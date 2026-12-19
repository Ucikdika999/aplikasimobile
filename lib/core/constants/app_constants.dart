import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'NEXED AI';
  static const String appTagline = 'Adaptive Learning Companion';

  static const String _envApiUrl = String.fromEnvironment('NEXED_API_URL');

  /// Base URL otomatis menyesuaikan platform lokal atau env produksi (--dart-define=NEXED_API_URL=...)
  static String get apiBaseUrl {
    if (_envApiUrl.isNotEmpty) {
      return _envApiUrl.replaceAll(RegExp(r'/+$'), '');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  // Storage keys
  static const String tokenKey = 'nexed_auth_token';
  static const String userKey = 'nexed_user_data';
  static const String themeKey = 'nexed_theme_mode';
}
