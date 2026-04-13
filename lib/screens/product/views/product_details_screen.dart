import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/buy_full_ui_kit.dart';
import 'package:afri_commerce/components/cart_button.dart';
import 'package:afri_commerce/components/custom_modal_bottom_sheet.dart';
import 'package:afri_commerce/components/product/product_card.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/screens/product/views/product_returns_screen.dart';
import 'package:afri_commerce/route/screen_export.dart';

import 'components/notify_me_card.dart';
import 'components/product_images.dart';
import 'components/product_info.dart';
import 'components/product_list_tile.dart';
import '../../../components/review_card.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, this.isProductAvailable = true});

  final bool isProductAvailable;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  static const String _productId = 'product_1';
  static const String _productTitle = 'Sleeveless Ruffle';
  static const String _brandName = 'LIPSY LONDON';
  static const double _discountedPrice = 110.0;
  static const String _sellerName = 'Fashion Boutique';
  static const String _sellerLocation = 'Nairobi, Kenya';
  static const double _sellerRating = 4.8;
  static const int _sellerReviews = 245;

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProductProvider, CartProvider>(
      builder: (context, productProvider, cartProvider, _) {
        final isWishlisted = productProvider.isWishlisted(_productId);

        return Scaffold(
          bottomNavigationBar: widget.isProductAvailable
              ? CartButton(
                  price: _discountedPrice,
                  press: () {
                    final cartItem = CartItem(
                      id: '${_productId}_${DateTime.now().millisecondsSinceEpoch}',
                      productId: _productId,
                      name: _productTitle,
                      price: _discountedPrice,
                      image: productDemoImg1,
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
                            Navigator.pushNamed(context, cartScreenRoute);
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
                      onPressed: () {
                        productProvider.toggleWishlist(_productId);
                      },
                      icon: Icon(
                        isWishlisted ? Icons.bookmark : Icons.bookmark_outline,
                        color: isWishlisted
                            ? Theme.of(context).primaryColor
                            : Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                    ),
                  ],
                ),
                const ProductImages(
                  images: [productDemoImg1, productDemoImg2, productDemoImg3],
                ),
                ProductInfo(
                  brand: _brandName,
                  title: _productTitle,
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
                      customModalBottomSheet(
                        context,
                        height: MediaQuery.of(context).size.height * 0.92,
                        child: const BuyFullKit(
                            images: ["assets/screens/Product detail.png"]),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: ProductListTile(
                    svgSrc: "assets/icons/Delivery.svg",
                    title: "Shipping Information",
                    press: () {
                      customModalBottomSheet(
                        context,
                        height: MediaQuery.of(context).size.height * 0.92,
                        child: const BuyFullKit(
                          images: ["assets/screens/Shipping information.png"],
                        ),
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
                      Navigator.pushNamed(context, productReviewsScreenRoute);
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
                          press: () {},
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
}
