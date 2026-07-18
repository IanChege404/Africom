// Mock providers for SellerProvider, SellerAnalyticsProvider,
// SellerChatProvider, SellerReviewProvider, SellerVerificationProvider and
// UserProfileAdapter.
//
// Same convention as mock_providers_extended.dart / MockCartProvider: each
// mock owns its own state and overrides the base class's public getters and
// data-loading methods with deterministic, synchronous data so tests never
// depend on the real providers' `Future.delayed` calls or on demo/database
// data defined in lib/.

import 'package:afri_commerce/providers/seller_provider.dart';
import 'package:afri_commerce/providers/seller_analytics_provider.dart';
import 'package:afri_commerce/providers/seller_chat_provider.dart';
import 'package:afri_commerce/providers/seller_review_provider.dart';
import 'package:afri_commerce/providers/seller_verification_provider.dart';
import 'package:afri_commerce/providers/user_profile_adapter.dart';
import 'package:afri_commerce/models/seller_model.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/models/chat_message_model.dart';
import 'package:afri_commerce/models/seller_review_model.dart';
import 'package:afri_commerce/models/seller_verification_model.dart';

/// Mock for [SellerProvider]. Uses an in-memory product list instead of the
/// real provider's demo product lists.
class MockSellerProvider extends SellerProvider {
  final List<String> _mockFollowedSellers = [];
  SellerModel? _mockSelectedSeller;

  final List<ProductModel> _mockProducts = [
    ProductModel(
      id: 'mock_prod_1',
      image: 'assets/images/mock1.jpg',
      title: 'Mock Product 1',
      brandName: 'Mock Brand',
      price: 100.0,
    ),
    ProductModel(
      id: 'mock_prod_2',
      image: 'assets/images/mock2.jpg',
      title: 'Mock Product 2',
      brandName: 'Mock Brand',
      price: 200.0,
    ),
  ];

  @override
  List<String> get followedSellers => _mockFollowedSellers;

  @override
  SellerModel? get selectedSeller => _mockSelectedSeller;

  @override
  bool isFollowing(String sellerId) => _mockFollowedSellers.contains(sellerId);

  @override
  void toggleFollowSeller(String sellerId) {
    if (_mockFollowedSellers.contains(sellerId)) {
      _mockFollowedSellers.remove(sellerId);
    } else {
      _mockFollowedSellers.add(sellerId);
    }
    notifyListeners();
  }

  @override
  void selectSeller(SellerModel seller) {
    _mockSelectedSeller = seller;
    notifyListeners();
  }

  @override
  List<ProductModel> getSellerProducts(String sellerId) => _mockProducts;

  @override
  double getSellerAverageRating(String sellerId) =>
      _mockSelectedSeller?.rating ?? 0.0;

  @override
  String getSellerName(String sellerId) =>
      _mockSelectedSeller?.name ?? 'Unknown Seller';

  @override
  void clearSelectedSeller() {
    _mockSelectedSeller = null;
    notifyListeners();
  }
}

/// Mock for [SellerAnalyticsProvider]. Populates fixed analytics without the
/// real provider's `Future.delayed` call.
class MockSellerAnalyticsProvider extends SellerAnalyticsProvider {
  double _mockTotalRevenue = 0;
  double _mockTotalSales = 0;
  int _mockTotalOrders = 0;
  int _mockTotalProducts = 0;
  double _mockAverageOrderValue = 0;
  double _mockConversionRate = 0;
  List<int> _mockDailyOrders = [];
  List<double> _mockDailyRevenue = [];
  List<int> _mockTopProducts = [];
  bool _mockIsLoading = false;

  @override
  double get totalRevenue => _mockTotalRevenue;

  @override
  double get totalSales => _mockTotalSales;

  @override
  int get totalOrders => _mockTotalOrders;

  @override
  int get totalProducts => _mockTotalProducts;

  @override
  double get averageOrderValue => _mockAverageOrderValue;

  @override
  double get conversionRate => _mockConversionRate;

  @override
  List<int> get dailyOrders => _mockDailyOrders;

  @override
  List<double> get dailyRevenue => _mockDailyRevenue;

  @override
  List<int> get topProducts => _mockTopProducts;

  @override
  bool get isLoading => _mockIsLoading;

  @override
  Future<void> getAnalytics(String sellerId, {String period = 'month'}) async {
    _mockIsLoading = true;
    notifyListeners();

    _mockTotalRevenue = 10000.0;
    _mockTotalSales = 12000.0;
    _mockTotalOrders = 20;
    _mockTotalProducts = 15;
    _mockAverageOrderValue = _mockTotalRevenue / _mockTotalOrders;
    _mockConversionRate = 2.5;
    _mockDailyOrders = [2, 3, 1, 4, 2, 3, 5];
    _mockDailyRevenue = [1000, 1500, 500, 2000, 1000, 1500, 2500];
    _mockTopProducts = [1, 2, 3];

    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  double getGrowthRate(String metric) => metric == 'revenue' ? 10.0 : 5.0;

  @override
  int getProductsInStock() => _mockTotalProducts;

  @override
  int getLowStockProducts() => 2;

  @override
  double getCustomerSatisfaction() => 4.5;

  @override
  int getPendingOrders() => 3;

  @override
  int getShippedOrders() => 15;

  @override
  int getCancelledOrders() => 2;

  @override
  Map<String, dynamic> getSalesMetrics() => {
        'totalRevenue': _mockTotalRevenue,
        'totalOrders': _mockTotalOrders,
        'averageOrderValue': _mockAverageOrderValue,
        'conversionRate': _mockConversionRate,
        'growth': 10.0,
      };

  @override
  Map<String, dynamic> getInventoryMetrics() => {
        'totalProducts': _mockTotalProducts,
        'inStock': getProductsInStock(),
        'lowStock': getLowStockProducts(),
        'outOfStock': _mockTotalProducts - getProductsInStock(),
      };

  @override
  Map<String, dynamic> getOrderMetrics() => {
        'pendingOrders': getPendingOrders(),
        'shippedOrders': getShippedOrders(),
        'deliveredOrders':
            _mockTotalOrders - getPendingOrders() - getShippedOrders(),
        'cancelledOrders': getCancelledOrders(),
      };
}

/// Mock for [SellerChatProvider]. Seeds one deterministic conversation.
class MockSellerChatProvider extends SellerChatProvider {
  List<ChatConversationModel> _mockConversations = [];
  ChatConversationModel? _mockCurrentConversation;
  bool _mockIsLoading = false;

  @override
  List<ChatConversationModel> get conversations => _mockConversations;

  @override
  ChatConversationModel? get currentConversation => _mockCurrentConversation;

  @override
  bool get isLoading => _mockIsLoading;

  @override
  Future<void> getConversations(String userId) async {
    _mockIsLoading = true;
    notifyListeners();

    _mockConversations = [
      ChatConversationModel(
        id: 'mock_conv_001',
        sellerId: 'mock_seller_001',
        sellerName: 'Mock Shop',
        buyerId: userId,
        buyerName: 'Mock Buyer',
        lastMessage: 'Hello!',
        lastMessageTime: DateTime(2026, 1, 1),
        unreadCount: 1,
      ),
    ];

    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  Future<void> openConversation(String conversationId) async {
    final conversation =
        _mockConversations.firstWhere((c) => c.id == conversationId);
    final messages = [
      ChatMessageModel(
        id: 'mock_msg_001',
        conversationId: conversationId,
        senderId: conversation.buyerId,
        senderName: conversation.buyerName,
        senderAvatar: 'https://example.com/avatar.png',
        message: 'Hello!',
        timestamp: DateTime(2026, 1, 1),
        isRead: true,
      ),
    ];
    _mockCurrentConversation = conversation.copyWith(messages: messages);
    notifyListeners();
  }

  @override
  Future<void> sendMessage(String conversationId, String message,
      {String? attachmentUrl, String? attachmentType}) async {
    if (_mockCurrentConversation == null) return;

    final newMessage = ChatMessageModel(
      id: 'mock_msg_${_mockCurrentConversation!.messages.length + 1}',
      conversationId: conversationId,
      senderId: 'mock_seller_001',
      senderName: _mockCurrentConversation!.sellerName,
      senderAvatar: 'https://example.com/avatar.png',
      message: message,
      timestamp: DateTime.now(),
      attachmentUrl: attachmentUrl,
      attachmentType: attachmentType,
    );

    final updatedMessages = [
      ..._mockCurrentConversation!.messages,
      newMessage
    ];
    _mockCurrentConversation =
        _mockCurrentConversation!.copyWith(messages: updatedMessages);

    final convIndex =
        _mockConversations.indexWhere((c) => c.id == conversationId);
    if (convIndex >= 0) {
      _mockConversations[convIndex] = _mockConversations[convIndex].copyWith(
        lastMessage: message,
        lastMessageTime: DateTime.now(),
      );
    }
    notifyListeners();
  }

  @override
  Future<void> markConversationAsRead(String conversationId) async {
    final index =
        _mockConversations.indexWhere((c) => c.id == conversationId);
    if (index >= 0) {
      _mockConversations[index] =
          _mockConversations[index].copyWith(unreadCount: 0);
      notifyListeners();
    }
  }

  @override
  int getTotalUnreadCount() =>
      _mockConversations.fold<int>(0, (sum, c) => sum + c.unreadCount);

  @override
  Future<void> deleteConversation(String conversationId) async {
    _mockConversations.removeWhere((c) => c.id == conversationId);
    if (_mockCurrentConversation?.id == conversationId) {
      _mockCurrentConversation = null;
    }
    notifyListeners();
  }
}

/// Mock for [SellerReviewProvider]. Seeds two deterministic reviews.
class MockSellerReviewProvider extends SellerReviewProvider {
  List<SellerReviewModel> _mockReviews = [];
  bool _mockIsLoading = false;

  @override
  List<SellerReviewModel> get reviews => _mockReviews;

  @override
  bool get isLoading => _mockIsLoading;

  @override
  Future<void> getSellerReviews(String sellerId) async {
    _mockIsLoading = true;
    notifyListeners();

    _mockReviews = [
      SellerReviewModel(
        id: 'mock_rev_001',
        sellerId: sellerId,
        buyerId: 'mock_buyer_001',
        buyerName: 'Mock Buyer 1',
        buyerAvatar: 'https://example.com/avatar1.png',
        rating: 5,
        title: 'Great!',
        review: 'Mock review text.',
        createdAt: DateTime(2026, 1, 1),
        verifiedPurchase: true,
        helpfulCount: 3,
      ),
      SellerReviewModel(
        id: 'mock_rev_002',
        sellerId: sellerId,
        buyerId: 'mock_buyer_002',
        buyerName: 'Mock Buyer 2',
        buyerAvatar: 'https://example.com/avatar2.png',
        rating: 3,
        title: 'Okay',
        review: 'Mock review text 2.',
        createdAt: DateTime(2026, 1, 2),
        verifiedPurchase: true,
        helpfulCount: 1,
      ),
    ];

    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  Future<void> submitReview(SellerReviewModel review) async {
    _mockReviews.insert(0, review);
    notifyListeners();
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    _mockReviews.removeWhere((r) => r.id == reviewId);
    notifyListeners();
  }

  @override
  double getAverageRating(String sellerId) {
    if (_mockReviews.isEmpty) return 0;
    final total = _mockReviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / _mockReviews.length;
  }

  @override
  int getRatingCount(String sellerId, int rating) {
    return _mockReviews.where((r) => r.rating == rating).length;
  }

  @override
  Future<void> markHelpful(String reviewId) async {
    final index = _mockReviews.indexWhere((r) => r.id == reviewId);
    if (index >= 0) {
      _mockReviews[index] = _mockReviews[index].copyWith(
        helpfulCount: _mockReviews[index].helpfulCount + 1,
      );
      notifyListeners();
    }
  }
}

/// Mock for [SellerVerificationProvider]. Seeds one approved verification.
class MockSellerVerificationProvider extends SellerVerificationProvider {
  SellerVerificationModel? _mockVerification;
  bool _mockIsLoading = false;

  @override
  SellerVerificationModel? get verification => _mockVerification;

  @override
  List<SellerVerificationModel> get verifications =>
      _mockVerification != null ? [_mockVerification!] : [];

  @override
  bool get isLoading => _mockIsLoading;

  @override
  Future<void> getVerification(String sellerId) async {
    _mockIsLoading = true;
    notifyListeners();

    _mockVerification = SellerVerificationModel(
      id: 'mock_ver_001',
      sellerId: sellerId,
      businessName: 'Mock Business Ltd',
      businessRegistration: 'MOCK-REG-001',
      taxIdentificationNumber: 'MOCK-TIN-001',
      businessAddress: 'Mock City',
      businessPhone: '+254700000000',
      ownerName: 'Mock Owner',
      ownerIdNumber: 'MOCK-ID-001',
      ownerIdType: 'national_id',
      businessDocuments: const [],
      ownerDocuments: const [],
      status: VerificationStatus.approved,
      submittedAt: DateTime(2026, 1, 1),
      verifiedAt: DateTime(2026, 1, 5),
    );

    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  Future<void> submitVerification(SellerVerificationModel verification) async {
    _mockVerification = verification.copyWith(
      status: VerificationStatus.inReview,
      submittedAt: DateTime.now(),
    );
    notifyListeners();
  }

  @override
  Future<void> resubmitVerification(
      SellerVerificationModel verification) async {
    _mockVerification = verification.copyWith(
      status: VerificationStatus.inReview,
      submittedAt: DateTime.now(),
    );
    notifyListeners();
  }

  @override
  bool canEditVerification() {
    if (_mockVerification == null) return true;
    return _mockVerification!.isRejected || _mockVerification!.isPending;
  }

  @override
  Future<void> updateBankDetails(
      String accountNumber, String accountName, String bankCode) async {
    if (_mockVerification != null) {
      _mockVerification = _mockVerification!.copyWith(
        bankAccountNumber: accountNumber,
        bankAccountName: accountName,
        bankCode: bankCode,
      );
      notifyListeners();
    }
  }
}

/// Mock for [UserProfileAdapter]. The real adapter does no I/O of its own
/// (it only serializes to/from the `BinaryReader`/`BinaryWriter` it is
/// given), so this subclass exists mainly so tests can register/instantiate
/// an adapter without touching Hive's real global type registry via the
/// production adapter instance.
class MockUserProfileAdapter extends UserProfileAdapter {}
