import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';

class EmptyCartScreen extends StatelessWidget {
  const EmptyCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: AfriEmptyState(
        title: 'Your cart is empty',
        subtitle: 'Add products to your cart and they will appear here.',
        ctaText: 'Start Shopping',
        onCtaPressed: () => context.go('/home'),
      ),
    );
  }
}
