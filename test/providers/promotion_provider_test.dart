import 'package:flutter_test/flutter_test.dart';
import 'package:afri_commerce/providers/promotion_provider.dart';
import 'package:afri_commerce/models/promotion_model.dart';

void main() {
  group('PromotionProvider', () {
    late PromotionProvider provider;

    setUp(() {
      provider = PromotionProvider();
    });

    test('initializes with empty promotions', () {
      expect(provider.promotions, isEmpty);
    });

    test('loads promotions', () async {
      await provider.getPromotions('seller_001');
      expect(provider.promotions, isNotEmpty);
    });

    test('filters active promotions', () async {
      await provider.getPromotions('seller_001');
      final activePromotions = provider.getActivePromotions();
      expect(activePromotions, isNotEmpty);

      for (final promo in activePromotions) {
        expect(promo.isActive, true);
      }
    });

    test('filters scheduled promotions', () async {
      await provider.getPromotions('seller_001');
      final scheduledPromotions = provider.getScheduledPromotions();

      for (final promo in scheduledPromotions) {
        expect(promo.status, PromotionStatus.scheduled);
      }
    });

    test('creates new promotion', () async {
      await provider.getPromotions('seller_001');
      final initialCount = provider.promotions.length;

      final newPromo = PromotionModel(
        id: 'promo_new',
        sellerId: 'seller_001',
        title: 'New Test Promo',
        description: 'Test promotion',
        type: PromotionType.percentage,
        discountValue: 20.0,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 10)),
        status: PromotionStatus.draft,
      );

      await provider.createPromotion(newPromo);
      expect(provider.promotions.length, initialCount + 1);
    });

    test('calculates total discount amount', () async {
      await provider.getPromotions('seller_001');
      final totalDiscount = provider.getTotalDiscountAmount();
      expect(totalDiscount, greaterThanOrEqualTo(0));
    });

    test('calculates average usage rate', () async {
      await provider.getPromotions('seller_001');
      final usageRate = provider.getAverageUsageRate();
      expect(usageRate, greaterThanOrEqualTo(0));
      expect(usageRate, lessThanOrEqualTo(100));
    });

    test('pauses promotion', () async {
      await provider.getPromotions('seller_001');
      if (provider.promotions.isNotEmpty) {
        final promoId = provider.promotions.first.id;
        await provider.pausePromotion(promoId);

        final promotion =
            provider.promotions.firstWhere((p) => p.id == promoId);
        expect(promotion.status, PromotionStatus.paused);
        expect(promotion.isActive, false);
      }
    });

    test('resumes promotion', () async {
      await provider.getPromotions('seller_001');
      if (provider.promotions.isNotEmpty) {
        final promoId = provider.promotions.first.id;
        await provider.pausePromotion(promoId);
        await provider.resumePromotion(promoId);

        final promotion =
            provider.promotions.firstWhere((p) => p.id == promoId);
        expect(promotion.status, PromotionStatus.active);
        expect(promotion.isActive, true);
      }
    });

    test('gets promotion analytics', () async {
      await provider.getPromotionAnalytics('promo_001');
      expect(provider.analytics['promo_001'], isNotNull);

      final analytics = provider.analytics['promo_001']!;
      expect(analytics.totalViews, greaterThan(0));
      expect(analytics.clickThroughRate, greaterThanOrEqualTo(0));
    });
  });
}
