import '../entities/notification_item.dart';

abstract class NotificationRepository {
  Future<List<NotificationItem>> getAll();
  Future<void> add(NotificationItem n);
  Future<void> markAllRead();
  Future<void> markRead(int id);
}
