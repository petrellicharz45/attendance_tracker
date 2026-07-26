class PresenceRecord {
  final int agentId;
  final String agentName;
  final String shop;
  final String region;
  final double lat;
  final double lng;
  final bool isActive;
  final String status;

  const PresenceRecord({
    required this.agentId,
    required this.agentName,
    required this.shop,
    required this.region,
    required this.lat,
    required this.lng,
    required this.isActive,
    required this.status,
  });
}
