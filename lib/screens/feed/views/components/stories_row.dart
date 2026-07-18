import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/feed_item_model.dart';
import 'package:afri_commerce/models/seller_model.dart';
import 'package:afri_commerce/providers/feed_provider.dart';

class StoriesRow extends StatelessWidget {
  const StoriesRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FeedProvider>(
      builder: (context, feedProvider, _) {
        final stories = feedProvider.stories;

        return SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            itemCount: stories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final story = stories[index];
              final seller = story.seller;
              if (seller == null) return const SizedBox.shrink();

              return _StoryItem(
                story: story,
                seller: seller,
                onTap: () {
                  feedProvider.markStoryViewed(story.id);
                  _showStoryPreview(context, story, seller);
                },
              );
            },
          ),
        );
      },
    );
  }

  void _showStoryPreview(
      BuildContext context, StoryModel story, SellerModel seller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(seller.profileImage),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            seller.name,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            seller.location,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.network(
                    story.imageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: const Center(
                        child: Icon(Icons.store, size: 64),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  final StoryModel story;
  final SellerModel seller;
  final VoidCallback onTap;

  const _StoryItem({
    required this.story,
    required this.seller,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: story.viewed
                    ? null
                    : const LinearGradient(
                        colors: [Color(0xFFC8442A), Color(0xFFE8956A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                border: story.viewed
                    ? Border.all(
                        color: Theme.of(context).dividerColor,
                        width: 2,
                      )
                    : null,
              ),
              child: CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(seller.profileImage),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              seller.name.split(' ').first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
