import 'package:flutter/material.dart';
import '../../data/agent_seed.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
import '../../core/theme.dart';
import '../../data/audit_repository_impl.dart';
import '../../data/exception_repository_impl.dart';
import '../../data/leave_repository_impl.dart';
import '../../data/notification_repository_impl.dart';
import '../widgets/card.dart';
import '../widgets/section_title.dart';

class DangerPage extends StatelessWidget {
  const DangerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('Danger zone'),
          const SizedBox(height: 6),
          Text(
            'Use this only for demo resets and supervised testing.',
            style: TextStyle(color: AppColors.textSub, fontSize: 13),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This action will reset seeded demo data in the current session.',
                  style: TextStyle(color: AppColors.text, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Text(
                  'Includes attendance history, leave requests, notifications, audit logs, and exceptions.',
                  style: TextStyle(color: AppColors.textSub, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              AgentRepositoryImpl().reset();
              LeaveRepositoryImpl().reset();
              ExceptionRepositoryImpl().reset();
              NotificationRepositoryImpl().reset();
              AuditRepositoryImpl().reset();
              AttendanceRepositoryImpl().reset(
                seedAgents().map((e) => e.id).toList(),
              );
              await AuditRepositoryImpl().add(
                '⚠ Test data cleared by Super Admin',
                'Super Admin',
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Test data reset complete')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear test data'),
          ),
        ],
      ),
    );
  }
}
