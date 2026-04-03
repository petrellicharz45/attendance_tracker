import 'app_role.dart';
import 'demo_accounts.dart';

class AppSession {
  AppSession._();
  static DemoAccount? current;
  static bool checkedIn = false;
  static bool monitoringLive = false;

  static void login(DemoAccount a) {
    current = a;
    checkedIn = false;
    monitoringLive = false;
  }

  static void logout() {
    current = null;
    checkedIn = false;
    monitoringLive = false;
  }

  static AppRole? get role => current?.role;
}
