import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/product_provider.dart';

class FilterSheet extends StatefulWidget {
  final ScrollController scrollController;

  const FilterSheet({
    super.key,
    required this.scrollController,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late RangeValues _priceRange;
  Set<String> _selectedCategories = {};
  Set<int> _selectedRatings = {};

  @override
  void initState() {
    super.initState();
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    _priceRange = RangeValues(
      productProvider.minPrice,
      productProvider.maxPrice,
    );
    _selectedCategories = Set.from(productProvider.selectedCategories);
    _selectedRatings = Set.from(productProvider.selectedRatings);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(defaultBorderRadious * 2),
              topRight: Radius.circular(defaultBorderRadious * 2),
            ),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Filter Products",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Divider(color: Theme.of(context).dividerColor),

              // Scrollable content
              Expanded(
                child: ListView(
                  controller: widget.scrollController,
                  padding: const EdgeInsets.all(defaultPadding),
                  children: [
                    // Price Range Section
                    _buildSectionTitle("Price Range"),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: defaultPadding / 2),
                      child: RangeSlider(
                        values: _priceRange,
                        min: 0,
                        max: 2000,
                        onChanged: (RangeValues values) {
                          setState(() {
                            _priceRange = values;
                          });
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: defaultPadding),
                      child: Text(
                        "\$${_priceRange.start.toStringAsFixed(0)} - \$${_priceRange.end.toStringAsFixed(0)}",
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),

                    // Categories Section
                    _buildSectionTitle("Categories"),
                    _buildCheckboxTile("Woman's", "womans"),
                    _buildCheckboxTile("Man's", "mans"),
                    _buildCheckboxTile("Kid's", "kids"),
                    _buildCheckboxTile("Accessories", "accessories"),

                    const SizedBox(height: defaultPadding),

                    // Ratings Section
                    _buildSectionTitle("Ratings"),
                    _buildRatingFilterTile(5),
                    _buildRatingFilterTile(4),
                    _buildRatingFilterTile(3),
                    _buildRatingFilterTile(2),
                    _buildRatingFilterTile(1),

                    const SizedBox(height: defaultPadding * 2),
                  ],
                ),
              ),

              // Footer buttons
              Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          productProvider.clearFilters();
                          Navigator.pop(context);
                        },
                        child: const Text("Clear All"),
                      ),
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          productProvider.applyFilters(
                            min: _priceRange.start,
                            max: _priceRange.end,
                            categories: _selectedCategories.toList(),
                            ratings: _selectedRatings.toList(),
                          );
                          Navigator.pop(context);
                        },
                        child: const Text("Apply Filters"),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: defaultPadding / 2),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildCheckboxTile(String label, String category) {
    return CheckboxListTile(
      title: Text(label),
      value: _selectedCategories.contains(category),
      onChanged: (bool? value) {
        setState(() {
          if (value ?? false) {
            _selectedCategories.add(category);
          } else {
            _selectedCategories.remove(category);
          }
        });
      },
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildRatingFilterTile(int rating) {
    return CheckboxListTile(
      title: Row(
        children: [
          ...List.generate(
            5,
            (index) => Icon(
              Icons.star,
              size: 16,
              color: index < rating ? Colors.amber : Colors.grey,
            ),
          ),
          const SizedBox(width: defaultPadding / 2),
          Text("$rating★ & up"),
        ],
      ),
      value: _selectedRatings.contains(rating),
      onChanged: (bool? value) {
        setState(() {
          if (value ?? false) {
            _selectedRatings.add(rating);
          } else {
            _selectedRatings.remove(rating);
          }
        });
      },
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}
