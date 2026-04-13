import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';

class EmptyOrdersScreen extends StatelessWidget {
  const EmptyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: AfriEmptyState(
        title: 'No orders yet',
        subtitle:
            'Your order history will appear here once you place an order.',
        ctaText: 'Browse Products',
        onCtaPressed: () => context.go('/home'),
      ),
    );
  }
}
