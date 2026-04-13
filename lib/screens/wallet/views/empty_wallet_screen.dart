import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';

class EmptyWalletScreen extends StatelessWidget {
  const EmptyWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet'),
      ),
      body: AfriEmptyState(
        title: 'Wallet is empty',
        subtitle: 'No transactions yet. Top up to start using your wallet.',
        ctaText: 'Top Up',
        onCtaPressed: () => context.go('/wallet'),
      ),
    );
  }
}
