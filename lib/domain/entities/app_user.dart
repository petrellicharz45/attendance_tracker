import '../../core/app_role.dart';

class AppUser {
  final String phone;
  final String pin;
  final AppRole role;
  final String displayName;
  final int? agentId;

  const AppUser({
    required this.phone,
    required this.pin,
    required this.role,
    required this.displayName,
    this.agentId,
  });
}
