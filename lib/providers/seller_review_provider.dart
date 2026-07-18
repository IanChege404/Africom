import 'package:flutter/foundation.dart';
import 'package:afri_commerce/models/seller_review_model.dart';

class SellerReviewProvider extends ChangeNotifier {
  List<SellerReviewModel> _reviews = [];
  bool _isLoading = false;
  String? _error;

  List<SellerReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> getSellerReviews(String sellerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _reviews = [
        SellerReviewModel(
          id: 'rev_001',
          sellerId: sellerId,
          buyerId: 'buyer_001',
          buyerName: 'John Doe',
          buyerAvatar: 'https://i.imgur.com/dbbT6PA.png',
          rating: 5,
          title: 'Excellent seller!',
          review: 'Fast shipping and great quality products. Would buy again!',
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          verifiedPurchase: true,
          helpfulCount: 24,
          photos: ['https://i.imgur.com/tXyOMMG.png'],
        ),
        SellerReviewModel(
          id: 'rev_002',
          sellerId: sellerId,
          buyerId: 'buyer_002',
          buyerName: 'Jane Smith',
          buyerAvatar: 'https://i.imgur.com/7fSxC7k.png',
          rating: 4,
          title: 'Good experience',
          review: 'Product arrived on time. Packaging could be better.',
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
          verifiedPurchase: true,
          helpfulCount: 12,
        ),
        SellerReviewModel(
          id: 'rev_003',
          sellerId: sellerId,
          buyerId: 'buyer_003',
          buyerName: 'Mike Johnson',
          buyerAvatar: 'https://i.imgur.com/pXnYE9Q.png',
          rating: 5,
          title: 'Highly recommended',
          review: 'Best prices in town and great customer service.',
          createdAt: DateTime.now().subtract(const Duration(days: 15)),
          verifiedPurchase: true,
          helpfulCount: 45,
        ),
      ];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitReview(SellerReviewModel review) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _reviews.insert(0, review);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteReview(String reviewId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));

      _reviews.removeWhere((r) => r.id == reviewId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  double getAverageRating(String sellerId) {
    if (_reviews.isEmpty) return 0;
    final total = _reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / _reviews.length;
  }

  int getRatingCount(String sellerId, int rating) {
    return _reviews.where((r) => r.rating == rating).length;
  }

  Future<void> markHelpful(String reviewId) async {
    try {
      final index = _reviews.indexWhere((r) => r.id == reviewId);
      if (index >= 0) {
        _reviews[index] = _reviews[index].copyWith(
          helpfulCount: _reviews[index].helpfulCount + 1,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
