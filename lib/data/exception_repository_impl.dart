import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firebase_bootstrap.dart';
import '../domain/entities/exception.dart';
import '../domain/repositories/exception_repository.dart';

class ExceptionRepositoryImpl implements ExceptionRepository {
  ExceptionRepositoryImpl._();
  static final ExceptionRepositoryImpl instance = ExceptionRepositoryImpl._();
  factory ExceptionRepositoryImpl() => instance;

  final List<ExceptionRecord> _exceptions = [];
  bool _loaded = false;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('exceptions');

  static List<ExceptionRecord> _seed() => [
    ExceptionRecord(
      id: 1,
      scId: 1,
      scName: 'Faith Nakato',
      shop: 'Kampala Main',
      region: 'Central',
      tl: 'Amara Osei',
      date: '2026-03-16',
      leftAt: '09:14',
      returnedAt: '09:38',
      durationMins: 24,
      maxDistanceM: 47,
      escalated: false,
      escalateReason: null,
      isActive: false,
    ),
    ExceptionRecord(
      id: 2,
      scId: 1,
      scName: 'Faith Nakato',
      shop: 'Kampala Main',
      region: 'Central',
      tl: 'Amara Osei',
      date: '2026-03-16',
      leftAt: '11:52',
      returnedAt: '12:26',
      durationMins: 34,
      maxDistanceM: 89,
      escalated: true,
      escalateReason: '30+ min absence occurred twice in one day',
      isActive: false,
    ),
    ExceptionRecord(
      id: 3,
      scId: 8,
      scName: 'Moses Onen',
      shop: 'Mbale Store',
      region: 'Eastern',
      tl: 'Brian Mukasa',
      date: '2026-03-16',
      leftAt: '10:05',
      returnedAt: '11:18',
      durationMins: 73,
      maxDistanceM: 214,
      escalated: true,
      escalateReason: 'Single absence exceeded 1 hour (73 min)',
      isActive: false,
    ),
  ];

  void reset() {
    _exceptions
      ..clear()
      ..addAll(_seed());
    _loaded = true;
  }

  Future<void> load() async {
    if (_loaded) return;

    if (!FirebaseBootstrap.isSupportedPlatform) {
      reset();
      return;
    }

    try {
      await _seedMissingExceptions();
      final snap = await _collection.get();
      final loaded =
          snap.docs
              .map((doc) => _fromMap(doc.id, doc.data()))
              .whereType<ExceptionRecord>()
              .toList()
            ..sort((a, b) => b.id.compareTo(a.id));

      if (loaded.isEmpty) {
        reset();
        return;
      }

      _exceptions
        ..clear()
        ..addAll(loaded);
      _loaded = true;
    } catch (_) {
      reset();
    }
  }

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    await load();
  }

  Future<void> _seedMissingExceptions() async {
    final batch = FirebaseFirestore.instance.batch();

    for (final record in _seed()) {
      final ref = _collection.doc('${record.id}');
      final snap = await ref.get();
      final data = snap.data();
      if (!snap.exists || data == null || data.isEmpty) {
        batch.set(ref, _toMap(record), SetOptions(merge: true));
      }
    }

    await batch.commit();
  }

  Map<String, dynamic> _toMap(ExceptionRecord record) {
    return {
      'id': record.id,
      'scId': record.scId,
      'scName': record.scName,
      'shop': record.shop,
      'region': record.region,
      'tl': record.tl,
      'date': record.date,
      'leftAt': record.leftAt,
      'returnedAt': record.returnedAt,
      'durationMins': record.durationMins,
      'maxDistanceM': record.maxDistanceM,
      'escalated': record.escalated,
      'escalateReason': record.escalateReason,
      'isActive': record.isActive,
    };
  }

  ExceptionRecord? _fromMap(String docId, Map<String, dynamic> data) {
    final parsedId = data['id'] is int
        ? data['id'] as int
        : int.tryParse('${data['id'] ?? docId}');
    final parsedScId = data['scId'] is int
        ? data['scId'] as int
        : int.tryParse('${data['scId'] ?? ''}');
    final parsedDistance = data['maxDistanceM'] is int
        ? data['maxDistanceM'] as int
        : int.tryParse('${data['maxDistanceM'] ?? 0}');
    if (parsedId == null || parsedScId == null || parsedDistance == null) {
      return null;
    }

    return ExceptionRecord(
      id: parsedId,
      scId: parsedScId,
      scName: '${data['scName'] ?? 'Unknown Agent'}',
      shop: '${data['shop'] ?? ''}',
      region: '${data['region'] ?? ''}',
      tl: '${data['tl'] ?? ''}',
      date: '${data['date'] ?? ''}',
      leftAt: '${data['leftAt'] ?? ''}',
      returnedAt: data['returnedAt'] as String?,
      durationMins: data['durationMins'] is int
          ? data['durationMins'] as int
          : null,
      maxDistanceM: parsedDistance,
      escalated: data['escalated'] == true,
      escalateReason: data['escalateReason'] as String?,
      isActive: data['isActive'] == true,
    );
  }

  @override
  Future<List<ExceptionRecord>> getExceptions() async {
    await _ensureLoaded();
    return List.unmodifiable(_exceptions);
  }

  @override
  Future<void> addException(ExceptionRecord record) async {
    await _ensureLoaded();
    _exceptions.insert(0, record);

    if (FirebaseBootstrap.isSupportedPlatform) {
      await _collection
          .doc('${record.id}')
          .set(_toMap(record), SetOptions(merge: true));
    }
  }
}
