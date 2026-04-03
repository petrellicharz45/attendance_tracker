import '../entities/attendance_day.dart';

abstract class AttendanceRepository {
  Future<List<AttendanceDay>> getAttendanceForAgent(int agentId);
  Future<AttendanceDay?> getTodayForAgent(int agentId);
  Future<void> recordCheckIn(int agentId, {String? checkinTime});
  Map<int, Map<String, AttendanceDay>> get rawMap;
}
