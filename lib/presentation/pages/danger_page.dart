import 'package:flutter/material.dart';
import '../../data/agent_seed.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
import '../../core/theme.dart';
import '../../data/audit_repository_impl.dart';
import '../../data/exception_repository_impl.dart';
import '../../data/leave_repository_impl.dart';
import '../../data/notification_repository_impl.dart';

class DangerPage extends StatelessWidget {
  const DangerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Danger zone',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.red,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Clears test notifications and exceptions from this session.',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              AgentRepositoryImpl().reset();
              LeaveRepositoryImpl().reset();
              ExceptionRepositoryImpl().reset();
              NotificationRepositoryImpl().reset();
              AuditRepositoryImpl().reset();
              AttendanceRepositoryImpl()
                  .reset(seedAgents().map((e) => e.id).toList());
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
