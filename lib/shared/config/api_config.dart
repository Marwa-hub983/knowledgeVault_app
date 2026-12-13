import 'package:flutter/foundation.dart';

/// Centralized backend API configuration for `vault-server` (PORT=3000).
///
/// Override at build/run time with:
/// `flutter run --dart-define=API_BASE_URL=http://localhost:3000`
/// `flutter run --dart-define=DEV_USER=marwa`
class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String _envDevUser = String.fromEnvironment(
    'DEV_USER',
    defaultValue: 'marwa',
  );

  /// Base URL of your Node.js backend (`vault-server`).
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator maps host localhost to 10.0.2.2
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  /// Header value for `x-dev-user` when DEV_AUTH=true and no Firebase token is present.
  static String get devUser => _envDevUser;

  static const Duration requestTimeout = Duration(seconds: 15);
}
