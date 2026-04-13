import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    // In a real app, load from SharedPreferences or similar
    // For now, we use light theme as default
    _isDarkMode = false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    // In a real app, persist this to SharedPreferences or similar
    notifyListeners();
  }

  Future<void> setDarkMode(bool isDark) async {
    if (isDark != _isDarkMode) {
      _isDarkMode = isDark;
      notifyListeners();
    }
  }

  ThemeMode get themeMode {
    if (_isDarkMode) {
      return ThemeMode.dark;
    } else {
      return ThemeMode.light;
    }
  }
}
