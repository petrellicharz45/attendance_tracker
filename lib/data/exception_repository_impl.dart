import '../domain/entities/exception.dart';
import '../domain/repositories/exception_repository.dart';

class ExceptionRepositoryImpl implements ExceptionRepository {
  ExceptionRepositoryImpl._();
  static final ExceptionRepositoryImpl instance =
      ExceptionRepositoryImpl._();
  factory ExceptionRepositoryImpl() => instance;

  final List<ExceptionRecord> _exceptions = _seed();

  static List<ExceptionRecord> _seed() => [
    ExceptionRecord(
      id: 1,
      scId: 1,
      scName: 'Faith Nakato',
      shop: 'Kampala Main',
      region: 'Central',
      tl: 'Amara Osei',
      date: '2026-03-16',
      leftAt: '09:14',
      returnedAt: '09:38',
      durationMins: 24,
      maxDistanceM: 47,
      escalated: false,
      escalateReason: null,
      isActive: false,
    ),
    ExceptionRecord(
      id: 2,
      scId: 1,
      scName: 'Faith Nakato',
      shop: 'Kampala Main',
      region: 'Central',
      tl: 'Amara Osei',
      date: '2026-03-16',
      leftAt: '11:52',
      returnedAt: '12:26',
      durationMins: 34,
      maxDistanceM: 89,
      escalated: true,
      escalateReason: '30+ min absence occurred twice in one day',
      isActive: false,
    ),
    ExceptionRecord(
      id: 3,
      scId: 8,
      scName: 'Moses Onen',
      shop: 'Mbale Store',
      region: 'Eastern',
      tl: 'Brian Mukasa',
      date: '2026-03-16',
      leftAt: '10:05',
      returnedAt: '11:18',
      durationMins: 73,
      maxDistanceM: 214,
      escalated: true,
      escalateReason: 'Single absence exceeded 1 hour (73 min)',
      isActive: false,
    ),
  ];

  void reset() {
    _exceptions
      ..clear()
      ..addAll(_seed());
  }

  @override
  Future<List<ExceptionRecord>> getExceptions() async {
    return _exceptions;
  }

  @override
  Future<void> addException(ExceptionRecord record) async {
    _exceptions.add(record);
  }
}
