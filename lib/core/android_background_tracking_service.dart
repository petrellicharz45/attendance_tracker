import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';

import '../data/settings_repository_impl.dart';
import 'firebase_bootstrap.dart';
import 'location_service.dart';

class AndroidTrackingStartResult {
  final bool started;
  final String? message;

  const AndroidTrackingStartResult({required this.started, this.message});
}

class AndroidBackgroundTrackingService {
  AndroidBackgroundTrackingService._();

  static final FlutterBackgroundService _service = FlutterBackgroundService();
  static bool _configured = false;

  static Future<void> initialize() async {
    if (!Platform.isAndroid || _configured) return;

    await _service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _backgroundTrackingEntryPoint,
        autoStart: false,
        autoStartOnBoot: false,
        isForegroundMode: true,
        initialNotificationTitle: 'Attendance Tracker',
        initialNotificationContent: 'Live location standby',
        notificationChannelId: _channelId,
        foregroundServiceNotificationId: _notificationId,
        foregroundServiceTypes: [AndroidForegroundType.location],
      ),
      iosConfiguration: IosConfiguration(),
    );

    _configured = true;
  }

  static Future<AndroidTrackingStartResult> start({
    required String shopName,
    required int agentId,
    required String agentName,
    required String shop,
    required String region,
    required String tl,
  }) async {
    if (!Platform.isAndroid) {
      return const AndroidTrackingStartResult(started: false);
    }

    final permissionMessage = await _ensurePermissionReadiness();
    if (permissionMessage != null) {
      return AndroidTrackingStartResult(
        started: false,
        message: permissionMessage,
      );
    }

    await initialize();
    final settings = await SettingsRepositoryImpl().load();
    final coords = LocationService.shopLocations[shopName];

    if (!await _service.isRunning()) {
      await _service.startService();
      await Future<void>.delayed(const Duration(milliseconds: 600));
    }

    _service.invoke('startTracking', {
      'shopName': shopName,
      'agentId': agentId,
      'agentName': agentName,
      'shop': shop,
      'region': region,
      'tl': tl,
      'geofenceRadiusMeters': settings.geofenceRadiusMeters,
      'notifyEnabled': settings.notifyEnabled,
      'shopLat': coords?.lat,
      'shopLng': coords?.lng,
    });

    return const AndroidTrackingStartResult(started: true);
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;

    await initialize();
    if (await _service.isRunning()) {
      _service.invoke('stopTracking');
    }
  }

  static Future<String?> _ensurePermissionReadiness() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return 'Turn on device location to keep live tracking active in the background.';
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return 'Location permission was denied, so only on-screen tracking is available.';
    }

    if (permission == LocationPermission.deniedForever) {
      return 'Location permission is permanently denied. Enable it in Android app settings to allow background tracking.';
    }

    if (permission != LocationPermission.always) {
      permission = await Geolocator.requestPermission();
    }

    if (permission != LocationPermission.always) {
      return 'Background tracking needs "Allow all the time" location access on Android. The app will still monitor location while it stays open.';
    }

    return null;
  }
}

const String _channelId = 'attendance_live_tracking';
const int _notificationId = 8142;
const Duration _breachCooldown = Duration(minutes: 5);

StreamSubscription<Position>? _backgroundPositionSubscription;
Map<String, dynamic>? _activeTrackingPayload;
DateTime? _lastBreachAlertAt;

@pragma('vm:entry-point')
Future<void> _backgroundTrackingEntryPoint(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();

  if (service is AndroidServiceInstance) {
    await service.setForegroundNotificationInfo(
      title: 'Attendance Tracker',
      content: 'Live location standby',
    );
  }

  service.on('startTracking').listen((event) async {
    if (event == null) return;
    await _startBackgroundTracking(service, Map<String, dynamic>.from(event));
  });

  service.on('stopTracking').listen((event) async {
    await _stopBackgroundTracking(service);
  });
}

Future<void> _startBackgroundTracking(
  ServiceInstance service,
  Map<String, dynamic> payload,
) async {
  _activeTrackingPayload = payload;
  _lastBreachAlertAt = null;
  await _backgroundPositionSubscription?.cancel();

  if (service is AndroidServiceInstance) {
    await service.setForegroundNotificationInfo(
      title: 'Attendance Tracker',
      content: 'Tracking ${payload['agentName'] ?? 'agent'} live location',
    );
  }

  const locationSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10,
  );

  _backgroundPositionSubscription =
      Geolocator.getPositionStream(locationSettings: locationSettings).listen((
        position,
      ) async {
        await _handleBackgroundPositionUpdate(position);
      });
}

Future<void> _stopBackgroundTracking(ServiceInstance service) async {
  await _backgroundPositionSubscription?.cancel();
  _backgroundPositionSubscription = null;

  final payload = _activeTrackingPayload;
  _activeTrackingPayload = null;

  final agentId = _asInt(payload?['agentId']);
  if (agentId != null) {
    await FirebaseFirestore.instance
        .collection('agent_presence')
        .doc('$agentId')
        .set({
          'isActive': false,
          'status': 'offline',
          'lastSeen': Timestamp.now(),
        }, SetOptions(merge: true));
  }

  await service.stopSelf();
}

Future<void> _handleBackgroundPositionUpdate(Position position) async {
  final payload = _activeTrackingPayload;
  if (payload == null) return;

  final agentId = _asInt(payload['agentId']);
  final shopLat = _asDouble(payload['shopLat']);
  final shopLng = _asDouble(payload['shopLng']);
  if (agentId == null) return;

  final radiusMeters = _asInt(payload['geofenceRadiusMeters']) ?? 25;
  final distanceMeters = shopLat != null && shopLng != null
      ? Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          shopLat,
          shopLng,
        ).round()
      : 0;
  final insideGeofence =
      shopLat == null || shopLng == null || distanceMeters <= radiusMeters;
  final status = insideGeofence ? 'monitoring' : 'breach';
  final now = DateTime.now();
  final firestore = FirebaseFirestore.instance;

  await firestore.collection('agent_presence').doc('$agentId').set({
    'agentId': agentId,
    'agentName': '${payload['agentName'] ?? 'Agent'}',
    'shop': '${payload['shop'] ?? ''}',
    'region': '${payload['region'] ?? ''}',
    'lat': position.latitude,
    'lng': position.longitude,
    'isActive': true,
    'status': status,
    'lastSeen': Timestamp.now(),
  }, SetOptions(merge: true));

  if (insideGeofence) {
    return;
  }

  final shouldNotify =
      _lastBreachAlertAt == null ||
      now.difference(_lastBreachAlertAt!) >= _breachCooldown;
  if (!shouldNotify) return;

  _lastBreachAlertAt = now;
  final dateText =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  final timeText =
      '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  final reason =
      'You are ${distanceMeters}m away from ${payload['shopName']}. Must be within ${radiusMeters}m to stay compliant.';

  await firestore
      .collection('exceptions')
      .doc('${now.microsecondsSinceEpoch}')
      .set({
        'id': now.microsecondsSinceEpoch,
        'scId': agentId,
        'scName': '${payload['agentName'] ?? 'Agent'}',
        'shop': '${payload['shop'] ?? ''}',
        'region': '${payload['region'] ?? ''}',
        'tl': '${payload['tl'] ?? '-'}',
        'date': dateText,
        'leftAt': timeText,
        'returnedAt': null,
        'durationMins': null,
        'maxDistanceM': distanceMeters,
        'escalated': false,
        'escalateReason': reason,
        'isActive': true,
      });

  if (payload['notifyEnabled'] == true) {
    await firestore
        .collection('notifications')
        .doc('${now.microsecondsSinceEpoch + 1}')
        .set({
          'id': now.microsecondsSinceEpoch + 1,
          'type': 'flag',
          'msg':
              '${payload['agentName']} left ${payload['shop']} — ${distanceMeters}m away',
          'time': timeText,
          'read': false,
        });
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return null;
}
