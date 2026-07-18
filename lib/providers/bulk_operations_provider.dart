import 'package:flutter/foundation.dart';

class BulkOperation {
  final String id;
  final String operationType; // price_update, inventory_update, status_change
  final List<String> productIds;
  final Map<String, dynamic> updateData;
  final DateTime createdAt;
  final String status; // pending, processing, completed, failed
  final int processedCount;
  final int totalCount;
  final String? errorMessage;

  BulkOperation({
    required this.id,
    required this.operationType,
    required this.productIds,
    required this.updateData,
    required this.createdAt,
    this.status = 'pending',
    this.processedCount = 0,
    this.totalCount = 0,
    this.errorMessage,
  });

  BulkOperation copyWith({
    String? id,
    String? operationType,
    List<String>? productIds,
    Map<String, dynamic>? updateData,
    DateTime? createdAt,
    String? status,
    int? processedCount,
    int? totalCount,
    String? errorMessage,
  }) {
    return BulkOperation(
      id: id ?? this.id,
      operationType: operationType ?? this.operationType,
      productIds: productIds ?? this.productIds,
      updateData: updateData ?? this.updateData,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      processedCount: processedCount ?? this.processedCount,
      totalCount: totalCount ?? this.totalCount,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  double get progress =>
      totalCount > 0 ? (processedCount / totalCount) * 100 : 0;
  bool get isCompleted => status == 'completed';
  bool get isProcessing => status == 'processing';
  bool get isFailed => status == 'failed';
}

class BulkOperationsProvider extends ChangeNotifier {
  List<BulkOperation> _operations = [];
  bool _isLoading = false;
  String? _error;

  List<BulkOperation> get operations => _operations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> bulkUpdatePrice(String sellerId, List<String> productIds,
      {required double newPrice,
      double? discountPercent,
      bool percentageIncrease = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final operation = BulkOperation(
        id: 'bulk_${DateTime.now().millisecondsSinceEpoch}',
        operationType: 'price_update',
        productIds: productIds,
        updateData: {
          'newPrice': newPrice,
          'discountPercent': discountPercent,
          'percentageIncrease': percentageIncrease,
        },
        createdAt: DateTime.now(),
        status: 'pending',
        totalCount: productIds.length,
      );

      _operations.add(operation);

      await Future.delayed(const Duration(milliseconds: 300));

      final index = _operations.indexWhere((o) => o.id == operation.id);
      if (index >= 0) {
        _operations[index] = _operations[index].copyWith(
          status: 'processing',
        );

        for (int i = 0; i < productIds.length; i++) {
          await Future.delayed(const Duration(milliseconds: 50));
          _operations[index] = _operations[index].copyWith(
            processedCount: i + 1,
          );
          notifyListeners();
        }

        _operations[index] = _operations[index].copyWith(
          status: 'completed',
        );
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> bulkUpdateInventory(String sellerId, List<String> productIds,
      {required int newStock, bool increaseBy = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final operation = BulkOperation(
        id: 'bulk_${DateTime.now().millisecondsSinceEpoch}',
        operationType: 'inventory_update',
        productIds: productIds,
        updateData: {
          'newStock': newStock,
          'increaseBy': increaseBy,
        },
        createdAt: DateTime.now(),
        status: 'pending',
        totalCount: productIds.length,
      );

      _operations.add(operation);

      await Future.delayed(const Duration(milliseconds: 300));

      final index = _operations.indexWhere((o) => o.id == operation.id);
      if (index >= 0) {
        _operations[index] = _operations[index].copyWith(
          status: 'processing',
        );

        for (int i = 0; i < productIds.length; i++) {
          await Future.delayed(const Duration(milliseconds: 50));
          _operations[index] = _operations[index].copyWith(
            processedCount: i + 1,
          );
          notifyListeners();
        }

        _operations[index] = _operations[index].copyWith(
          status: 'completed',
        );
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> bulkUpdateProductStatus(
      String sellerId, List<String> productIds, String newStatus) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final operation = BulkOperation(
        id: 'bulk_${DateTime.now().millisecondsSinceEpoch}',
        operationType: 'status_change',
        productIds: productIds,
        updateData: {
          'newStatus': newStatus,
        },
        createdAt: DateTime.now(),
        status: 'pending',
        totalCount: productIds.length,
      );

      _operations.add(operation);

      await Future.delayed(const Duration(milliseconds: 300));

      final index = _operations.indexWhere((o) => o.id == operation.id);
      if (index >= 0) {
        _operations[index] = _operations[index].copyWith(
          status: 'processing',
        );

        for (int i = 0; i < productIds.length; i++) {
          await Future.delayed(const Duration(milliseconds: 50));
          _operations[index] = _operations[index].copyWith(
            processedCount: i + 1,
          );
          notifyListeners();
        }

        _operations[index] = _operations[index].copyWith(
          status: 'completed',
        );
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> bulkDeleteProducts(
      String sellerId, List<String> productIds) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final operation = BulkOperation(
        id: 'bulk_${DateTime.now().millisecondsSinceEpoch}',
        operationType: 'delete_products',
        productIds: productIds,
        updateData: {},
        createdAt: DateTime.now(),
        status: 'pending',
        totalCount: productIds.length,
      );

      _operations.add(operation);

      await Future.delayed(const Duration(milliseconds: 300));

      final index = _operations.indexWhere((o) => o.id == operation.id);
      if (index >= 0) {
        _operations[index] = _operations[index].copyWith(
          status: 'processing',
        );

        for (int i = 0; i < productIds.length; i++) {
          await Future.delayed(const Duration(milliseconds: 50));
          _operations[index] = _operations[index].copyWith(
            processedCount: i + 1,
          );
          notifyListeners();
        }

        _operations[index] = _operations[index].copyWith(
          status: 'completed',
        );
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  BulkOperation? getOperationById(String operationId) {
    try {
      return _operations.firstWhere((o) => o.id == operationId);
    } catch (e) {
      return null;
    }
  }

  List<BulkOperation> getOperationsByStatus(String status) {
    return _operations.where((o) => o.status == status).toList();
  }

  void clearCompleted() {
    _operations.removeWhere((o) => o.isCompleted);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
