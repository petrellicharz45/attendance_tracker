import '../domain/entities/appearance_config.dart';
import '../domain/repositories/appearance_repository.dart';

class AppearanceRepositoryImpl implements AppearanceRepository {
  AppearanceRepositoryImpl._();
  static final AppearanceRepositoryImpl instance =
      AppearanceRepositoryImpl._();
  factory AppearanceRepositoryImpl() => instance;

  AppearanceConfig _c = const AppearanceConfig();

  @override
  AppearanceConfig get current => _c;

  @override
  Future<void> save(AppearanceConfig c) async {
    _c = c;
  }
}
