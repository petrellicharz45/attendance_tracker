import 'package:flutter/material.dart';
import '../../core/biometric_service.dart';
import '../../core/theme.dart';
import '../../data/agent_repository_impl.dart';
import '../../domain/entities/agent.dart';
import '../widgets/avatar.dart';

class AgentMgmtPage extends StatefulWidget {
  const AgentMgmtPage({super.key});

  @override
  State<AgentMgmtPage> createState() => _AgentMgmtPageState();
}

class _AgentMgmtPageState extends State<AgentMgmtPage> {
  final _repo = AgentRepositoryImpl();
  final _bio = BiometricService();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  Future<void> _enroll(Agent a) async {
    final r = await _bio.authenticate(reason: 'Enroll biometric for ${a.name}');
    if (!r) return;
    if (!mounted) return;
      await _repo.updateAgent(a.copyWith(biometricEnrolled: true));
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Biometric enrolled')),
    );
  }

  Future<void> _addAgent() async {
    final n = _name.text.trim();
    final p = _phone.text.trim();
    if (n.isEmpty || p.isEmpty) return;
    await _repo.addAgent(
      Agent(
        id: 0,
        name: n,
        shop: 'Kampala Main',
        region: 'Central',
        status: 'active',
        tl: 'Amara Osei',
        phone: p,
        country: 'Uganda',
      ),
    );
    _name.clear();
    _phone.clear();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'New agent name'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
              ),
              IconButton(onPressed: _addAgent, icon: const Icon(Icons.add)),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder(
            future: _repo.getAgents(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: snap.data!.length,
                itemBuilder: (context, i) {
                  final a = snap.data![i];
                  return Card(
                    color: AppColors.card,
                    child: ListTile(
                      leading: Avatar(name: a.name, size: 40),
                      title:
                          Text(a.name, style: TextStyle(color: AppColors.text)),
                      subtitle: Text(
                        '${a.shop} · ${a.phone} · ${a.biometricEnrolled ? "Bio ✓" : "No bio"}',
                        style: TextStyle(color: AppColors.muted, fontSize: 11),
                      ),
                      trailing: Wrap(
                        spacing: 6,
                        children: [
                          TextButton(
                            onPressed: () => _enroll(a),
                            child: const Text('Enroll'),
                          ),
                          IconButton(
                            onPressed: () async {
                              await _repo.deleteAgent(a.id);
                              if (mounted) setState(() {});
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
