import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/components/error_state.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('No Internet')),
      body: ErrorState(
        title: "You're Offline",
        message: 'Check your connection and try again.',
        icon: Icons.wifi_off_rounded,
        onRetry: () {
          context.pop();
        },
      ),
    );
  }
}
