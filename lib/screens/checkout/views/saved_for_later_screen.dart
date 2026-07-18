import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';
import 'package:afri_commerce/components/network_image_with_loader.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/models/cart_item_model.dart';

class SavedForLaterScreen extends StatelessWidget {
  const SavedForLaterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        if (cartProvider.savedForLater.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Saved for Later'),
              centerTitle: true,
            ),
            body: const AfriEmptyState(
              title: 'No saved items',
              subtitle: 'Save items to view them here later',
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title:
                Text('Saved for Later (${cartProvider.savedForLater.length})'),
            centerTitle: true,
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(defaultPadding),
            itemCount: cartProvider.savedForLater.length,
            itemBuilder: (context, index) {
              final item = cartProvider.savedForLater[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: defaultPadding),
                child: Slidable(
                  key: Key(item.id),
                  endActionPane: ActionPane(
                    motion: const ScrollMotion(),
                    dismissible: DismissiblePane(
                      onDismissed: () {
                        cartProvider.removeSavedItem(item.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Item removed')),
                        );
                      },
                    ),
                    children: [
                      SlidableAction(
                        onPressed: (context) {
                          cartProvider.removeSavedItem(item.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Item removed')),
                          );
                        },
                        backgroundColor: Theme.of(context).colorScheme.error,
                        foregroundColor: Colors.white,
                        icon: Icons.delete_outline,
                        label: 'Delete',
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: NetworkImageWithLoader(
                            item.image,
                            radius: defaultBorderRadious,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: defaultPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: Theme.of(context).textTheme.titleMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: defaultPadding / 4),
                              if (item.size != null || item.color != null)
                                Text(
                                  [
                                    if (item.size != null) 'Size: ${item.size}',
                                    if (item.color != null)
                                      'Color: ${item.color}',
                                  ].join(' • '),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              const SizedBox(height: defaultPadding / 2),
                              Text(
                                'KES ${item.price.toStringAsFixed(2)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: defaultPadding / 2),
                              ElevatedButton(
                                onPressed: () {
                                  cartProvider.moveFromSavedToCart(item.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Added to cart'),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: defaultPadding,
                                    vertical: 8,
                                  ),
                                ),
                                child: const Text('Add to Cart'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
