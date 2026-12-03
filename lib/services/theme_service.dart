import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class ThemeService extends ChangeNotifier {
  static const _prefKey = 'theme_mode_dark';
  bool _isDark = true;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;
  bool get isDark => _isDark;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool(_prefKey) ?? true;
    _apply();
    notifyListeners();
  }

  Future<void> toggle() async {
    _isDark = !_isDark;
    _apply();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, _isDark);
  }

  void _apply() {
    if (_isDark) {
      AppColors.applyDark();
    } else {
      AppColors.applyLight();
    }
  }
}
