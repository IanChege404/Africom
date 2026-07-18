// For demo only
import 'package:afri_commerce/constants.dart';

class ProductModel {
  final String id;
  final String image, brandName, title;
  final double price;
  final double? priceAfetDiscount;
  final int? dicountpercent;
  final String? sellerId;
  final String? sellerName;
  final String? description;
  final int? stock;
  final double? rating;
  final int? reviewCount;
  final String? category;
  final List<String>? images;

  ProductModel({
    required this.id,
    required this.image,
    required this.brandName,
    required this.title,
    required this.price,
    this.priceAfetDiscount,
    this.dicountpercent,
    this.sellerId,
    this.sellerName,
    this.description,
    this.stock,
    this.rating,
    this.reviewCount,
    this.category,
    this.images,
  });

  ProductModel copyWith({
    String? id,
    String? image,
    String? brandName,
    String? title,
    double? price,
    double? priceAfetDiscount,
    int? dicountpercent,
    String? sellerId,
    String? sellerName,
    String? description,
    int? stock,
    double? rating,
    int? reviewCount,
    String? category,
    List<String>? images,
  }) {
    return ProductModel(
      id: id ?? this.id,
      image: image ?? this.image,
      brandName: brandName ?? this.brandName,
      title: title ?? this.title,
      price: price ?? this.price,
      priceAfetDiscount: priceAfetDiscount ?? this.priceAfetDiscount,
      dicountpercent: dicountpercent ?? this.dicountpercent,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      description: description ?? this.description,
      stock: stock ?? this.stock,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      category: category ?? this.category,
      images: images ?? this.images,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'image': image,
        'brandName': brandName,
        'title': title,
        'price': price,
        'priceAfetDiscount': priceAfetDiscount,
        'dicountpercent': dicountpercent,
        'sellerId': sellerId,
        'sellerName': sellerName,
        'description': description,
        'stock': stock,
        'rating': rating,
        'reviewCount': reviewCount,
        'category': category,
        'images': images,
      };

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      image: json['image'] as String,
      brandName: json['brandName'] as String,
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      priceAfetDiscount: (json['priceAfetDiscount'] as num?)?.toDouble(),
      dicountpercent: json['dicountpercent'] as int?,
      sellerId: json['sellerId'] as String?,
      sellerName: json['sellerName'] as String?,
      description: json['description'] as String?,
      stock: json['stock'] as int?,
      rating: (json['rating'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'] as int?,
      category: json['category'] as String?,
      images: json['images'] != null
          ? List<String>.from(json['images'] as List)
          : null,
    );
  }
}

List<ProductModel> demoPopularProducts = [
  ProductModel(
    id: 'prod_001',
    image: productDemoImg1,
    title: "Mountain Warehouse for Women",
    brandName: "Lipsy london",
    price: 540,
    priceAfetDiscount: 420,
    dicountpercent: 20,
    sellerId: 'fashion_boutique',
    sellerName: 'Fashion Boutique',
    stock: 45,
    rating: 4.7,
    reviewCount: 234,
  ),
  ProductModel(
    id: 'prod_002',
    image: productDemoImg4,
    title: "Premium Leather Handbag",
    brandName: "Lipsy london",
    price: 800,
    sellerId: 'fashion_boutique',
    sellerName: 'Fashion Boutique',
    stock: 32,
    rating: 4.8,
    reviewCount: 156,
  ),
  ProductModel(
    id: 'prod_003',
    image: productDemoImg5,
    title: "FS - Nike Air Max 270 Really React",
    brandName: "Lipsy london",
    price: 650.62,
    priceAfetDiscount: 390.36,
    dicountpercent: 40,
    sellerId: 'sports_arena',
    sellerName: 'Sports Arena',
    stock: 28,
    rating: 4.5,
    reviewCount: 189,
  ),
  ProductModel(
    id: 'prod_004',
    image: productDemoImg6,
    title: "Green Poplin Ruched Front",
    brandName: "Lipsy london",
    price: 1264,
    priceAfetDiscount: 1200.8,
    dicountpercent: 5,
    sellerId: 'fashion_boutique',
    sellerName: 'Fashion Boutique',
    stock: 15,
    rating: 4.9,
    reviewCount: 98,
  ),
  ProductModel(
    id: 'prod_005',
    image: "https://i.imgur.com/tXyOMMG.png",
    title: "Green Poplin Ruched Front",
    brandName: "Lipsy london",
    price: 650.62,
    priceAfetDiscount: 390.36,
    dicountpercent: 40,
    sellerId: 'home_essentials',
    sellerName: 'Home Essentials Plus',
    stock: 52,
    rating: 4.6,
    reviewCount: 145,
  ),
  ProductModel(
    id: 'prod_006',
    image: "https://i.imgur.com/h2LqppX.png",
    title: "white satin corset top",
    brandName: "Lipsy london",
    price: 1264,
    priceAfetDiscount: 1200.8,
    dicountpercent: 5,
    sellerId: 'beauty_glow',
    sellerName: 'Beauty & Glow',
    stock: 38,
    rating: 4.8,
    reviewCount: 267,
  ),
];
List<ProductModel> demoFlashSaleProducts = [
  ProductModel(
    id: 'flash_001',
    image: productDemoImg5,
    title: "FS - Nike Air Max 270 Really React",
    brandName: "Lipsy london",
    price: 650.62,
    priceAfetDiscount: 390.36,
    dicountpercent: 40,
  ),
  ProductModel(
    id: 'flash_002',
    image: productDemoImg6,
    title: "Green Poplin Ruched Front",
    brandName: "Lipsy london",
    price: 1264,
    priceAfetDiscount: 1200.8,
    dicountpercent: 5,
  ),
  ProductModel(
    id: 'flash_003',
    image: productDemoImg4,
    title: "Premium Leather Handbag",
    brandName: "Lipsy london",
    price: 800,
    priceAfetDiscount: 680,
    dicountpercent: 15,
  ),
];
List<ProductModel> demoBestSellersProducts = [
  ProductModel(
    id: 'best_001',
    image: "https://i.imgur.com/tXyOMMG.png",
    title: "Green Poplin Ruched Front",
    brandName: "Lipsy london",
    price: 650.62,
    priceAfetDiscount: 390.36,
    dicountpercent: 40,
  ),
  ProductModel(
    id: 'best_002',
    image: "https://i.imgur.com/h2LqppX.png",
    title: "white satin corset top",
    brandName: "Lipsy london",
    price: 1264,
    priceAfetDiscount: 1200.8,
    dicountpercent: 5,
  ),
  ProductModel(
    id: 'best_003',
    image: productDemoImg4,
    title: "Premium Leather Handbag",
    brandName: "Lipsy london",
    price: 800,
    priceAfetDiscount: 680,
    dicountpercent: 15,
  ),
];
List<ProductModel> kidsProducts = [
  ProductModel(
    id: 'kids_001',
    image: "https://i.imgur.com/dbbT6PA.png",
    title: "Green Poplin Ruched Front",
    brandName: "Lipsy london",
    price: 650.62,
    priceAfetDiscount: 590.36,
    dicountpercent: 24,
  ),
  ProductModel(
    id: 'kids_002',
    image: "https://i.imgur.com/7fSxC7k.png",
    title: "Printed Sleeveless Tiered Swing Dress",
    brandName: "Lipsy london",
    price: 650.62,
  ),
  ProductModel(
    id: 'kids_003',
    image: "https://i.imgur.com/pXnYE9Q.png",
    title: "Ruffle-Sleeve Ponte-Knit Sheath ",
    brandName: "Lipsy london",
    price: 400,
  ),
  ProductModel(
    id: 'kids_004',
    image: "https://i.imgur.com/V1MXgfa.png",
    title: "Kids Casual Sneakers",
    brandName: "Lipsy london",
    price: 400,
    priceAfetDiscount: 360,
    dicountpercent: 20,
  ),
  ProductModel(
    id: 'kids_005',
    image: "https://i.imgur.com/8gvE5Ss.png",
    title: "Printed Sleeveless Tiered Swing Dress",
    brandName: "Lipsy london",
    price: 654,
  ),
  ProductModel(
    id: 'kids_006',
    image: "https://i.imgur.com/cBvB5YB.png",
    title: "Premium Leather Handbag",
    brandName: "Lipsy london",
    price: 250,
  ),
];
