import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode;
  final SharedPreferences _prefs;

  ThemeProvider(this._prefs)
      : _themeMode = _themeMode_(
            _prefs.getString(AppConstants.prefThemeMode) ?? 'system');

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  static ThemeMode _themeMode_(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    String val;
    switch (mode) {
      case ThemeMode.light:
        val = 'light';
      case ThemeMode.dark:
        val = 'dark';
      default:
        val = 'system';
    }
    await _prefs.setString(AppConstants.prefThemeMode, val);
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    await setThemeMode(
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}
