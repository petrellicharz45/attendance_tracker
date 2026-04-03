class Leave {
  final int id;
  final int agentId;
  final String agentName;
  final String type;
  final String from;
  final String to;
  final String reason;
  final String status;
  final String tl;
  final String cover;

  Leave({
    required this.id,
    required this.agentId,
    required this.agentName,
    required this.type,
    required this.from,
    required this.to,
    required this.reason,
    required this.status,
    required this.tl,
    required this.cover,
  });

  Leave copyWith({int? id, String? status}) {
    return Leave(
      id: id ?? this.id,
      agentId: agentId,
      agentName: agentName,
      type: type,
      from: from,
      to: to,
      reason: reason,
      status: status ?? this.status,
      tl: tl,
      cover: cover,
    );
  }
}
