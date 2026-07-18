import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/product/product_card.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/providers/product_provider.dart';

enum _SortBy { featured, priceLowToHigh, priceHighToLow, discount }

class WomansScreen extends StatefulWidget {
  const WomansScreen({super.key});

  @override
  State<WomansScreen> createState() => _WomansScreenState();
}

class _WomansScreenState extends State<WomansScreen> {
  bool _isGrid = true;
  _SortBy _sortBy = _SortBy.featured;

  List<ProductModel> _sortProducts(List<ProductModel> products) {
    final sorted = [...products];

    switch (_sortBy) {
      case _SortBy.featured:
        return sorted;
      case _SortBy.priceLowToHigh:
        sorted.sort((a, b) {
          final aPrice = a.priceAfetDiscount ?? a.price;
          final bPrice = b.priceAfetDiscount ?? b.price;
          return aPrice.compareTo(bPrice);
        });
        return sorted;
      case _SortBy.priceHighToLow:
        sorted.sort((a, b) {
          final aPrice = a.priceAfetDiscount ?? a.price;
          final bPrice = b.priceAfetDiscount ?? b.price;
          return bPrice.compareTo(aPrice);
        });
        return sorted;
      case _SortBy.discount:
        sorted.sort(
          (a, b) => (b.dicountpercent ?? 0).compareTo(a.dicountpercent ?? 0),
        );
        return sorted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final allProducts = productProvider.getPopularProducts();
        final products = _sortProducts(allProducts);

        return Scaffold(
          appBar: AppBar(
            title: const Text("Women's Fashion"),
            actions: [
              IconButton(
                onPressed: _showSortSheet,
                icon: const Icon(Icons.sort),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _isGrid = !_isGrid;
                  });
                },
                icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
              ),
            ],
          ),
          body: products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_bag_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No women\'s products available',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: _isGrid
                      ? GridView.builder(
                          itemCount: products.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: defaultPadding,
                            crossAxisSpacing: defaultPadding,
                            childAspectRatio: 0.74,
                          ),
                          itemBuilder: (context, index) {
                            final product = products[index];
                            final productId =
                                productProvider.getProductId(product);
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
                        )
                      : ListView.separated(
                          itemCount: products.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: defaultPadding),
                          itemBuilder: (context, index) {
                            final product = products[index];
                            final productId =
                                productProvider.getProductId(product);
                            final finalPrice =
                                product.priceAfetDiscount ?? product.price;

                            return ListTile(
                              tileColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainer,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(defaultBorderRadious),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding,
                                vertical: defaultPadding / 2,
                              ),
                              leading: CircleAvatar(
                                radius: 26,
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                child:
                                    Text('${(product.dicountpercent ?? 0)}%'),
                              ),
                              title: Text(
                                product.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(product.brandName),
                              trailing: Text(
                                '\$$finalPrice',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              onTap: () {
                                context.push('/product-details/$productId');
                              },
                            );
                          },
                        ),
                ),
        );
      },
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Featured'),
                trailing: _sortBy == _SortBy.featured
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  setState(() {
                    _sortBy = _SortBy.featured;
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Price: Low to High'),
                trailing: _sortBy == _SortBy.priceLowToHigh
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  setState(() {
                    _sortBy = _SortBy.priceLowToHigh;
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Price: High to Low'),
                trailing: _sortBy == _SortBy.priceHighToLow
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  setState(() {
                    _sortBy = _SortBy.priceHighToLow;
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Highest Discount'),
                trailing: _sortBy == _SortBy.discount
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  setState(() {
                    _sortBy = _SortBy.discount;
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
