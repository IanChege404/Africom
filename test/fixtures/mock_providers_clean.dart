// Mock implementations of providers for testing
// Simplified version that provides basic stub implementations without exact interface compliance

import 'package:flutter/material.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/models/order_model.dart';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/providers/locale_provider.dart';
import 'package:afri_commerce/providers/order_provider.dart';
import 'package:afri_commerce/providers/orders_provider.dart';
import 'package:afri_commerce/providers/theme_provider.dart';
import 'package:afri_commerce/providers/user_provider.dart';

import 'test_data.dart';

// ============================================================================
// SIMPLIFIED MOCK PROVIDERS - For testing without full interface compliance
// ============================================================================

class MockAuthProvider extends ChangeNotifier {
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

  Future<void> login(String email, String password) async {}
  Future<void> logout() async {
    _user = null;
    notifyListeners();
  }
}

class MockCartProvider extends ChangeNotifier {
  final List<CartItem> _items = [...testCartItemList];
  double _discount = 10.0;
  double _shipping = 50.0;

  List<CartItem> get items => _items;
  double get subtotal => _items.fold(0, (sum, item) => sum + item.subtotal);
  double get discountAmount => _discount;
  double get shippingCost => _shipping;
  double get total => subtotal - discount + shipping + tax;
  double get tax => total * 0.12;
  double get discount => _discount;
  double get shipping => _shipping;
  int get itemCount => _items.length;

  void addItem(CartItem item) {
    _items.add(item);
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  void updateQuantity(String id, int qty) {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(quantity: qty);
      notifyListeners();
    }
  }
}

class MockOrderProvider extends ChangeNotifier {
  Future<String> createOrder(OrderModel order) async => 'ORD-2024-001';
  OrderModel? getOrderById(String id) => testOrder;
}

class MockOrdersProvider extends ChangeNotifier {
  List<OrderModel> get orders =>
      [testOrder, testOrderPending, testOrderInTransit];
  Future<void> fetchOrders() async {
    notifyListeners();
  }

  void filterByStatus(String status) {
    notifyListeners();
  }
}

class MockThemeProvider extends ChangeNotifier {
  bool _isDark = false;
  bool get isDarkMode => _isDark;
  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    notifyListeners();
  }
}

class MockLocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  Locale get currentLocale => _locale;
  Future<void> setLocale(String code) async {
    _locale = Locale(code);
    notifyListeners();
  }
}

class MockUserProvider extends ChangeNotifier {
  UserProfile? _profile = UserProfile(
    id: 'user_1',
    name: testUserName,
    email: testUserEmail,
    phone: testUserPhone,
  );

  UserProfile? get userProfile => _profile;
  Future<void> updateProfile(
      {String? name,
      String? email,
      String? phone,
      String? profileImage,
      String? dateOfBirth,
      String? gender}) async {
    notifyListeners();
  }
}

// ============================================================================
// FACTORY FUNCTION
// ============================================================================

/// Creates a complete set of mock providers for integration testing
Map<Type, dynamic> createMockProviders() {
  return {
    AuthProvider: MockAuthProvider(),
    CartProvider: MockCartProvider(),
    OrderProvider: MockOrderProvider(),
    OrdersProvider: MockOrdersProvider(),
    ThemeProvider: MockThemeProvider(),
    LocaleProvider: MockLocaleProvider(),
    UserProvider: MockUserProvider(),
  };
}
