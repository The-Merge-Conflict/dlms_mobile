import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized, environment-driven constants.
class AppConstants {
  AppConstants._();

  /// Base URL of the ASP.NET 9 backend API. Loaded from `.env`.
  static String get baseUrl =>
      dotenv.maybeGet('BASE_URL') ?? 'http://10.0.2.2:5000/api';

  // Secure storage keys
  static const String accessTokenKey = 'dlms_access_token';
  static const String refreshTokenKey = 'dlms_refresh_token';

  // Shared preferences keys
  static const String localeKey = 'dlms_locale';
  static const String themeModeKey = 'dlms_theme_mode';

  // Networking
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Pagination
  static const int defaultPageSize = 20;
}
