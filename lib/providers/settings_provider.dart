import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  bool _orderUpdatesEnabled = true;
  bool _promotionsEnabled = true;
  bool _newArrivalsEnabled = true;
  bool _messagesEnabled = true;

  bool _ordersPush = true;
  bool _ordersSms = true;
  bool _ordersEmail = false;
  bool _promotionsPush = true;
  bool _promotionsSms = false;
  bool _promotionsEmail = true;
  bool _messagesPush = true;
  bool _messagesSms = false;
  bool _messagesEmail = false;
  bool _systemPush = true;
  bool _systemSms = false;
  bool _systemEmail = true;

  bool _onboardingCompleted = false;
  bool _biometricEnabled = false;
  bool _termsAccepted = false;
  String _currencyCode = 'KES';
  bool _isLoading = false;
  String? _error;

  bool get orderUpdatesEnabled => _orderUpdatesEnabled;
  bool get promotionsEnabled => _promotionsEnabled;
  bool get newArrivalsEnabled => _newArrivalsEnabled;
  bool get messagesEnabled => _messagesEnabled;
  bool get ordersPush => _ordersPush;
  bool get ordersSms => _ordersSms;
  bool get ordersEmail => _ordersEmail;
  bool get promotionsPush => _promotionsPush;
  bool get promotionsSms => _promotionsSms;
  bool get promotionsEmail => _promotionsEmail;
  bool get messagesPush => _messagesPush;
  bool get messagesSms => _messagesSms;
  bool get messagesEmail => _messagesEmail;
  bool get systemPush => _systemPush;
  bool get systemSms => _systemSms;
  bool get systemEmail => _systemEmail;
  bool get onboardingCompleted => _onboardingCompleted;
  bool get biometricEnabled => _biometricEnabled;
  bool get termsAccepted => _termsAccepted;
  String get currencyCode => _currencyCode;
  bool get isLoading => _isLoading;
  String? get error => _error;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _orderUpdatesEnabled = prefs.getBool('order_updates_enabled') ?? true;
      _promotionsEnabled = prefs.getBool('promotions_enabled') ?? true;
      _newArrivalsEnabled = prefs.getBool('new_arrivals_enabled') ?? true;
      _messagesEnabled = prefs.getBool('messages_enabled') ?? true;

      _ordersPush = prefs.getBool('orders_push') ?? _orderUpdatesEnabled;
      _ordersSms = prefs.getBool('orders_sms') ?? true;
      _ordersEmail = prefs.getBool('orders_email') ?? false;
      _promotionsPush = prefs.getBool('promotions_push') ?? _promotionsEnabled;
      _promotionsSms = prefs.getBool('promotions_sms') ?? false;
      _promotionsEmail = prefs.getBool('promotions_email') ?? true;
      _messagesPush = prefs.getBool('messages_push') ?? _messagesEnabled;
      _messagesSms = prefs.getBool('messages_sms') ?? false;
      _messagesEmail = prefs.getBool('messages_email') ?? false;
      _systemPush = prefs.getBool('system_push') ?? true;
      _systemSms = prefs.getBool('system_sms') ?? false;
      _systemEmail = prefs.getBool('system_email') ?? true;

      _orderUpdatesEnabled = _ordersPush || _ordersSms || _ordersEmail;
      _promotionsEnabled =
          _promotionsPush || _promotionsSms || _promotionsEmail;
      _messagesEnabled = _messagesPush || _messagesSms || _messagesEmail;

      _onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
      _biometricEnabled = prefs.getBool('biometric_enabled') ?? false;
      _termsAccepted = prefs.getBool('terms_accepted') ?? false;
      _currencyCode = prefs.getString('currency_code') ?? 'KES';
    } catch (e) {
      debugPrint('Error loading settings: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('order_updates_enabled', _orderUpdatesEnabled);
      await prefs.setBool('promotions_enabled', _promotionsEnabled);
      await prefs.setBool('new_arrivals_enabled', _newArrivalsEnabled);
      await prefs.setBool('messages_enabled', _messagesEnabled);

      await prefs.setBool('orders_push', _ordersPush);
      await prefs.setBool('orders_sms', _ordersSms);
      await prefs.setBool('orders_email', _ordersEmail);
      await prefs.setBool('promotions_push', _promotionsPush);
      await prefs.setBool('promotions_sms', _promotionsSms);
      await prefs.setBool('promotions_email', _promotionsEmail);
      await prefs.setBool('messages_push', _messagesPush);
      await prefs.setBool('messages_sms', _messagesSms);
      await prefs.setBool('messages_email', _messagesEmail);
      await prefs.setBool('system_push', _systemPush);
      await prefs.setBool('system_sms', _systemSms);
      await prefs.setBool('system_email', _systemEmail);

      await prefs.setBool('onboarding_completed', _onboardingCompleted);
      await prefs.setBool('biometric_enabled', _biometricEnabled);
      await prefs.setBool('terms_accepted', _termsAccepted);
      await prefs.setString('currency_code', _currencyCode);
    } catch (e) {
      debugPrint('Error saving settings: $e');
      _error = e.toString();
    }
  }

  Future<void> toggleOrderUpdates(bool value) async {
    _orderUpdatesEnabled = value;
    _ordersPush = value;
    _ordersSms = value;
    _ordersEmail = value;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> togglePromotions(bool value) async {
    _promotionsEnabled = value;
    _promotionsPush = value;
    _promotionsSms = value;
    _promotionsEmail = value;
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
    _messagesPush = value;
    _messagesSms = value;
    _messagesEmail = value;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setOrdersChannels({
    bool? push,
    bool? sms,
    bool? email,
  }) async {
    if (push != null) _ordersPush = push;
    if (sms != null) _ordersSms = sms;
    if (email != null) _ordersEmail = email;
    _orderUpdatesEnabled = _ordersPush || _ordersSms || _ordersEmail;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setPromotionsChannels({
    bool? push,
    bool? sms,
    bool? email,
  }) async {
    if (push != null) _promotionsPush = push;
    if (sms != null) _promotionsSms = sms;
    if (email != null) _promotionsEmail = email;
    _promotionsEnabled = _promotionsPush || _promotionsSms || _promotionsEmail;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setMessagesChannels({
    bool? push,
    bool? sms,
    bool? email,
  }) async {
    if (push != null) _messagesPush = push;
    if (sms != null) _messagesSms = sms;
    if (email != null) _messagesEmail = email;
    _messagesEnabled = _messagesPush || _messagesSms || _messagesEmail;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setSystemChannels({
    bool? push,
    bool? sms,
    bool? email,
  }) async {
    if (push != null) _systemPush = push;
    if (sms != null) _systemSms = sms;
    if (email != null) _systemEmail = email;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setOnboardingCompleted(bool value) async {
    _onboardingCompleted = value;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool value) async {
    _biometricEnabled = value;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setTermsAccepted(bool value) async {
    _termsAccepted = value;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setCurrencyCode(String value) async {
    _currencyCode = value;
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
      'biometricEnabled': _biometricEnabled,
    };
  }
}
