import '../domain/entities/audit_entry.dart';
import '../domain/repositories/audit_repository.dart';

class AuditRepositoryImpl implements AuditRepository {
  AuditRepositoryImpl._();
  static final AuditRepositoryImpl instance = AuditRepositoryImpl._();
  factory AuditRepositoryImpl() => instance;

  final List<AuditEntry> _logs = _seed();

  static List<AuditEntry> _seed() => [
    AuditEntry(
      msg: 'System started — attendance tracking active',
      time: '08:00',
      actor: 'System',
    ),
    AuditEntry(
      msg: 'Faith Nakato checked in at 07:52 — Kampala Main',
      time: '07:52',
      actor: 'Faith Nakato',
    ),
  ];

  void reset() {
    _logs
      ..clear()
      ..addAll(_seed());
  }

  @override
  Future<List<AuditEntry>> getAll() async => List.unmodifiable(_logs);

  @override
  Future<void> add(String msg, String actor) async {
    final t = DateTime.now();
    final time =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    _logs.insert(0, AuditEntry(msg: msg, time: time, actor: actor));
  }
}
