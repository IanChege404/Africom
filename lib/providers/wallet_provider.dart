import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Transaction {
  final String id;
  final DateTime date;
  final String type; // 'credit' or 'debit'
  final double amount;
  final String description;
  final String status; // 'completed', 'pending', 'failed'
  final String icon;
  final String? paymentMethod;

  Transaction({
    required this.id,
    required this.date,
    required this.type,
    required this.amount,
    required this.description,
    required this.status,
    this.icon = '💰',
    this.paymentMethod,
  });
}

class WalletProvider extends ChangeNotifier {
  double _balance = 15000.0;
  final List<Transaction> _transactions = [];
  String _selectedFilter = 'All';
  bool _isLoading = false;
  String? _error;

  double get balance => _balance;
  List<Transaction> get transactions => _filteredTransactions;
  String get selectedFilter => _selectedFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Transaction> get _filteredTransactions {
    if (_selectedFilter == 'All') {
      return _transactions;
    } else if (_selectedFilter == 'Credits') {
      return _transactions.where((t) => t.type == 'credit').toList();
    } else {
      return _transactions.where((t) => t.type == 'debit').toList();
    }
  }

  WalletProvider() {
    _initializeMockData();
    _loadFromPreferences();
  }

  void _initializeMockData() {
    _transactions.addAll([
      Transaction(
        id: 'TXN-001',
        date: DateTime.now().subtract(const Duration(days: 1)),
        type: 'credit',
        amount: 5000.0,
        description: 'Top-up via M-Pesa',
        status: 'completed',
        icon: '📱',
        paymentMethod: 'mpesa',
      ),
      Transaction(
        id: 'TXN-002',
        date: DateTime.now().subtract(const Duration(days: 2)),
        type: 'debit',
        amount: 11999.0,
        description: 'Order ORD-2024-001 - Premium sneaker',
        status: 'completed',
        icon: '🛍️',
      ),
      Transaction(
        id: 'TXN-003',
        date: DateTime.now().subtract(const Duration(days: 5)),
        type: 'credit',
        amount: 325.0,
        description: 'Cashback - Order ORD-2024-003',
        status: 'completed',
        icon: '💰',
      ),
      Transaction(
        id: 'TXN-004',
        date: DateTime.now().subtract(const Duration(days: 10)),
        type: 'credit',
        amount: 10000.0,
        description: 'Top-up via Card',
        status: 'completed',
        icon: '💳',
        paymentMethod: 'card',
      ),
      Transaction(
        id: 'TXN-005',
        date: DateTime.now().subtract(const Duration(days: 5)),
        type: 'debit',
        amount: 4500.0,
        description: 'Order ORD-2024-002 - Laptop bag',
        status: 'completed',
        icon: '🛍️',
      ),
      Transaction(
        id: 'TXN-006',
        date: DateTime.now().subtract(const Duration(days: 15)),
        type: 'credit',
        amount: 1500.0,
        description: 'Referral bonus',
        status: 'completed',
        icon: '🎁',
      ),
      Transaction(
        id: 'TXN-007',
        date: DateTime.now().subtract(const Duration(days: 20)),
        type: 'credit',
        amount: 3000.0,
        description: 'Top-up via Airtel Money',
        status: 'completed',
        icon: '📱',
        paymentMethod: 'airtel',
      ),
      Transaction(
        id: 'TXN-008',
        date: DateTime.now().subtract(const Duration(days: 20)),
        type: 'debit',
        amount: 7500.0,
        description: 'Order ORD-2024-005 - Casual shirt',
        status: 'completed',
        icon: '🛍️',
      ),
    ]);
  }

  Future<void> _loadFromPreferences() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _balance = prefs.getDouble('wallet_balance') ?? _balance;
    } catch (e) {
      debugPrint('Error loading wallet from preferences: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveToPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('wallet_balance', _balance);
    } catch (e) {
      debugPrint('Error saving wallet to preferences: $e');
      _error = e.toString();
    }
  }

  /// Filter transactions by type
  void filterTransactions(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  /// Add credit to wallet
  Future<void> addCredit(
    double amount,
    String description,
    String paymentMethod,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _balance += amount;
      final transaction = Transaction(
        id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
        date: DateTime.now(),
        type: 'credit',
        amount: amount,
        description: description,
        status: 'completed',
        icon: _getPaymentMethodIcon(paymentMethod),
        paymentMethod: paymentMethod,
      );
      _transactions.insert(0, transaction);
      await _saveToPreferences();
    } catch (e) {
      debugPrint('Error adding credit: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Debit from wallet
  Future<void> debit(double amount, String description) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_balance >= amount) {
        _balance -= amount;
        final transaction = Transaction(
          id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
          date: DateTime.now(),
          type: 'debit',
          amount: amount,
          description: description,
          status: 'completed',
          icon: '🛍️',
        );
        _transactions.insert(0, transaction);
        await _saveToPreferences();
      } else {
        debugPrint('Insufficient balance');
        _error = 'Insufficient balance';
      }
    } catch (e) {
      debugPrint('Error debiting wallet: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get transactions grouped by date
  Map<String, List<Transaction>> getGroupedTransactions() {
    final grouped = <String, List<Transaction>>{};
    final now = DateTime.now();

    for (final transaction in _filteredTransactions) {
      final date = transaction.date;
      String groupKey;

      if (_isSameDay(date, now)) {
        groupKey = 'Today';
      } else if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
        groupKey = 'Yesterday';
      } else if (date.isAfter(now.subtract(const Duration(days: 7)))) {
        groupKey = 'Last Week';
      } else {
        groupKey = 'Earlier';
      }

      if (!grouped.containsKey(groupKey)) {
        grouped[groupKey] = [];
      }
      grouped[groupKey]!.add(transaction);
    }

    return grouped;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  String _getPaymentMethodIcon(String method) {
    switch (method) {
      case 'mpesa':
        return '📱';
      case 'airtel':
        return '📱';
      case 'card':
        return '💳';
      default:
        return '💰';
    }
  }

  /// Get transaction count by filter
  int getTransactionCount(String filter) {
    if (filter == 'All') {
      return _transactions.length;
    } else if (filter == 'Credits') {
      return _transactions.where((t) => t.type == 'credit').length;
    } else {
      return _transactions.where((t) => t.type == 'debit').length;
    }
  }

  /// Format currency
  String formatCurrency(double amount) {
    return 'KES ${amount.toStringAsFixed(2)}';
  }

  /// Legacy method - kept for compatibility
  Future<void> addFunds(double amount) async {
    await addCredit(amount, 'Add funds', 'other');
  }

  /// Legacy method - kept for compatibility
  Future<void> withdraw(double amount) async {
    await debit(amount, 'Withdrawal');
  }

  /// Legacy method - kept for compatibility
  Future<void> deductFromPurchase(double amount) async {
    await debit(amount, 'Purchase');
  }

  /// Legacy method - kept for compatibility
  Future<void> refund(double amount) async {
    await addCredit(amount, 'Refund', 'other');
  }

  void clearTransactionHistory() {
    _error = null;
    _transactions.clear();
    notifyListeners();
  }
}
