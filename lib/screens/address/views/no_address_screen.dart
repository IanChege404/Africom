import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';

class NoAddressScreen extends StatelessWidget {
  const NoAddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Addresses'), centerTitle: true),
      body: AfriEmptyState(
        icon: Icons.location_off_outlined,
        title: 'No saved addresses',
        subtitle: 'Add a delivery address so checkout is faster next time.',
        ctaText: 'Add Address',
        onCtaPressed: () => context.push('/add-new-addresses'),
      ),
    );
  }
}
