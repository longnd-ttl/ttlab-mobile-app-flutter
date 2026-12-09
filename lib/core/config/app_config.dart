import 'app_environment.dart';

/// Values that differ per environment come from `--dart-define`, e.g.
/// `flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=https://api.dev.example.com`.
abstract final class AppConfig {
  static final environment = AppEnvironment.fromName(
    const String.fromEnvironment('APP_ENV'),
  );

  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );

  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 15);

  static const refreshTokenPath = '/auth/refresh-token';
}
