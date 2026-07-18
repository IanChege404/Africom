class CouponModel {
  final String code;
  final String description;
  final double discountPercent; // or discountAmount for fixed discounts
  final bool isPercentage; // true for %, false for fixed amount
  final double? minPurchaseAmount;
  final DateTime? expiryDate;
  final int? maxUses;
  final int? currentUses;

  CouponModel({
    required this.code,
    required this.description,
    required this.discountPercent,
    required this.isPercentage,
    this.minPurchaseAmount,
    this.expiryDate,
    this.maxUses,
    this.currentUses,
  });

  bool get isValid {
    if (expiryDate != null && DateTime.now().isAfter(expiryDate!)) {
      return false;
    }
    if (maxUses != null && currentUses != null && currentUses! >= maxUses!) {
      return false;
    }
    return true;
  }

  bool canApplyTo(double subtotal) {
    if (minPurchaseAmount != null && subtotal < minPurchaseAmount!) {
      return false;
    }
    return isValid;
  }

  double calculateDiscount(double subtotal) {
    if (!canApplyTo(subtotal)) return 0;
    if (isPercentage) {
      return subtotal * (discountPercent / 100);
    }
    return discountPercent;
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'description': description,
        'discountPercent': discountPercent,
        'isPercentage': isPercentage,
        'minPurchaseAmount': minPurchaseAmount,
        'expiryDate': expiryDate?.toIso8601String(),
        'maxUses': maxUses,
        'currentUses': currentUses,
      };

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      code: json['code'] as String,
      description: json['description'] as String,
      discountPercent: (json['discountPercent'] as num).toDouble(),
      isPercentage: json['isPercentage'] as bool,
      minPurchaseAmount: json['minPurchaseAmount'] != null
          ? (json['minPurchaseAmount'] as num).toDouble()
          : null,
      expiryDate: json['expiryDate'] != null
          ? DateTime.parse(json['expiryDate'] as String)
          : null,
      maxUses: json['maxUses'] as int?,
      currentUses: json['currentUses'] as int?,
    );
  }
}

// Available demo coupons
final List<CouponModel> demoCoupons = [
  CouponModel(
    code: 'WELCOME10',
    description: '10% off on first purchase',
    discountPercent: 10,
    isPercentage: true,
    minPurchaseAmount: 100,
  ),
  CouponModel(
    code: 'SAVE20',
    description: '20% discount on orders above 500',
    discountPercent: 20,
    isPercentage: true,
    minPurchaseAmount: 500,
  ),
  CouponModel(
    code: 'SUMMER50',
    description: 'KES 50 off on summer collection',
    discountPercent: 50,
    isPercentage: false,
    minPurchaseAmount: 200,
  ),
  CouponModel(
    code: 'VIPFREE',
    description: 'Free shipping on all orders',
    discountPercent: 200,
    isPercentage: false,
    minPurchaseAmount: 0,
  ),
  CouponModel(
    code: 'BESTDEAL25',
    description: '25% off on selected items',
    discountPercent: 25,
    isPercentage: true,
    minPurchaseAmount: 300,
  ),
];
