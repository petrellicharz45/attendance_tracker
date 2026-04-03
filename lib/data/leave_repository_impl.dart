import '../domain/entities/leave.dart';
import '../domain/repositories/leave_repository.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  LeaveRepositoryImpl._();
  static final LeaveRepositoryImpl instance = LeaveRepositoryImpl._();
  factory LeaveRepositoryImpl() => instance;

  final List<Leave> _leaves = _seed();

  static List<Leave> _seed() => [
    Leave(
      id: 1,
      agentId: 2,
      agentName: 'George Okello',
      type: 'AL',
      from: '2026-03-18',
      to: '2026-03-21',
      reason: 'Family event',
      status: 'pending',
      tl: 'Amara Osei',
      cover: 'Faith Nakato',
    ),
    Leave(
      id: 2,
      agentId: 5,
      agentName: 'Jane Akullo',
      type: 'SL',
      from: '2026-03-13',
      to: '2026-03-14',
      reason: 'Medical',
      status: 'pending',
      tl: 'David Ssali',
      cover: '',
    ),
    Leave(
      id: 3,
      agentId: 7,
      agentName: 'Linda Atim',
      type: 'ML',
      from: '2026-04-01',
      to: '2026-05-13',
      reason: 'Maternity',
      status: 'approved',
      tl: 'Cynthia Adong',
      cover: 'Cover assigned',
    ),
  ];

  void reset() {
    _leaves
      ..clear()
      ..addAll(_seed());
  }

  @override
  Future<List<Leave>> getLeavesForAgent(int agentId) async {
    return _leaves.where((l) => l.agentId == agentId).toList();
  }

  @override
  Future<List<Leave>> getAll() async => List.unmodifiable(_leaves);

  @override
  Future<void> submitLeave(Leave leave) async {
    final nextId = _leaves.isEmpty
        ? 1
        : _leaves.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    _leaves.add(leave.copyWith(id: nextId));
  }

  @override
  Future<void> updateStatus(int id, String status) async {
    final i = _leaves.indexWhere((l) => l.id == id);
    if (i >= 0) _leaves[i] = _leaves[i].copyWith(status: status);
  }
}
