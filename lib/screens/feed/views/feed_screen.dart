import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/feed_provider.dart';
import 'components/stories_row.dart';
import 'components/feed_post_card.dart';
import 'components/trending_section.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<FeedProvider>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FeedProvider>(
      builder: (context, feedProvider, _) {
        return RefreshIndicator(
          onRefresh: () => feedProvider.refresh(),
          color: Theme.of(context).colorScheme.primary,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Stories
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const StoriesRow(),
                    const SizedBox(height: 4),
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      color: Theme.of(context).dividerColor,
                    ),
                  ],
                ),
              ),

              // Trending section
              const SliverToBoxAdapter(child: TrendingSection()),

              // Feed posts header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding, vertical: 8),
                  child: Row(
                    children: [
                      Text(
                        'Your Feed',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const Spacer(),
                      Icon(Icons.swap_vert,
                          size: 18,
                          color: Theme.of(context).colorScheme.outline),
                    ],
                  ),
                ),
              ),

              // Feed posts
              if (feedProvider.feedItems.isEmpty && feedProvider.isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index < feedProvider.feedItems.length) {
                        return FeedPostCard(
                          item: feedProvider.feedItems[index],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                    childCount: feedProvider.feedItems.length,
                  ),
                ),

              // Load more indicator
              if (feedProvider.isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(defaultPadding),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                ),

              // End of feed
              if (!feedProvider.hasMore && feedProvider.feedItems.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(defaultPadding * 2),
                    child: Center(
                      child: Text(
                        "You're all caught up!",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                      ),
                    ),
                  ),
                ),

              // Bottom padding for nav bar
              const SliverToBoxAdapter(
                child: SizedBox(height: defaultPadding),
              ),
            ],
          ),
        );
      },
    );
  }
}
