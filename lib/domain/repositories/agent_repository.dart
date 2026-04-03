import '../entities/agent.dart';

abstract class AgentRepository {
  Future<List<Agent>> getAgents();
  Future<Agent?> getAgentById(int id);
  Future<Agent?> getByName(String name);
  Future<Agent?> getByPhone(String phone);
  Future<void> addAgent(Agent agent);
  Future<void> updateAgent(Agent agent);
  Future<void> deleteAgent(int id);
}
