import 'package:flutter/material.dart';
import '../../core/attendance_helpers.dart';
import '../../core/theme.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
import '../widgets/avatar.dart';
import '../widgets/card.dart';
import '../widgets/pill.dart';
import '../widgets/section_title.dart';

class MgmtDashboardPage extends StatelessWidget {
  const MgmtDashboardPage({super.key});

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
        final list = snap.data!.where((a) => a.status == 'active').toList();
        final today = DateTime.now();
        final ds =
            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
        var present = 0, late = 0, absent = 0, leave = 0;
        for (final a in list) {
          final d = att.rawMap[a.id]?[ds];
          if (d == null) continue;
          final s = d.status;
          if (s == 'present' || s == 'no-checkout') present++;
          if (s.startsWith('late')) late++;
          if (s == 'absent') absent++;
          if (s == 'leave') leave++;
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Daily visibility across active field teams.',
              style: TextStyle(fontSize: 13, color: AppColors.textSub),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _kpi('Active', '${list.length}', AppColors.text),
                _kpi('Present', '$present', AppColors.green),
                _kpi('Late', '$late', AppColors.yellow),
                _kpi('Flagged', '$absent', AppColors.red),
                _kpi('Leave', '$leave', AppColors.blue),
              ],
            ),
            const SizedBox(height: 20),
            const SectionTitle('Active agents today'),
            const SizedBox(height: 10),
            ...list.map((a) {
              final rec = att.rawMap[a.id]?[ds];
              final st = rec?.status ?? 'absent';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Avatar(name: a.name, size: 36),
                    title: Text(
                      a.name,
                      style: TextStyle(color: AppColors.text, fontSize: 13),
                    ),
                    subtitle: Text(
                      '${a.shop} · ${a.region}',
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (rec?.checkin != null)
                          Text(
                            'In: ${rec!.checkin}',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSub,
                            ),
                          ),
                        const SizedBox(width: 6),
                        Pill(label: statusLabel(st), color: statusColor(st)),
                      ],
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

  Widget _kpi(String l, String v, Color c) {
    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            v,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: c,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSub,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
