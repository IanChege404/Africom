class SellerModel {
  final String id;
  final String name;
  final String description;
  final String profileImage;
  final String bannerImage;
  final String location;
  final String country;
  final double rating;
  final int reviewCount;
  final int productCount;
  final int followerCount;
  final int followingCount;
  final double deliverySuccessRate;
  final int avgResponseTimeHours;
  final DateTime joinDate;
  final bool isVerified;
  final List<String> paymentMethods; // mpesa, card, bank transfer, etc
  final String? phoneNumber;
  final String? email;
  final String? website;
  final List<String> operatingHours; // Mon-Fri: 9AM-6PM, etc
  final double averageDeliveryDays;
  final bool acceptsReturns;
  final int returnPolicyDays;

  SellerModel({
    required this.id,
    required this.name,
    required this.description,
    required this.profileImage,
    required this.bannerImage,
    required this.location,
    required this.country,
    required this.rating,
    required this.reviewCount,
    required this.productCount,
    required this.followerCount,
    required this.followingCount,
    required this.deliverySuccessRate,
    required this.avgResponseTimeHours,
    required this.joinDate,
    required this.isVerified,
    required this.paymentMethods,
    this.phoneNumber,
    this.email,
    this.website,
    this.operatingHours = const [],
    this.averageDeliveryDays = 3.0,
    this.acceptsReturns = true,
    this.returnPolicyDays = 14,
  });

  String get yearsInBusiness {
    final years = DateTime.now().difference(joinDate).inDays ~/ 365;
    return years > 0 ? '$years year${years > 1 ? 's' : ''}' : 'New seller';
  }

  String get responseTimeLabel {
    if (avgResponseTimeHours < 1) return '< 1 hour';
    if (avgResponseTimeHours < 24)
      return '${avgResponseTimeHours.toInt()} hours';
    final days = (avgResponseTimeHours / 24).ceil();
    return '$days day${days > 1 ? 's' : ''}';
  }

  bool get isTrustedSeller =>
      rating >= 4.5 && deliverySuccessRate >= 95 && isVerified;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'profileImage': profileImage,
        'bannerImage': bannerImage,
        'location': location,
        'country': country,
        'rating': rating,
        'reviewCount': reviewCount,
        'productCount': productCount,
        'followerCount': followerCount,
        'followingCount': followingCount,
        'deliverySuccessRate': deliverySuccessRate,
        'avgResponseTimeHours': avgResponseTimeHours,
        'joinDate': joinDate.toIso8601String(),
        'isVerified': isVerified,
        'paymentMethods': paymentMethods,
        'phoneNumber': phoneNumber,
        'email': email,
        'website': website,
        'operatingHours': operatingHours,
        'averageDeliveryDays': averageDeliveryDays,
        'acceptsReturns': acceptsReturns,
        'returnPolicyDays': returnPolicyDays,
      };

  factory SellerModel.fromJson(Map<String, dynamic> json) {
    return SellerModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      profileImage: json['profileImage'] as String,
      bannerImage: json['bannerImage'] as String,
      location: json['location'] as String,
      country: json['country'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      productCount: json['productCount'] as int,
      followerCount: json['followerCount'] as int,
      followingCount: json['followingCount'] as int,
      deliverySuccessRate: (json['deliverySuccessRate'] as num).toDouble(),
      avgResponseTimeHours: json['avgResponseTimeHours'] as int,
      joinDate: DateTime.parse(json['joinDate'] as String),
      isVerified: json['isVerified'] as bool,
      paymentMethods: List<String>.from(json['paymentMethods'] as List),
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      operatingHours: List<String>.from(json['operatingHours'] as List? ?? []),
      averageDeliveryDays:
          (json['averageDeliveryDays'] as num?)?.toDouble() ?? 3.0,
      acceptsReturns: json['acceptsReturns'] as bool? ?? true,
      returnPolicyDays: json['returnPolicyDays'] as int? ?? 14,
    );
  }

  SellerModel copyWith({
    String? id,
    String? name,
    String? description,
    String? profileImage,
    String? bannerImage,
    String? location,
    String? country,
    double? rating,
    int? reviewCount,
    int? productCount,
    int? followerCount,
    int? followingCount,
    double? deliverySuccessRate,
    int? avgResponseTimeHours,
    DateTime? joinDate,
    bool? isVerified,
    List<String>? paymentMethods,
    String? phoneNumber,
    String? email,
    String? website,
    List<String>? operatingHours,
    double? averageDeliveryDays,
    bool? acceptsReturns,
    int? returnPolicyDays,
  }) {
    return SellerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      profileImage: profileImage ?? this.profileImage,
      bannerImage: bannerImage ?? this.bannerImage,
      location: location ?? this.location,
      country: country ?? this.country,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      productCount: productCount ?? this.productCount,
      followerCount: followerCount ?? this.followerCount,
      followingCount: followingCount ?? this.followingCount,
      deliverySuccessRate: deliverySuccessRate ?? this.deliverySuccessRate,
      avgResponseTimeHours: avgResponseTimeHours ?? this.avgResponseTimeHours,
      joinDate: joinDate ?? this.joinDate,
      isVerified: isVerified ?? this.isVerified,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      website: website ?? this.website,
      operatingHours: operatingHours ?? this.operatingHours,
      averageDeliveryDays: averageDeliveryDays ?? this.averageDeliveryDays,
      acceptsReturns: acceptsReturns ?? this.acceptsReturns,
      returnPolicyDays: returnPolicyDays ?? this.returnPolicyDays,
    );
  }
}

// Demo sellers for testing
final List<SellerModel> demoSellers = [
  SellerModel(
    id: 'fashion_boutique',
    name: 'Fashion Boutique',
    description:
        'Premium fashion and clothing for all occasions. Quality guaranteed. Fast shipping across Kenya and East Africa.',
    profileImage: 'https://i.imgur.com/5M89G2P.png',
    bannerImage: 'https://i.imgur.com/UM3GdWg.png',
    location: 'Nairobi, Kenya',
    country: 'Kenya',
    rating: 4.8,
    reviewCount: 2450,
    productCount: 156,
    followerCount: 12500,
    followingCount: 45,
    deliverySuccessRate: 98.5,
    avgResponseTimeHours: 2,
    joinDate: DateTime(2020, 3, 15),
    isVerified: true,
    paymentMethods: ['mpesa', 'card', 'bank_transfer'],
    phoneNumber: '+254 712 345678',
    email: 'contact@fashionboutique.co.ke',
    website: 'www.fashionboutique.co.ke',
    operatingHours: [
      'Mon-Fri: 9:00 AM - 6:00 PM',
      'Sat: 10:00 AM - 4:00 PM',
      'Sun: Closed'
    ],
    averageDeliveryDays: 2.5,
    acceptsReturns: true,
    returnPolicyDays: 14,
  ),
  SellerModel(
    id: 'tech_hub',
    name: 'Tech Hub Kenya',
    description:
        'Electronics and gadgets. Original products only. Warranty included on all items.',
    profileImage: 'https://i.imgur.com/Lp0D6k5.png',
    bannerImage: 'https://i.imgur.com/3mSE5sN.png',
    location: 'Westlands, Nairobi',
    country: 'Kenya',
    rating: 4.7,
    reviewCount: 1890,
    productCount: 234,
    followerCount: 8900,
    followingCount: 32,
    deliverySuccessRate: 97.2,
    avgResponseTimeHours: 3,
    joinDate: DateTime(2019, 7, 22),
    isVerified: true,
    paymentMethods: ['mpesa', 'card', 'bank_transfer', 'airtel_money'],
    phoneNumber: '+254 723 456789',
    email: 'support@techhubke.com',
    website: 'www.techhubke.com',
    operatingHours: [
      'Mon-Fri: 8:30 AM - 7:00 PM',
      'Sat: 9:00 AM - 5:00 PM',
      'Sun: 10:00 AM - 3:00 PM'
    ],
    averageDeliveryDays: 1.5,
    acceptsReturns: true,
    returnPolicyDays: 30,
  ),
  SellerModel(
    id: 'home_essentials',
    name: 'Home Essentials Plus',
    description:
        'Home decor, furniture, and kitchen essentials. Transform your space affordably.',
    profileImage: 'https://i.imgur.com/tXyOMMG.png',
    bannerImage: 'https://i.imgur.com/h2LqppX.png',
    location: 'Kilimani, Nairobi',
    country: 'Kenya',
    rating: 4.6,
    reviewCount: 1250,
    productCount: 89,
    followerCount: 5600,
    followingCount: 28,
    deliverySuccessRate: 96.8,
    avgResponseTimeHours: 4,
    joinDate: DateTime(2021, 1, 10),
    isVerified: true,
    paymentMethods: ['mpesa', 'card'],
    phoneNumber: '+254 734 567890',
    email: 'info@homeessentialsplus.ke',
    operatingHours: ['Mon-Sun: 9:00 AM - 5:00 PM'],
    averageDeliveryDays: 3.0,
    acceptsReturns: true,
    returnPolicyDays: 21,
  ),
  SellerModel(
    id: 'beauty_glow',
    name: 'Beauty & Glow',
    description:
        'Cosmetics, skincare, and beauty products. Authentic brands. Expert beauty advice available.',
    profileImage: 'https://i.imgur.com/dbbT6PA.png',
    bannerImage: 'https://i.imgur.com/7fSxC7k.png',
    location: 'Parklands, Nairobi',
    country: 'Kenya',
    rating: 4.9,
    reviewCount: 3120,
    productCount: 198,
    followerCount: 18700,
    followingCount: 56,
    deliverySuccessRate: 99.1,
    avgResponseTimeHours: 1,
    joinDate: DateTime(2019, 11, 5),
    isVerified: true,
    paymentMethods: ['mpesa', 'card', 'bank_transfer'],
    phoneNumber: '+254 745 678901',
    email: 'hello@beautyglow.co.ke',
    website: 'www.beautyglow.co.ke',
    operatingHours: [
      'Mon-Fri: 8:00 AM - 8:00 PM',
      'Sat: 9:00 AM - 6:00 PM',
      'Sun: 10:00 AM - 5:00 PM'
    ],
    averageDeliveryDays: 2.0,
    acceptsReturns: true,
    returnPolicyDays: 7,
  ),
  SellerModel(
    id: 'sports_arena',
    name: 'Sports Arena',
    description:
        'Athletic wear, sports equipment, and fitness gear. Performance guaranteed.',
    profileImage: 'https://i.imgur.com/pXnYE9Q.png',
    bannerImage: 'https://i.imgur.com/V1MXgfa.png',
    location: 'Upper Hill, Nairobi',
    country: 'Kenya',
    rating: 4.5,
    reviewCount: 890,
    productCount: 145,
    followerCount: 7200,
    followingCount: 38,
    deliverySuccessRate: 95.4,
    avgResponseTimeHours: 5,
    joinDate: DateTime(2020, 6, 12),
    isVerified: false,
    paymentMethods: ['mpesa', 'card'],
    phoneNumber: '+254 756 789012',
    operatingHours: ['Mon-Sun: 10:00 AM - 6:00 PM'],
    averageDeliveryDays: 3.5,
    acceptsReturns: true,
    returnPolicyDays: 10,
  ),
];

SellerModel? getSellerById(String sellerId) {
  try {
    return demoSellers.firstWhere((seller) => seller.id == sellerId);
  } catch (e) {
    return null;
  }
}
