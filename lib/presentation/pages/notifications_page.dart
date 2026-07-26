import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/notification_repository_impl.dart';
import '../widgets/card.dart';
import '../widgets/section_title.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final n = NotificationRepositoryImpl();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await n.markAllRead();
              if (mounted) setState(() {});
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: FutureBuilder(
        future: n.getAll(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return Center(
              child: Text(
                'No notifications yet.',
                style: TextStyle(color: AppColors.textSub),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionTitle('Inbox'),
              const SizedBox(height: 6),
              Text(
                'Updates from attendance, leave, and field monitoring.',
                style: TextStyle(fontSize: 13, color: AppColors.textSub),
              ),
              const SizedBox(height: 14),
              ...items.map((e) {
                final icon = e.type == 'leave'
                    ? Icons.assignment_outlined
                    : e.type == 'late'
                    ? Icons.schedule_outlined
                    : Icons.notifications_active_outlined;
                final accent = e.read ? AppColors.borderHi : AppColors.accent;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () async {
                      await n.markRead(e.id);
                      if (mounted) setState(() {});
                    },
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Icon(icon, color: accent, size: 18),
                        ),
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
                                  fontWeight: e.read
                                      ? FontWeight.w500
                                      : FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                e.time,
                                style: TextStyle(
                                  color: AppColors.textSub,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!e.read)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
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
      ),
    );
  }
}
