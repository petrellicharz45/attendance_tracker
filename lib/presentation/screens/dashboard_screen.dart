import 'package:flutter/material.dart';
import '../widgets/pill.dart';
import '../widgets/avatar.dart';
import '../widgets/card.dart';
import '../../core/theme.dart';
import '../../domain/entities/agent.dart';
import '../../data/agent_repository_impl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Agent> agents = [];
  final agentRepo = AgentRepositoryImpl();

  @override
  void initState() {
    super.initState();
    agentRepo.getAgents().then((a) {
      setState(() { agents = a; });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Tracker'),
        backgroundColor: AppColors.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment),
            tooltip: 'Leave',
            onPressed: () => Navigator.pushNamed(context, '/leave', arguments: {'name': agents.isNotEmpty ? agents[0].name : 'Agent'}),
          ),
          IconButton(
            icon: const Icon(Icons.fingerprint),
            tooltip: 'Check-In',
            onPressed: () => Navigator.pushNamed(context, '/checkin', arguments: {'name': agents.isNotEmpty ? agents[0].name : 'Agent'}),
          ),
          IconButton(
            icon: const Icon(Icons.warning),
            tooltip: 'Exceptions',
            onPressed: () => Navigator.pushNamed(context, '/exceptions'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: agents.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Agents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: agents.length,
                      itemBuilder: (context, index) {
                        final agent = agents[index];
                        return AppCard(
                          child: Row(
                            children: [
                              Avatar(name: agent.name, size: 42),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(agent.name, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.text)),
                                    Text('${agent.shop} · ${agent.region}', style: TextStyle(fontSize: 12, color: AppColors.textSub)),
                                  ],
                                ),
                              ),
                              Pill(label: agent.status, color: agent.status == 'active' ? AppColors.green : AppColors.muted),
                              IconButton(
                                icon: const Icon(Icons.arrow_forward_ios, size: 18),
                                tooltip: 'View Profile',
                                onPressed: () => Navigator.pushNamed(context, '/agent', arguments: {'name': agent.name}),
                              ),
                            ],
                          ),
                          onTap: () => Navigator.pushNamed(context, '/agent', arguments: {'name': agent.name}),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
