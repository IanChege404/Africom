enum PromotionType { percentage, fixed, bogo, bundle }

enum PromotionStatus { draft, active, scheduled, ended, paused }

class PromotionModel {
  final String id;
  final String sellerId;
  final String title;
  final String description;
  final PromotionType type;
  final double discountValue; // percentage or fixed amount
  final List<String> productIds; // empty means all products
  final int minimumPurchaseAmount;
  final int maximumDiscountAmount; // for percentage discounts
  final int usageLimit;
  final int usedCount;
  final DateTime startDate;
  final DateTime endDate;
  final PromotionStatus status;
  final String? bannerImage;
  final List<String> appliedCoupons; // coupon codes
  final int boostedSalesPercent; // expected sales boost
  final bool isActive;

  PromotionModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.description,
    required this.type,
    required this.discountValue,
    this.productIds = const [],
    this.minimumPurchaseAmount = 0,
    this.maximumDiscountAmount = 0,
    this.usageLimit = 0,
    this.usedCount = 0,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.bannerImage,
    this.appliedCoupons = const [],
    this.boostedSalesPercent = 0,
    this.isActive = false,
  });

  PromotionModel copyWith({
    String? id,
    String? sellerId,
    String? title,
    String? description,
    PromotionType? type,
    double? discountValue,
    List<String>? productIds,
    int? minimumPurchaseAmount,
    int? maximumDiscountAmount,
    int? usageLimit,
    int? usedCount,
    DateTime? startDate,
    DateTime? endDate,
    PromotionStatus? status,
    String? bannerImage,
    List<String>? appliedCoupons,
    int? boostedSalesPercent,
    bool? isActive,
  }) {
    return PromotionModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      discountValue: discountValue ?? this.discountValue,
      productIds: productIds ?? this.productIds,
      minimumPurchaseAmount:
          minimumPurchaseAmount ?? this.minimumPurchaseAmount,
      maximumDiscountAmount:
          maximumDiscountAmount ?? this.maximumDiscountAmount,
      usageLimit: usageLimit ?? this.usageLimit,
      usedCount: usedCount ?? this.usedCount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      bannerImage: bannerImage ?? this.bannerImage,
      appliedCoupons: appliedCoupons ?? this.appliedCoupons,
      boostedSalesPercent: boostedSalesPercent ?? this.boostedSalesPercent,
      isActive: isActive ?? this.isActive,
    );
  }

  bool get isExpired => DateTime.now().isAfter(endDate);
  bool get hasStarted => DateTime.now().isAfter(startDate);
  bool get isFull => usageLimit > 0 && usedCount >= usageLimit;
  double get usagePercentage =>
      usageLimit > 0 ? (usedCount / usageLimit) * 100 : 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sellerId': sellerId,
        'title': title,
        'description': description,
        'type': type.toString().split('.').last,
        'discountValue': discountValue,
        'productIds': productIds,
        'minimumPurchaseAmount': minimumPurchaseAmount,
        'maximumDiscountAmount': maximumDiscountAmount,
        'usageLimit': usageLimit,
        'usedCount': usedCount,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'status': status.toString().split('.').last,
        'bannerImage': bannerImage,
        'appliedCoupons': appliedCoupons,
        'boostedSalesPercent': boostedSalesPercent,
        'isActive': isActive,
      };

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    return PromotionModel(
      id: json['id'] as String,
      sellerId: json['sellerId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      type: PromotionType.values.firstWhere(
        (e) => e.toString().split('.').last == (json['type'] as String),
        orElse: () => PromotionType.percentage,
      ),
      discountValue: (json['discountValue'] as num).toDouble(),
      productIds: List<String>.from(json['productIds'] as List? ?? []),
      minimumPurchaseAmount: json['minimumPurchaseAmount'] as int? ?? 0,
      maximumDiscountAmount: json['maximumDiscountAmount'] as int? ?? 0,
      usageLimit: json['usageLimit'] as int? ?? 0,
      usedCount: json['usedCount'] as int? ?? 0,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      status: PromotionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == (json['status'] as String),
        orElse: () => PromotionStatus.draft,
      ),
      bannerImage: json['bannerImage'] as String?,
      appliedCoupons: List<String>.from(json['appliedCoupons'] as List? ?? []),
      boostedSalesPercent: json['boostedSalesPercent'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? false,
    );
  }
}

class PromotionAnalyticsModel {
  final String promotionId;
  final String sellerId;
  final int totalViews;
  final int totalClicks;
  final int totalConversions;
  final double totalRevenue;
  final double conversionRate;
  final double roas; // Return on ad spend
  final List<int> dailyClicks; // last 7 days
  final List<double> dailyRevenue; // last 7 days
  final List<String> topProductIds;

  PromotionAnalyticsModel({
    required this.promotionId,
    required this.sellerId,
    required this.totalViews,
    required this.totalClicks,
    required this.totalConversions,
    required this.totalRevenue,
    required this.conversionRate,
    required this.roas,
    required this.dailyClicks,
    required this.dailyRevenue,
    required this.topProductIds,
  });

  double get clickThroughRate =>
      totalViews > 0 ? (totalClicks / totalViews) : 0;

  PromotionAnalyticsModel copyWith({
    String? promotionId,
    String? sellerId,
    int? totalViews,
    int? totalClicks,
    int? totalConversions,
    double? totalRevenue,
    double? conversionRate,
    double? roas,
    List<int>? dailyClicks,
    List<double>? dailyRevenue,
    List<String>? topProductIds,
  }) {
    return PromotionAnalyticsModel(
      promotionId: promotionId ?? this.promotionId,
      sellerId: sellerId ?? this.sellerId,
      totalViews: totalViews ?? this.totalViews,
      totalClicks: totalClicks ?? this.totalClicks,
      totalConversions: totalConversions ?? this.totalConversions,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      conversionRate: conversionRate ?? this.conversionRate,
      roas: roas ?? this.roas,
      dailyClicks: dailyClicks ?? this.dailyClicks,
      dailyRevenue: dailyRevenue ?? this.dailyRevenue,
      topProductIds: topProductIds ?? this.topProductIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'promotionId': promotionId,
        'sellerId': sellerId,
        'totalViews': totalViews,
        'totalClicks': totalClicks,
        'totalConversions': totalConversions,
        'totalRevenue': totalRevenue,
        'conversionRate': conversionRate,
        'roas': roas,
        'dailyClicks': dailyClicks,
        'dailyRevenue': dailyRevenue,
        'topProductIds': topProductIds,
      };

  factory PromotionAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return PromotionAnalyticsModel(
      promotionId: json['promotionId'] as String,
      sellerId: json['sellerId'] as String,
      totalViews: json['totalViews'] as int,
      totalClicks: json['totalClicks'] as int,
      totalConversions: json['totalConversions'] as int,
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      conversionRate: (json['conversionRate'] as num).toDouble(),
      roas: (json['roas'] as num).toDouble(),
      dailyClicks: List<int>.from(json['dailyClicks'] as List),
      dailyRevenue: List<double>.from(
        (json['dailyRevenue'] as List).map((v) => (v as num).toDouble()),
      ),
      topProductIds: List<String>.from(json['topProductIds'] as List),
    );
  }
}
