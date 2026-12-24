/// Configuration globale de l'application
class AppConfig {
  AppConfig._();

  static bool get isDebug => bool.fromEnvironment('dart.vm.product') == false;
  static String get apiBaseUrl => 'http://10.0.2.2:8080/api/v1';
  static String get wsBaseUrl => 'ws://10.0.2.2:8080/ws/notifications';

  // Firebase
  static const String firebaseProjectId = 'anonym-app';
}
