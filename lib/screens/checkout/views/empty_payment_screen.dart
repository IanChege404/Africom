import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';

class EmptyPaymentScreen extends StatelessWidget {
  const EmptyPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Methods'), centerTitle: true),
      body: AfriEmptyState(
        icon: Icons.credit_card_off_outlined,
        title: 'No payment methods',
        subtitle: 'Add a card, M-Pesa or Airtel Money to check out faster.',
        ctaText: 'Add Card',
        onCtaPressed: () => context.push('/add-new-card'),
      ),
    );
  }
}
