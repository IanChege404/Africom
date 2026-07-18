import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/components/network_image_with_loader.dart';
import 'package:afri_commerce/providers/orders_provider.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key, this.initialFilter});

  /// Optional initial tab, e.g. 'Delivered' or 'Cancelled'. Defaults to 'All'.
  final String? initialFilter;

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
    final initialIndex = widget.initialFilter != null
        ? _tabs.indexOf(widget.initialFilter!).clamp(0, _tabs.length - 1)
        : 0;
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: initialIndex,
    );
    _tabController.addListener(_onTabChanged);
    if (initialIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<OrdersProvider>().filterByStatus(_tabs[initialIndex]);
        }
      });
    }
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
          return AfriEmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'No orders found',
            subtitle: 'Your order history will appear here',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(defaultPadding),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            final statusStyle =
                ordersProvider.getStatusBadgeStyle(order.status);

            final semanticLabel =
                'Order ${order.orderId}, ${order.status}, KES ${order.total.toStringAsFixed(2)}, ${order.cartItems.length} items';

            return Semantics(
              button: true,
              label: semanticLabel,
              onTap: () {
                context.push('/orders/${order.orderId}');
              },
              child: GestureDetector(
                onTap: () {
                  context.push('/orders/${order.orderId}');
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
                              SizedBox(
                                width: 60,
                                height: 60,
                                child: NetworkImageWithLoader(
                                  ordersProvider.getOrderThumbnail(order)!,
                                  radius: defaultBorderRadious,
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
                                  borderRadius: BorderRadius.circular(
                                      defaultBorderRadious),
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
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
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
                                        color: Theme.of(context)
                                            .colorScheme
                                            .outline,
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
                            Row(
                              children: [
                                if (order.status == 'Processing') ...[
                                  TextButton(
                                    onPressed: () {
                                      context.push(
                                          '/orders/${order.orderId}/cancel');
                                    },
                                    child: const Text('Cancel'),
                                  ),
                                  const SizedBox(width: defaultPadding / 2),
                                ],
                                _buildActionButton(
                                    context, order, ordersProvider),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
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
          context.push('/orders/${order.orderId}/tracking');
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
          context.push('/orders/${order.orderId}');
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
