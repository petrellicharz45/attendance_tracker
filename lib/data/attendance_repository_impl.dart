import 'dart:math';
import '../domain/entities/attendance_day.dart';
import '../domain/repositories/attendance_repository.dart';
import 'attendance_gen.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl._();
  static final AttendanceRepositoryImpl instance =
      AttendanceRepositoryImpl._();
  factory AttendanceRepositoryImpl() => instance;

  late Map<int, Map<String, AttendanceDay>> _map;

  void ensureInit(List<int> agentIds) {
    _map = generateAttendance(agentIds, Random(42));
  }

  void reset(List<int> agentIds) {
    _map = generateAttendance(agentIds, Random(42));
  }

  @override
  Map<int, Map<String, AttendanceDay>> get rawMap => _map;

  @override
  Future<List<AttendanceDay>> getAttendanceForAgent(int agentId) async {
    final m = _map[agentId];
    if (m == null) return [];
    final list = m.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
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
    final time = checkinTime ??
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    _map[agentId]![ds] = AttendanceDay(
      dateIso: ds,
      status: 'present',
      score: 100,
      checkin: time,
      checkout: null,
    );
  }
}
