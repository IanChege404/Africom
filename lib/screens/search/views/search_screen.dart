import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/components/product/product_card.dart';
import '../views/components/filter_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  late FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _searchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("Search"),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Column(
              children: [
                // Search Bar with Filter
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        label: 'Search products',
                        textField: true,
                        enabled: true,
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          onChanged: (value) {
                            productProvider.search(value);
                          },
                          decoration: InputDecoration(
                            hintText: "Search products...",
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? Semantics(
                                    button: true,
                                    label: 'Clear search',
                                    onTap: () {
                                      _searchController.clear();
                                      productProvider.search('');
                                    },
                                    child: IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        productProvider.search('');
                                      },
                                    ),
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(defaultBorderRadious),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: defaultPadding / 2),
                    Semantics(
                      button: true,
                      label: 'Open search filters',
                      onTap: () {
                        _showFilterSheet(context);
                      },
                      child: GestureDetector(
                        onTap: () {
                          _showFilterSheet(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(defaultPadding / 2),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Theme.of(context)
                                      .inputDecorationTheme
                                      .enabledBorder
                                      ?.borderSide
                                      .color ??
                                  Theme.of(context).colorScheme.outline,
                            ),
                            borderRadius:
                                BorderRadius.circular(defaultBorderRadious),
                          ),
                          child: Icon(
                            Icons.tune,
                            color: Theme.of(context).iconTheme.color,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding),

                // Show results or recent searches
                if (_searchController.text.isEmpty)
                  _buildRecentSearchesSection(productProvider)
                else
                  _buildSearchResultsSection(productProvider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentSearchesSection(ProductProvider productProvider) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (productProvider.recentSearches.isNotEmpty) ...[
            Text(
              "Recent Searches",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: defaultPadding),
            Wrap(
              spacing: defaultPadding / 2,
              runSpacing: defaultPadding / 2,
              children: [
                for (final search in productProvider.recentSearches)
                  Semantics(
                    button: true,
                    label: 'Search for $search',
                    onTap: () {
                      _searchController.text = search;
                      productProvider.search(search);
                    },
                    child: GestureDetector(
                      onTap: () {
                        _searchController.text = search;
                        productProvider.search(search);
                      },
                      child: Chip(
                        label: Text(search),
                        onDeleted: () {
                          // Optionally, remove from recent searches
                        },
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: defaultPadding),
            ElevatedButton.icon(
              onPressed: () {
                productProvider.clearRecentSearches();
                setState(() {});
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text("Clear Recent Searches"),
            ),
          ] else
            Center(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: defaultPadding * 2),
                child: Column(
                  children: [
                    Icon(
                      Icons.search,
                      size: 50,
                      color: Theme.of(context)
                          .textTheme
                          .bodySmall!
                          .color!
                          .withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: defaultPadding),
                    Text(
                      "No recent searches",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchResultsSection(ProductProvider productProvider) {
    if (productProvider.filteredProducts.isEmpty) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 50,
                color: Theme.of(context)
                    .textTheme
                    .bodySmall!
                    .color!
                    .withValues(alpha: 0.5),
              ),
              const SizedBox(height: defaultPadding),
              Text(
                "No products found",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: defaultPadding / 2),
              Text(
                "Try adjusting your search or filters",
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    return Expanded(
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: defaultPadding,
          crossAxisSpacing: defaultPadding,
          childAspectRatio: 0.75,
        ),
        itemCount: productProvider.filteredProducts.length,
        itemBuilder: (context, index) {
          final product = productProvider.filteredProducts[index];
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
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        builder: (context, scrollController) {
          return FilterSheet(
            scrollController: scrollController,
          );
        },
      ),
    );
  }
}
