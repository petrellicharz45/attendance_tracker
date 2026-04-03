import '../repositories/agent_repository.dart';
import '../entities/agent.dart';

class GetAgents {
  final AgentRepository repository;
  GetAgents(this.repository);

  Future<List<Agent>> call() {
    return repository.getAgents();
  }
}
