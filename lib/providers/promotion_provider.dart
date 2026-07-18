import 'package:flutter/foundation.dart';
import 'package:afri_commerce/models/promotion_model.dart';

class PromotionProvider extends ChangeNotifier {
  List<PromotionModel> _promotions = [];
  Map<String, PromotionAnalyticsModel> _analytics = {};
  bool _isLoading = false;
  String? _error;

  List<PromotionModel> get promotions => _promotions;
  Map<String, PromotionAnalyticsModel> get analytics => _analytics;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> getPromotions(String sellerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _promotions = [
        PromotionModel(
          id: 'promo_001',
          sellerId: sellerId,
          title: 'Summer Sale - 30% Off',
          description: 'Get 30% discount on all summer collection items',
          type: PromotionType.percentage,
          discountValue: 30.0,
          minimumPurchaseAmount: 500,
          maximumDiscountAmount: 5000,
          usageLimit: 500,
          usedCount: 245,
          startDate: DateTime.now().subtract(const Duration(days: 10)),
          endDate: DateTime.now().add(const Duration(days: 20)),
          status: PromotionStatus.active,
          bannerImage: 'https://i.imgur.com/tXyOMMG.png',
          appliedCoupons: ['SUMMER30', 'SAVE30'],
          boostedSalesPercent: 45,
          isActive: true,
        ),
        PromotionModel(
          id: 'promo_002',
          sellerId: sellerId,
          title: 'Flash Sale - Limited Time',
          description: 'Buy 2 Get 1 Free on selected items',
          type: PromotionType.bogo,
          discountValue: 33.33,
          usageLimit: 200,
          usedCount: 156,
          startDate: DateTime.now().subtract(const Duration(days: 2)),
          endDate: DateTime.now().add(const Duration(days: 5)),
          status: PromotionStatus.active,
          boostedSalesPercent: 78,
          isActive: true,
        ),
        PromotionModel(
          id: 'promo_003',
          sellerId: sellerId,
          title: 'Bulk Order Discount',
          description: 'Flat 1000 KES off on orders above 10,000 KES',
          type: PromotionType.fixed,
          discountValue: 1000.0,
          minimumPurchaseAmount: 10000,
          usageLimit: 100,
          usedCount: 45,
          startDate: DateTime.now().subtract(const Duration(days: 20)),
          endDate: DateTime.now().add(const Duration(days: 30)),
          status: PromotionStatus.active,
          boostedSalesPercent: 25,
          isActive: true,
        ),
        PromotionModel(
          id: 'promo_004',
          sellerId: sellerId,
          title: 'New Year Sale - 50% Off',
          description: 'Massive discounts on all categories',
          type: PromotionType.percentage,
          discountValue: 50.0,
          usageLimit: 1000,
          usedCount: 0,
          startDate: DateTime.now().add(const Duration(days: 15)),
          endDate: DateTime.now().add(const Duration(days: 45)),
          status: PromotionStatus.scheduled,
          boostedSalesPercent: 0,
          isActive: false,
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

  Future<void> createPromotion(PromotionModel promotion) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 600));

      _promotions.add(promotion);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updatePromotion(PromotionModel promotion) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 600));

      final index = _promotions.indexWhere((p) => p.id == promotion.id);
      if (index >= 0) {
        _promotions[index] = promotion;
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deletePromotion(String promotionId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _promotions.removeWhere((p) => p.id == promotionId);
      _analytics.remove(promotionId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getPromotionAnalytics(String promotionId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 400));

      _analytics[promotionId] = PromotionAnalyticsModel(
        promotionId: promotionId,
        sellerId: 'seller_001',
        totalViews: 5420,
        totalClicks: 1240,
        totalConversions: 245,
        totalRevenue: 125000.0,
        conversionRate: 19.76,
        roas: 8.5,
        dailyClicks: [120, 145, 135, 160, 155, 180, 165],
        dailyRevenue: [
          12000.0,
          14500.0,
          13500.0,
          16000.0,
          15500.0,
          18000.0,
          16500.0
        ],
        topProductIds: ['prod_001', 'prod_002', 'prod_003'],
      );

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  List<PromotionModel> getActivePromotions() {
    return _promotions.where((p) => p.isActive).toList();
  }

  List<PromotionModel> getScheduledPromotions() {
    return _promotions
        .where((p) => p.status == PromotionStatus.scheduled)
        .toList();
  }

  double getTotalDiscountAmount() {
    return _promotions.fold<double>(
      0,
      (sum, p) => sum + (p.discountValue * p.usedCount),
    );
  }

  double getAverageUsageRate() {
    if (_promotions.isEmpty) return 0;
    final totalUsed = _promotions.fold<int>(0, (sum, p) => sum + p.usedCount);
    final totalLimit = _promotions.fold<int>(0, (sum, p) => sum + p.usageLimit);
    return totalLimit > 0 ? (totalUsed / totalLimit) * 100 : 0;
  }

  Future<void> pausePromotion(String promotionId) async {
    try {
      final index = _promotions.indexWhere((p) => p.id == promotionId);
      if (index >= 0) {
        _promotions[index] = _promotions[index].copyWith(
          status: PromotionStatus.paused,
          isActive: false,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> resumePromotion(String promotionId) async {
    try {
      final index = _promotions.indexWhere((p) => p.id == promotionId);
      if (index >= 0) {
        _promotions[index] = _promotions[index].copyWith(
          status: PromotionStatus.active,
          isActive: true,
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
