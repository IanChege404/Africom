// Unit tests for CartItemModel
// Tests cart item data models and calculations

import 'package:flutter_test/flutter_test.dart';
import 'package:afri_commerce/models/cart_item_model.dart';

void main() {
  group('CartItemModel Tests', () {
    final testItem = CartItem(
      id: 'item_1',
      productId: 'prod_1',
      name: 'Test Product',
      price: 100.0,
      image: 'test.jpg',
      quantity: 2,
      size: 'M',
      color: 'Red',
    );

    test('CartItem creates instance with correct values', () {
      expect(testItem.id, equals('item_1'));
      expect(testItem.name, equals('Test Product'));
      expect(testItem.price, equals(100.0));
      expect(testItem.quantity, equals(2));
      expect(testItem.size, equals('M'));
      expect(testItem.color, equals('Red'));
    });

    test('totalPrice calculates correctly (price * quantity)', () {
      expect(testItem.totalPrice, equals(200.0)); // 100 * 2
    });

    test('subtotal equals totalPrice', () {
      expect(testItem.subtotal, equals(testItem.totalPrice));
    });

    test('copyWith creates new instance with updated values', () {
      final updatedItem = testItem.copyWith(
        quantity: 5,
        color: 'Blue',
      );

      expect(updatedItem.id, equals(testItem.id));
      expect(updatedItem.quantity, equals(5));
      expect(updatedItem.color, equals('Blue'));
      expect(updatedItem.price, equals(testItem.price));
    });

    test('copyWith maintains original values when not updated', () {
      final updatedItem = testItem.copyWith(quantity: 3);
      expect(updatedItem.size, equals(testItem.size));
      expect(updatedItem.name, equals(testItem.name));
    });

    test('Item without size and color has null values', () {
      final itemWithoutOptionals = CartItem(
        id: 'item_2',
        productId: 'prod_2',
        name: 'Simple Product',
        price: 50.0,
        image: 'simple.jpg',
        quantity: 1,
      );

      expect(itemWithoutOptionals.size, isNull);
      expect(itemWithoutOptionals.color, isNull);
    });

    test('totalPrice with quantity 1 equals price', () {
      final singleItem = CartItem(
        id: 'item_3',
        productId: 'prod_3',
        name: 'Single Item',
        price: 75.0,
        image: 'single.jpg',
        quantity: 1,
      );

      expect(singleItem.totalPrice, equals(75.0));
    });

    test('totalPrice calculation with decimal prices', () {
      final decimalItem = CartItem(
        id: 'item_4',
        productId: 'prod_4',
        name: 'Decimal Product',
        price: 19.99,
        image: 'decimal.jpg',
        quantity: 3,
      );

      expect(decimalItem.totalPrice, closeTo(59.97, 0.01)); // 19.99 * 3
    });

    test('Large quantity calculation', () {
      final bulkItem = CartItem(
        id: 'item_5',
        productId: 'prod_5',
        name: 'Bulk Item',
        price: 10.0,
        image: 'bulk.jpg',
        quantity: 100,
      );

      expect(bulkItem.totalPrice, equals(1000.0)); // 10 * 100
    });
  });
}
