import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firebase_bootstrap.dart';
import '../core/location_service.dart';
import '../domain/entities/presence_record.dart';

class PresenceRepositoryImpl {
  PresenceRepositoryImpl._();

  static final PresenceRepositoryImpl instance = PresenceRepositoryImpl._();

  factory PresenceRepositoryImpl() => instance;

  final _location = LocationService();

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('agent_presence');

  Stream<List<PresenceRecord>> watchPresence() {
    if (!FirebaseBootstrap.isSupportedPlatform) {
      return const Stream<List<PresenceRecord>>.empty();
    }

    return _collection.snapshots().map((snap) {
      final items =
          snap.docs
              .map((doc) => _fromMap(doc.data()))
              .whereType<PresenceRecord>()
              .where((item) => item.isActive)
              .toList()
            ..sort((a, b) => a.agentName.compareTo(b.agentName));
      return items;
    });
  }

  Future<void> upsertPresence({
    required int agentId,
    required String agentName,
    required String shop,
    required String region,
    required bool isActive,
    required String status,
  }) async {
    if (!FirebaseBootstrap.isSupportedPlatform) return;

    final position = await _location.getCurrentPosition();
    if (position == null) return;

    await _collection.doc('$agentId').set({
      'agentId': agentId,
      'agentName': agentName,
      'shop': shop,
      'region': region,
      'lat': position.latitude,
      'lng': position.longitude,
      'isActive': isActive,
      'status': status,
      'lastSeen': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  Future<void> setActive(
    int agentId, {
    required bool isActive,
    String status = 'offline',
  }) async {
    if (!FirebaseBootstrap.isSupportedPlatform) return;

    await _collection.doc('$agentId').set({
      'isActive': isActive,
      'status': status,
      'lastSeen': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  PresenceRecord? _fromMap(Map<String, dynamic> data) {
    final lat = data['lat'];
    final lng = data['lng'];
    final agentId = data['agentId'];
    if (lat is! num || lng is! num || agentId is! int) return null;

    return PresenceRecord(
      agentId: agentId,
      agentName: '${data['agentName'] ?? 'Agent'}',
      shop: '${data['shop'] ?? ''}',
      region: '${data['region'] ?? ''}',
      lat: lat.toDouble(),
      lng: lng.toDouble(),
      isActive: data['isActive'] == true,
      status: '${data['status'] ?? 'active'}',
    );
  }
}
