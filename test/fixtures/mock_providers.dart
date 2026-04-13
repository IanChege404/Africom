// Mock implementations of providers for testing
// These provide predictable behavior for unit and widget tests

import 'package:flutter/material.dart';
import 'package:afri_commerce/models/address_model.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/models/delivery_method_model.dart';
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

// ============================================================================
// SIMPLIFIED MOCK CLASSES - Core implementations without full compliance
// ============================================================================

class MockAuthProvider extends ChangeNotifier {
  User? get user => User(
        id: 'user_1',
        name: testUserName,
        email: testUserEmail,
        phone: testUserPhone,
      );

  String? get token => 'mock_token';

  bool get isLoading => false;

  String? get error => null;

  bool get isAuthenticated => true;

  String? get tempPhone => testUserPhone;

  String? get countryCode => '+255';

  int get otpResendCountdown => 0;

  void setCountryCode(String code) {}

  Future<void> loginWithPhone(String phone, String password) async {}

  Future<void> verifyOtp(String otp) async {}

  Future<void> resendOtp() async {}

  Future<void> login(String email, String password) async {}

  Future<void> signup(String name, String phone, String password) async {}

  Future<void> logout() async {}

  Future<void> updateProfile(
      String name, String? phone, String? address) async {}

  void clearError() {}
}

class MockCartProvider extends ChangeNotifier {
  final List<CartItem> _items = [...testCartItemList];
  double _discountAmount = 10.0;
  double _shippingCost = 50.0;

  List<CartItem> get items => _items;

  double get subtotal => _items.fold(0, (sum, item) => sum + item.subtotal);

  double get discountAmount => _discountAmount;

  double get shippingCost => _shippingCost;

  double get total => subtotal - discountAmount + shippingCost + tax;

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
    if (index != -1) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  DeliveryMethodModel? get selectedDeliveryMethod => DeliveryMethodModel(
        id: 'delivery_1',
        name: 'Standard Delivery',
        description: 'Delivered in 3-5 business days',
        costKES: 50.0,
        costUGX: 180000.0,
        costTZS: 120000.0,
        estimatedDays: 5,
        icon: 'local_shipping',
      );

  void setDeliveryMethod(DeliveryMethodModel method) {
    notifyListeners();
  }

  Future<void> applyCoupon(String couponCode) async {}

  Future<void> removeCoupon() async {}

  void setShippingCost(double cost) {
    _shippingCost = cost;
    notifyListeners();
  }

  void setTax(double tax) {}

  void updateDeliveryMethodCost(double cost) {}

  double get tax => total * 0.12;

  double get taxAmount => total * 0.12;

  String? get couponCode => null;

  String? get appliedCoupon => null;

  double get couponDiscount => 0.0;

  Future<void> validateCoupon(String couponCode) async {}

  CartItem? getItemById(String itemId) =>
      _items.firstWhere((item) => item.id == itemId);

  void updateItemNote(String itemId, String note) {}
}

class MockOrderProvider extends ChangeNotifier {
  Future<String> createOrder(OrderModel order) async {
    return 'ORD-2024-001';
  }

  OrderModel? getOrderById(String orderId) {
    return testOrder;
  }

  List<OrderModel> get orders => [testOrder];

  Future<void> cancelOrder(String orderId) async {}

  Future<void> updateOrderStatus(String orderId, String newStatus) async {}

  Future<void> updateOrder(OrderModel order) async {}

  void clearAll() {}

  List<OrderModel> getOrdersByStatus(String status) => [];

  int get pendingOrdersCount => 0;

  List<OrderModel> get recentOrders => [];
}

class MockOrdersProvider extends ChangeNotifier {
  List<OrderModel> get orders =>
      [testOrder, testOrderPending, testOrderInTransit];

  String get selectedStatus => 'All';

  Future<void> fetchOrders() async {
    notifyListeners();
  }

  void filterByStatus(String status) {
    notifyListeners();
  }

  Future<void> cancelOrder(String orderId) async {}

  Future<String?> reorder(String orderId) async => 'ORD-NEW-001';

  Future<void> returnOrder(String orderId, String reason) async {}

  OrderModel? getOrderById(String orderId) => testOrder;

  String? getOrderThumbnail(OrderModel order) =>
      order.cartItems.isNotEmpty ? order.cartItems[0].image : null;

  Map<String, dynamic> getStatusBadgeStyle(String status) => {
        'color': Colors.blue,
        'bgColor': Colors.blue.withValues(alpha: 0.1),
      };
}

class MockWalletProvider extends ChangeNotifier {
  double _balance = 500.0;

  double get balance => _balance;

  Future<void> addFunds(double amount) async {
    _balance += amount;
    notifyListeners();
  }

  Future<void> deductFunds(double amount) async {
    _balance -= amount;
    notifyListeners();
  }

  Future<List<dynamic>> getTransactionHistory() async => [];

  Future<void> topUpWallet(double amount, String method) async {}

  Stream<double> get balanceStream => Stream.value(_balance);
}

class MockAddressProvider extends ChangeNotifier {
  final List<AddressModel> _addresses = [];
  AddressModel? _selectedAddress;

  List<AddressModel> get addresses => _addresses;

  AddressModel? get selectedAddress => _selectedAddress;

  void setSelectedAddress(AddressModel address) {
    _selectedAddress = address;
    notifyListeners();
  }

  Future<void> addAddress(String fullName, String phone, String country,
      String region, String town, String street, String? landmark) async {
    _addresses.add(AddressModel(
      id: 'addr_${_addresses.length}',
      fullName: fullName,
      phone: phone,
      country: country,
      region: region,
      town: town,
      street: street,
      landmark: landmark,
      isDefault: _addresses.isEmpty,
      createdAt: DateTime.now(),
    ));
    notifyListeners();
  }

  Future<void> deleteAddress(String addressId) async {
    _addresses.removeWhere((addr) => addr.id == addressId);
    notifyListeners();
  }

  Future<void> updateAddress(
      String id,
      String fullName,
      String phone,
      String country,
      String region,
      String town,
      String street,
      String? landmark) async {
    notifyListeners();
  }

  Future<void> fetchAddresses() async {}

  bool isValidPostalCode(String code) => code.isNotEmpty;
}

class MockPaymentProvider extends ChangeNotifier {
  final List<PaymentMethodModel> _paymentMethods = [];

  List<PaymentMethodModel> get paymentMethods => _paymentMethods;

  PaymentMethodModel? get defaultPaymentMethod =>
      _paymentMethods.isNotEmpty ? _paymentMethods[0] : null;

  Future<void> addPaymentMethod(
      {String? cardNumber,
      String? cardholderName,
      String? cvv,
      String? expiryDate,
      bool isDefault = false,
      String? phone,
      required String type}) async {
    _paymentMethods.add(PaymentMethodModel(
      id: 'card_${_paymentMethods.length}',
      type: type,
      cardNumber: cardNumber,
      cardholderName: cardholderName,
      expiryDate: expiryDate,
      cvv: cvv,
      isDefault: isDefault,
      createdAt: DateTime.now(),
    ));
    notifyListeners();
  }

  Future<void> deletePaymentMethod(String methodId) async {
    _paymentMethods.removeWhere((method) => method.id == methodId);
    notifyListeners();
  }

  Future<void> updatePaymentMethod(String id,
      {String? cardNumber,
      String? cardholderName,
      String? cvv,
      String? expiryDate,
      bool? isDefault,
      String? phone,
      String? type}) async {
    notifyListeners();
  }

  Future<bool> processPayment(double amount, String methodId) async => true;

  Future<void> fetchPaymentMethods() async {}

  bool validateCardNumber(String number) => number.isNotEmpty;

  bool validateCVV(String cvv) => cvv.length == 3 || cvv.length == 4;
}

class MockThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeData get themeData => _isDarkMode ? ThemeData.dark() : ThemeData.light();

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setThemeMode(bool isDark) {
    _isDarkMode = isDark;
    notifyListeners();
  }
}

class MockLocaleProvider extends ChangeNotifier {
  Locale _currentLocale = const Locale('en');

  Locale get currentLocale => _currentLocale;

  void changeLanguage(Locale locale) {
    _currentLocale = locale;
    notifyListeners();
  }

  Future<void> setLocale(String languageCode) async {
    _currentLocale = Locale(languageCode);
    notifyListeners();
  }

  List<Locale> get supportedLocales => [const Locale('en'), const Locale('sw')];
}

class MockUserProvider extends ChangeNotifier {
  UserProfile? _userProfile = UserProfile(
    id: 'user_1',
    name: testUserName,
    email: testUserEmail,
    phone: testUserPhone,
  );

  UserProfile? get userProfile => _userProfile;

  bool get isLoading => false;

  String? get error => null;

  String? get successMessage => null;

  Future<void> updateProfile(
      {String? name,
      String? email,
      String? phone,
      String? profileImage,
      String? dateOfBirth,
      String? gender}) async {
    notifyListeners();
  }

  Future<void> updateUserProfile(UserProfile user) async {
    _userProfile = user;
    notifyListeners();
  }

  Future<void> fetchUserProfile() async {}

  Future<void> updateUserImage(String imagePath) async {}

  String? get userImage => null;
}

class MockProductProvider extends ChangeNotifier {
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

  bool isInWishlist(String productId) => _wishlist.contains(productId);

  Future<void> loadWishlist() async {
    notifyListeners();
  }

  Future<void> fetchProducts() async {}

  List<String> get products => [];
}

class MockSettingsProvider extends ChangeNotifier {
  bool _notificationsEnabled = true;

  bool get notificationsEnabled => _notificationsEnabled;

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  Future<void> saveSettings() async {}

  Future<void> loadSettings() async {}
}

// ============================================================================
// FACTORY FUNCTIONS FOR CREATING PROVIDER COMBINATIONS
// ============================================================================

/// Creates a complete set of mock providers for integration testing
Map<Type, dynamic> createMockProviders() {
  return {
    AuthProvider: MockAuthProvider(),
    CartProvider: MockCartProvider(),
    OrderProvider: MockOrderProvider(),
    OrdersProvider: MockOrdersProvider(),
    WalletProvider: MockWalletProvider(),
    AddressProvider: MockAddressProvider(),
    PaymentProvider: MockPaymentProvider(),
    ThemeProvider: MockThemeProvider(),
    LocaleProvider: MockLocaleProvider(),
    UserProvider: MockUserProvider(),
    ProductProvider: MockProductProvider(),
    SettingsProvider: MockSettingsProvider(),
  };
}
