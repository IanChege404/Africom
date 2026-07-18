import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:afri_commerce/models/order_model.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/models/address_model.dart';
import 'package:afri_commerce/services/api_service.dart';

class OrdersProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  String _selectedStatus = 'All';
  bool _isLoading = false;
  String? _error;

  static const String _storageKey = 'user_orders';

  List<OrderModel> get orders {
    if (_selectedStatus == 'All') {
      return _orders;
    }
    return _orders.where((order) => order.status == _selectedStatus).toList();
  }

  List<OrderModel> get recentOrders =>
      _orders.length > 5 ? _orders.take(5).toList() : _orders;

  String get selectedStatus => _selectedStatus;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalOrders => _orders.length;

  int get pendingOrdersCount =>
      _orders.where((order) => order.status == 'Processing').length;

  OrdersProvider() {
    _initializeMockData();
    _loadPersistedOrders();
  }

  /// Load any locally-persisted orders (created via [createOrder]) and merge
  /// them in front of the seeded mock data, newest first.
  Future<void> _loadPersistedOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final ordersJson = prefs.getString(_storageKey);
      if (ordersJson != null) {
        final List<dynamic> decoded = jsonDecode(ordersJson);
        final persisted = decoded
            .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
            .toList();
        _orders.insertAll(0, persisted);
        _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (e) {
      debugPrint('Error loading persisted orders: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _savePersistedOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ordersJson = jsonEncode(
        _orders.map((order) => order.toJson()).toList(),
      );
      await prefs.setString(_storageKey, ordersJson);
    } catch (e) {
      debugPrint('Error saving persisted orders: $e');
      _error = e.toString();
    }
  }

  /// Create a new order (e.g. after checkout) and persist it locally.
  Future<String> createOrder(OrderModel order) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders.insert(0, order);
      await _savePersistedOrders();
      return order.orderId;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _initializeMockData() {
    _orders = [
      OrderModel(
        orderId: 'ORD-2024-001',
        cartItems: [
          CartItem(
            id: '1',
            productId: 'prod_1',
            name: 'Premium sneaker',
            image:
                'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&h=400&fit=crop',
            quantity: 1,
            price: 8999.0,
          ),
          CartItem(
            id: '2',
            productId: 'prod_2',
            name: 'Fitted t-shirt',
            image:
                'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400&h=400&fit=crop',
            quantity: 2,
            price: 1500.0,
          ),
        ],
        subtotal: 11999.0,
        deliveryFee: 500.0,
        discount: 0.0,
        tax: 1440.0,
        total: 13939.0,
        paymentMethod: 'M-Pesa',
        deliveryAddress: AddressModel(
          id: 'addr_1',
          fullName: 'John Doe',
          phone: '+254 712 345 678',
          country: 'Kenya',
          region: 'Nairobi',
          town: 'Nairobi',
          street: 'Ngong Road, Apt 5B',
          landmark: 'P.O. Box 1234',
          createdAt: DateTime.now(),
        ),
        status: 'Processing',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        estimatedDelivery: DateTime.now().add(const Duration(days: 3)),
        paymentPhone: '+254 712 345 678',
      ),
      OrderModel(
        orderId: 'ORD-2024-002',
        cartItems: [
          CartItem(
            id: '3',
            productId: 'prod_3',
            name: 'Laptop bag',
            image:
                'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400&h=400&fit=crop',
            quantity: 1,
            price: 4500.0,
          ),
        ],
        subtotal: 4500.0,
        deliveryFee: 300.0,
        discount: 0.0,
        tax: 540.0,
        total: 5340.0,
        paymentMethod: 'Card',
        deliveryAddress: AddressModel(
          id: 'addr_2',
          fullName: 'Jane Smith',
          phone: '+254 789 012 345',
          country: 'Kenya',
          region: 'Nairobi',
          town: 'Westlands',
          street: 'Office Complex, Floor 3',
          createdAt: DateTime.now(),
        ),
        status: 'Shipped',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        estimatedDelivery: DateTime.now().add(const Duration(days: 1)),
        paymentPhone: '+254 789 012 345',
      ),
      OrderModel(
        orderId: 'ORD-2024-003',
        cartItems: [
          CartItem(
            id: '4',
            productId: 'prod_4',
            name: 'Running shoes',
            image:
                'https://images.unsplash.com/photo-1542760899-b8841f0ce750?w=400&h=400&fit=crop',
            quantity: 1,
            price: 6500.0,
          ),
        ],
        subtotal: 6500.0,
        deliveryFee: 400.0,
        discount: 500.0,
        tax: 720.0,
        total: 7120.0,
        paymentMethod: 'Wallet',
        deliveryAddress: AddressModel(
          id: 'addr_3',
          fullName: 'Peter Mwangi',
          phone: '+254 722 111 222',
          country: 'Kenya',
          region: 'Nairobi',
          town: 'Kilimani',
          street: 'Residential Area',
          createdAt: DateTime.now(),
        ),
        status: 'Delivered',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        estimatedDelivery: DateTime.now().subtract(const Duration(days: 5)),
      ),
      OrderModel(
        orderId: 'ORD-2024-004',
        cartItems: [
          CartItem(
            id: '5',
            productId: 'prod_5',
            name: 'Winter jacket',
            image:
                'https://images.unsplash.com/photo-1551028719-00167b16ebc5?w=400&h=400&fit=crop',
            quantity: 1,
            price: 12000.0,
          ),
        ],
        subtotal: 12000.0,
        deliveryFee: 600.0,
        discount: 1000.0,
        tax: 1320.0,
        total: 12920.0,
        paymentMethod: 'Cash on Delivery',
        deliveryAddress: AddressModel(
          id: 'addr_4',
          fullName: 'Sarah Kipchoge',
          phone: '+254 733 333 444',
          country: 'Kenya',
          region: 'Nairobi',
          town: 'Parklands',
          street: 'Near Town Center',
          createdAt: DateTime.now(),
        ),
        status: 'Cancelled',
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        estimatedDelivery: DateTime.now().subtract(const Duration(days: 10)),
      ),
      OrderModel(
        orderId: 'ORD-2024-005',
        cartItems: [
          CartItem(
            id: '6',
            productId: 'prod_6',
            name: 'Casual shirt',
            image:
                'https://images.unsplash.com/photo-1596862726919-297daeed4b13?w=400&h=400&fit=crop',
            quantity: 3,
            price: 2500.0,
          ),
        ],
        subtotal: 7500.0,
        deliveryFee: 250.0,
        discount: 500.0,
        tax: 840.0,
        total: 8090.0,
        paymentMethod: 'M-Pesa',
        deliveryAddress: AddressModel(
          id: 'addr_5',
          fullName: 'James Kariuki',
          phone: '+254 744 555 666',
          country: 'Kenya',
          region: 'Nairobi',
          town: 'CBD',
          street: 'Business District',
          createdAt: DateTime.now(),
        ),
        status: 'Delivered',
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        estimatedDelivery: DateTime.now().subtract(const Duration(days: 15)),
        paymentPhone: '+254 744 555 666',
      ),
    ];
  }

  /// Filter orders by status
  void filterByStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  /// Fetch all orders.
  Future<void> fetchOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _orders.indexWhere((o) => o.orderId == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(status: newStatus);
        await _savePersistedOrders();
      }
    } catch (e) {
      debugPrint('Error updating order status: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cancel an order. Only orders still in 'Processing' can be cancelled.
  Future<void> cancelOrder(String orderId) async {
    _error = null;
    try {
      final order = getOrderById(orderId);
      if (order != null && order.status == 'Processing') {
        await updateOrderStatus(orderId, 'Cancelled');
      }
    } catch (e) {
      debugPrint('Error cancelling order: $e');
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Reorder - create a new order from existing order items
  Future<String?> reorder(String orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final order = _orders.firstWhere((o) => o.orderId == orderId);
      final newOrderId = 'ORD-2024-${DateTime.now().millisecondsSinceEpoch}';
      final newOrder = OrderModel(
        orderId: newOrderId,
        cartItems: order.cartItems,
        subtotal: order.subtotal,
        deliveryFee: order.deliveryFee,
        discount: order.discount,
        tax: order.tax,
        total: order.total,
        paymentMethod: order.paymentMethod,
        deliveryAddress: order.deliveryAddress,
        status: 'Processing',
        createdAt: DateTime.now(),
        estimatedDelivery: DateTime.now().add(const Duration(days: 3)),
        paymentPhone: order.paymentPhone,
        cardLast4: order.cardLast4,
      );
      _orders.insert(0, newOrder);
      return newOrderId;
    } catch (e) {
      debugPrint('Error reordering: $e');
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Return an order (create return request)
  Future<void> returnOrder(String orderId, String reason) async {
    _error = null;
    try {
      debugPrint('Return request for $orderId: $reason');
    } catch (e) {
      debugPrint('Error returning order: $e');
      _error = e.toString();
    } finally {
      notifyListeners();
    }
  }

  /// Get a specific order by ID
  OrderModel? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((o) => o.orderId == orderId);
    } catch (e) {
      return null;
    }
  }

  /// Get the first item's image for thumbnail
  String? getOrderThumbnail(OrderModel order) {
    if (order.cartItems.isNotEmpty) {
      return order.cartItems[0].image;
    }
    return null;
  }

  /// Get color for status badge
  Map<String, dynamic> getStatusBadgeStyle(String status) {
    switch (status) {
      case 'Processing':
        return {
          'color': const Color.fromARGB(255, 255, 193, 7),
          'bgColor': const Color.fromARGB(25, 255, 193, 7),
        };
      case 'Shipped':
        return {
          'color': const Color.fromARGB(255, 33, 150, 243),
          'bgColor': const Color.fromARGB(25, 33, 150, 243),
        };
      case 'Delivered':
        return {
          'color': const Color.fromARGB(255, 76, 175, 80),
          'bgColor': const Color.fromARGB(25, 76, 175, 80),
        };
      case 'Cancelled':
        return {
          'color': const Color.fromARGB(255, 244, 67, 54),
          'bgColor': const Color.fromARGB(25, 244, 67, 54),
        };
      default:
        return {
          'color': const Color.fromARGB(255, 158, 158, 158),
          'bgColor': const Color.fromARGB(25, 158, 158, 158),
        };
    }
  }

  Future<void> fetchOrdersFromAPI() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get('/orders/user', requireAuth: true);
      if (response is List) {
        final orders = response as List<dynamic>;
        _orders = orders.map((order) {
          final orderMap = order as Map<String, dynamic>;
          final createdAt = orderMap['createdAt'] != null
              ? DateTime.parse(orderMap['createdAt'] as String)
              : DateTime.now();
          return OrderModel(
            orderId: orderMap['id'] as String? ?? '',
            cartItems: ((orderMap['items'] ?? []) as List<dynamic>)
                .map<CartItem>((item) {
              final itemMap = item as Map<String, dynamic>;
              return CartItem(
                id: itemMap['id'] as String? ?? '',
                productId: itemMap['productId'] as String? ?? '',
                name: itemMap['product']?['title'] as String? ?? 'Product',
                image: itemMap['product']?['image'] as String? ?? '',
                quantity: itemMap['quantity'] as int? ?? 1,
                price: ((itemMap['price'] ?? 0) as num).toDouble(),
              );
            }).toList(),
            subtotal: (((orderMap['subtotal'] ?? orderMap['totalAmount']) ?? 0)
                    as num)
                .toDouble(),
            deliveryFee: (((orderMap['deliveryFee']) ?? 0) as num).toDouble(),
            discount: (((orderMap['discount']) ?? 0) as num).toDouble(),
            tax: (((orderMap['tax']) ?? 0) as num).toDouble(),
            total:
                (((orderMap['total'] ?? orderMap['totalAmount']) ?? 0) as num)
                    .toDouble(),
            status: orderMap['status'] as String? ?? 'pending',
            deliveryAddress: AddressModel(
              id: orderMap['addressId'] as String? ?? '',
              fullName: orderMap['customerName'] as String? ?? '',
              phone: orderMap['phone'] as String? ?? '',
              country: 'Kenya',
              region: orderMap['state'] as String? ?? '',
              town: orderMap['city'] as String? ?? '',
              street: orderMap['address'] as String? ?? '',
              isDefault: false,
              createdAt: createdAt,
            ),
            paymentMethod: orderMap['paymentMethod'] as String? ?? 'cod',
            createdAt: createdAt,
            estimatedDelivery: orderMap['estimatedDelivery'] != null
                ? DateTime.parse(orderMap['estimatedDelivery'] as String)
                : createdAt.add(const Duration(days: 3)),
            paymentPhone: orderMap['paymentPhone'] as String?,
            cardLast4: orderMap['cardLast4'] as String?,
          );
        }).toList();
      }
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
