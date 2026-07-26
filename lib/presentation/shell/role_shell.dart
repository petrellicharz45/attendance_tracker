import 'package:flutter/material.dart';
import '../../core/app_role.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../data/appearance_repository_impl.dart';
import '../widgets/brand_logo.dart';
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
  late List<IconData> _icons;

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
        _labels = [
          'Dashboard',
          'Approvals',
          'Daily',
          'Monthly',
          'Analytics',
          'Exceptions',
        ];
        _icons = [
          Icons.dashboard_outlined,
          Icons.fact_check_outlined,
          Icons.today_outlined,
          Icons.calendar_month_outlined,
          Icons.insights_outlined,
          Icons.warning_amber_rounded,
        ];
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
          'Dashboard',
          'Map',
          'Approvals',
          'Daily',
          'Monthly',
          'Analytics',
          'Exceptions',
          'Agents',
          'Audit',
          'Settings',
        ];
        _icons = [
          Icons.dashboard_outlined,
          Icons.map_outlined,
          Icons.fact_check_outlined,
          Icons.today_outlined,
          Icons.calendar_month_outlined,
          Icons.insights_outlined,
          Icons.warning_amber_rounded,
          Icons.groups_outlined,
          Icons.receipt_long_outlined,
          Icons.settings_outlined,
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
          'Dashboard',
          'Map',
          'Approvals',
          'Daily',
          'Monthly',
          'Analytics',
          'Exceptions',
          'Agents',
          'Audit',
          'Settings',
          'Appearance',
          'Reset',
        ];
        _icons = [
          Icons.dashboard_outlined,
          Icons.map_outlined,
          Icons.fact_check_outlined,
          Icons.today_outlined,
          Icons.calendar_month_outlined,
          Icons.insights_outlined,
          Icons.warning_amber_rounded,
          Icons.groups_outlined,
          Icons.receipt_long_outlined,
          Icons.settings_outlined,
          Icons.palette_outlined,
          Icons.gpp_bad_outlined,
        ];
        break;
      default:
        _pages = [const SizedBox()];
        _labels = [];
        _icons = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final branding = AppearanceRepositoryImpl().current;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            BrandLogo(logoUrl: branding.logoUrl, width: 78, height: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    branding.appName,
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
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (_) => false,
              );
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
        height: 78,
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
                margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: sel ? AppColors.accentGlow : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: sel ? AppColors.borderHi : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _icons[i],
                      size: 16,
                      color: sel ? AppColors.accent : AppColors.muted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _labels[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                        color: sel ? AppColors.accent : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
