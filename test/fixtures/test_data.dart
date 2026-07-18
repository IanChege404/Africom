// Test data fixtures for unit and widget tests
// Provides reusable mock data for products, cart items, orders, addresses, etc.

import 'package:afri_commerce/models/address_model.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/models/order_model.dart';
import 'package:afri_commerce/models/product_model.dart';

// Product test data
final testProduct = ProductModel(
  id: 'test_product_1',
  image: 'assets/images/test_product.jpg',
  title: 'Test Product',
  brandName: 'Test Brand',
  price: 100.0,
  priceAfetDiscount: 80.0,
  dicountpercent: 20,
);

final testProductWithoutDiscount = ProductModel(
  id: 'test_product_2',
  image: 'assets/images/test_product2.jpg',
  title: 'Test Product 2',
  brandName: 'Test Brand 2',
  price: 150.0,
);

final testProductList = [
  testProduct,
  testProductWithoutDiscount,
  ProductModel(
    id: 'test_product_3',
    image: 'assets/images/test_product3.jpg',
    title: 'Test Product 3',
    brandName: 'Test Brand 3',
    price: 200.0,
    priceAfetDiscount: 150.0,
    dicountpercent: 25,
  ),
];

// Cart item test data
final testCartItem = CartItem(
  id: '1',
  productId: 'prod_1',
  name: 'Test Product',
  price: 100.0,
  image: 'assets/images/test.jpg',
  quantity: 1,
  size: 'M',
  color: 'Red',
);

final testCartItem2 = CartItem(
  id: '2',
  productId: 'prod_2',
  name: 'Another Product',
  price: 50.0,
  image: 'assets/images/test2.jpg',
  quantity: 2,
  size: 'L',
  color: 'Blue',
);

final testCartItemList = [testCartItem, testCartItem2];

// Address test data model
final testAddressModel = AddressModel(
  id: '1',
  fullName: 'John Doe',
  phone: '+254712345678',
  street: '123 Main Street',
  town: 'Nairobi',
  region: 'Nairobi',
  country: 'Kenya',
  createdAt: DateTime.now(),
);

// Order test data
final testOrder = OrderModel(
  orderId: 'order_1',
  cartItems: testCartItemList,
  subtotal: 150.0,
  deliveryFee: 50.0,
  discount: 0.0,
  tax: 0.0,
  total: 200.0,
  deliveryAddress: testAddressModel,
  paymentMethod: 'mpesa',
  createdAt: DateTime.now().subtract(const Duration(days: 5)),
  estimatedDelivery: DateTime.now().add(const Duration(days: 3)),
  status: 'completed',
);

final testOrderPending = OrderModel(
  orderId: 'order_2',
  cartItems: [testCartItem],
  subtotal: 100.0,
  deliveryFee: 0.0,
  discount: 0.0,
  tax: 0.0,
  total: 100.0,
  deliveryAddress: testAddressModel,
  paymentMethod: 'card',
  createdAt: DateTime.now().subtract(const Duration(days: 1)),
  estimatedDelivery: DateTime.now().add(const Duration(days: 5)),
  status: 'pending',
);

final testOrderInTransit = OrderModel(
  orderId: 'order_3',
  cartItems: testCartItemList,
  subtotal: 250.0,
  deliveryFee: 50.0,
  discount: 0.0,
  tax: 0.0,
  total: 300.0,
  deliveryAddress: testAddressModel,
  paymentMethod: 'mpesa',
  createdAt: DateTime.now().subtract(const Duration(hours: 12)),
  estimatedDelivery: DateTime.now().add(const Duration(days: 2)),
  status: 'in_transit',
);

// User test data
const testUserPhone = '+254712345678';
const testUserName = 'John Doe';
const testUserEmail = 'john@example.com';

// Payment test data
const testMpesaNumber = '+254712345678';
const testCardNumber = '4111111111111111';
const testCardHolder = 'John Doe';
const testCardExpiry = '12/25';
const testCardCVV = '123';

// Address test data constants
const testAddressFullName = 'John Doe';
const testAddressPhone = '+254712345678';
const testAddressRegion = 'Nairobi';
const testAddressCountry = 'Kenya';
const testAddressStreet = '123 Main Street';
const testAddressZipCode = '00100';
const testAddressLandmark = 'Near the park';
