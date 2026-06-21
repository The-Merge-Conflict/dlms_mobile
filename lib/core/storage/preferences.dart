import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Lightweight, non-sensitive settings (locale, theme).
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  String? get localeCode => _prefs.getString(AppConstants.localeKey);
  Future<void> setLocaleCode(String code) =>
      _prefs.setString(AppConstants.localeKey, code);

  String? get themeMode => _prefs.getString(AppConstants.themeModeKey);
  Future<void> setThemeMode(String mode) =>
      _prefs.setString(AppConstants.themeModeKey, mode);
}
