import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
import '../widgets/avatar.dart';
import '../widgets/card.dart';
import '../widgets/score_pill.dart';
import '../widgets/section_title.dart';

class MonthlyReportPage extends StatelessWidget {
  const MonthlyReportPage({super.key});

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
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle('Monthly Summary'),
            const SizedBox(height: 6),
            Text(
              'Average attendance score for each active agent this month.',
              style: TextStyle(fontSize: 13, color: AppColors.textSub),
            ),
            const SizedBox(height: 12),
            ...snap.data!.map((a) {
              final days = att.rawMap[a.id]?.values ?? [];
              int sum = 0, n = 0;
              for (final d in days) {
                if (d.score != null) {
                  sum += d.score!;
                  n++;
                }
              }
              final avg = n == 0 ? 0 : (sum / n).round();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Avatar(name: a.name, size: 40),
                    title: Text(
                      a.name,
                      style: TextStyle(color: AppColors.text),
                    ),
                    subtitle: Text(
                      a.shop,
                      style: TextStyle(color: AppColors.textSub, fontSize: 12),
                    ),
                    trailing: ScorePill(score: avg),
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
