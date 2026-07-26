import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/audit_repository_impl.dart';
import '../../data/leave_repository_impl.dart';
import '../widgets/card.dart';
import '../widgets/pill.dart';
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
            const SizedBox(height: 6),
            Text(
              'Review pending requests from field teams.',
              style: TextStyle(fontSize: 13, color: AppColors.textSub),
            ),
            const SizedBox(height: 10),
            if (pending.isEmpty)
              AppCard(
                child: Text(
                  'All caught up. No pending leave requests right now.',
                  style: TextStyle(color: AppColors.textSub),
                ),
              ),
            ...pending.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.agentName,
                                  style: TextStyle(
                                    color: AppColors.text,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${r.type} · ${r.from} → ${r.to}',
                                  style: TextStyle(
                                    color: AppColors.textSub,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Pill(label: r.type, color: AppColors.accent),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                await _repo.updateStatus(r.id, 'rejected');
                                await _audit.add(
                                  'Leave rejected: ${r.agentName}',
                                  'TL',
                                );
                                setState(() {});
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.red,
                              ),
                              child: const Text('Reject'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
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
                          ),
                        ],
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
