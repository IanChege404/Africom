class SellerReviewModel {
  final String id;
  final String sellerId;
  final String buyerId;
  final String buyerName;
  final String buyerAvatar;
  final int rating;
  final String title;
  final String review;
  final DateTime createdAt;
  final List<String> photos;
  final bool verifiedPurchase;
  final int helpfulCount;
  final int unhelpfulCount;
  final String? orderId;

  SellerReviewModel({
    required this.id,
    required this.sellerId,
    required this.buyerId,
    required this.buyerName,
    required this.buyerAvatar,
    required this.rating,
    required this.title,
    required this.review,
    required this.createdAt,
    this.photos = const [],
    this.verifiedPurchase = false,
    this.helpfulCount = 0,
    this.unhelpfulCount = 0,
    this.orderId,
  });

  SellerReviewModel copyWith({
    String? id,
    String? sellerId,
    String? buyerId,
    String? buyerName,
    String? buyerAvatar,
    int? rating,
    String? title,
    String? review,
    DateTime? createdAt,
    List<String>? photos,
    bool? verifiedPurchase,
    int? helpfulCount,
    int? unhelpfulCount,
    String? orderId,
  }) {
    return SellerReviewModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      buyerId: buyerId ?? this.buyerId,
      buyerName: buyerName ?? this.buyerName,
      buyerAvatar: buyerAvatar ?? this.buyerAvatar,
      rating: rating ?? this.rating,
      title: title ?? this.title,
      review: review ?? this.review,
      createdAt: createdAt ?? this.createdAt,
      photos: photos ?? this.photos,
      verifiedPurchase: verifiedPurchase ?? this.verifiedPurchase,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      unhelpfulCount: unhelpfulCount ?? this.unhelpfulCount,
      orderId: orderId ?? this.orderId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sellerId': sellerId,
        'buyerId': buyerId,
        'buyerName': buyerName,
        'buyerAvatar': buyerAvatar,
        'rating': rating,
        'title': title,
        'review': review,
        'createdAt': createdAt.toIso8601String(),
        'photos': photos,
        'verifiedPurchase': verifiedPurchase,
        'helpfulCount': helpfulCount,
        'unhelpfulCount': unhelpfulCount,
        'orderId': orderId,
      };

  factory SellerReviewModel.fromJson(Map<String, dynamic> json) {
    return SellerReviewModel(
      id: json['id'] as String,
      sellerId: json['sellerId'] as String,
      buyerId: json['buyerId'] as String,
      buyerName: json['buyerName'] as String,
      buyerAvatar: json['buyerAvatar'] as String,
      rating: json['rating'] as int,
      title: json['title'] as String,
      review: json['review'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      photos: List<String>.from(json['photos'] as List? ?? []),
      verifiedPurchase: json['verifiedPurchase'] as bool? ?? false,
      helpfulCount: json['helpfulCount'] as int? ?? 0,
      unhelpfulCount: json['unhelpfulCount'] as int? ?? 0,
      orderId: json['orderId'] as String?,
    );
  }
}
