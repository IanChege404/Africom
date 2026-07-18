class ReviewModel {
  final String id;
  final String productId;
  final String reviewer;
  final String avatar;
  final int rating;
  final String date;
  final String title;
  final String review;
  final int helpful;
  final bool verified;

  ReviewModel({
    required this.id,
    required this.productId,
    required this.reviewer,
    required this.avatar,
    required this.rating,
    required this.date,
    required this.title,
    required this.review,
    required this.helpful,
    required this.verified,
  });

  ReviewModel copyWith({
    String? id,
    String? productId,
    String? reviewer,
    String? avatar,
    int? rating,
    String? date,
    String? title,
    String? review,
    int? helpful,
    bool? verified,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      reviewer: reviewer ?? this.reviewer,
      avatar: avatar ?? this.avatar,
      rating: rating ?? this.rating,
      date: date ?? this.date,
      title: title ?? this.title,
      review: review ?? this.review,
      helpful: helpful ?? this.helpful,
      verified: verified ?? this.verified,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'reviewer': reviewer,
        'avatar': avatar,
        'rating': rating,
        'date': date,
        'title': title,
        'review': review,
        'helpful': helpful,
        'verified': verified,
      };

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      productId: json['productId'] as String,
      reviewer: json['reviewer'] as String,
      avatar: json['avatar'] as String,
      rating: json['rating'] as int,
      date: json['date'] as String,
      title: json['title'] as String,
      review: json['review'] as String,
      helpful: json['helpful'] as int,
      verified: json['verified'] as bool,
    );
  }
}
