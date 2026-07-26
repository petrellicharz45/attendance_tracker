import '../entities/operational_settings.dart';

abstract class SettingsRepository {
  OperationalSettings get current;
  Future<OperationalSettings> load();
  Future<void> save(OperationalSettings settings);
}
