import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';
import 'package:afri_commerce/components/product/product_card.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/product_provider.dart';

class SubDiscoverScreen extends StatelessWidget {
  const SubDiscoverScreen({super.key, required this.categoryName});

  final String categoryName;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final products = productProvider.getProductsByCategory(categoryName);
        return Scaffold(
          appBar: AppBar(title: Text(categoryName), centerTitle: true),
          body: products.isEmpty
              ? AfriEmptyState(
                  icon: Icons.category_outlined,
                  title: 'No products yet',
                  subtitle: 'Check back soon for $categoryName items.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(defaultPadding),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: defaultPadding,
                    crossAxisSpacing: defaultPadding,
                    childAspectRatio: 0.66,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final productId = productProvider.getProductId(product);
                    return ProductCard(
                      image: product.image,
                      title: product.title,
                      brandName: product.brandName,
                      price: product.price,
                      priceAfetDiscount: product.priceAfetDiscount,
                      dicountpercent: product.dicountpercent,
                      press: () => context.push('/product-details/$productId'),
                    );
                  },
                ),
        );
      },
    );
  }
}
