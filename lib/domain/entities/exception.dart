class ExceptionRecord {
  final int id;
  final int scId;
  final String scName;
  final String shop;
  final String region;
  final String tl;
  final String date;
  final String leftAt;
  final String? returnedAt;
  final int? durationMins;
  final int maxDistanceM;
  final bool escalated;
  final String? escalateReason;
  final bool isActive;

  ExceptionRecord({
    required this.id,
    required this.scId,
    required this.scName,
    required this.shop,
    required this.region,
    required this.tl,
    required this.date,
    required this.leftAt,
    this.returnedAt,
    this.durationMins,
    required this.maxDistanceM,
    required this.escalated,
    this.escalateReason,
    this.isActive = false,
  });
}
