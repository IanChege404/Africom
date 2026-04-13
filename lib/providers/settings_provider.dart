import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  bool _orderUpdatesEnabled = true;
  bool _promotionsEnabled = true;
  bool _newArrivalsEnabled = true;
  bool _messagesEnabled = true;
  bool _onboardingCompleted = false;

  bool get orderUpdatesEnabled => _orderUpdatesEnabled;
  bool get promotionsEnabled => _promotionsEnabled;
  bool get newArrivalsEnabled => _newArrivalsEnabled;
  bool get messagesEnabled => _messagesEnabled;
  bool get onboardingCompleted => _onboardingCompleted;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _orderUpdatesEnabled = prefs.getBool('order_updates_enabled') ?? true;
      _promotionsEnabled = prefs.getBool('promotions_enabled') ?? true;
      _newArrivalsEnabled = prefs.getBool('new_arrivals_enabled') ?? true;
      _messagesEnabled = prefs.getBool('messages_enabled') ?? true;
      _onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('order_updates_enabled', _orderUpdatesEnabled);
      await prefs.setBool('promotions_enabled', _promotionsEnabled);
      await prefs.setBool('new_arrivals_enabled', _newArrivalsEnabled);
      await prefs.setBool('messages_enabled', _messagesEnabled);
      await prefs.setBool('onboarding_completed', _onboardingCompleted);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  Future<void> toggleOrderUpdates(bool value) async {
    _orderUpdatesEnabled = value;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> togglePromotions(bool value) async {
    _promotionsEnabled = value;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> toggleNewArrivals(bool value) async {
    _newArrivalsEnabled = value;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> toggleMessages(bool value) async {
    _messagesEnabled = value;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setOnboardingCompleted(bool value) async {
    _onboardingCompleted = value;
    await _saveSettings();
    notifyListeners();
  }

  /// Get all settings as a map
  Map<String, bool> getSettingsMap() {
    return {
      'orderUpdates': _orderUpdatesEnabled,
      'promotions': _promotionsEnabled,
      'newArrivals': _newArrivalsEnabled,
      'messages': _messagesEnabled,
      'onboardingCompleted': _onboardingCompleted,
    };
  }
}
