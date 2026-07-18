import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/product/secondary_product_card.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/providers/product_provider.dart';

class KidsScreen extends StatelessWidget {
  const KidsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kids Collection'),
        centerTitle: true,
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, _) {
          final kidsProducts = demoPopularProducts
              .where((p) =>
                  p.title.toLowerCase().contains('kid') ||
                  p.brandName.toLowerCase().contains('kid'))
              .toList();

          if (kidsProducts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 80,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: defaultPadding * 2),
                  Text(
                    'No kids products available',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: defaultPadding),
                  ElevatedButton(
                    onPressed: () => context.go('/home'),
                    child: const Text('Back to Shopping'),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(defaultPadding),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
              mainAxisSpacing: defaultPadding,
              crossAxisSpacing: defaultPadding,
              childAspectRatio: 0.7,
            ),
            itemCount: kidsProducts.length,
            itemBuilder: (context, index) {
              final product = kidsProducts[index];
              final productId = productProvider.getProductId(product);

              return SecondaryProductCard(
                image: product.image,
                title: product.title,
                brandName: product.brandName,
                price: product.price,
                priceAfetDiscount: product.priceAfetDiscount,
                press: () {
                  context.push('/product-details/$productId');
                },
              );
            },
          );
        },
      ),
    );
  }
}
