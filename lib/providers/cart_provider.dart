import 'package:flutter/material.dart';
import 'package:afri_commerce/models/delivery_method_model.dart';
import 'package:afri_commerce/models/cart_item_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  String? _couponCode;
  double _discountAmount = 0.0;
  double _shippingCost = 0.0;
  double _taxAmount = 0.0;
  DeliveryMethodModel? _selectedDeliveryMethod;

  List<CartItem> get items => _items;
  int get itemCount => _items.length;
  String? get couponCode => _couponCode;
  double get discountAmount => _discountAmount;
  double get shippingCost => _shippingCost;
  double get taxAmount => _taxAmount;
  DeliveryMethodModel? get selectedDeliveryMethod => _selectedDeliveryMethod;

  double get subtotal => _items.fold(0, (sum, item) => sum + item.subtotal);
  double get total => subtotal - _discountAmount + _shippingCost + _taxAmount;

  void addItem(CartItem item) {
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
    notifyListeners();
  }

  void removeItem(String itemId) {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void updateQuantity(String itemId, int quantity) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void applyCoupon(String code) {
    // Mock coupon logic
    if (code == 'SAVE10') {
      _couponCode = code;
      _discountAmount = subtotal * 0.1; // 10% discount
    } else if (code == 'SAVE20') {
      _couponCode = code;
      _discountAmount = subtotal * 0.2; // 20% discount
    } else {
      _couponCode = null;
      _discountAmount = 0.0;
    }
    notifyListeners();
  }

  void removeCoupon() {
    _couponCode = null;
    _discountAmount = 0.0;
    notifyListeners();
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
    _shippingCost = method
        .costKES; // Default to KES, can be updated based on user's country
    notifyListeners();
  }

  void updateDeliveryMethodCost(double cost) {
    _shippingCost = cost;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _couponCode = null;
    _discountAmount = 0.0;
    _shippingCost = 0.0;
    _taxAmount = 0.0;
    _selectedDeliveryMethod = null;
    notifyListeners();
  }
}
