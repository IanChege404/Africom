// This is a simplified version focusing on core test fixtures
// For unit tests, we can use this simplified mock approach

import 'package:flutter/material.dart';
import 'package:afri_commerce/models/address_model.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/models/order_model.dart';
import 'package:afri_commerce/models/payment_method_model.dart';
import 'package:afri_commerce/providers/address_provider.dart';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/providers/locale_provider.dart';
import 'package:afri_commerce/providers/order_provider.dart';
import 'package:afri_commerce/providers/orders_provider.dart';
import 'package:afri_commerce/providers/payment_provider.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/providers/settings_provider.dart';
import 'package:afri_commerce/providers/theme_provider.dart';
import 'package:afri_commerce/providers/user_provider.dart';
import 'package:afri_commerce/providers/wallet_provider.dart';
import 'test_data.dart';

// For testing, using simplified mocks that cover the most critical functionality
// This avoids the need to implement every method from each provider interface

class SimpleAuthProvider extends ChangeNotifier {
  User? _user = User(
    id: 'user_1',
    name: testUserName,
    email: testUserEmail,
    phone: testUserPhone,
  );

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => false;
  String? get error => null;
  String? get tempPhone => testUserPhone;
  String? get countryCode => '+255';
  int get otpResendCountdown => 0;

  Future<void> loginWithPhone(String phone, String password) async {}
  Future<void> verifyOtp(String otp) async {}
  Future<void> resendOtp() async {}
  void setCountryCode(String code) {}
  Future<void> logout() async {
    _user = null;
    notifyListeners();
  }
}

class SimpleCartProvider extends ChangeNotifier {
  final List<CartItem> _items = [...testCartItemList];
  double _discountAmount = 10.0;
  double _shippingCost = 50.0;

  List<CartItem> get items => _items;
  double get subtotal => _items.fold(0, (sum, item) => sum + item.subtotal);
  double get discountAmount => _discountAmount;
  double get shippingCost => _shippingCost;
  double get total => subtotal - discountAmount + shippingCost;
  int get itemCount => _items.length;

  void addItem(CartItem item) {
    _items.add(item);
    notifyListeners();
  }

  void removeItem(String itemId) {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void updateQuantity(String itemId, int quantity) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

class SimpleOrderProvider extends ChangeNotifier {
  Future<String> createOrder(OrderModel order) async => 'ORD-2024-001';
  OrderModel? getOrderById(String orderId) => testOrder;
}

class SimpleOrdersProvider extends ChangeNotifier {
  List<OrderModel> get orders =>
      [testOrder, testOrderPending, testOrderInTransit];
  Future<void> fetchOrders() async {
    notifyListeners();
  }
}

class SimpleWalletProvider extends ChangeNotifier {
  double _balance = 5000.0;
  double get balance => _balance;

  Future<void> addFunds(double amount) async {
    _balance += amount;
    notifyListeners();
  }
}

class SimpleAddressProvider extends ChangeNotifier {
  final List<AddressModel> _addresses = [];
  List<AddressModel> get addresses => _addresses;

  Future<void> addAddress(AddressModel address) async {
    _addresses.add(address);
    notifyListeners();
  }
}

class SimplePaymentProvider extends ChangeNotifier {
  final List<PaymentMethodModel> _methods = [];
  List<PaymentMethodModel> get paymentMethods => _methods;

  Future<void> addPaymentMethod(PaymentMethodModel method) async {
    _methods.add(method);
    notifyListeners();
  }
}

class SimpleThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}

class SimpleLocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  Locale get currentLocale => _locale;

  void changeLanguage(Locale locale) {
    _locale = locale;
    notifyListeners();
  }
}

class SimpleUserProvider extends ChangeNotifier {
  UserProfile? _user = UserProfile(
    id: 'user_1',
    name: testUserName,
    email: testUserEmail,
    phone: testUserPhone,
  );

  UserProfile? get user => _user;

  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    String? dateOfBirth,
    String? gender,
  }) async {
    notifyListeners();
  }
}

class SimpleProductProvider extends ChangeNotifier {
  final List<String> _wishlist = [];
  List<String> get wishlist => _wishlist;

  void toggleWishlist(String productId) {
    if (_wishlist.contains(productId)) {
      _wishlist.remove(productId);
    } else {
      _wishlist.add(productId);
    }
    notifyListeners();
  }
}

class SimpleSettingsProvider extends ChangeNotifier {
  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }
}

// Factory for creating a complete set of simplified mocks
Map<Type, dynamic> createSimpleMockProviders() {
  return {
    AuthProvider: SimpleAuthProvider(),
    CartProvider: SimpleCartProvider(),
    OrderProvider: SimpleOrderProvider(),
    OrdersProvider: SimpleOrdersProvider(),
    WalletProvider: SimpleWalletProvider(),
    AddressProvider: SimpleAddressProvider(),
    PaymentProvider: SimplePaymentProvider(),
    ThemeProvider: SimpleThemeProvider(),
    LocaleProvider: SimpleLocaleProvider(),
    UserProvider: SimpleUserProvider(),
    ProductProvider: SimpleProductProvider(),
    SettingsProvider: SimpleSettingsProvider(),
  };
}
