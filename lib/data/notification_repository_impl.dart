import '../domain/entities/notification_item.dart';
import '../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl._();
  static final NotificationRepositoryImpl instance =
      NotificationRepositoryImpl._();
  factory NotificationRepositoryImpl() => instance;

  final List<NotificationItem> _items = _seed();

  static List<NotificationItem> _seed() => [
    NotificationItem(
      id: 1,
      type: 'flag',
      msg: 'George Okello — Entebbe Rd — absent, no leave',
      time: '08:35',
    ),
    NotificationItem(
      id: 2,
      type: 'late',
      msg: 'Hilda Apio checked in late at 08:22 — Jinja Depot',
      time: '08:24',
    ),
    NotificationItem(
      id: 3,
      type: 'leave',
      msg: 'Jane Akullo submitted sick leave (2 days)',
      time: '07:55',
    ),
  ];

  void reset() {
    _items
      ..clear()
      ..addAll(_seed());
  }

  @override
  Future<List<NotificationItem>> getAll() async =>
      List.unmodifiable(_items);

  @override
  Future<void> add(NotificationItem n) async {
    _items.insert(0, n);
  }

  @override
  Future<void> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = NotificationItem(
        id: _items[i].id,
        type: _items[i].type,
        msg: _items[i].msg,
        time: _items[i].time,
        read: true,
      );
    }
  }

  @override
  Future<void> markRead(int id) async {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final e = _items[i];
    _items[i] = NotificationItem(
      id: e.id,
      type: e.type,
      msg: e.msg,
      time: e.time,
      read: true,
    );
  }
}
