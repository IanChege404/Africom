import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/providers/order_provider.dart';
import 'package:afri_commerce/providers/address_provider.dart';
import 'package:afri_commerce/models/order_model.dart';
import 'package:afri_commerce/route/route_constants.dart';
import 'package:afri_commerce/screens/order/views/order_details_screen.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final String paymentMethod;
  final bool success;

  const OrderConfirmationScreen({
    super.key,
    required this.paymentMethod,
    this.success = true,
  });

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen>
    with TickerProviderStateMixin {
  late String _orderId;
  late DateTime _estimatedDelivery;

  @override
  void initState() {
    super.initState();
    _createOrder();
  }

  void _createOrder() {
    final cartProvider = context.read<CartProvider>();
    final addressProvider = context.read<AddressProvider>();
    final orderProvider = context.read<OrderProvider>();

    // Generate order ID
    _orderId =
        '#AFR-2026-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    // Calculate estimated delivery date
    final deliveryMethod = cartProvider.selectedDeliveryMethod;
    _estimatedDelivery = DateTime.now().add(
      Duration(days: deliveryMethod?.estimatedDays ?? 3),
    );

    // Create order model
    final order = OrderModel(
      orderId: _orderId,
      cartItems: cartProvider.items,
      subtotal: cartProvider.subtotal,
      deliveryFee: cartProvider.shippingCost,
      discount: cartProvider.discountAmount,
      tax: cartProvider.taxAmount,
      total: cartProvider.total,
      status: 'processing',
      deliveryAddress: addressProvider.selectedAddress!,
      paymentMethod: widget.paymentMethod,
      createdAt: DateTime.now(),
      estimatedDelivery: _estimatedDelivery,
      paymentPhone: '', // Will be set from payment screen
    );

    // Save order
    orderProvider.createOrder(order);

    // Clear cart
    cartProvider.clear();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                children: [
                  const SizedBox(height: defaultPadding),
                  // Success Animation (could use Lottie here)
                  _buildSuccessAnimation(),
                  const SizedBox(height: defaultPadding * 2),

                  // Order Placed Text
                  Text(
                    'Order Placed!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: defaultPadding / 2),

                  // Order Number
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: defaultPadding / 2,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                    ),
                    child: Text(
                      _orderId,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ),
                  const SizedBox(height: defaultPadding * 2),

                  // Estimated Delivery Date
                  _buildInfoCardSection(
                    icon: Icons.calendar_today,
                    title: 'Estimated Delivery',
                    value: _formatDate(_estimatedDelivery),
                    subtitle: _getDeliveryMessage(_estimatedDelivery),
                  ),
                  const SizedBox(height: defaultPadding),

                  // Order Status
                  _buildInfoCardSection(
                    icon: Icons.assignment,
                    title: 'Order Status',
                    value: 'Processing',
                    subtitle: 'Your order is being prepared',
                  ),
                  const SizedBox(height: defaultPadding),

                  // Payment Method
                  _buildInfoCardSection(
                    icon: Icons.payment,
                    title: 'Payment Method',
                    value: _getPaymentMethodName(widget.paymentMethod),
                    subtitle:
                        'Payment ${widget.success ? 'successful' : 'pending'}',
                  ),
                  const SizedBox(height: defaultPadding * 2),

                  // Action Buttons
                  _buildActionButtons(context),
                  const SizedBox(height: defaultPadding * 2),

                  // Order Details Preview
                  _buildOrderDetailsPreview(context),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(defaultPadding),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).dividerColor,
              ),
            ),
          ),
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                entryPointScreenRoute,
                (route) => false,
              );
            },
            child: const Text('Continue Shopping'),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessAnimation() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: const Color(0xFF2ED573),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check,
        size: 60,
        color: Colors.white,
      ),
    );
  }

  Widget _buildInfoCardSection({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(defaultBorderRadious),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(defaultPadding / 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: defaultPadding),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  // Navigate to order details
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderDetailsScreen(
                        orderId: _orderId,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.local_shipping),
                label: const Text('Track Order'),
              ),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  _shareOrder();
                },
                icon: const Icon(Icons.share),
                label: const Text('Share'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderDetailsPreview(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        final order = orderProvider.getOrderById(_orderId);
        if (order == null) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.all(defaultPadding),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(defaultBorderRadious),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order Summary',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: defaultPadding),
              // Items count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${order.cartItems.length} items',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'KES ${order.subtotal.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: defaultPadding / 2),
              // Delivery fee
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Delivery Fee',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'KES ${order.deliveryFee.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              if (order.discount > 0) ...[
                const SizedBox(height: defaultPadding / 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Discount',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      'KES -${order.discount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: defaultPadding / 2),
              Divider(color: Theme.of(context).dividerColor),
              const SizedBox(height: defaultPadding / 2),
              // Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'KES ${order.total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _shareOrder() {
    Share.share(
      'I just placed order $_orderId on AfriShop! Order total: KES ${context.read<CartProvider>().total.toStringAsFixed(2)}. Estimated delivery: ${_formatDate(_estimatedDelivery)}',
      subject: 'My Order on AfriShop',
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _getDeliveryMessage(DateTime estimatedDelivery) {
    final daysUntil = estimatedDelivery.difference(DateTime.now()).inDays;
    if (daysUntil == 0) {
      return 'Today';
    } else if (daysUntil == 1) {
      return 'Tomorrow';
    } else {
      return 'In $daysUntil days';
    }
  }

  String _getPaymentMethodName(String method) {
    switch (method) {
      case 'mpesa':
        return 'M-Pesa';
      case 'airtel':
        return 'Airtel Money';
      case 'card':
        return 'Credit/Debit Card';
      case 'cod':
        return 'Cash on Delivery';
      case 'wallet':
        return 'Afri Wallet';
      default:
        return method;
    }
  }
}
