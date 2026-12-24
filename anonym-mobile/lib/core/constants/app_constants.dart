/// Constantes globales de l'application ANONYM
class AppConstants {
  AppConstants._();

  static const String appName = 'ANONYM';
  static const String appVersion = '1.0.0';

  // API : surchargeable au build via --dart-define=API_BASE_URL=https://.../api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8081/api/v1',
  );

  // WebSocket (dérivé de l'URL d'API : http -> ws, https -> wss)
  static String get wsUrl {
    final wsBase = baseUrl.replaceFirst(RegExp(r'^http'), 'ws');
    return '$wsBase/ws/notifications';
  }

  // Pagination
  static const int pageSize = 20;

  // Limites
  static const int maxMessageLength = 500;
  static const int maxBioLength = 500;

  // Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String messages = '/messages';
  static const String share = '/share';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
}
