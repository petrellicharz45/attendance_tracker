import 'dart:math';
import '../domain/entities/attendance_day.dart';

String _pad(int n) => n.toString().padLeft(2, '0');

String _rndTime(Random r, int baseH, [int maxM = 59]) {
  return '${_pad(baseH)}:${_pad(r.nextInt(maxM + 1))}';
}

Map<int, Map<String, AttendanceDay>> generateAttendance(
    List<int> agentIds, Random random) {
  final out = <int, Map<String, AttendanceDay>>{};
  final today = DateTime.now();
  for (final id in agentIds) {
    out[id] = {};
    for (var d = 29; d >= 0; d--) {
      final dt = today.subtract(Duration(days: d));
      final ds =
          '${dt.year}-${_pad(dt.month)}-${_pad(dt.day)}';
      final dow = dt.weekday;
      if (dow == DateTime.saturday || dow == DateTime.sunday) {
        out[id]![ds] = AttendanceDay(dateIso: ds, status: 'weekend', score: null);
        continue;
      }
      final p = random.nextDouble();
      if (p < 0.07) {
        out[id]![ds] = AttendanceDay(
          dateIso: ds,
          status: 'absent',
          score: 0,
        );
      } else if (p < 0.13) {
        out[id]![ds] = AttendanceDay(
          dateIso: ds,
          status: 'leave',
          score: null,
          leaveType: ['AL', 'SL', 'ML'][random.nextInt(3)],
        );
      } else if (p < 0.23) {
        final co = random.nextBool();
        out[id]![ds] = AttendanceDay(
          dateIso: ds,
          status: co ? 'late-in-out' : 'late-no-out',
          checkin: _rndTime(random, 8, 44),
          checkout: co ? _rndTime(random, 17, 58) : null,
          score: co ? 50 : 0,
        );
      } else {
        final co = random.nextDouble() > 0.08;
        out[id]![ds] = AttendanceDay(
          dateIso: ds,
          status: co ? 'present' : 'no-checkout',
          checkin: _rndTime(random, 7, 45),
          checkout: co ? _rndTime(random, 17, 58) : null,
          score: co ? 100 : 50,
        );
      }
    }
  }
  return out;
}
