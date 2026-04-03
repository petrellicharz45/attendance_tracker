import 'dart:async';
import 'package:flutter/foundation.dart';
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

  static void start({
    required String shopName,
    required int agentId,
    required String scName,
    required String shop,
    required String region,
    required String tl,
  }) {
    stop();
    AppSession.monitoringLive = true;
    final loc = LocationService();
    _timer = Timer.periodic(const Duration(seconds: 45), (_) async {
      if (!AppSession.checkedIn) return;
      final res = await loc.checkWithinRadius(shopName: shopName);
      if (res.ok) return;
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
      await _notifs.add(
        NotificationItem(
          id: now.millisecondsSinceEpoch + 1,
          type: 'flag',
          msg: '$scName left $shop — ${res.distanceMeters}m away',
          time: t,
        ),
      );
      if (kDebugMode) {
        debugPrint('Live monitor: geofence breach');
      }
    });
  }

  static void stop() {
    _timer?.cancel();
    _timer = null;
    AppSession.monitoringLive = false;
  }
}
