import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:afri_commerce/models/delivery_method_model.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/models/coupon_model.dart';
import 'package:afri_commerce/models/location_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  final List<CartItem> _savedForLater = [];
  String? _couponCode;
  double _discountAmount = 0.0;
  double _shippingCost = 0.0;
  double _taxAmount = 0.0;
  DeliveryMethodModel? _selectedDeliveryMethod;
  LocationModel? _selectedLocation;
  String? _couponError;
  bool _isLoading = false;
  String? _error;

  List<CartItem> get items => _items;
  List<CartItem> get savedForLater => _savedForLater;
  int get itemCount => _items.length;
  String? get couponCode => _couponCode;
  double get discountAmount => _discountAmount;
  double get shippingCost => _shippingCost;
  double get taxAmount => _taxAmount;
  DeliveryMethodModel? get selectedDeliveryMethod => _selectedDeliveryMethod;
  LocationModel? get selectedLocation => _selectedLocation;
  String? get couponError => _couponError;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get subtotal => _items.fold(0, (sum, item) => sum + item.subtotal);
  double get total => (subtotal - _discountAmount + _shippingCost + _taxAmount)
      .clamp(0, double.infinity);

  CartProvider() {
    _loadCartFromStorage();
  }

  Future<void> _loadCartFromStorage() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString('cart_items');
      final locationId = prefs.getString('selected_location');

      if (cartJson != null) {
        final List<dynamic> decoded = jsonDecode(cartJson);
        _items.clear();
        _items.addAll(
          decoded.map((item) => CartItem(
                id: item['id'],
                productId: item['productId'],
                name: item['name'],
                price: (item['price'] as num).toDouble(),
                image: item['image'],
                quantity: item['quantity'],
                size: item['size'],
                color: item['color'],
              )),
        );
      }

      if (locationId != null) {
        _selectedLocation = demoLocations.firstWhere(
          (loc) => loc.id == locationId,
          orElse: () => demoLocations.first,
        );
        _updateLocationPricing();
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveCartToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = jsonEncode(
        _items
            .map((item) => {
                  'id': item.id,
                  'productId': item.productId,
                  'name': item.name,
                  'price': item.price,
                  'image': item.image,
                  'quantity': item.quantity,
                  'size': item.size,
                  'color': item.color,
                })
            .toList(),
      );
      await prefs.setString('cart_items', cartJson);
      if (_selectedLocation != null) {
        await prefs.setString('selected_location', _selectedLocation!.id);
      }
    } catch (e) {
      debugPrint('Error saving cart: $e');
      _error = e.toString();
    }
  }

  void setLocation(LocationModel location) {
    _selectedLocation = location;
    _updateLocationPricing();
    notifyListeners();
  }

  void _updateLocationPricing() {
    if (_selectedLocation == null) return;
    _shippingCost = _selectedLocation!.shippingCost;
    _taxAmount = _selectedLocation!.calculateTax(subtotal);
  }

  void addItem(CartItem item) {
    _error = null;
    final existingIndex = _items.indexWhere(
      (i) =>
          i.productId == item.productId &&
          i.size == item.size &&
          i.color == item.color,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += item.quantity;
    } else {
      _items.add(item);
    }
    _updateTaxAmount();
    _saveCartToStorage();
    notifyListeners();
  }

  void removeItem(String itemId) {
    _error = null;
    _items.removeWhere((item) => item.id == itemId);
    _updateTaxAmount();
    _saveCartToStorage();
    notifyListeners();
  }

  void updateQuantity(String itemId, int quantity) {
    _error = null;
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      _updateTaxAmount();
      _saveCartToStorage();
      notifyListeners();
    }
  }

  void saveForLater(String itemId) {
    final item = _items.firstWhere((i) => i.id == itemId);
    _savedForLater.add(item);
    removeItem(itemId);
  }

  void moveFromSavedToCart(String itemId) {
    final item = _savedForLater.firstWhere((i) => i.id == itemId);
    addItem(item);
    _savedForLater.removeWhere((i) => i.id == itemId);
    notifyListeners();
  }

  void removeSavedItem(String itemId) {
    _savedForLater.removeWhere((i) => i.id == itemId);
    notifyListeners();
  }

  void applyCoupon(String code) {
    _couponError = null;

    // Find coupon in demo list
    CouponModel? coupon;
    try {
      coupon = demoCoupons.firstWhere(
        (c) => c.code.toUpperCase() == code.toUpperCase(),
      );
    } catch (e) {
      _couponCode = null;
      _discountAmount = 0.0;
      _couponError = 'Coupon code not found';
      notifyListeners();
      return;
    }

    // Validate coupon
    if (!coupon.isValid) {
      _couponCode = null;
      _discountAmount = 0.0;
      _couponError = 'This coupon has expired';
      notifyListeners();
      return;
    }

    if (!coupon.canApplyTo(subtotal)) {
      _couponCode = null;
      _discountAmount = 0.0;
      _couponError =
          'Minimum purchase of KES ${coupon.minPurchaseAmount?.toStringAsFixed(0)} required';
      notifyListeners();
      return;
    }

    // Apply coupon
    _couponCode = coupon.code;
    _discountAmount = coupon.calculateDiscount(subtotal);
    notifyListeners();
  }

  void removeCoupon() {
    _couponCode = null;
    _discountAmount = 0.0;
    _couponError = null;
    notifyListeners();
  }

  void _updateTaxAmount() {
    if (_selectedLocation != null) {
      _taxAmount = _selectedLocation!.calculateTax(subtotal);
    }
  }

  void setShippingCost(double cost) {
    _shippingCost = cost;
    notifyListeners();
  }

  void setTax(double tax) {
    _taxAmount = tax;
    notifyListeners();
  }

  void setDeliveryMethod(DeliveryMethodModel method) {
    _selectedDeliveryMethod = method;
    _shippingCost = method.costKES;
    notifyListeners();
  }

  void updateDeliveryMethodCost(double cost) {
    _shippingCost = cost;
    notifyListeners();
  }

  Future<void> clear() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _items.clear();
    _savedForLater.clear();
    _couponCode = null;
    _discountAmount = 0.0;
    _shippingCost = 0.0;
    _taxAmount = 0.0;
    _selectedDeliveryMethod = null;
    _couponError = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('cart_items');
    } catch (e) {
      debugPrint('Error clearing cart: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
