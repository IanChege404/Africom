import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/models/feed_item_model.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/providers/feed_provider.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/components/network_image_with_loader.dart';

class FeedPostCard extends StatelessWidget {
  final FeedItemModel item;

  const FeedPostCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final seller = item.seller;
    final feedProvider = context.watch<FeedProvider>();
    final displayPrice = item.product.priceAfetDiscount ?? item.product.price;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Shop header
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: defaultPadding, vertical: 8),
          child: GestureDetector(
            onTap: () {
              if (seller != null) {
                context.push('/shop/${seller.id}');
              }
            },
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage:
                      seller != null ? NetworkImage(seller.profileImage) : null,
                  child:
                      seller == null ? const Icon(Icons.store, size: 18) : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            seller?.name ?? 'Shop',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          if (seller?.isVerified == true) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.verified,
                              size: 14,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        _timeAgo(item.timestamp),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _showPostOptions(context);
                  },
                  icon: const Icon(Icons.more_horiz, size: 20),
                ),
              ],
            ),
          ),
        ),

        // Product image
        GestureDetector(
          onTap: () {
            final productId =
                context.read<ProductProvider>().getProductId(item.product);
            context.push('/product-details/$productId');
          },
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                NetworkImageWithLoader(
                  item.product.image,
                  radius: 0,
                ),
                if (item.product.dicountpercent != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: errorColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${item.product.dicountpercent}% OFF',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Action buttons
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: defaultPadding / 2, vertical: 4),
          child: Row(
            children: [
              _ActionBtn(
                icon: item.isLiked ? Icons.favorite : Icons.favorite_border,
                color: item.isLiked ? errorColor : null,
                onTap: () {
                  HapticFeedback.lightImpact();
                  feedProvider.toggleLike(item.id);
                },
              ),
              _ActionBtn(
                icon: Icons.chat_bubble_outline,
                onTap: () {},
              ),
              _ActionBtn(
                icon: Icons.share_outlined,
                onTap: () {},
              ),
              const Spacer(),
              _ActionBtn(
                icon: item.isSaved ? Icons.bookmark : Icons.bookmark_border,
                color:
                    item.isSaved ? Theme.of(context).colorScheme.primary : null,
                onTap: () {
                  HapticFeedback.lightImpact();
                  feedProvider.toggleSave(item.id);
                },
              ),
            ],
          ),
        ),

        // Likes count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Text(
            '${item.likes} likes',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),

        // Caption
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: defaultPadding, vertical: 4),
          child: RichText(
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: Theme.of(context).textTheme.bodySmall,
              children: [
                TextSpan(
                  text: '${seller?.name.split(' ').first ?? 'Shop'} ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: item.caption),
              ],
            ),
          ),
        ),

        // Product info + price + add to cart
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: defaultPadding, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    final productId = context
                        .read<ProductProvider>()
                        .getProductId(item.product);
                    context.push('/product-details/$productId');
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            'KES ${displayPrice.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          if (item.product.priceAfetDiscount != null) ...[
                            const SizedBox(width: 6),
                            Text(
                              'KES ${item.product.price.toStringAsFixed(0)}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.outline,
                                fontSize: 12,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Add ${item.product.title} to cart',
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    final productId = context
                        .read<ProductProvider>()
                        .getProductId(item.product);
                    context.read<CartProvider>().addItem(
                          CartItem(
                            id: 'cart_${DateTime.now().millisecondsSinceEpoch}',
                            productId: productId,
                            name: item.product.title,
                            price: displayPrice,
                            image: item.product.image,
                            quantity: 1,
                          ),
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${item.product.title} added to cart'),
                        duration: const Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Add to Cart',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),
        Divider(
          height: 1,
          thickness: 0.5,
          color: Theme.of(context).dividerColor,
        ),
      ],
    );
  }

  String _timeAgo(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  void _showPostOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: const Text('Save post'),
              onTap: () {
                Navigator.pop(context);
                context.read<FeedProvider>().toggleSave(item.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: Text('Follow ${item.seller?.name ?? 'shop'}'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Report post'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.block_outlined),
              title: Text('Hide ${item.seller?.name ?? 'shop'}'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 24,
        color: color ?? Theme.of(context).iconTheme.color,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}
