import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firebase_bootstrap.dart';
import '../domain/entities/operational_settings.dart';
import '../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl._();

  static final SettingsRepositoryImpl instance = SettingsRepositoryImpl._();

  factory SettingsRepositoryImpl() => instance;

  OperationalSettings _current = const OperationalSettings();
  bool _loaded = false;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('settings');

  @override
  OperationalSettings get current => _current;

  @override
  Future<OperationalSettings> load() async {
    if (_loaded) return _current;

    if (!FirebaseBootstrap.isSupportedPlatform) {
      _loaded = true;
      return _current;
    }

    try {
      final snap = await _collection.doc('operational').get();
      final data = snap.data();
      if (data == null) {
        await save(_current);
        return _current;
      }

      final radius = data['geofenceRadiusMeters'];
      _current = OperationalSettings(
        notifyEnabled: data['notifyEnabled'] is bool
            ? data['notifyEnabled'] as bool
            : _current.notifyEnabled,
        strictGeofence: data['strictGeofence'] is bool
            ? data['strictGeofence'] as bool
            : _current.strictGeofence,
        geofenceRadiusMeters: radius is int
            ? radius
            : radius is String
            ? int.tryParse(radius) ?? _current.geofenceRadiusMeters
            : _current.geofenceRadiusMeters,
      );
    } catch (_) {
      // Keep defaults if Firestore is unavailable.
    }

    _loaded = true;
    return _current;
  }

  @override
  Future<void> save(OperationalSettings settings) async {
    _current = settings;
    _loaded = true;

    if (!FirebaseBootstrap.isSupportedPlatform) return;

    await _collection.doc('operational').set({
      'notifyEnabled': settings.notifyEnabled,
      'strictGeofence': settings.strictGeofence,
      'geofenceRadiusMeters': settings.geofenceRadiusMeters,
    }, SetOptions(merge: true));
  }
}
