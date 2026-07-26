import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firebase_bootstrap.dart';
import '../domain/entities/leave.dart';
import '../domain/repositories/leave_repository.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  LeaveRepositoryImpl._();
  static final LeaveRepositoryImpl instance = LeaveRepositoryImpl._();
  factory LeaveRepositoryImpl() => instance;

  final List<Leave> _leaves = [];
  bool _loaded = false;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('leaves');

  static List<Leave> _seed() => [
    Leave(
      id: 1,
      agentId: 2,
      agentName: 'George Okello',
      type: 'AL',
      from: '2026-03-18',
      to: '2026-03-21',
      reason: 'Family event',
      status: 'pending',
      tl: 'Amara Osei',
      cover: 'Faith Nakato',
    ),
    Leave(
      id: 2,
      agentId: 5,
      agentName: 'Jane Akullo',
      type: 'SL',
      from: '2026-03-13',
      to: '2026-03-14',
      reason: 'Medical',
      status: 'pending',
      tl: 'David Ssali',
      cover: '',
    ),
    Leave(
      id: 3,
      agentId: 7,
      agentName: 'Linda Atim',
      type: 'ML',
      from: '2026-04-01',
      to: '2026-05-13',
      reason: 'Maternity',
      status: 'approved',
      tl: 'Cynthia Adong',
      cover: 'Cover assigned',
    ),
  ];

  void reset() {
    _leaves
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
      await _seedMissingLeaves();
      final snap = await _collection.get();
      final loaded =
          snap.docs
              .map((doc) => _fromMap(doc.id, doc.data()))
              .whereType<Leave>()
              .toList()
            ..sort((a, b) => a.id.compareTo(b.id));

      if (loaded.isEmpty) {
        reset();
        return;
      }

      _leaves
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

  Future<void> _seedMissingLeaves() async {
    final batch = FirebaseFirestore.instance.batch();

    for (final leave in _seed()) {
      final ref = _collection.doc('${leave.id}');
      final snap = await ref.get();
      final data = snap.data();
      if (!snap.exists || data == null || data.isEmpty) {
        batch.set(ref, _toMap(leave), SetOptions(merge: true));
      }
    }

    await batch.commit();
  }

  Map<String, dynamic> _toMap(Leave leave) {
    return {
      'id': leave.id,
      'agentId': leave.agentId,
      'agentName': leave.agentName,
      'type': leave.type,
      'from': leave.from,
      'to': leave.to,
      'reason': leave.reason,
      'status': leave.status,
      'tl': leave.tl,
      'cover': leave.cover,
    };
  }

  Leave? _fromMap(String docId, Map<String, dynamic> data) {
    if (data.isEmpty && int.tryParse(docId) == null) return null;

    final idValue = data['id'];
    final parsedId = idValue is int
        ? idValue
        : idValue is String
        ? int.tryParse(idValue)
        : int.tryParse(docId);
    final agentIdValue = data['agentId'];
    final parsedAgentId = agentIdValue is int
        ? agentIdValue
        : agentIdValue is String
        ? int.tryParse(agentIdValue)
        : null;
    if (parsedId == null || parsedAgentId == null) return null;

    return Leave(
      id: parsedId,
      agentId: parsedAgentId,
      agentName: '${data['agentName'] ?? 'Unknown Agent'}',
      type: '${data['type'] ?? 'AL'}',
      from: '${data['from'] ?? ''}',
      to: '${data['to'] ?? ''}',
      reason: '${data['reason'] ?? ''}',
      status: '${data['status'] ?? 'pending'}',
      tl: '${data['tl'] ?? ''}',
      cover: '${data['cover'] ?? ''}',
    );
  }

  @override
  Future<List<Leave>> getLeavesForAgent(int agentId) async {
    await _ensureLoaded();
    return _leaves.where((l) => l.agentId == agentId).toList();
  }

  @override
  Future<List<Leave>> getAll() async {
    await _ensureLoaded();
    return List.unmodifiable(_leaves);
  }

  @override
  Future<void> submitLeave(Leave leave) async {
    await _ensureLoaded();
    final nextId = _leaves.isEmpty
        ? 1
        : _leaves.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    final created = leave.copyWith(id: nextId);
    _leaves.add(created);

    if (FirebaseBootstrap.isSupportedPlatform) {
      await _collection.doc('$nextId').set(_toMap(created));
    }
  }

  @override
  Future<void> updateStatus(int id, String status) async {
    await _ensureLoaded();
    final i = _leaves.indexWhere((l) => l.id == id);
    if (i >= 0) _leaves[i] = _leaves[i].copyWith(status: status);

    if (FirebaseBootstrap.isSupportedPlatform) {
      await _collection.doc('$id').set({
        'status': status,
      }, SetOptions(merge: true));
    }
  }
}
