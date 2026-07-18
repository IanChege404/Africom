import 'package:flutter/material.dart';
import 'package:afri_commerce/screens/seller/views/seller_analytics_screen.dart';
import 'package:afri_commerce/screens/seller/views/seller_chat_screen.dart';
import 'package:afri_commerce/screens/seller/views/seller_reviews_screen.dart';
import 'package:afri_commerce/screens/seller/views/seller_verification_screen.dart';
import 'package:afri_commerce/screens/seller/views/commission_screen.dart';
import 'package:afri_commerce/screens/seller/views/promotions_screen.dart';
import 'package:afri_commerce/screens/seller/views/bulk_operations_screen.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({Key? key}) : super(key: key);

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Dashboard'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            _buildQuickActionGrid(context),
            const SizedBox(height: 32),
            const Text(
              'Features',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            _buildFeaturesList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _buildQuickActionCard(
          'Messages',
          Icons.message,
          Colors.blue,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SellerChatScreen(),
            ),
          ),
        ),
        _buildQuickActionCard(
          'Reviews',
          Icons.star,
          Colors.orange,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SellerReviewsScreen(
                sellerId: 'seller_001',
                sellerName: 'My Shop',
              ),
            ),
          ),
        ),
        _buildQuickActionCard(
          'Analytics',
          Icons.analytics,
          Colors.purple,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SellerAnalyticsScreen(),
            ),
          ),
        ),
        _buildQuickActionCard(
          'Earnings',
          Icons.attach_money,
          Colors.green,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CommissionScreen(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesList(BuildContext context) {
    final features = [
      {
        'title': 'Promotions & Campaigns',
        'description': 'Create and manage seller promotions',
        'icon': Icons.local_offer,
        'color': Colors.red,
        'page': const PromotionsScreen(),
      },
      {
        'title': 'Bulk Operations',
        'description': 'Update multiple products at once',
        'icon': Icons.batch_prediction,
        'color': Colors.indigo,
        'page': const BulkOperationsScreen(),
      },
      {
        'title': 'Seller Verification',
        'description': 'Manage verification documents',
        'icon': Icons.verified_user,
        'color': Colors.teal,
        'page': const SellerVerificationScreen(),
      },
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: features.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final feature = features[index];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => feature['page'] as Widget),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (feature['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    feature['icon'] as IconData,
                    color: feature['color'] as Color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feature['title'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        feature['description'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, color: Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }
}
