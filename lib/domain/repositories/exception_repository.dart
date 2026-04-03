import '../entities/exception.dart';

abstract class ExceptionRepository {
  Future<List<ExceptionRecord>> getExceptions();
  Future<void> addException(ExceptionRecord record);
}
