import 'package:flutter/material.dart';
import 'core/app_role.dart';
import 'core/theme.dart';
import 'data/agent_seed.dart';
import 'data/attendance_repository_impl.dart';
import 'presentation/screens/agent_profile_screen.dart';
import 'presentation/screens/checkin_screen.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/exception_screen.dart';
import 'presentation/screens/leave_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/sc_home_screen.dart';
import 'presentation/shell/role_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final ids = seedAgents().map((a) => a.id).toList();
  AttendanceRepositoryImpl().ensureInit(ids);
  runApp(const AttendanceTrackerApp());
}

class AttendanceTrackerApp extends StatelessWidget {
  const AttendanceTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MKOPA Attendance Tracker',
      theme: appTheme,
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/': (context) => DashboardScreen(),
        '/exceptions': (context) => ExceptionScreen(),
        '/tl-shell': (context) => const RoleShell(role: AppRole.teamLead),
        '/admin-shell': (context) => const RoleShell(role: AppRole.admin),
        '/sa-shell': (context) => const RoleShell(role: AppRole.superAdmin),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/sc-home') {
          final args = settings.arguments as Map<String, dynamic>? ?? {};
          final name = args['name'] as String? ?? 'Agent';
          final shop = args['shop'] as String? ?? 'Kampala Main';
          final region = args['region'] as String? ?? 'Central';
          final agentId = args['agentId'] as int? ?? 1;
          return MaterialPageRoute(
            builder: (context) => ScHomeScreen(
              agentName: name,
              shop: shop,
              region: region,
              agentId: agentId,
            ),
            settings: settings,
          );
        }
        if (settings.name == '/agent') {
          return MaterialPageRoute(
            builder: (context) => AgentProfileScreen(),
            settings: settings,
          );
        }
        if (settings.name == '/checkin') {
          final args = settings.arguments as Map<String, dynamic>?;
          final name = args?['name'] ?? 'Agent';
          return MaterialPageRoute(
            builder: (context) => CheckInScreen(
              agentName: name,
              shop: args?['shop'] ?? 'Kampala Main',
              region: args?['region'] ?? 'Central',
              agentId: args?['agentId'] as int? ?? 1,
            ),
            settings: settings,
          );
        }
        if (settings.name == '/leave') {
          final args = settings.arguments as Map<String, dynamic>?;
          final name = args?['name'] ?? 'Agent';
          return MaterialPageRoute(
            builder: (context) => LeaveScreen(
              agentName: name,
              agentId: args?['agentId'] as int? ?? 1,
            ),
            settings: settings,
          );
        }
        return null;
      },
    );
  }
}
