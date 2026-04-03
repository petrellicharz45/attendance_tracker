import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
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
              return Card(
                child: ListTile(
                  title: Text(a.name, style: TextStyle(color: AppColors.text)),
                  subtitle: Text(a.shop,
                      style: TextStyle(color: AppColors.muted, fontSize: 12)),
                  trailing: Text('$avg%',
                      style: TextStyle(
                          color: avg >= 75 ? AppColors.green : AppColors.yellow,
                          fontWeight: FontWeight.w900)),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
