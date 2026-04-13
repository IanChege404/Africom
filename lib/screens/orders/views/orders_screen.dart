import 'package:flutter/material.dart';
import 'orders_list_screen.dart';

/// Main orders screen - wraps the orders list screen
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const OrdersListScreen();
  }
}
