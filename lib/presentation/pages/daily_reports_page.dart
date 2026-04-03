import 'package:flutter/material.dart';
import '../../core/attendance_helpers.dart';
import '../../core/theme.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
import '../widgets/section_title.dart';

class DailyReportsPage extends StatelessWidget {
  const DailyReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final agents = AgentRepositoryImpl();
    final att = AttendanceRepositoryImpl();
    final today = DateTime.now();
    final ds =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    return FutureBuilder(
      future: agents.getAgents(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle('Daily Report'),
            const SizedBox(height: 12),
            ...snap.data!.map((a) {
              final d = att.rawMap[a.id]?[ds];
              final st = d?.status ?? 'none';
              return Card(
                child: ListTile(
                  title: Text(a.name, style: TextStyle(color: AppColors.text)),
                  subtitle: Text('${a.shop} · $ds',
                      style: TextStyle(color: AppColors.muted, fontSize: 12)),
                  trailing: Text(
                    st == 'none' ? '—' : statusLabel(st),
                    style: TextStyle(
                      color: st == 'none' ? AppColors.muted : statusColor(st),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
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
