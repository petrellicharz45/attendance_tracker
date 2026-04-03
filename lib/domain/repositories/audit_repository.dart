import '../entities/audit_entry.dart';

abstract class AuditRepository {
  Future<List<AuditEntry>> getAll();
  Future<void> add(String msg, String actor);
}
