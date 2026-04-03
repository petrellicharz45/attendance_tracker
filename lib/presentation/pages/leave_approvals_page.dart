import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/audit_repository_impl.dart';
import '../../data/leave_repository_impl.dart';
import '../widgets/section_title.dart';
class LeaveApprovalsPage extends StatefulWidget {
  const LeaveApprovalsPage({super.key});

  @override
  State<LeaveApprovalsPage> createState() => _LeaveApprovalsPageState();
}

class _LeaveApprovalsPageState extends State<LeaveApprovalsPage> {
  final _repo = LeaveRepositoryImpl();
  final _audit = AuditRepositoryImpl();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _repo.getAll(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final pending = snap.data!.where((l) => l.status == 'pending').toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle('Leave Approvals'),
            const SizedBox(height: 10),
            ...pending.map(
              (r) => Card(
                child: ListTile(
                  title: Text(
                    r.agentName,
                    style: TextStyle(color: AppColors.text),
                  ),
                  subtitle: Text(
                    '${r.type} · ${r.from} → ${r.to}',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () async {
                          await _repo.updateStatus(r.id, 'approved');
                          await _audit.add(
                            'Leave approved: ${r.agentName} ${r.type}',
                            'TL',
                          );
                          setState(() {});
                        },
                        child: const Text('Approve'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await _repo.updateStatus(r.id, 'rejected');
                          await _audit.add(
                            'Leave rejected: ${r.agentName}',
                            'TL',
                          );
                          setState(() {});
                        },
                        child: Text(
                          'Reject',
                          style: TextStyle(color: AppColors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
