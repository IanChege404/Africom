import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/product_provider.dart';

class SearchHistoryScreen extends StatelessWidget {
  const SearchHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final recent = productProvider.recentSearches;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Search History'),
            centerTitle: true,
            actions: [
              if (recent.isNotEmpty)
                TextButton(
                  onPressed: productProvider.clearRecentSearches,
                  child: const Text('Clear all'),
                ),
            ],
          ),
          body: recent.isEmpty
              ? AfriEmptyState(
                  icon: Icons.history,
                  title: 'No recent searches',
                  subtitle: 'Searches you make will show up here.',
                  ctaText: 'Start Searching',
                  onCtaPressed: () => context.push('/search'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(defaultPadding),
                  itemCount: recent.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: defaultPadding / 2),
                  itemBuilder: (context, index) {
                    final query = recent[index];
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                        side: BorderSide(color: Theme.of(context).dividerColor),
                      ),
                      leading: const Icon(Icons.history),
                      title: Text(query),
                      trailing: const Icon(Icons.north_west, size: 16),
                      onTap: () {
                        productProvider.search(query);
                        context.push('/search');
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}
