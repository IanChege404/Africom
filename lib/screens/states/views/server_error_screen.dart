import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/components/error_state.dart';

class ServerErrorScreen extends StatelessWidget {
  const ServerErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Server Error')),
      body: ErrorState(
        title: 'Something went wrong',
        message: 'Our servers are currently unavailable. Please refresh.',
        icon: Icons.store_mall_directory_outlined,
        onRetry: () {
          context.pop();
        },
      ),
    );
  }
}
