import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:afri_commerce/models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];

  static const String _storageKey = 'user_orders';

  // Getters
  List<OrderModel> get orders => _orders;
  List<OrderModel> get recentOrders =>
      _orders.length > 5 ? _orders.take(5).toList() : _orders;

  OrderProvider() {
    _loadOrders();
  }

  // Load orders from SharedPreferences
  Future<void> _loadOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ordersJson = prefs.getString(_storageKey);

      if (ordersJson != null) {
        final List<dynamic> decoded = jsonDecode(ordersJson);
        _orders.clear();
        _orders.addAll(decoded
            .map((item) => OrderModel.fromJson(item as Map<String, dynamic>)));
        // Sort by date, newest first
        _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
      notifyListeners();
    } catch (e) {
      // Error loading orders silently
    }
  }

  // Save orders to SharedPreferences
  Future<void> _saveOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ordersJson = jsonEncode(
        _orders.map((order) => order.toJson()).toList(),
      );
      await prefs.setString(_storageKey, ordersJson);
    } catch (e) {
      // Error saving orders silently
    }
  }

  // Create new order
  Future<String> createOrder(OrderModel order) async {
    _orders.insert(0, order); // Add to front (newest first)
    await _saveOrders();
    notifyListeners();
    return order.orderId;
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final index = _orders.indexWhere((order) => order.orderId == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(status: newStatus);
      await _saveOrders();
      notifyListeners();
    }
  }

  // Get order by ID
  OrderModel? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.orderId == orderId);
    } catch (e) {
      return null;
    }
  }

  // Get orders by status
  List<OrderModel> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  // Cancel order
  Future<void> cancelOrder(String orderId) async {
    final index = _orders.indexWhere((order) => order.orderId == orderId);
    if (index != -1 && _orders[index].status == 'processing') {
      _orders[index] = _orders[index].copyWith(status: 'cancelled');
      await _saveOrders();
      notifyListeners();
    }
  }

  // Clear all orders
  Future<void> clearAll() async {
    _orders.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    notifyListeners();
  }

  // Get total number of orders
  int get totalOrders => _orders.length;

  // Get pending orders count
  int get pendingOrdersCount =>
      _orders.where((order) => order.status == 'processing').length;
}
