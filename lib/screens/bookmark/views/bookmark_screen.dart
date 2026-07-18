import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';
import 'package:afri_commerce/components/product/product_card.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/providers/product_provider.dart';

import '../../../constants.dart';

class BookmarkScreen extends StatelessWidget {
  const BookmarkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final savedProducts = _resolveSavedProducts(productProvider);

        if (savedProducts.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Saved Products'),
              centerTitle: true,
            ),
            body: const AfriEmptyState(
              title: 'No saved products yet',
              subtitle: 'Tap the wishlist icon on products to save them here.',
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Saved Products (${savedProducts.length})'),
            centerTitle: true,
          ),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding, vertical: defaultPadding),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200.0,
                      mainAxisSpacing: defaultPadding,
                      crossAxisSpacing: defaultPadding,
                      childAspectRatio: 0.66,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) {
                        final product = savedProducts[index];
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
                      childCount: savedProducts.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<ProductModel> _resolveSavedProducts(ProductProvider productProvider) {
    if (productProvider.wishlisted.isEmpty) return const [];

    return productProvider.wishlisted
        .map(productProvider.getProductById)
        .whereType<ProductModel>()
        .toList();
  }
}
