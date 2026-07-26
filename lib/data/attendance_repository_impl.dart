import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firebase_bootstrap.dart';
import '../domain/entities/attendance_day.dart';
import '../domain/repositories/attendance_repository.dart';
import 'attendance_gen.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl._();
  static final AttendanceRepositoryImpl instance = AttendanceRepositoryImpl._();
  factory AttendanceRepositoryImpl() => instance;

  Map<int, Map<String, AttendanceDay>> _map = {};

  Future<void> ensureInit(List<int> agentIds) async {
    final seedMap = generateAttendance(agentIds, Random(42));

    if (!FirebaseBootstrap.isSupportedPlatform) {
      _map = seedMap;
      return;
    }

    try {
      await _seedMissingAttendance(seedMap);
      await _loadRemoteAttendance(agentIds, fallback: seedMap);
    } catch (_) {
      _map = seedMap;
    }
  }

  void reset(List<int> agentIds) {
    _map = generateAttendance(agentIds, Random(42));
  }

  @override
  Map<int, Map<String, AttendanceDay>> get rawMap => _map;

  Future<void> _seedMissingAttendance(
    Map<int, Map<String, AttendanceDay>> seedMap,
  ) async {
    final batch = FirebaseFirestore.instance.batch();

    for (final entry in seedMap.entries) {
      final attendanceRef = FirebaseFirestore.instance
          .collection('agents')
          .doc('${entry.key}')
          .collection('attendance');
      final existing = await attendanceRef.get();
      final existingIds = existing.docs.map((doc) => doc.id).toSet();

      for (final dayEntry in entry.value.entries) {
        if (existingIds.contains(dayEntry.key)) continue;

        batch.set(
          attendanceRef.doc(dayEntry.key),
          _toMap(dayEntry.value),
          SetOptions(merge: true),
        );
      }
    }

    await batch.commit();
  }

  Future<void> _loadRemoteAttendance(
    List<int> agentIds, {
    required Map<int, Map<String, AttendanceDay>> fallback,
  }) async {
    final out = <int, Map<String, AttendanceDay>>{};

    for (final agentId in agentIds) {
      final snap = await FirebaseFirestore.instance
          .collection('agents')
          .doc('$agentId')
          .collection('attendance')
          .get();

      if (snap.docs.isEmpty) {
        out[agentId] = Map<String, AttendanceDay>.from(fallback[agentId] ?? {});
        continue;
      }

      final days = <String, AttendanceDay>{};
      for (final doc in snap.docs) {
        final day = _fromMap(doc.id, doc.data());
        days[day.dateIso] = day;
      }
      out[agentId] = days;
    }

    _map = out;
  }

  Map<String, dynamic> _toMap(AttendanceDay day) {
    return {
      'dateIso': day.dateIso,
      'status': day.status,
      'score': day.score,
      'checkin': day.checkin,
      'checkout': day.checkout,
      'leaveType': day.leaveType,
    };
  }

  AttendanceDay _fromMap(String docId, Map<String, dynamic> data) {
    return AttendanceDay(
      dateIso: '${data['dateIso'] ?? docId}',
      status: '${data['status'] ?? 'absent'}',
      score: data['score'] is int ? data['score'] as int : null,
      checkin: data['checkin'] as String?,
      checkout: data['checkout'] as String?,
      leaveType: data['leaveType'] as String?,
    );
  }

  @override
  Future<List<AttendanceDay>> getAttendanceForAgent(int agentId) async {
    final m = _map[agentId];
    if (m == null) return [];
    final list = m.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return list.map((e) => e.value).toList();
  }

  @override
  Future<AttendanceDay?> getTodayForAgent(int agentId) async {
    final t = DateTime.now();
    final ds =
        '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
    return _map[agentId]?[ds];
  }

  @override
  Future<void> recordCheckIn(int agentId, {String? checkinTime}) async {
    final t = DateTime.now();
    final ds =
        '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
    _map.putIfAbsent(agentId, () => {});
    final time =
        checkinTime ??
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    _map[agentId]![ds] = AttendanceDay(
      dateIso: ds,
      status: 'present',
      score: 100,
      checkin: time,
      checkout: null,
    );

    if (FirebaseBootstrap.isSupportedPlatform) {
      await FirebaseFirestore.instance
          .collection('agents')
          .doc('$agentId')
          .collection('attendance')
          .doc(ds)
          .set(_toMap(_map[agentId]![ds]!), SetOptions(merge: true));
    }
  }
}
