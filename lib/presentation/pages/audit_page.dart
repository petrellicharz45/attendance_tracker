import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/audit_repository_impl.dart';
import '../widgets/avatar.dart';
import '../widgets/card.dart';
import '../widgets/section_title.dart';

class AuditPage extends StatelessWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context) {
    final audit = AuditRepositoryImpl();
    return FutureBuilder(
      future: audit.getAll(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle('Audit trail'),
            const SizedBox(height: 6),
            Text(
              'System actions and operational updates.',
              style: TextStyle(fontSize: 13, color: AppColors.textSub),
            ),
            const SizedBox(height: 14),
            ...items.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Avatar(name: e.actor, size: 40, color: AppColors.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.msg,
                              style: TextStyle(
                                color: AppColors.text,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${e.actor} · ${e.time}',
                              style: TextStyle(
                                color: AppColors.textSub,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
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
