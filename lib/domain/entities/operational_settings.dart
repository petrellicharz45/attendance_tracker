class OperationalSettings {
  final bool notifyEnabled;
  final bool strictGeofence;
  final int geofenceRadiusMeters;

  const OperationalSettings({
    this.notifyEnabled = true,
    this.strictGeofence = true,
    this.geofenceRadiusMeters = 8,
  });

  OperationalSettings copyWith({
    bool? notifyEnabled,
    bool? strictGeofence,
    int? geofenceRadiusMeters,
  }) {
    return OperationalSettings(
      notifyEnabled: notifyEnabled ?? this.notifyEnabled,
      strictGeofence: strictGeofence ?? this.strictGeofence,
      geofenceRadiusMeters: geofenceRadiusMeters ?? this.geofenceRadiusMeters,
    );
  }
}
