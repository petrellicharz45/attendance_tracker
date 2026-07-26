import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firebase_bootstrap.dart';
import '../domain/entities/notification_item.dart';
import '../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl._();
  static final NotificationRepositoryImpl instance =
      NotificationRepositoryImpl._();
  factory NotificationRepositoryImpl() => instance;

  final List<NotificationItem> _items = [];
  bool _loaded = false;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('notifications');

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
    _loaded = true;
  }

  Future<void> load() async {
    if (_loaded) return;

    if (!FirebaseBootstrap.isSupportedPlatform) {
      reset();
      return;
    }

    try {
      await _seedMissingNotifications();
      final snap = await _collection.get();
      final loaded =
          snap.docs
              .map((doc) => _fromMap(doc.id, doc.data()))
              .whereType<NotificationItem>()
              .toList()
            ..sort((a, b) => b.id.compareTo(a.id));

      if (loaded.isEmpty) {
        reset();
        return;
      }

      _items
        ..clear()
        ..addAll(loaded);
      _loaded = true;
    } catch (_) {
      reset();
    }
  }

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    await load();
  }

  Future<void> _seedMissingNotifications() async {
    final batch = FirebaseFirestore.instance.batch();

    for (final item in _seed()) {
      final ref = _collection.doc('${item.id}');
      final snap = await ref.get();
      final data = snap.data();
      if (!snap.exists || data == null || data.isEmpty) {
        batch.set(ref, _toMap(item), SetOptions(merge: true));
      }
    }

    await batch.commit();
  }

  Map<String, dynamic> _toMap(NotificationItem item) {
    return {
      'id': item.id,
      'type': item.type,
      'msg': item.msg,
      'time': item.time,
      'read': item.read,
    };
  }

  NotificationItem? _fromMap(String docId, Map<String, dynamic> data) {
    final parsedId = data['id'] is int
        ? data['id'] as int
        : int.tryParse('${data['id'] ?? docId}');
    if (parsedId == null) return null;

    return NotificationItem(
      id: parsedId,
      type: '${data['type'] ?? 'info'}',
      msg: '${data['msg'] ?? ''}',
      time: '${data['time'] ?? ''}',
      read: data['read'] == true,
    );
  }

  @override
  Future<List<NotificationItem>> getAll() async {
    await _ensureLoaded();
    return List.unmodifiable(_items);
  }

  @override
  Future<void> add(NotificationItem n) async {
    await _ensureLoaded();
    _items.insert(0, n);

    if (FirebaseBootstrap.isSupportedPlatform) {
      await _collection.doc('${n.id}').set(_toMap(n));
    }
  }

  @override
  Future<void> markAllRead() async {
    await _ensureLoaded();
    final batch = FirebaseFirestore.instance.batch();

    for (var i = 0; i < _items.length; i++) {
      _items[i] = NotificationItem(
        id: _items[i].id,
        type: _items[i].type,
        msg: _items[i].msg,
        time: _items[i].time,
        read: true,
      );

      if (FirebaseBootstrap.isSupportedPlatform) {
        batch.set(_collection.doc('${_items[i].id}'), {
          'read': true,
        }, SetOptions(merge: true));
      }
    }

    if (FirebaseBootstrap.isSupportedPlatform) {
      await batch.commit();
    }
  }

  @override
  Future<void> markRead(int id) async {
    await _ensureLoaded();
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

    if (FirebaseBootstrap.isSupportedPlatform) {
      await _collection.doc('$id').set({'read': true}, SetOptions(merge: true));
    }
  }
}
