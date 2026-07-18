import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/providers/bulk_operations_provider.dart';

class BulkOperationsScreen extends StatefulWidget {
  const BulkOperationsScreen({Key? key}) : super(key: key);

  @override
  State<BulkOperationsScreen> createState() => _BulkOperationsScreenState();
}

class _BulkOperationsScreenState extends State<BulkOperationsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bulk Operations'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showBulkOperationDialog(context);
        },
        child: const Icon(Icons.add),
      ),
      body: Consumer<BulkOperationsProvider>(
        builder: (context, provider, _) {
          if (provider.operations.isEmpty) {
            return const Center(
              child: Text('No bulk operations yet'),
            );
          }

          return ListView.separated(
            itemCount: provider.operations.length,
            separatorBuilder: (context, index) =>
                const Divider(indent: 16, endIndent: 16),
            itemBuilder: (context, index) {
              final operation = provider.operations[index];
              return _buildOperationItem(operation);
            },
          );
        },
      ),
    );
  }

  Widget _buildOperationItem(BulkOperation operation) {
    late Color statusColor;
    late String statusText;

    if (operation.isCompleted) {
      statusColor = Colors.green;
      statusText = 'Completed';
    } else if (operation.isProcessing) {
      statusColor = Colors.blue;
      statusText = 'Processing';
    } else if (operation.isFailed) {
      statusColor = Colors.red;
      statusText = 'Failed';
    } else {
      statusColor = Colors.orange;
      statusText = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getOperationTitle(operation.operationType),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${operation.totalCount} items',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (operation.isProcessing || operation.isCompleted)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Progress',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      '${operation.processedCount}/${operation.totalCount} (${operation.progress.toStringAsFixed(1)}%)',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: operation.progress / 100,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                operation.createdAt.toString().split(' ')[0],
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              if (operation.isFailed && operation.errorMessage != null)
                Tooltip(
                  message: operation.errorMessage,
                  child: const Icon(Icons.error, color: Colors.red, size: 18),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _getOperationTitle(String operationType) {
    switch (operationType) {
      case 'price_update':
        return 'Price Update';
      case 'inventory_update':
        return 'Inventory Update';
      case 'status_change':
        return 'Status Change';
      case 'delete_products':
        return 'Delete Products';
      default:
        return operationType;
    }
  }

  void _showBulkOperationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Operation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Bulk Price Update'),
              onTap: () {
                Navigator.pop(context);
                _showPriceUpdateDialog(context);
              },
            ),
            ListTile(
              title: const Text('Bulk Inventory Update'),
              onTap: () {
                Navigator.pop(context);
                _showInventoryUpdateDialog(context);
              },
            ),
            ListTile(
              title: const Text('Bulk Status Change'),
              onTap: () {
                Navigator.pop(context);
                _showStatusChangeDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPriceUpdateDialog(BuildContext context) {
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bulk Price Update'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: priceController,
              decoration: const InputDecoration(
                hintText: 'Enter new price',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<BulkOperationsProvider>().bulkUpdatePrice(
                    'seller_001',
                    ['prod_001', 'prod_002', 'prod_003'],
                    newPrice: double.parse(priceController.text),
                  );
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showInventoryUpdateDialog(BuildContext context) {
    final stockController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bulk Inventory Update'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: stockController,
              decoration: const InputDecoration(
                hintText: 'Enter stock quantity',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<BulkOperationsProvider>().bulkUpdateInventory(
                    'seller_001',
                    ['prod_001', 'prod_002', 'prod_003'],
                    newStock: int.parse(stockController.text),
                  );
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showStatusChangeDialog(BuildContext context) {
    String selectedStatus = 'active';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bulk Status Change'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedStatus,
              items: ['active', 'inactive', 'archived']
                  .map((status) => DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) selectedStatus = value;
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<BulkOperationsProvider>().bulkUpdateProductStatus(
                    'seller_001',
                    ['prod_001', 'prod_002', 'prod_003'],
                    selectedStatus,
                  );
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
