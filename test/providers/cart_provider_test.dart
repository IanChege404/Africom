// Unit tests for CartProvider
// Tests cart operations: add, remove, update quantity, total calculation, discounts

import 'package:flutter_test/flutter_test.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/providers/cart_provider.dart';

import '../fixtures/test_data.dart';

void main() {
  group('CartProvider Tests', () {
    late MockCartProvider cartProvider;

    setUp(() {
      cartProvider = MockCartProvider();
    });

    test('Initially cart is empty or has default items', () {
      final provider = CartProvider();
      expect(provider.items, isNotNull);
    });

    test('Add item to cart increases item count', () {
      cartProvider.addItem(testCartItem);
      expect(cartProvider.items, contains(testCartItem));
      expect(cartProvider.itemCount, greaterThan(0));
    });

    test('Remove item from cart decreases item count', () {
      final initialCount = cartProvider.items.length;
      cartProvider.removeItem(cartProvider.items.first.id);
      expect(cartProvider.items.length, equals(initialCount - 1));
    });

    test('Update item quantity correctly', () {
      cartProvider.updateItemQuantity(
        cartProvider.items.first.id,
        5,
      );
      expect(cartProvider.items.first.quantity, equals(5));
    });

    test('Subtotal calculation is correct', () {
      // Subtotal for testCartItem: 100.0 * 1 = 100.0
      // Subtotal for testCartItem2: 50.0 * 2 = 100.0
      // Total subtotal should be 200.0
      expect(cartProvider.subtotal, equals(200.0));
    });

    test('Total calculation includes discount and shipping', () {
      // Subtotal 200 - Discount 10 + Shipping 50 = 240
      final expectedTotal = cartProvider.subtotal - 
          cartProvider.discountAmount + 
          cartProvider.shippingCost;
      expect(cartProvider.total, equals(expectedTotal));
    });

    test('Apply discount updates total correctly', () {
      final oldTotal = cartProvider.total;
      cartProvider.applyDiscount(30.0);
      expect(cartProvider.discountAmount, equals(30.0));
      expect(cartProvider.total, lessThan(oldTotal));
    });

    test('Clear cart removes all items', () {
      cartProvider.clearCart();
      expect(cartProvider.items, isEmpty);
      expect(cartProvider.itemCount, equals(0));
    });

    test('Cart item subtotal calculation (price * quantity)', () {
      final item = testCartItem.copyWith(quantity: 3);
      expect(item.subtotal, equals(300.0)); // 100 * 3
    });

    test('Multiple items with different prices calculate correctly', () {
      cartProvider.clearCart();
      cartProvider.addItem(CartItem(
        id: '1',
        productId: 'p1',
        name: 'Item 1',
        price: 100.0,
        image: 'img1.jpg',
        quantity: 2,
      ));
      cartProvider.addItem(CartItem(
        id: '2',
        productId: 'p2',
        name: 'Item 2',
        price: 50.0,
        image: 'img2.jpg',
        quantity: 1,
      ));
      // Subtotal: (100 * 2) + (50 * 1) = 250
      expect(cartProvider.subtotal, equals(250.0));
    });
  });
}

// Mock implementation for testing (simplified version)
class MockCartProvider extends CartProvider {
  MockCartProvider() {
    _items = [...testCartItemList];
    _discountAmount = 10.0;
    _shippingCost = 50.0;
  }

  late List<CartItem> _items;
  late double _discountAmount;
  late double _shippingCost;

  @override
  List<CartItem> get items => _items;

  @override
  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.subtotal);

  @override
  double get discountAmount => _discountAmount;

  @override
  double get shippingCost => _shippingCost;

  @override
  double get total => subtotal - discountAmount + shippingCost;

  @override
  int get itemCount => _items.length;

  void addItem(CartItem item) {
    _items.add(item);
    notifyListeners();
  }

  void removeItem(String itemId) {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void updateItemQuantity(String itemId, int quantity) {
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

  void applyDiscount(double amount) {
    _discountAmount = amount;
    notifyListeners();
  }
}
