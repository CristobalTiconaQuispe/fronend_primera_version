import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';
  static const Duration timeout = Duration(seconds: 30);
  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String biometricKey = 'biometric_enabled';
  static const String themeModeKey = 'theme_mode';
}
