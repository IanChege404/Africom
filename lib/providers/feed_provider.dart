import 'package:flutter/material.dart';
import 'package:afri_commerce/models/feed_item_model.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/models/seller_model.dart';
import 'package:afri_commerce/database/database_service.dart';

class FeedProvider extends ChangeNotifier {
  List<FeedItemModel> _feedItems = [];
  List<StoryModel> _stories = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _page = 0;
  static const int _pageSize = 10;

  List<FeedItemModel> get feedItems => _feedItems;
  List<StoryModel> get stories => _stories;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;

  FeedProvider() {
    _loadInitialData();
  }

  void _loadInitialData() {
    _stories = _generateMockStories();
    _feedItems = _generateFeedItems(0);
  }

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    _page = 0;
    _hasMore = true;
    _stories = _generateMockStories();
    _feedItems = _generateFeedItems(0);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    _page++;
    final newItems = _generateFeedItems(_page);

    if (newItems.isEmpty || _page >= 4) {
      _hasMore = false;
    } else {
      _feedItems.addAll(newItems);
    }

    _isLoading = false;
    notifyListeners();
  }

  void toggleLike(String feedItemId) {
    final index = _feedItems.indexWhere((item) => item.id == feedItemId);
    if (index == -1) return;

    final item = _feedItems[index];
    _feedItems[index] = item.copyWith(
      isLiked: !item.isLiked,
      likes: item.isLiked ? item.likes - 1 : item.likes + 1,
    );
    notifyListeners();
  }

  void toggleSave(String feedItemId) {
    final index = _feedItems.indexWhere((item) => item.id == feedItemId);
    if (index == -1) return;

    final item = _feedItems[index];
    _feedItems[index] = item.copyWith(isSaved: !item.isSaved);
    notifyListeners();
  }

  void markStoryViewed(String storyId) {
    final index = _stories.indexWhere((s) => s.id == storyId);
    if (index == -1) return;

    _stories[index] = _stories[index].copyWith(viewed: true);
    notifyListeners();
  }

  List<StoryModel> _generateMockStories() {
    return demoSellers.take(5).map((seller) {
      return StoryModel(
        id: 'story_${seller.id}',
        sellerId: seller.id,
        imageUrl: seller.bannerImage,
        viewed: false,
        timestamp: DateTime.now().subtract(
          Duration(minutes: demoSellers.indexOf(seller) * 15),
        ),
      );
    }).toList();
  }

  List<FeedItemModel> _generateFeedItems(int page) {
    // Read products from database
    List<ProductModel> products;
    try {
      final dbMaps = DatabaseService.getAllProducts();
      products = dbMaps.map((m) => ProductModel.fromJson(m)).toList();
    } catch (e) {
      products = [...demoPopularProducts, ...demoBestSellersProducts];
    }

    final sellers = demoSellers;

    final captions = [
      'New collection just dropped! Check out these amazing deals.',
      'Trending now across Nairobi. Limited stock available.',
      'Customer favorite! Over 500+ happy customers.',
      'Perfect for the season. Free delivery on orders over KES 2000.',
      'Just restocked! Don\'t miss out on this bestseller.',
      'Style meets affordability. Shop the look now.',
      'Flash deal ending soon! Grab yours before it\'s gone.',
      'Top rated by our community. 4.8★ average rating.',
      'New arrival alert! Be the first to rock this.',
      'Back by popular demand. Limited quantities available.',
    ];

    final start = page * _pageSize;
    final end = (start + _pageSize).clamp(0, products.length);

    if (start >= products.length) return [];

    final items = <FeedItemModel>[];
    for (int i = start; i < end; i++) {
      final product = products[i % products.length];
      final seller = sellers[i % sellers.length];
      final caption = captions[i % captions.length];

      items.add(FeedItemModel(
        id: 'feed_${page}_$i',
        sellerId: seller.id,
        product: product,
        caption: caption,
        likes: 50 + (i * 23) % 500,
        comments: 5 + (i * 7) % 80,
        shares: 2 + (i * 3) % 30,
        timestamp: DateTime.now().subtract(Duration(hours: i + page * 10)),
      ));
    }
    return items;
  }
}
