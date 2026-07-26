import 'package:flutter/material.dart';
import '../widgets/avatar.dart';
import '../widgets/pill.dart';
import '../widgets/card.dart';
import '../../core/attendance_helpers.dart';
import '../../core/app_role.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/attendance_day.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
import '../widgets/section_title.dart';

class AgentProfileScreen extends StatefulWidget {
  const AgentProfileScreen({super.key});

  @override
  State<AgentProfileScreen> createState() => _AgentProfileScreenState();
}

class _AgentProfileScreenState extends State<AgentProfileScreen> {
  Agent? agent;
  List<AttendanceDay> attendance = [];
  final agentRepo = AgentRepositoryImpl();
  final attendanceRepo = AttendanceRepositoryImpl();

  @override
  void initState() {
    super.initState();
    final currentAgentId = AppSession.current?.agentId ?? 1;
    agentRepo.getAgentById(currentAgentId).then((a) {
      setState(() {
        agent = a;
      });
      if (a != null) {
        attendanceRepo.getAttendanceForAgent(a.id).then((att) {
          setState(() {
            attendance = att;
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(agent?.name ?? 'Agent Profile'),
        backgroundColor: AppColors.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Dashboard',
            onPressed: () async {
              final role = AppSession.role;
              if (role == AppRole.stockController) {
                final id = AppSession.current?.agentId ?? 1;
                final a = await agentRepo.getAgentById(id);
                if (!context.mounted || a == null) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/sc-home',
                  (route) => false,
                  arguments: {
                    'name': a.name,
                    'shop': a.shop,
                    'region': a.region,
                    'agentId': a.id,
                  },
                );
                return;
              }

              final route = role == AppRole.teamLead
                  ? '/tl-shell'
                  : role == AppRole.admin
                  ? '/admin-shell'
                  : role == AppRole.superAdmin
                  ? '/sa-shell'
                  : '/';
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, route, (r) => false);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: agent == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    child: Row(
                      children: [
                        Avatar(name: agent!.name, size: 54),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                agent!.name,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${agent!.shop} · ${agent!.region}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSub,
                                ),
                              ),
                              Text(
                                'TL: ${agent!.tl} · ${agent!.phone}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Pill(
                                label: agent!.status,
                                color: agent!.status == 'active'
                                    ? AppColors.green
                                    : AppColors.muted,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const SectionTitle('Attendance'),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: attendance.length,
                      itemBuilder: (context, i) {
                        final rec = attendance[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppCard(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 14,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        rec.dateIso,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        rec.checkin != null
                                            ? 'In ${rec.checkin}${rec.checkout != null ? " · Out ${rec.checkout}" : ""}'
                                            : 'No check-in recorded',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSub,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Pill(
                                      label: statusLabel(rec.status),
                                      color: statusColor(rec.status),
                                    ),
                                    if (rec.score != null) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        '${rec.score}%',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: statusColor(rec.status),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
