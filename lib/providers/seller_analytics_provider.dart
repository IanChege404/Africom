import 'package:flutter/foundation.dart';

class SellerAnalyticsProvider extends ChangeNotifier {
  double _totalRevenue = 0;
  double _totalSales = 0;
  int _totalOrders = 0;
  int _totalProducts = 0;
  double _averageOrderValue = 0;
  double _conversionRate = 0;
  List<int> _dailyOrders = [];
  List<double> _dailyRevenue = [];
  List<int> _topProducts = [];
  bool _isLoading = false;
  String? _error;

  double get totalRevenue => _totalRevenue;
  double get totalSales => _totalSales;
  int get totalOrders => _totalOrders;
  int get totalProducts => _totalProducts;
  double get averageOrderValue => _averageOrderValue;
  double get conversionRate => _conversionRate;
  List<int> get dailyOrders => _dailyOrders;
  List<double> get dailyRevenue => _dailyRevenue;
  List<int> get topProducts => _topProducts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> getAnalytics(String sellerId, {String period = 'month'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 800));

      _totalRevenue = 125000.0;
      _totalSales = 145000.0;
      _totalOrders = 234;
      _totalProducts = 156;
      _averageOrderValue = _totalRevenue / _totalOrders;
      _conversionRate = 3.2;

      _dailyOrders = [12, 15, 18, 22, 19, 25, 28, 32, 26, 30];
      _dailyRevenue = [
        3500.0,
        4200.0,
        4800.0,
        6100.0,
        5300.0,
        7200.0,
        8100.0,
        9500.0,
        7800.0,
        9000.0
      ];
      _topProducts = [1, 2, 3, 4, 5];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  double getGrowthRate(String metric) {
    return metric == 'revenue' ? 12.5 : 8.3;
  }

  int getProductsInStock() {
    return 142;
  }

  int getLowStockProducts() {
    return 14;
  }

  double getCustomerSatisfaction() {
    return 4.7;
  }

  int getPendingOrders() {
    return 23;
  }

  int getShippedOrders() {
    return 201;
  }

  int getCancelledOrders() {
    return 10;
  }

  Map<String, dynamic> getSalesMetrics() {
    return {
      'totalRevenue': _totalRevenue,
      'totalOrders': _totalOrders,
      'averageOrderValue': _averageOrderValue,
      'conversionRate': _conversionRate,
      'growth': 12.5,
    };
  }

  Map<String, dynamic> getInventoryMetrics() {
    return {
      'totalProducts': _totalProducts,
      'inStock': getProductsInStock(),
      'lowStock': getLowStockProducts(),
      'outOfStock': _totalProducts - getProductsInStock(),
    };
  }

  Map<String, dynamic> getOrderMetrics() {
    return {
      'pendingOrders': getPendingOrders(),
      'shippedOrders': getShippedOrders(),
      'deliveredOrders': _totalOrders - getPendingOrders() - getShippedOrders(),
      'cancelledOrders': getCancelledOrders(),
    };
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
