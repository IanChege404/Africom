import 'package:flutter/foundation.dart';
import 'package:afri_commerce/models/commission_model.dart';

class CommissionProvider extends ChangeNotifier {
  List<CommissionModel> _commissions = [];
  CommissionStatementModel? _currentStatement;
  double _pendingBalance = 0;
  double _paidBalance = 0;
  bool _isLoading = false;
  String? _error;
  double commissionRate = 10.0; // Default 10% commission

  List<CommissionModel> get commissions => _commissions;
  CommissionStatementModel? get currentStatement => _currentStatement;
  double get pendingBalance => _pendingBalance;
  double get paidBalance => _paidBalance;
  double get totalEarnings => _pendingBalance + _paidBalance;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> getCommissions(String sellerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _commissions = [
        CommissionModel(
          id: 'comm_001',
          sellerId: sellerId,
          orderId: 'ord_001',
          orderAmount: 1500.0,
          commissionRate: 10.0,
          commissionAmount: 150.0,
          discountAmount: 100.0,
          netAmount: 1350.0,
          status: CommissionStatus.paid,
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
          paidAt: DateTime.now().subtract(const Duration(days: 25)),
          payoutId: 'payout_001',
          paymentMethod: 'mpesa',
        ),
        CommissionModel(
          id: 'comm_002',
          sellerId: sellerId,
          orderId: 'ord_002',
          orderAmount: 2500.0,
          commissionRate: 10.0,
          commissionAmount: 250.0,
          discountAmount: 150.0,
          netAmount: 2350.0,
          status: CommissionStatus.pending,
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          paymentMethod: 'bank_transfer',
        ),
        CommissionModel(
          id: 'comm_003',
          sellerId: sellerId,
          orderId: 'ord_003',
          orderAmount: 3200.0,
          commissionRate: 10.0,
          commissionAmount: 320.0,
          discountAmount: 200.0,
          netAmount: 3000.0,
          status: CommissionStatus.processed,
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
          paymentMethod: 'mpesa',
        ),
      ];

      _calculateBalances();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getStatement(String sellerId,
      {DateTime? startDate, DateTime? endDate}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 600));

      final start =
          startDate ?? DateTime.now().subtract(const Duration(days: 30));
      final end = endDate ?? DateTime.now();

      _currentStatement = CommissionStatementModel(
        id: 'stmt_001',
        sellerId: sellerId,
        periodStart: start,
        periodEnd: end,
        totalSales: 45000.0,
        totalCommission: 4500.0,
        totalDiscount: 2000.0,
        netEarnings: 42500.0,
        totalOrders: 28,
        commissions: _commissions,
        generatedAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void _calculateBalances() {
    _pendingBalance = 0;
    _paidBalance = 0;

    for (final commission in _commissions) {
      if (commission.isPaid) {
        _paidBalance += commission.netAmount;
      } else if (commission.isPending || commission.isProcessed) {
        _pendingBalance += commission.netAmount;
      }
    }
  }

  double calculateCommissionAmount(double orderAmount) {
    return (orderAmount * commissionRate) / 100;
  }

  Future<void> requestPayout(
      String sellerId, double amount, String paymentMethod) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 600));

      if (amount > _pendingBalance) {
        throw Exception('Insufficient balance for payout');
      }

      _pendingBalance -= amount;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  List<CommissionModel> getCommissionsByStatus(CommissionStatus status) {
    return _commissions.where((c) => c.status == status).toList();
  }

  int getPendingCommissionCount() {
    return _commissions.where((c) => c.isPending).length;
  }

  double getAverageCommissionPerOrder() {
    if (_commissions.isEmpty) return 0;
    final total =
        _commissions.fold<double>(0, (sum, c) => sum + c.commissionAmount);
    return total / _commissions.length;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
