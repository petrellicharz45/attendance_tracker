import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/app_role.dart';
import '../core/demo_accounts.dart';
import '../core/firebase_bootstrap.dart';
import '../domain/entities/app_user.dart';

class UserRepositoryImpl {
  UserRepositoryImpl._();

  static final UserRepositoryImpl instance = UserRepositoryImpl._();

  factory UserRepositoryImpl() => instance;

  final List<AppUser> _users = [];
  bool _loaded = false;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('users');

  List<AppUser> _seedUsers() {
    return demoAccounts
        .map(
          (account) => AppUser(
            phone: account.phone,
            pin: account.pin,
            role: account.role,
            displayName: account.displayName,
            agentId: account.agentId,
          ),
        )
        .toList();
  }

  Future<void> load() async {
    if (_loaded) return;

    if (!FirebaseBootstrap.isSupportedPlatform) {
      _users
        ..clear()
        ..addAll(_seedUsers());
      _loaded = true;
      return;
    }

    try {
      await _seedMissingUsers();
      final snap = await _collection.get();
      final loaded = snap.docs
          .map((doc) => _fromMap(doc.data()))
          .whereType<AppUser>()
          .toList();

      if (loaded.isEmpty) {
        _users
          ..clear()
          ..addAll(_seedUsers());
      } else {
        _users
          ..clear()
          ..addAll(loaded);
      }
    } catch (_) {
      _users
        ..clear()
        ..addAll(_seedUsers());
    }

    _loaded = true;
  }

  Future<void> _seedMissingUsers() async {
    final batch = FirebaseFirestore.instance.batch();

    for (final user in _seedUsers()) {
      final ref = _collection.doc(user.phone);
      final snap = await ref.get();
      final data = snap.data();
      if (!snap.exists || data == null || data.isEmpty) {
        batch.set(ref, _toMap(user), SetOptions(merge: true));
      }
    }

    await batch.commit();
  }

  Map<String, dynamic> _toMap(AppUser user) {
    return {
      'phone': user.phone,
      'pin': user.pin,
      'role': roleKey(user.role),
      'displayName': user.displayName,
      'agentId': user.agentId,
    };
  }

  AppUser? _fromMap(Map<String, dynamic> data) {
    final phone = data['phone'];
    final pin = data['pin'];
    final role = data['role'];
    if (phone is! String || pin is! String || role is! String) return null;

    final agentId = data['agentId'];
    return AppUser(
      phone: phone,
      pin: pin,
      role: parseRole(role),
      displayName: '${data['displayName'] ?? phone}',
      agentId: agentId is int
          ? agentId
          : agentId is String
          ? int.tryParse(agentId)
          : null,
    );
  }

  Future<AppUser?> authenticate(String phone, String pin) async {
    await load();
    try {
      return _users.firstWhere(
        (user) => user.phone == phone && user.pin == pin,
      );
    } catch (_) {
      return null;
    }
  }
}
