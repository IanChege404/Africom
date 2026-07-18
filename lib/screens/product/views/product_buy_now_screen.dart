import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/cart_button.dart';
import 'package:afri_commerce/components/custom_modal_bottom_sheet.dart';
import 'package:afri_commerce/components/network_image_with_loader.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/screens/product/views/added_to_cart_message_screen.dart';
import 'package:afri_commerce/screens/product/views/components/product_list_tile.dart';
import 'package:afri_commerce/screens/product/views/location_permission_store_availability_screen.dart';
import 'package:afri_commerce/screens/product/views/size_guide_screen.dart';

import '../../../constants.dart';
import 'components/product_quantity.dart';
import 'components/selected_colors.dart';
import 'components/selected_size.dart';
import 'components/unit_price.dart';

const List<Color> _buyNowColorOptions = [
  Color(0xFFEA6262),
  Color(0xFFB1CC63),
  Color(0xFFFFBF5F),
  Color(0xFF9FE1DD),
  Color(0xFFC482DB),
];
const List<String> _buyNowSizeOptions = ["S", "M", "L", "XL", "XXL"];

class ProductBuyNowScreen extends StatefulWidget {
  const ProductBuyNowScreen({super.key, required this.productId});

  final String productId;

  @override
  ProductBuyNowScreenState createState() => ProductBuyNowScreenState();
}

class ProductBuyNowScreenState extends State<ProductBuyNowScreen> {
  int _quantity = 1;
  int _selectedColorIndex = 0;
  int _selectedSizeIndex = 0;

  void _increment() => setState(() => _quantity++);

  void _decrement() {
    if (_quantity > 1) setState(() => _quantity--);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProductProvider, CartProvider>(
      builder: (context, productProvider, cartProvider, _) {
        final product = productProvider.getProductById(widget.productId) ??
            demoPopularProducts.first;
        final resolvedProductId = productProvider.getProductId(product);
        final isWishlisted = productProvider.isWishlisted(resolvedProductId);
        final discountedPrice = product.priceAfetDiscount ?? product.price;
        final totalPrice = discountedPrice * _quantity;

        return Scaffold(
          bottomNavigationBar: CartButton(
            price: totalPrice,
            title: "Add to cart",
            subTitle: "Total price",
            press: () {
              final cartItem = CartItem(
                id: '${resolvedProductId}_${DateTime.now().millisecondsSinceEpoch}',
                productId: resolvedProductId,
                name: product.title,
                price: discountedPrice,
                image: product.image,
                quantity: _quantity,
                size: _buyNowSizeOptions[_selectedSizeIndex],
                color: _buyNowColorOptions[_selectedColorIndex].toString(),
              );
              cartProvider.addItem(cartItem);
              customModalBottomSheet(
                context,
                isDismissible: false,
                child: const AddedToCartMessageScreen(),
              );
            },
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding / 2, vertical: defaultPadding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const BackButton(),
                    Expanded(
                      child: Text(
                        product.title,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    Semantics(
                      button: true,
                      selected: isWishlisted,
                      label: isWishlisted
                          ? 'Remove from wishlist'
                          : 'Add to wishlist',
                      child: IconButton(
                        onPressed: () =>
                            productProvider.toggleWishlist(resolvedProductId),
                        icon: SvgPicture.asset(
                          "assets/icons/Bookmark.svg",
                          color: isWishlisted
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).textTheme.bodyLarge!.color,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: defaultPadding),
                        child: AspectRatio(
                          aspectRatio: 1.05,
                          child: NetworkImageWithLoader(product.image),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.all(defaultPadding),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: UnitPrice(
                                price: product.price,
                                priceAfterDiscount: product.priceAfetDiscount,
                              ),
                            ),
                            ProductQuantity(
                              numOfItem: _quantity,
                              onIncrement: _increment,
                              onDecrement: _decrement,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: Divider()),
                    SliverToBoxAdapter(
                      child: SelectedColors(
                        colors: _buyNowColorOptions,
                        selectedColorIndex: _selectedColorIndex,
                        press: (value) =>
                            setState(() => _selectedColorIndex = value),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SelectedSize(
                        sizes: _buyNowSizeOptions,
                        selectedIndex: _selectedSizeIndex,
                        press: (value) =>
                            setState(() => _selectedSizeIndex = value),
                      ),
                    ),
                    SliverPadding(
                      padding:
                          const EdgeInsets.symmetric(vertical: defaultPadding),
                      sliver: ProductListTile(
                        title: "Size guide",
                        svgSrc: "assets/icons/Sizeguid.svg",
                        isShowBottomBorder: true,
                        press: () {
                          customModalBottomSheet(
                            context,
                            height: MediaQuery.of(context).size.height * 0.9,
                            child: const SizeGuideScreen(),
                          );
                        },
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: defaultPadding / 2),
                            Text(
                              "Store pickup availability",
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: defaultPadding / 2),
                            const Text(
                                "Select a size to check store availability and In-Store pickup options.")
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding:
                          const EdgeInsets.symmetric(vertical: defaultPadding),
                      sliver: ProductListTile(
                        title: "Check stores",
                        svgSrc: "assets/icons/Stores.svg",
                        isShowBottomBorder: true,
                        press: () {
                          customModalBottomSheet(
                            context,
                            height: MediaQuery.of(context).size.height * 0.92,
                            child:
                                const LocationPermissionStoreAvailabilityScreen(),
                          );
                        },
                      ),
                    ),
                    const SliverToBoxAdapter(
                        child: SizedBox(height: defaultPadding))
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
