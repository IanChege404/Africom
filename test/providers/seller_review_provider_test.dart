import 'package:flutter_test/flutter_test.dart';
import 'package:afri_commerce/providers/seller_review_provider.dart';
import 'package:afri_commerce/models/seller_review_model.dart';

void main() {
  group('SellerReviewProvider', () {
    late SellerReviewProvider provider;

    setUp(() {
      provider = SellerReviewProvider();
    });

    test('initializes with empty reviews', () {
      expect(provider.reviews, isEmpty);
      expect(provider.isLoading, false);
      expect(provider.error, isNull);
    });

    test('loads seller reviews', () async {
      await provider.getSellerReviews('seller_001');
      expect(provider.reviews, isNotEmpty);
      expect(provider.isLoading, false);
    });

    test('calculates average rating correctly', () async {
      await provider.getSellerReviews('seller_001');
      final avgRating = provider.getAverageRating('seller_001');
      expect(avgRating, greaterThan(0));
      expect(avgRating, lessThanOrEqualTo(5));
    });

    test('counts reviews by rating', () async {
      await provider.getSellerReviews('seller_001');
      final count5Stars = provider.getRatingCount('seller_001', 5);
      expect(count5Stars, greaterThanOrEqualTo(0));
    });

    test('adds review successfully', () async {
      await provider.getSellerReviews('seller_001');
      final initialCount = provider.reviews.length;

      final newReview = SellerReviewModel(
        id: 'rev_new',
        sellerId: 'seller_001',
        buyerId: 'buyer_new',
        buyerName: 'New Buyer',
        buyerAvatar: 'https://example.com/avatar.png',
        rating: 4,
        title: 'Good product',
        review: 'Nice product and fast shipping',
        createdAt: DateTime.now(),
      );

      await provider.submitReview(newReview);
      expect(provider.reviews.length, initialCount + 1);
      expect(provider.reviews.first.id, 'rev_new');
    });

    test('marks review as helpful', () async {
      await provider.getSellerReviews('seller_001');
      if (provider.reviews.isNotEmpty) {
        final initialCount = provider.reviews.first.helpfulCount;
        await provider.markHelpful(provider.reviews.first.id);
        expect(
          provider.reviews.first.helpfulCount,
          initialCount + 1,
        );
      }
    });

    test('deletes review successfully', () async {
      await provider.getSellerReviews('seller_001');
      if (provider.reviews.isNotEmpty) {
        final reviewId = provider.reviews.first.id;
        final initialCount = provider.reviews.length;

        await provider.deleteReview(reviewId);
        expect(provider.reviews.length, initialCount - 1);
        expect(
          provider.reviews.any((r) => r.id == reviewId),
          false,
        );
      }
    });

    test('clears error message', () async {
      provider.clearError();
      expect(provider.error, isNull);
    });
  });
}
