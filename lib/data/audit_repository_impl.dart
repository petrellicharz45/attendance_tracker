import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firebase_bootstrap.dart';
import '../domain/entities/audit_entry.dart';
import '../domain/repositories/audit_repository.dart';

class AuditRepositoryImpl implements AuditRepository {
  AuditRepositoryImpl._();
  static final AuditRepositoryImpl instance = AuditRepositoryImpl._();
  factory AuditRepositoryImpl() => instance;

  final List<AuditEntry> _logs = [];
  bool _loaded = false;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('audit_logs');

  static List<AuditEntry> _seed() => [
    AuditEntry(
      msg: 'System started — attendance tracking active',
      time: '08:00',
      actor: 'System',
    ),
    AuditEntry(
      msg: 'Faith Nakato checked in at 07:52 — Kampala Main',
      time: '07:52',
      actor: 'Faith Nakato',
    ),
  ];

  void reset() {
    _logs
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
      await _seedMissingLogs();
      final snap = await _collection.get();
      final loaded = snap.docs.map((doc) => _fromMap(doc.data())).toList();

      if (loaded.isEmpty) {
        reset();
        return;
      }

      _logs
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

  Future<void> _seedMissingLogs() async {
    final batch = FirebaseFirestore.instance.batch();
    final seeds = _seed();

    for (var i = 0; i < seeds.length; i++) {
      final ref = _collection.doc('${i + 1}');
      final snap = await ref.get();
      final data = snap.data();
      if (!snap.exists || data == null || data.isEmpty) {
        batch.set(ref, _toMap(seeds[i]), SetOptions(merge: true));
      }
    }

    await batch.commit();
  }

  Map<String, dynamic> _toMap(AuditEntry entry) {
    return {'msg': entry.msg, 'time': entry.time, 'actor': entry.actor};
  }

  AuditEntry _fromMap(Map<String, dynamic> data) {
    return AuditEntry(
      msg: '${data['msg'] ?? ''}',
      time: '${data['time'] ?? ''}',
      actor: '${data['actor'] ?? ''}',
    );
  }

  @override
  Future<List<AuditEntry>> getAll() async {
    await _ensureLoaded();
    return List.unmodifiable(_logs.reversed.toList());
  }

  @override
  Future<void> add(String msg, String actor) async {
    await _ensureLoaded();
    final t = DateTime.now();
    final time =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final entry = AuditEntry(msg: msg, time: time, actor: actor);
    _logs.add(entry);

    if (FirebaseBootstrap.isSupportedPlatform) {
      await _collection.doc('${t.millisecondsSinceEpoch}').set(_toMap(entry));
    }
  }
}
