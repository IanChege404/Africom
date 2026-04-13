import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';

class OutOfStockScreen extends StatelessWidget {
  const OutOfStockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Availability')),
      body: AfriEmptyState(
        title: 'Out of Stock',
        subtitle:
            'This item is currently unavailable. We can notify you when it is back.',
        ctaText: 'Notify Me',
        onCtaPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('You will be notified once available')),
          );
          context.pop();
        },
      ),
    );
  }
}
