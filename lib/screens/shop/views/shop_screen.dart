import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/seller_model.dart';
import 'package:afri_commerce/components/product/product_card.dart';
import 'package:afri_commerce/providers/seller_provider.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ShopScreen extends StatefulWidget {
  final String sellerId;

  const ShopScreen({
    super.key,
    required this.sellerId,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late SellerModel seller;
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    seller = getSellerById(widget.sellerId)!;
    final sellerProvider = context.read<SellerProvider>();
    _isFollowing = sellerProvider.isFollowing(widget.sellerId);
    sellerProvider.selectSeller(seller);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<SellerProvider, ProductProvider>(
      builder: (context, sellerProvider, productProvider, _) {
        final products = sellerProvider.getSellerProducts(widget.sellerId);
        _isFollowing = sellerProvider.isFollowing(widget.sellerId);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Shop Banner
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(seller.bannerImage),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Shop Profile Card
              SliverToBoxAdapter(
                child: _buildShopProfileCard(context, sellerProvider),
              ),
              // Trust & Stats Section
              SliverToBoxAdapter(
                child: _buildTrustSection(context),
              ),
              // Action Buttons
              SliverToBoxAdapter(
                child: _buildActionButtons(context, sellerProvider),
              ),
              // Shop Info Section
              SliverToBoxAdapter(
                child: _buildShopInfo(context),
              ),
              // Products Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    defaultPadding,
                    defaultPadding * 1.5,
                    defaultPadding,
                    defaultPadding / 2,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Products from ${seller.name}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${seller.productCount} products available',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              // Products Grid
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200.0,
                    mainAxisSpacing: defaultPadding,
                    crossAxisSpacing: defaultPadding,
                    childAspectRatio: 0.66,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                      final product = products[index];
                      final productId = productProvider.getProductId(product);
                      return ProductCard(
                        image: product.image,
                        brandName: product.brandName,
                        title: product.title,
                        price: product.price,
                        priceAfetDiscount: product.priceAfetDiscount,
                        dicountpercent: product.dicountpercent,
                        press: () {
                          context.push('/product-details/$productId');
                        },
                      );
                    },
                    childCount: products.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: defaultPadding * 2),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShopProfileCard(
      BuildContext context, SellerProvider sellerProvider) {
    return Container(
      margin: const EdgeInsets.all(defaultPadding),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Image (negative margin to overlap banner)
              Transform.translate(
                offset: const Offset(0, -50),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 4,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      seller.profileImage,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: defaultPadding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                seller.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              if (seller.isVerified)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.verified_user,
                                      size: 14,
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Verified Seller',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: Colors.blue),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Theme.of(context).textTheme.bodySmall!.color,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            seller.location,
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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

  Widget _buildTrustSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      margin: const EdgeInsets.symmetric(horizontal: defaultPadding),
      decoration: BoxDecoration(
        color: seller.isTrustedSeller
            ? Colors.green.withValues(alpha: 0.1)
            : Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: seller.isTrustedSeller
              ? Colors.green.withValues(alpha: 0.3)
              : Theme.of(context).dividerColor,
        ),
        borderRadius: BorderRadius.circular(defaultBorderRadious),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (seller.isTrustedSeller)
            Padding(
              padding: const EdgeInsets.only(bottom: defaultPadding / 2),
              child: Row(
                children: [
                  Icon(
                    Icons.verified,
                    color: Colors.green,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Trusted Seller',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                context,
                '${seller.rating}',
                'Rating',
                Icons.star,
              ),
              _buildStatItem(
                context,
                '${seller.deliverySuccessRate.toStringAsFixed(1)}%',
                'Delivery Success',
                Icons.local_shipping_outlined,
              ),
              _buildStatItem(
                context,
                seller.responseTimeLabel,
                'Response Time',
                Icons.schedule_outlined,
              ),
              _buildStatItem(
                context,
                seller.yearsInBusiness,
                'In Business',
                Icons.calendar_today_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).primaryColor,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    SellerProvider sellerProvider,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    sellerProvider.toggleFollowSeller(widget.sellerId);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _isFollowing
                              ? 'Unfollowed ${seller.name}'
                              : 'Following ${seller.name}',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: Icon(
                    _isFollowing ? Icons.favorite : Icons.favorite_outline,
                  ),
                  label: Text(
                    _isFollowing ? 'Following' : 'Follow',
                  ),
                ),
              ),
              const SizedBox(width: defaultPadding / 2),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _contactSeller(context),
                  icon: const Icon(Icons.mail_outline),
                  label: const Text('Message'),
                ),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding / 2),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showStoreHours(context),
              icon: const Icon(Icons.schedule_outlined),
              label: const Text('Store Hours & Info'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopInfo(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(defaultPadding),
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(defaultBorderRadious),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About this shop',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: defaultPadding / 2),
          Text(
            seller.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: defaultPadding),
          _buildInfoRow(
            context,
            'Payment Methods',
            seller.paymentMethods.join(', ').replaceAll('_', ' ').toUpperCase(),
          ),
          const SizedBox(height: defaultPadding / 2),
          _buildInfoRow(
            context,
            'Avg. Delivery',
            '${seller.averageDeliveryDays.toStringAsFixed(1)} days',
          ),
          const SizedBox(height: defaultPadding / 2),
          _buildInfoRow(
            context,
            'Returns Policy',
            seller.acceptsReturns
                ? '${seller.returnPolicyDays} days'
                : 'No returns',
          ),
          if (seller.email != null) ...[
            const SizedBox(height: defaultPadding / 2),
            _buildInfoRow(context, 'Email', seller.email!),
          ],
          if (seller.phoneNumber != null) ...[
            const SizedBox(height: defaultPadding / 2),
            _buildInfoRow(context, 'Phone', seller.phoneNumber!),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _contactSeller(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Contact ${seller.name}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: defaultPadding),
            if (seller.phoneNumber != null)
              ListTile(
                leading: const Icon(Icons.phone),
                title: Text(seller.phoneNumber!),
                onTap: () {
                  launchUrl(Uri(scheme: 'tel', path: seller.phoneNumber));
                  Navigator.pop(context);
                },
              ),
            if (seller.email != null)
              ListTile(
                leading: const Icon(Icons.email),
                title: Text(seller.email!),
                onTap: () {
                  launchUrl(Uri(
                    scheme: 'mailto',
                    path: seller.email,
                    queryParameters: {
                      'subject': 'Inquiry about your products',
                    },
                  ));
                  Navigator.pop(context);
                },
              ),
            ListTile(
              leading: const Icon(Icons.message),
              title: const Text('Send Message'),
              onTap: () {
                Navigator.pop(context);
                context.push('/support-chat');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showStoreHours(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Store Hours',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: defaultPadding),
            ...seller.operatingHours.map((hours) => Padding(
                  padding: const EdgeInsets.only(bottom: defaultPadding / 2),
                  child: Text(
                    hours,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )),
            const SizedBox(height: defaultPadding),
            Center(
              child: Text(
                'Timezone: EAT (East Africa Time)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
