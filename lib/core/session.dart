import 'app_role.dart';
import '../domain/entities/app_user.dart';

class AppSession {
  AppSession._();
  static AppUser? current;
  static bool checkedIn = false;
  static bool monitoringLive = false;

  static void login(AppUser a) {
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
