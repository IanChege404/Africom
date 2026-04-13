import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const String _localeKey = 'selected_locale';
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLocale = prefs.getString(_localeKey) ?? 'en';
      _locale = Locale(savedLocale);
      notifyListeners();
    } catch (_) {
      _locale = const Locale('en');
      notifyListeners();
    }
  }

  Future<void> setLocale(String languageCode) async {
    if (languageCode != _locale.languageCode) {
      _locale = Locale(languageCode);
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_localeKey, languageCode);
      } catch (_) {}
      notifyListeners();
    }
  }

  bool get isEnglish => _locale.languageCode == 'en';
  bool get isSwahili => _locale.languageCode == 'sw';
}
