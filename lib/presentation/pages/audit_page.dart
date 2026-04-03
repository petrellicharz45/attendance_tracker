import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/audit_repository_impl.dart';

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
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.length,
          itemBuilder: (context, i) {
            final e = snap.data![i];
            return ListTile(
              title: Text(e.msg, style: TextStyle(color: AppColors.text, fontSize: 13)),
              subtitle: Text('${e.actor} · ${e.time}',
                  style: TextStyle(color: AppColors.muted, fontSize: 11)),
            );
          },
        );
      },
    );
  }
}
