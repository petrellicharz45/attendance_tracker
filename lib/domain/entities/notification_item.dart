class NotificationItem {
  final int id;
  final String type;
  final String msg;
  final String time;
  final bool read;

  NotificationItem({
    required this.id,
    required this.type,
    required this.msg,
    required this.time,
    this.read = false,
  });
}

