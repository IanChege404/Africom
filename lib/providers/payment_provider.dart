import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:afri_commerce/models/payment_method_model.dart';
import 'package:uuid/uuid.dart';

class PaymentProvider extends ChangeNotifier {
  final List<PaymentMethodModel> _paymentMethods = [];
  PaymentMethodModel? _selectedPaymentMethod;
  bool _isLoading = false;
  String? _error;

  static const String _storageKey = 'payment_methods';
  static const String _selectedPaymentKey = 'selected_payment_id';

  // Getters
  List<PaymentMethodModel> get paymentMethods => _paymentMethods;
  PaymentMethodModel? get selectedPaymentMethod => _selectedPaymentMethod;
  bool get isLoading => _isLoading;
  String? get error => _error;

  PaymentProvider() {
    _loadPaymentMethods();
  }

  // Load payment methods from SharedPreferences
  Future<void> _loadPaymentMethods() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final methodsJson = prefs.getString(_storageKey);
      final selectedId = prefs.getString(_selectedPaymentKey);

      if (methodsJson != null) {
        final List<dynamic> decoded = jsonDecode(methodsJson);
        _paymentMethods.clear();
        _paymentMethods.addAll(decoded.map((item) =>
            PaymentMethodModel.fromJson(item as Map<String, dynamic>)));

        // Restore selected payment method
        if (selectedId != null) {
          _selectedPaymentMethod = _paymentMethods.firstWhere(
            (method) => method.id == selectedId,
            orElse: () => _paymentMethods.first,
          );
        } else if (_paymentMethods.isNotEmpty) {
          _selectedPaymentMethod = _paymentMethods.firstWhere(
            (method) => method.isDefault,
            orElse: () => _paymentMethods.first,
          );
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save payment methods to SharedPreferences
  Future<void> _savePaymentMethods() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final methodsJson = jsonEncode(
        _paymentMethods.map((method) => method.toJson()).toList(),
      );
      await prefs.setString(_storageKey, methodsJson);
    } catch (e) {
      _error = e.toString();
    }
  }

  // Save selected payment method
  Future<void> _saveSelectedPayment() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_selectedPaymentMethod != null) {
        await prefs.setString(_selectedPaymentKey, _selectedPaymentMethod!.id);
      }
    } catch (e) {
      // Error saving selected payment silently
    }
  }

  // Add new payment method.
  // `cardNumber`/`cvv` are accepted only to validate the entry in-session —
  // neither is ever stored; only the last 4 digits of the card are kept for
  // display. A real integration must tokenize via a PCI-compliant provider
  // (Stripe, M-Pesa) instead of handling raw PAN/CVV at all.
  Future<void> addPaymentMethod({
    required String type, // mpesa, airtel, card, wallet
    String? phone,
    String? cardNumber,
    String? cardholderName,
    String? expiryDate,
    String? cvv,
    bool isDefault = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Remove default flag from other methods if new one is default
      if (isDefault) {
        for (var method in _paymentMethods) {
          method = method.copyWith(isDefault: false);
        }
      }

      final method = PaymentMethodModel(
        id: const Uuid().v4(),
        type: type,
        phone: phone,
        cardLast4: _last4(cardNumber),
        cardholderName: cardholderName,
        expiryDate: expiryDate,
        isDefault: isDefault || _paymentMethods.isEmpty,
        createdAt: DateTime.now(),
      );

      _paymentMethods.add(method);

      // If first method or marked as default, select it
      if (_paymentMethods.length == 1 || isDefault) {
        _selectedPaymentMethod = method;
        await _saveSelectedPayment();
      }

      await _savePaymentMethods();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update payment method. See addPaymentMethod() for why cardNumber/cvv
  // are accepted but never persisted.
  Future<void> updatePaymentMethod(
    String id, {
    String? type,
    String? phone,
    String? cardNumber,
    String? cardholderName,
    String? expiryDate,
    String? cvv,
    bool? isDefault,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _paymentMethods.indexWhere((method) => method.id == id);
      if (index != -1) {
        _paymentMethods[index] = _paymentMethods[index].copyWith(
          type: type,
          phone: phone,
          cardLast4: _last4(cardNumber) ?? _paymentMethods[index].cardLast4,
          cardholderName: cardholderName,
          expiryDate: expiryDate,
          isDefault: isDefault,
        );

        if (_selectedPaymentMethod?.id == id) {
          _selectedPaymentMethod = _paymentMethods[index];
          await _saveSelectedPayment();
        }

        await _savePaymentMethods();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete payment method
  Future<void> deletePaymentMethod(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _paymentMethods.removeWhere((method) => method.id == id);

      if (_selectedPaymentMethod?.id == id) {
        if (_paymentMethods.isNotEmpty) {
          _selectedPaymentMethod = _paymentMethods.first;
          await _saveSelectedPayment();
        } else {
          _selectedPaymentMethod = null;
        }
      }

      await _savePaymentMethods();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Select payment method
  Future<void> selectPaymentMethod(String id) async {
    _error = null;
    try {
      final method = _paymentMethods.firstWhere(
        (m) => m.id == id,
        orElse: () => _paymentMethods.first,
      );
      _selectedPaymentMethod = method;
      await _saveSelectedPayment();
    } catch (e) {
      _error = e.toString();
    } finally {
      notifyListeners();
    }
  }

  // Quick select by type (useful for checkout)
  Future<void> selectPaymentByType(String type) async {
    _error = null;
    try {
      final method = _paymentMethods.firstWhere(
        (m) => m.type == type,
        orElse: () => _paymentMethods.first,
      );
      _selectedPaymentMethod = method;
      await _saveSelectedPayment();
    } catch (e) {
      _error = e.toString();
    } finally {
      notifyListeners();
    }
  }

  // Get payment method by ID
  PaymentMethodModel? getPaymentMethodById(String id) {
    try {
      return _paymentMethods.firstWhere((method) => method.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get payment methods by type
  List<PaymentMethodModel> getPaymentMethodsByType(String type) {
    return _paymentMethods.where((method) => method.type == type).toList();
  }

  // Clear all payment methods
  Future<void> clearAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _paymentMethods.clear();
      _selectedPaymentMethod = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      await prefs.remove(_selectedPaymentKey);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Validate card
  bool validateCard(String cardNumber, String expiryDate, String cvv) {
    // Basic validation (in production, use a library like card_validator)
    return cardNumber.replaceAll(' ', '').length == 16 &&
        expiryDate.contains('/') &&
        cvv.length >= 3;
  }

  // Never store more than the last 4 digits of a card number.
  String? _last4(String? cardNumber) {
    if (cardNumber == null) return null;
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    return digits
        .substring(digits.length - (digits.length < 4 ? digits.length : 4));
  }

  // Format card number
  String formatCardNumber(String number) {
    final cleaned = number.replaceAll(RegExp(r'\D'), '');
    return cleaned
        .replaceAllMapped(RegExp(r'.{1,4}'), (match) => '${match.group(0)} ')
        .trim();
  }
}
