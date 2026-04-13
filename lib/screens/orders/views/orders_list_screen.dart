import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/orders_provider.dart';
import 'package:afri_commerce/screens/orders/views/order_detail_screen.dart';
import 'package:afri_commerce/screens/orders/views/order_tracking_screen.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabs = [
    'All',
    'Processing',
    'Shipped',
    'Delivered',
    'Cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    final ordersProvider = context.read<OrdersProvider>();
    ordersProvider.filterByStatus(_tabs[_tabController.index]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        centerTitle: true,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Theme.of(context).colorScheme.primary,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Theme.of(context).colorScheme.outline,
          tabs: List.generate(
            _tabs.length,
            (index) => Tab(text: _tabs[index]),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: List.generate(
          _tabs.length,
          (index) => _buildOrdersList(),
        ),
      ),
    );
  }

  Widget _buildOrdersList() {
    return Consumer<OrdersProvider>(
      builder: (context, ordersProvider, _) {
        final orders = ordersProvider.orders;

        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shopping_bag_outlined, size: 64),
                const SizedBox(height: defaultPadding),
                Text(
                  'No orders found',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(defaultPadding),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            final statusStyle =
                ordersProvider.getStatusBadgeStyle(order.status);

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderDetailScreen(
                      orderId: order.orderId,
                    ),
                  ),
                );
              },
              child: Card(
                margin: const EdgeInsets.only(bottom: defaultPadding),
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order header with ID and status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Order ${order.orderId}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding / 2,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusStyle['bgColor'] as Color,
                              borderRadius:
                                  BorderRadius.circular(defaultBorderRadious),
                            ),
                            child: Text(
                              order.status,
                              style: TextStyle(
                                color: statusStyle['color'] as Color,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      // Item thumbnail and date
                      Row(
                        children: [
                          // Thumbnail
                          if (ordersProvider.getOrderThumbnail(order) != null)
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(defaultBorderRadious),
                              child: Image.network(
                                ordersProvider.getOrderThumbnail(order)!,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            )
                          else
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                borderRadius:
                                    BorderRadius.circular(defaultBorderRadious),
                              ),
                              child: Icon(
                                Icons.image,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          const SizedBox(width: defaultPadding),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${order.cartItems.length} item${order.cartItems.length > 1 ? 's' : ''}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  order.createdAt.toString().split('.')[0],
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .outline,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: defaultPadding),
                      // Total and action button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.outline,
                                    ),
                              ),
                              Text(
                                'KES ${order.total.toStringAsFixed(2)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          _buildActionButton(context, order, ordersProvider),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActionButton(
      BuildContext context, dynamic order, OrdersProvider ordersProvider) {
    late String buttonText;
    late VoidCallback onPressed;

    switch (order.status) {
      case 'Processing':
      case 'Shipped':
        buttonText = 'Track';
        onPressed = () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderTrackingScreen(
                orderId: order.orderId,
              ),
            ),
          );
        };
        break;
      case 'Delivered':
        buttonText = 'Reorder';
        onPressed = () async {
          final newOrderId = await ordersProvider.reorder(order.orderId);
          if (context.mounted) {
            if (newOrderId != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Items added to cart. Proceed to checkout.')),
              );
            }
          }
        };
        break;
      case 'Cancelled':
        buttonText = 'Reorder';
        onPressed = () async {
          final newOrderId = await ordersProvider.reorder(order.orderId);
          if (context.mounted) {
            if (newOrderId != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Items added to cart. Proceed to checkout.')),
              );
            }
          }
        };
        break;
      default:
        buttonText = 'View';
        onPressed = () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailScreen(
                orderId: order.orderId,
              ),
            ),
          );
        };
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: defaultPadding,
          vertical: 8,
        ),
      ),
      child: Text(buttonText),
    );
  }
}
