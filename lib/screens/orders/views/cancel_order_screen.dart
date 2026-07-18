import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/orders_provider.dart';

class CancelOrderScreen extends StatefulWidget {
  const CancelOrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<CancelOrderScreen> createState() => _CancelOrderScreenState();
}

class _CancelOrderScreenState extends State<CancelOrderScreen> {
  static const _reasons = [
    'Ordered by mistake',
    'Found a better price elsewhere',
    'Delivery is taking too long',
    'Changed my mind',
    'Other',
  ];

  String? _selectedReason;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<OrdersProvider>(
      builder: (context, ordersProvider, _) {
        final order = ordersProvider.getOrderById(widget.orderId);
        return Scaffold(
          appBar: AppBar(title: const Text('Cancel Order'), centerTitle: true),
          body: order == null
              ? const Center(child: Text('Order not found'))
              : Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Order ${order.orderId}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tell us why you\'re cancelling this order.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: defaultPadding),
                      Expanded(
                        child: ListView(
                          children: _reasons
                              .map(
                                (reason) => RadioListTile<String>(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(reason),
                                  value: reason,
                                  groupValue: _selectedReason,
                                  onChanged: (value) =>
                                      setState(() => _selectedReason = value),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: _selectedReason == null || _isSubmitting
                            ? null
                            : () async {
                                setState(() => _isSubmitting = true);
                                final nav = GoRouter.of(context);
                                final scaffold = ScaffoldMessenger.of(context);
                                await ordersProvider
                                    .cancelOrder(widget.orderId);
                                if (!mounted) return;
                                setState(() => _isSubmitting = false);
                                scaffold.showSnackBar(
                                  const SnackBar(
                                      content: Text('Order cancelled')),
                                );
                                nav.canPop()
                                    ? nav.pop()
                                    : nav.go('/orders');
                              },
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Cancel Order'),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
