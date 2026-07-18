/// Product-specific mock review data, used by both [ReviewsScreen] (read)
/// and [AddReviewScreen] (write) so a submitted review actually shows up.
library;

import 'package:afri_commerce/models/review_model.dart';

/// Map of productId -> list of reviews for that product
final Map<String, List<ReviewModel>> productReviews = {
  'lipsy_london_mountain_warehouse_for_women_42000_26': [
    ReviewModel(
      id: 'review_1',
      productId: 'lipsy_london_mountain_warehouse_for_women_42000_26',
      reviewer: 'Sarah M.',
      avatar: 'https://i.imgur.com/RYm3Zow.png',
      rating: 5,
      date: '2 days ago',
      title: 'Amazing quality!',
      review:
          'Exactly what I was looking for. The product arrived quickly and is even better than in the photos. Highly recommend!',
      helpful: 24,
      verified: true,
    ),
    ReviewModel(
      id: 'review_2',
      productId: 'lipsy_london_mountain_warehouse_for_women_42000_26',
      reviewer: 'John D.',
      avatar: 'https://i.imgur.com/kEn8Zw0.png',
      rating: 4,
      date: '1 week ago',
      title: 'Good, but slightly oversized',
      review:
          'Good quality product. However, it runs a bit large. Size down if you prefer a snug fit.',
      helpful: 15,
      verified: true,
    ),
    ReviewModel(
      id: 'review_3',
      productId: 'lipsy_london_mountain_warehouse_for_women_42000_26',
      reviewer: 'Emma L.',
      avatar: 'https://i.imgur.com/l0E4GyF.png',
      rating: 5,
      date: '2 weeks ago',
      title: 'Perfect!',
      review: 'Love it! Great value for money. Will definitely buy again.',
      helpful: 31,
      verified: true,
    ),
  ],
  'default': [
    ReviewModel(
      id: 'review_default_1',
      productId: 'default',
      reviewer: 'Michael T.',
      avatar: 'https://i.imgur.com/K9fGvL1.png',
      rating: 3,
      date: '3 weeks ago',
      title: 'Average',
      review:
          'It\'s okay. Not bad, but not amazing either. Works as described.',
      helpful: 8,
      verified: false,
    ),
    ReviewModel(
      id: 'review_default_2',
      productId: 'default',
      reviewer: 'Jessica R.',
      avatar: 'https://i.imgur.com/O2pZ5k6.png',
      rating: 5,
      date: '1 month ago',
      title: 'Exceeded expectations',
      review:
          'Super happy with this purchase. The customer service was also very helpful.',
      helpful: 42,
      verified: true,
    ),
    ReviewModel(
      id: 'review_default_3',
      productId: 'default',
      reviewer: 'Alex K.',
      avatar: 'https://i.imgur.com/L8K2wN3.png',
      rating: 4,
      date: '2 weeks ago',
      title: 'Good value',
      review: 'Decent product for the price. Shipping was fast.',
      helpful: 12,
      verified: true,
    ),
  ],
};

/// Get reviews for a specific product
List<ReviewModel> getReviewsForProduct(String productId) {
  return productReviews[productId] ?? productReviews['default'] ?? [];
}

/// Add a new review (for demo purposes)
void addReviewForProduct(ReviewModel review) {
  if (!productReviews.containsKey(review.productId)) {
    productReviews[review.productId] = [];
  }
  productReviews[review.productId]!.insert(0, review);
}
