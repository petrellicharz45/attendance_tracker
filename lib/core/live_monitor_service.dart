import 'dart:async';
import 'package:flutter/foundation.dart';

import 'android_background_tracking_service.dart';
import '../data/presence_repository_impl.dart';
import '../data/settings_repository_impl.dart';
import '../domain/entities/exception.dart';
import '../data/exception_repository_impl.dart';
import '../data/notification_repository_impl.dart';
import '../domain/entities/notification_item.dart';
import 'location_service.dart';
import 'session.dart';

class LiveMonitorService {
  LiveMonitorService._();
  static Timer? _timer;
  static final _exceptions = ExceptionRepositoryImpl();
  static final _notifs = NotificationRepositoryImpl();
  static final _presence = PresenceRepositoryImpl();

  static Future<String?> start({
    required String shopName,
    required int agentId,
    required String scName,
    required String shop,
    required String region,
    required String tl,
  }) async {
    stop();
    AppSession.monitoringLive = true;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final result = await AndroidBackgroundTrackingService.start(
        shopName: shopName,
        agentId: agentId,
        agentName: scName,
        shop: shop,
        region: region,
        tl: tl,
      );
      if (result.started) {
        return null;
      }

      _startForegroundFallback(
        shopName: shopName,
        agentId: agentId,
        scName: scName,
        shop: shop,
        region: region,
        tl: tl,
      );
      return result.message;
    }

    _startForegroundFallback(
      shopName: shopName,
      agentId: agentId,
      scName: scName,
      shop: shop,
      region: region,
      tl: tl,
    );
    return null;
  }

  static void _startForegroundFallback({
    required String shopName,
    required int agentId,
    required String scName,
    required String shop,
    required String region,
    required String tl,
  }) {
    final loc = LocationService();
    _timer = Timer.periodic(const Duration(seconds: 45), (_) async {
      if (!AppSession.checkedIn) return;
      final settings = await SettingsRepositoryImpl().load();
      await _presence.upsertPresence(
        agentId: agentId,
        agentName: scName,
        shop: shop,
        region: region,
        isActive: true,
        status: 'monitoring',
      );
      final res = await loc.checkWithinRadius(shopName: shopName);
      if (res.ok) return;
      await _presence.upsertPresence(
        agentId: agentId,
        agentName: scName,
        shop: shop,
        region: region,
        isActive: true,
        status: 'breach',
      );
      final now = DateTime.now();
      final ds =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final t =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      await _exceptions.addException(
        ExceptionRecord(
          id: now.millisecondsSinceEpoch,
          scId: agentId,
          scName: scName,
          shop: shop,
          region: region,
          tl: tl,
          date: ds,
          leftAt: t,
          returnedAt: null,
          durationMins: null,
          maxDistanceM: res.distanceMeters >= 0 ? res.distanceMeters : 0,
          escalated: false,
          escalateReason: res.message,
          isActive: true,
        ),
      );
      if (settings.notifyEnabled) {
        await _notifs.add(
          NotificationItem(
            id: now.millisecondsSinceEpoch + 1,
            type: 'flag',
            msg: '$scName left $shop — ${res.distanceMeters}m away',
            time: t,
          ),
        );
      }
      if (kDebugMode) {
        debugPrint('Live monitor: geofence breach');
      }
    });
  }

  static void stop() {
    _timer?.cancel();
    _timer = null;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      unawaited(AndroidBackgroundTrackingService.stop());
    }
    final agentId = AppSession.current?.agentId;
    if (agentId != null) {
      unawaited(_presence.setActive(agentId, isActive: false));
    }
    AppSession.monitoringLive = false;
  }
}
