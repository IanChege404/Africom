import 'package:flutter/material.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    // In a real app, load from SharedPreferences or similar
    // For now, we use English as default
    _locale = const Locale('en');
    notifyListeners();
  }

  Future<void> setLocale(String languageCode) async {
    if (languageCode != _locale.languageCode) {
      _locale = Locale(languageCode);
      // In a real app, persist this to SharedPreferences or similar
      notifyListeners();
    }
  }

  bool get isEnglish => _locale.languageCode == 'en';
  bool get isSwahili => _locale.languageCode == 'sw';
}
