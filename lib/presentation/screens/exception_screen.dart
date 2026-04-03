import 'package:flutter/material.dart';
import '../widgets/card.dart';
import '../widgets/pill.dart';
import '../../core/app_role.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../domain/entities/exception.dart';
import '../../data/exception_repository_impl.dart';
import '../../data/agent_repository_impl.dart';

class ExceptionScreen extends StatefulWidget {
  const ExceptionScreen({super.key});

  @override
  State<ExceptionScreen> createState() => _ExceptionScreenState();
}

class _ExceptionScreenState extends State<ExceptionScreen> {
  List<ExceptionRecord> exceptions = [];
  final exceptionRepo = ExceptionRepositoryImpl();
  final _agents = AgentRepositoryImpl();

  @override
  void initState() {
    super.initState();
    exceptionRepo.getExceptions().then((ex) {
      setState(() { exceptions = ex; });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Exceptions'),
        backgroundColor: AppColors.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Dashboard',
            onPressed: () async {
              final role = AppSession.role;
              if (role == AppRole.stockController) {
                final id = AppSession.current?.agentId ?? 1;
                final a = await _agents.getAgentById(id);
                if (!context.mounted || a == null) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/sc-home',
                  (route) => false,
                  arguments: {
                    'name': a.name,
                    'shop': a.shop,
                    'region': a.region,
                    'agentId': a.id,
                  },
                );
                return;
              }

              final route = role == AppRole.teamLead
                  ? '/tl-shell'
                  : role == AppRole.admin
                      ? '/admin-shell'
                      : role == AppRole.superAdmin
                          ? '/sa-shell'
                          : '/';
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                route,
                (r) => false,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.assignment),
            tooltip: 'Leave',
            onPressed: () => Navigator.pushNamed(context, '/leave', arguments: {'name': 'Faith Nakato'}),
          ),
          IconButton(
            icon: const Icon(Icons.fingerprint),
            tooltip: 'Check-In',
            onPressed: () => Navigator.pushNamed(context, '/checkin', arguments: {'name': 'Faith Nakato'}),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: () => Navigator.pushNamed(context, '/agent', arguments: {'name': 'Faith Nakato'}),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: exceptions.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: exceptions.length,
                itemBuilder: (context, index) {
                  final ex = exceptions[index];
                  return AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Pill(label: ex.scName, color: AppColors.accent),
                            const SizedBox(width: 8),
                            Text(ex.shop, style: TextStyle(fontSize: 12, color: AppColors.textSub)),
                            const SizedBox(width: 8),
                            Text(ex.region, style: TextStyle(fontSize: 12, color: AppColors.muted)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Date: ${ex.date}', style: TextStyle(fontSize: 11, color: AppColors.textSub)),
                        Text('Left At: ${ex.leftAt}  Returned At: ${ex.returnedAt ?? "-"}', style: TextStyle(fontSize: 11, color: AppColors.textSub)),
                        Text('Duration: ${ex.durationMins ?? "-"} min  Max Distance: ${ex.maxDistanceM}m', style: TextStyle(fontSize: 11, color: AppColors.textSub)),
                        if (ex.escalated)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Pill(label: 'Escalated', color: AppColors.red),
                          ),
                        if (ex.escalateReason != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text('Reason: ${ex.escalateReason}', style: TextStyle(fontSize: 11, color: AppColors.red)),
                          ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
