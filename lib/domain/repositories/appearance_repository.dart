import '../entities/appearance_config.dart';

abstract class AppearanceRepository {
  AppearanceConfig get current;
  Future<void> load();
  Future<void> save(AppearanceConfig c);
}
