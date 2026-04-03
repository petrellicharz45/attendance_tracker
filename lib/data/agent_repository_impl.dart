import '../domain/entities/agent.dart';
import '../domain/repositories/agent_repository.dart';
import 'agent_seed.dart';

class AgentRepositoryImpl implements AgentRepository {
  AgentRepositoryImpl._();
  static final AgentRepositoryImpl instance = AgentRepositoryImpl._();

  factory AgentRepositoryImpl() => instance;

  final List<Agent> _agents = List.from(seedAgents());

  void reset() {
    _agents
      ..clear()
      ..addAll(seedAgents());
  }

  @override
  Future<List<Agent>> getAgents() async => List.unmodifiable(_agents);

  @override
  Future<Agent?> getAgentById(int id) async {
    try {
      return _agents.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Agent?> getByName(String name) async {
    try {
      return _agents.firstWhere(
        (a) => a.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Agent?> getByPhone(String phone) async {
    try {
      return _agents.firstWhere((a) => a.phone == phone);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addAgent(Agent agent) async {
    final nextId = _agents.isEmpty
        ? 1
        : _agents.map((a) => a.id).reduce((a, b) => a > b ? a : b) + 1;
    _agents.add(
      Agent(
        id: nextId,
        name: agent.name,
        shop: agent.shop,
        region: agent.region,
        status: agent.status,
        tl: agent.tl,
        phone: agent.phone,
        country: agent.country,
        biometricEnrolled: agent.biometricEnrolled,
      ),
    );
  }

  @override
  Future<void> updateAgent(Agent agent) async {
    final i = _agents.indexWhere((a) => a.id == agent.id);
    if (i >= 0) _agents[i] = agent;
  }

  @override
  Future<void> deleteAgent(int id) async {
    _agents.removeWhere((a) => a.id == id);
  }
}
