import 'package:flutter/material.dart';

class ReviewsScreen extends StatelessWidget {
  final String productId;

  const ReviewsScreen({
    super.key,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Reviews'),
      ),
      body: Center(
        child: Text('Reviews for product #$productId'),
      ),
    );
  }
}
