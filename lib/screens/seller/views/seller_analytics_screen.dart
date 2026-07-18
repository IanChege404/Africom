import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/providers/seller_analytics_provider.dart';

class SellerAnalyticsScreen extends StatefulWidget {
  const SellerAnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<SellerAnalyticsScreen> createState() => _SellerAnalyticsScreenState();
}

class _SellerAnalyticsScreenState extends State<SellerAnalyticsScreen> {
  String _selectedPeriod = 'month';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<SellerAnalyticsProvider>()
          .getAnalytics('seller_001', period: _selectedPeriod);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        elevation: 0,
      ),
      body: Consumer<SellerAnalyticsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPeriodSelector(),
                const SizedBox(height: 24),
                _buildMetricsGrid(provider),
                const SizedBox(height: 24),
                _buildInventorySection(provider),
                const SizedBox(height: 24),
                _buildOrderSection(provider),
                const SizedBox(height: 24),
                _buildRevenueChart(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Row(
      children: ['week', 'month', 'year'].map((period) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: OutlinedButton(
              onPressed: () {
                setState(() => _selectedPeriod = period);
                context
                    .read<SellerAnalyticsProvider>()
                    .getAnalytics('seller_001', period: period);
              },
              style: OutlinedButton.styleFrom(
                backgroundColor:
                    _selectedPeriod == period ? Colors.blue[100] : null,
              ),
              child: Text(period.toUpperCase()),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMetricsGrid(SellerAnalyticsProvider provider) {
    final metrics = provider.getSalesMetrics();

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildMetricCard(
          'Total Revenue',
          '${metrics['totalRevenue']}',
          'KES',
          Icons.attach_money,
          Colors.green,
        ),
        _buildMetricCard(
          'Orders',
          '${metrics['totalOrders']}',
          '',
          Icons.shopping_bag,
          Colors.blue,
        ),
        _buildMetricCard(
          'Avg Order Value',
          '${(metrics['averageOrderValue'] as double).toStringAsFixed(0)}',
          'KES',
          Icons.trending_up,
          Colors.orange,
        ),
        _buildMetricCard(
          'Growth',
          '${(metrics['growth'] as double).toStringAsFixed(1)}%',
          '',
          Icons.arrow_upward,
          Colors.purple,
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    String unit,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: value,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    if (unit.isNotEmpty)
                      TextSpan(
                        text: ' $unit',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInventorySection(SellerAnalyticsProvider provider) {
    final inventory = provider.getInventoryMetrics();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Inventory',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildInventoryRow(
                  'Total Products', '${inventory['totalProducts']}'),
              _buildInventoryRow('In Stock', '${inventory['inStock']}'),
              _buildInventoryRow('Low Stock', '${inventory['lowStock']}'),
              _buildInventoryRow('Out of Stock', '${inventory['outOfStock']}'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInventoryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSection(SellerAnalyticsProvider provider) {
    final orders = provider.getOrderMetrics();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Orders',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildOrderRow(
                  'Pending', '${orders['pendingOrders']}', Colors.orange),
              _buildOrderRow(
                  'Shipped', '${orders['shippedOrders']}', Colors.blue),
              _buildOrderRow(
                  'Delivered', '${orders['deliveredOrders']}', Colors.green),
              _buildOrderRow(
                  'Cancelled', '${orders['cancelledOrders']}', Colors.red),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChart(SellerAnalyticsProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daily Revenue (Last 10 Days)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 150,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: provider.dailyRevenue.length,
                  itemBuilder: (context, index) {
                    final maxRevenue =
                        provider.dailyRevenue.reduce((a, b) => a > b ? a : b);
                    final height =
                        (provider.dailyRevenue[index] / maxRevenue) * 100;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'KES ${(provider.dailyRevenue[index] / 1000).toStringAsFixed(1)}K',
                            style: const TextStyle(fontSize: 10),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 30,
                            height: height,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Day ${index + 1}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
