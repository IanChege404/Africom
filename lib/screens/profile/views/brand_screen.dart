import 'package:flutter/material.dart';
import 'package:afri_commerce/constants.dart';

class BrandScreen extends StatelessWidget {
  const BrandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text('About Afri Commerce'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(defaultPadding),
        children: [
          Center(
            child: Image.asset(
              'assets/logo.png',
              width: 96,
            ),
          ),
          const SizedBox(height: defaultPadding),
          Text(
            'Afri Commerce',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Shop smarter across Africa',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: defaultPadding * 1.5),
          Text(
            'Our Story',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Afri Commerce connects shoppers across Kenya, Uganda and '
            'Tanzania with local and international brands, backed by '
            'fast delivery and mobile-first payments like M-Pesa.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: defaultPadding),
          Text(
            'What We Stand For',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Fair prices, dependable delivery and a shopping experience '
            'built around how East Africa actually pays, browses and '
            'ships.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
