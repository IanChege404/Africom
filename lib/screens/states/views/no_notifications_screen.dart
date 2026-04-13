import 'package:flutter/material.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';

class NoNotificationsScreen extends StatelessWidget {
  const NoNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: const AfriEmptyState(
        title: "You're all caught up!",
        subtitle: 'No notifications right now.',
      ),
    );
  }
}
