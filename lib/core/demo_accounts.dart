import 'app_role.dart';

class DemoAccount {
  final String phone;
  final String pin;
  final AppRole role;
  final String displayName;
  final int? agentId;

  const DemoAccount({
    required this.phone,
    required this.pin,
    required this.role,
    required this.displayName,
    this.agentId,
  });
}

const demoAccounts = <DemoAccount>[
  DemoAccount(
    phone: '0701234001',
    pin: '1234',
    role: AppRole.stockController,
    displayName: 'Faith Nakato',
    agentId: 1,
  ),
  DemoAccount(
    phone: '0701234010',
    pin: '1234',
    role: AppRole.teamLead,
    displayName: 'Amara Osei (TL)',
  ),
  DemoAccount(
    phone: '0701234020',
    pin: '1234',
    role: AppRole.admin,
    displayName: 'Admin User',
  ),
  DemoAccount(
    phone: '0701234030',
    pin: '1234',
    role: AppRole.superAdmin,
    displayName: 'Super Admin',
  ),
];

DemoAccount? matchAccount(String phone, String pin) {
  for (final a in demoAccounts) {
    if (a.phone == phone && a.pin == pin) return a;
  }
  return null;
}
