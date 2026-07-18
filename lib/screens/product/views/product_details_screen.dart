import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/custom_modal_bottom_sheet.dart';
import 'package:afri_commerce/components/product/product_card.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/models/seller_model.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/providers/seller_provider.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/screens/product/views/product_returns_screen.dart';
import 'package:afri_commerce/screens/reviews/data/reviews_data.dart';

import 'components/notify_me_card.dart';
import 'components/product_images.dart';
import 'components/product_info.dart';
import 'components/product_list_tile.dart';
import '../../../components/review_card.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.isProductAvailable = true,
  });

  final String productId;
  final bool isProductAvailable;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  bool _wishlistPopped = false;
  late SellerModel _seller;

  @override
  Widget build(BuildContext context) {
    // Initialize seller (in production, this would come from the product model)
    _seller = getSellerById('fashion_boutique') ?? demoSellers.first;

    return Consumer2<ProductProvider, CartProvider>(
      builder: (context, productProvider, cartProvider, _) {
        final product = productProvider.getProductById(widget.productId) ??
            demoPopularProducts.first;
        final resolvedProductId = productProvider.getProductId(product);
        final isWishlisted = productProvider.isWishlisted(resolvedProductId);
        final discountedPrice = product.priceAfetDiscount ?? product.price;

        return Scaffold(
          bottomNavigationBar: widget.isProductAvailable
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding,
                    vertical: defaultPadding / 2,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            final cartItem = CartItem(
                              id: '${resolvedProductId}_${DateTime.now().millisecondsSinceEpoch}',
                              productId: resolvedProductId,
                              name: product.title,
                              price: discountedPrice,
                              image: product.image,
                              quantity: 1,
                            );
                            cartProvider.addItem(cartItem);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Added to cart'),
                                duration: const Duration(seconds: 2),
                                action: SnackBarAction(
                                  label: 'View Cart',
                                  onPressed: () {
                                    context.push('/cart');
                                  },
                                ),
                              ),
                            );
                          },
                          child: const Text('Add to Cart'),
                        ),
                      ),
                      const SizedBox(width: defaultPadding / 2),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            context.push('/product/buy-now/$resolvedProductId');
                          },
                          child: const Text('Buy Now'),
                        ),
                      ),
                    ],
                  ),
                )
              : NotifyMeCard(
                  isNotify: false,
                  onChanged: (value) {},
                ),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  floating: true,
                  actions: [
                    Semantics(
                      button: true,
                      selected: isWishlisted,
                      label: isWishlisted
                          ? 'Remove from wishlist'
                          : 'Add to wishlist',
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        productProvider.toggleWishlist(resolvedProductId);
                        setState(() {
                          _wishlistPopped = true;
                        });
                        await Future.delayed(const Duration(milliseconds: 160));
                        if (mounted) {
                          setState(() {
                            _wishlistPopped = false;
                          });
                        }
                      },
                      child: IconButton(
                        tooltip: isWishlisted
                            ? 'Remove from wishlist'
                            : 'Add to wishlist',
                        onPressed: () async {
                          HapticFeedback.lightImpact();
                          productProvider.toggleWishlist(resolvedProductId);
                          setState(() {
                            _wishlistPopped = true;
                          });
                          await Future.delayed(
                              const Duration(milliseconds: 160));
                          if (mounted) {
                            setState(() {
                              _wishlistPopped = false;
                            });
                          }
                        },
                        icon: AnimatedScale(
                          duration: const Duration(milliseconds: 160),
                          scale: _wishlistPopped ? 1.22 : 1.0,
                          curve: Curves.easeOutBack,
                          child: Icon(
                            isWishlisted
                                ? Icons.bookmark
                                : Icons.bookmark_outline,
                            color: isWishlisted
                                ? Theme.of(context).primaryColor
                                : Theme.of(context).textTheme.bodyLarge!.color,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const ProductImages(
                  images: [productDemoImg1, productDemoImg2, productDemoImg3],
                ),
                ProductInfo(
                  brand: product.brandName,
                  title: product.title,
                  isAvailable: widget.isProductAvailable,
                  description:
                      "A cool gray cap in soft corduroy. Watch me.' By buying cotton products from Lindex, you're supporting more responsibly...",
                  rating: _getAverageRating(resolvedProductId),
                  numOfReviews: _getReviewCount(resolvedProductId),
                ),
                SliverToBoxAdapter(
                  child: _buildSellerCard(context),
                ),
                SliverToBoxAdapter(
                  child: ProductListTile(
                    svgSrc: "assets/icons/Product.svg",
                    title: "Product Details",
                    press: () {
                      _showInfoSheet(
                        title: 'Product Details',
                        sections: const [
                          'Material: Premium cotton blend',
                          'Fit: Regular fit with stretch comfort',
                          'Care: Machine wash cold, tumble dry low',
                          'Origin: Designed for everyday wear',
                        ],
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: ProductListTile(
                    svgSrc: "assets/icons/Delivery.svg",
                    title: "Shipping Information",
                    press: () {
                      _showInfoSheet(
                        title: 'Shipping Information',
                        sections: const [
                          'Standard delivery: 3-5 business days',
                          'Express delivery: 1-2 business days',
                          'Free shipping for orders above \$50',
                          'Real-time order tracking included',
                        ],
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: ProductListTile(
                    svgSrc: "assets/icons/Return.svg",
                    title: "Returns",
                    isShowBottomBorder: true,
                    press: () {
                      customModalBottomSheet(
                        context,
                        height: MediaQuery.of(context).size.height * 0.92,
                        child: const ProductReturnsScreen(),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(defaultPadding),
                    child: _buildReviewCard(resolvedProductId),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ProductListTile(
                    svgSrc: "assets/icons/Chat.svg",
                    title: "Reviews",
                    isShowBottomBorder: true,
                    press: () {
                      context.push('/reviews/$resolvedProductId');
                    },
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(defaultPadding),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      "You may also like",
                      style: Theme.of(context).textTheme.titleSmall!,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 5,
                      itemBuilder: (context, index) => Padding(
                        padding: EdgeInsets.only(
                            left: defaultPadding,
                            right: index == 4 ? defaultPadding : 0),
                        child: ProductCard(
                          image: productDemoImg2,
                          title: "Sleeveless Tiered Dobby Swing Dress",
                          brandName: "LIPSY LONDON",
                          price: 24.65,
                          priceAfetDiscount: index.isEven ? 20.99 : null,
                          dicountpercent: index.isEven ? 25 : null,
                          press: () {
                            final recommendation = demoPopularProducts[
                                index % demoPopularProducts.length];
                            final recommendationId =
                                productProvider.getProductId(recommendation);
                            context.push('/product-details/$recommendationId');
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: defaultPadding),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSellerCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(defaultPadding),
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
        borderRadius: BorderRadius.circular(defaultBorderRadious),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Seller Information",
                style: Theme.of(context).textTheme.titleSmall,
              ),
              if (_seller.isVerified)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user,
                        size: 14,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Verified',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: defaultPadding),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(_seller.profileImage),
              ),
              const SizedBox(width: defaultPadding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _seller.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Theme.of(context).textTheme.bodySmall!.color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _seller.location,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 14,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${_seller.rating} (${_seller.reviewCount} reviews)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Response: ${_seller.responseTimeLabel}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  context.push('/shop/${_seller.id}');
                },
                child: const Text("Visit Shop"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _getAverageRating(String productId) {
    final reviews = getReviewsForProduct(productId);
    if (reviews.isEmpty) return 0.0;
    return reviews.map((r) => r.rating).reduce((a, b) => a + b) /
        reviews.length;
  }

  int _getReviewCount(String productId) {
    return getReviewsForProduct(productId).length;
  }

  Widget _buildReviewCard(String productId) {
    final reviews = getReviewsForProduct(productId);
    if (reviews.isEmpty) {
      return ReviewCard(
        rating: 0.0,
        numOfReviews: 0,
        numOfFiveStar: 0,
        numOfFourStar: 0,
        numOfThreeStar: 0,
        numOfTwoStar: 0,
        numOfOneStar: 0,
      );
    }

    final avgRating =
        reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
    final counts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final review in reviews) {
      counts[review.rating] = (counts[review.rating] ?? 0) + 1;
    }

    return ReviewCard(
      rating: avgRating,
      numOfReviews: reviews.length,
      numOfFiveStar: counts[5] ?? 0,
      numOfFourStar: counts[4] ?? 0,
      numOfThreeStar: counts[3] ?? 0,
      numOfTwoStar: counts[2] ?? 0,
      numOfOneStar: counts[1] ?? 0,
    );
  }

  void _showInfoSheet({
    required String title,
    required List<String> sections,
  }) {
    customModalBottomSheet(
      context,
      height: MediaQuery.of(context).size.height * 0.7,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: defaultPadding),
              ...sections.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: defaultPadding / 1.5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Icon(Icons.circle, size: 8),
                      ),
                      const SizedBox(width: defaultPadding / 2),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
