class AttendanceDay {
  final String dateIso;
  final String status;
  final int? score;
  final String? checkin;
  final String? checkout;
  final String? leaveType;

  const AttendanceDay({
    required this.dateIso,
    required this.status,
    this.score,
    this.checkin,
    this.checkout,
    this.leaveType,
  });
}
