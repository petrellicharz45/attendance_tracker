import '../entities/leave.dart';

abstract class LeaveRepository {
  Future<List<Leave>> getLeavesForAgent(int agentId);
  Future<List<Leave>> getAll();
  Future<void> submitLeave(Leave leave);
  Future<void> updateStatus(int id, String status);
}
