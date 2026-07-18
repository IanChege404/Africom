import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const String _localeKey = 'selected_locale';
  Locale _locale = const Locale('en');
  bool _isLoading = false;
  String? _error;

  Locale get locale => _locale;
  bool get isLoading => _isLoading;
  String? get error => _error;

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLocale = prefs.getString(_localeKey) ?? 'en';
      _locale = Locale(savedLocale);
    } catch (e) {
      _locale = const Locale('en');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setLocale(String languageCode) async {
    if (languageCode != _locale.languageCode) {
      _isLoading = true;
      _error = null;
      _locale = Locale(languageCode);
      notifyListeners();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_localeKey, languageCode);
      } catch (e) {
        _error = e.toString();
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  bool get isEnglish => _locale.languageCode == 'en';
  bool get isSwahili => _locale.languageCode == 'sw';
}
