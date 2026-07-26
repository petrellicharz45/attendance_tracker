import 'package:flutter/material.dart';
import '../../core/attendance_helpers.dart';
import '../../core/theme.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
import '../widgets/card.dart';
import '../widgets/pill.dart';
import '../widgets/section_title.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final agents = AgentRepositoryImpl();
    final att = AttendanceRepositoryImpl();
    return FutureBuilder(
      future: agents.getAgents(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!;
        final stats = <String, int>{};
        for (final a in list) {
          final m = att.rawMap[a.id];
          if (m == null) continue;
          for (final d in m.values) {
            stats[d.status] = (stats[d.status] ?? 0) + 1;
          }
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle('Analytics'),
            const SizedBox(height: 6),
            Text(
              'Status distribution across the loaded attendance records.',
              style: TextStyle(fontSize: 13, color: AppColors.textSub),
            ),
            const SizedBox(height: 12),
            ...stats.entries.map((e) {
              final color = statusColor(e.key);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          statusLabel(e.key),
                          style: TextStyle(
                            color: AppColors.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Pill(label: '${e.value}', color: color),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
