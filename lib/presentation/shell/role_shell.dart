import 'package:flutter/material.dart';
import '../../core/app_role.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../pages/agent_mgmt_page.dart';
import '../pages/analytics_page.dart';
import '../pages/appearance_page.dart';
import '../pages/audit_page.dart';
import '../pages/daily_reports_page.dart';
import '../pages/danger_page.dart';
import '../pages/exceptions_full_page.dart';
import '../pages/leave_approvals_page.dart';
import '../pages/live_map_page.dart';
import '../pages/mgmt_dashboard_page.dart';
import '../pages/monthly_report_page.dart';
import '../pages/notifications_page.dart';
import '../pages/settings_page.dart';

class RoleShell extends StatefulWidget {
  final AppRole role;

  const RoleShell({super.key, required this.role});

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int _index = 0;
  late List<Widget> _pages;
  late List<String> _labels;

  @override
  void initState() {
    super.initState();
    switch (widget.role) {
      case AppRole.teamLead:
        _pages = const [
          MgmtDashboardPage(),
          LeaveApprovalsPage(),
          DailyReportsPage(),
          MonthlyReportPage(),
          AnalyticsPage(),
          ExceptionsFullPage(),
        ];
        _labels = ['Dashboard', 'Approvals', 'Daily', 'Monthly', 'Analytics', 'Exc'];
        break;
      case AppRole.admin:
        _pages = const [
          MgmtDashboardPage(),
          LiveMapPage(),
          LeaveApprovalsPage(),
          DailyReportsPage(),
          MonthlyReportPage(),
          AnalyticsPage(),
          ExceptionsFullPage(),
          AgentMgmtPage(),
          AuditPage(),
          SettingsPage(),
        ];
        _labels = [
          'Dash', 'Map', 'Appr', 'Daily', 'Month', 'Analyt', 'Exc', 'Agents', 'Audit', 'Set'
        ];
        break;
      case AppRole.superAdmin:
        _pages = const [
          MgmtDashboardPage(),
          LiveMapPage(),
          LeaveApprovalsPage(),
          DailyReportsPage(),
          MonthlyReportPage(),
          AnalyticsPage(),
          ExceptionsFullPage(),
          AgentMgmtPage(),
          AuditPage(),
          SettingsPage(),
          AppearancePage(),
          DangerPage(),
        ];
        _labels = [
          'Dash', 'Map', 'Appr', 'Daily', 'Month', 'Analyt', 'Exc', 'Agents', 'Audit', 'Set', 'Look', '⚠'
        ];
        break;
      default:
        _pages = [const SizedBox()];
        _labels = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  colors: [AppColors.accent, Color(0xFFDC2626)],
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                'S',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MKOPA Attendance Tracker',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  Text(
                    roleLabel(widget.role),
                    style: TextStyle(fontSize: 10, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              AppSession.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: IndexedStack(index: _index, children: _pages),
        ),
      ),
      bottomNavigationBar: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _labels.length,
          itemBuilder: (context, i) {
            final sel = i == _index;
            return InkWell(
              onTap: () => setState(() => _index = i),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: sel ? AppColors.accent : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  _labels[i],
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: sel ? FontWeight.w800 : FontWeight.w500,
                    color: sel ? AppColors.accent : AppColors.muted,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
