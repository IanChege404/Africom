import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/models/seller_model.dart';

class StoryModel {
  final String id;
  final String sellerId;
  final String imageUrl;
  final bool viewed;
  final DateTime timestamp;

  StoryModel({
    required this.id,
    required this.sellerId,
    required this.imageUrl,
    this.viewed = false,
    required this.timestamp,
  });

  SellerModel? get seller => getSellerById(sellerId);

  StoryModel copyWith({bool? viewed}) {
    return StoryModel(
      id: id,
      sellerId: sellerId,
      imageUrl: imageUrl,
      viewed: viewed ?? this.viewed,
      timestamp: timestamp,
    );
  }
}

class FeedItemModel {
  final String id;
  final String sellerId;
  final ProductModel product;
  final String caption;
  final int likes;
  final int comments;
  final int shares;
  final bool isLiked;
  final bool isSaved;
  final DateTime timestamp;

  FeedItemModel({
    required this.id,
    required this.sellerId,
    required this.product,
    required this.caption,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.isLiked = false,
    this.isSaved = false,
    required this.timestamp,
  });

  FeedItemModel copyWith({
    int? likes,
    int? comments,
    int? shares,
    bool? isLiked,
    bool? isSaved,
  }) {
    return FeedItemModel(
      id: id,
      sellerId: sellerId,
      product: product,
      caption: caption,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      timestamp: timestamp,
    );
  }

  SellerModel? get seller => getSellerById(sellerId);
}
