import 'package:geolocator/geolocator.dart';

import '../data/settings_repository_impl.dart';

class ShopCoords {
  final double lat;
  final double lng;

  const ShopCoords(this.lat, this.lng);
}

class GeofenceResult {
  final bool ok;
  final int distanceMeters;
  final String? message;

  const GeofenceResult({
    required this.ok,
    required this.distanceMeters,
    this.message,
  });
}

class LocationService {
  LocationService();

  /// Exposed for map markers.
  static const Map<String, ShopCoords> shopLocations = {
    'Kampala Main': ShopCoords(0.3163, 32.5856),
    'Entebbe Rd': ShopCoords(0.2989, 32.5519),
    'Namirembe': ShopCoords(0.3122, 32.5711),
    'Mbarara Hub': ShopCoords(-0.6062, 30.6562),
    'Fort Portal': ShopCoords(0.6710, 30.2748),
    'Jinja Depot': ShopCoords(0.4244, 33.2041),
    'Mbale Store': ShopCoords(1.0842, 34.1754),
    'Gulu Branch': ShopCoords(2.7747, 32.2990),
  };

  Future<bool> _ensurePermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<Position?> getCurrentPosition() async {
    final allowed = await _ensurePermission();
    if (!allowed) return null;

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<GeofenceResult> checkWithinRadius({
    required String shopName,
    int? radiusMeters,
  }) async {
    final coords = shopLocations[shopName];
    if (coords == null) {
      return const GeofenceResult(
        ok: true,
        distanceMeters: 0,
        message: 'Shop coordinates not configured.',
      );
    }

    final pos = await getCurrentPosition();
    if (pos == null) {
      return const GeofenceResult(
        ok: false,
        distanceMeters: -1,
        message: 'Location permission denied or GPS disabled.',
      );
    }

    final settings = await SettingsRepositoryImpl().load();
    final effectiveRadius = radiusMeters ?? settings.geofenceRadiusMeters;

    final distance = Geolocator.distanceBetween(
      pos.latitude,
      pos.longitude,
      coords.lat,
      coords.lng,
    ).round();

    if (distance <= effectiveRadius) {
      return GeofenceResult(ok: true, distanceMeters: distance);
    }

    return GeofenceResult(
      ok: false,
      distanceMeters: distance,
      message:
          'You are ${distance}m away from $shopName. Must be within ${effectiveRadius}m to check in.',
    );
  }
}
