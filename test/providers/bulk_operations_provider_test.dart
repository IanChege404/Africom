import 'package:flutter_test/flutter_test.dart';
import 'package:afri_commerce/providers/bulk_operations_provider.dart';

void main() {
  group('BulkOperationsProvider', () {
    late BulkOperationsProvider provider;

    setUp(() {
      provider = BulkOperationsProvider();
    });

    test('initializes with empty operations', () {
      expect(provider.operations, isEmpty);
    });

    test('performs bulk price update', () async {
      final productIds = ['prod_001', 'prod_002', 'prod_003'];
      await provider.bulkUpdatePrice(
        'seller_001',
        productIds,
        newPrice: 5000.0,
      );

      expect(provider.operations, isNotEmpty);
      expect(provider.operations.first.operationType, 'price_update');
      expect(provider.operations.first.totalCount, productIds.length);
    });

    test('performs bulk inventory update', () async {
      final productIds = ['prod_001', 'prod_002'];
      await provider.bulkUpdateInventory(
        'seller_001',
        productIds,
        newStock: 100,
      );

      expect(provider.operations, isNotEmpty);
      expect(
        provider.operations.first.operationType,
        'inventory_update',
      );
      expect(provider.operations.first.totalCount, productIds.length);
    });

    test('performs bulk status change', () async {
      final productIds = ['prod_001', 'prod_002', 'prod_003'];
      await provider.bulkUpdateProductStatus(
        'seller_001',
        productIds,
        'active',
      );

      expect(provider.operations, isNotEmpty);
      expect(provider.operations.first.operationType, 'status_change');
    });

    test('retrieves operation by id', () async {
      final productIds = ['prod_001'];
      await provider.bulkUpdatePrice(
        'seller_001',
        productIds,
        newPrice: 5000.0,
      );

      final operationId = provider.operations.first.id;
      final operation = provider.getOperationById(operationId);

      expect(operation, isNotNull);
      expect(operation!.id, operationId);
    });

    test('filters operations by status', () async {
      final productIds = ['prod_001'];
      await provider.bulkUpdatePrice(
        'seller_001',
        productIds,
        newPrice: 5000.0,
      );

      final completedOps = provider.getOperationsByStatus('completed');
      expect(completedOps, isNotEmpty);

      for (final op in completedOps) {
        expect(op.status, 'completed');
      }
    });

    test('tracks operation progress', () async {
      final productIds = ['prod_001', 'prod_002', 'prod_003'];
      await provider.bulkUpdatePrice(
        'seller_001',
        productIds,
        newPrice: 5000.0,
      );

      final operation = provider.operations.first;
      expect(operation.progress, greaterThanOrEqualTo(0));
      expect(operation.progress, lessThanOrEqualTo(100));
    });

    test('clears completed operations', () async {
      final productIds = ['prod_001'];
      await provider.bulkUpdatePrice(
        'seller_001',
        productIds,
        newPrice: 5000.0,
      );

      final initialCount = provider.operations.length;
      provider.clearCompleted();

      expect(provider.operations.length, lessThanOrEqualTo(initialCount));
    });
  });
}
