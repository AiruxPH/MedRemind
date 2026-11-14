import 'package:flutter/material.dart';

/// App Theme and Accessibility Controller for MedRemind.
/// Provides reactive ThemeMode switching (Light / Dark) and Font Scale adjustments
/// for senior readability without cognitive friction.
class ThemeController extends ChangeNotifier {
  ThemeController._internal();
  static final ThemeController instance = ThemeController._internal();
  factory ThemeController() => instance;

  ThemeMode _themeMode = ThemeMode.light;
  double _fontScale = 1.0; // 1.0 = Default, 1.15 = Large, 1.30 = Extra Large

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  double get fontScale => _fontScale;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setFontScale(double scale) {
    if (_fontScale != scale) {
      _fontScale = scale;
      notifyListeners();
    }
  }
}
