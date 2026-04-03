import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/notification_repository_impl.dart';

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
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snap.data!.length,
            itemBuilder: (context, i) {
              final e = snap.data![i];
              return ListTile(
                title: Text(
                  e.msg,
                  style: TextStyle(
                    color: AppColors.text,
                    fontWeight: e.read ? FontWeight.w400 : FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  e.time,
                  style: TextStyle(color: AppColors.muted, fontSize: 11),
                ),
                onTap: () async {
                  await n.markRead(e.id);
                  if (mounted) setState(() {});
                },
              );
            },
          );
        },
      ),
    );
  }
}
