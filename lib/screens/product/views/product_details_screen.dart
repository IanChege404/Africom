import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/cart_button.dart';
import 'package:afri_commerce/components/custom_modal_bottom_sheet.dart';
import 'package:afri_commerce/components/product/product_card.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/screens/product/views/product_returns_screen.dart';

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
  static const String _sellerName = 'Fashion Boutique';
  static const String _sellerLocation = 'Nairobi, Kenya';
  static const double _sellerRating = 4.8;
  static const int _sellerReviews = 245;
  bool _wishlistPopped = false;

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProductProvider, CartProvider>(
      builder: (context, productProvider, cartProvider, _) {
        final product = productProvider.getProductById(widget.productId) ??
            demoPopularProducts.first;
        final resolvedProductId = productProvider.getProductId(product);
        final isWishlisted = productProvider.isWishlisted(resolvedProductId);
        final discountedPrice = product.priceAfetDiscount ?? product.price;

        return Scaffold(
          bottomNavigationBar: widget.isProductAvailable
              ? CartButton(
                  price: discountedPrice,
                  press: () {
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
                    IconButton(
                      onPressed: () async {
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
                  rating: 4.4,
                  numOfReviews: 126,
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
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(defaultPadding),
                    child: ReviewCard(
                      rating: 4.3,
                      numOfReviews: 128,
                      numOfFiveStar: 80,
                      numOfFourStar: 30,
                      numOfThreeStar: 5,
                      numOfTwoStar: 4,
                      numOfOneStar: 1,
                    ),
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
          Text(
            "Seller Information",
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: defaultPadding),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(
                  'https://i.imgur.com/5M89G2P.png',
                ),
              ),
              const SizedBox(width: defaultPadding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _sellerName,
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
                          _sellerLocation,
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
                          '$_sellerRating ($_sellerReviews reviews)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                child: const Text("Visit Shop"),
              ),
            ],
          ),
        ],
      ),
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
