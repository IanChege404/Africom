// Mock providers for BulkOperationsProvider, CommissionProvider, FeedProvider,
// NotificationProvider and PromotionProvider.
//
// Each mock extends the real provider and overrides its public getters and
// data-loading methods with deterministic, synchronous data so tests never
// hit real I/O (network, Hive, SharedPreferences) or rely on artificial
// `Future.delayed` latency baked into the mock providers under lib/.
//
// Follows the same pattern as MockCartProvider in
// test/providers/cart_provider_test.dart: the mock keeps its own private
// state and overrides the getters, since the base classes' fields are
// library-private and not reachable from a subclass in another file.

import 'package:afri_commerce/providers/bulk_operations_provider.dart';
import 'package:afri_commerce/providers/commission_provider.dart';
import 'package:afri_commerce/providers/feed_provider.dart';
import 'package:afri_commerce/providers/notifications_provider.dart';
import 'package:afri_commerce/providers/promotion_provider.dart';
import 'package:afri_commerce/models/commission_model.dart';
import 'package:afri_commerce/models/promotion_model.dart';
import 'package:afri_commerce/models/feed_item_model.dart';

/// Mock for [BulkOperationsProvider]. Populates a single completed operation
/// synchronously so tests don't need to await artificial processing delays.
class MockBulkOperationsProvider extends BulkOperationsProvider {
  final List<BulkOperation> _mockOperations = [];
  bool _mockIsLoading = false;
  String? _mockError;

  @override
  List<BulkOperation> get operations => _mockOperations;

  @override
  bool get isLoading => _mockIsLoading;

  @override
  String? get error => _mockError;

  Future<void> _runMockOperation(String operationType, List<String> productIds,
      Map<String, dynamic> updateData) async {
    _mockIsLoading = true;
    notifyListeners();

    _mockOperations.add(BulkOperation(
      id: 'mock_bulk_${_mockOperations.length + 1}',
      operationType: operationType,
      productIds: productIds,
      updateData: updateData,
      createdAt: DateTime.now(),
      status: 'completed',
      processedCount: productIds.length,
      totalCount: productIds.length,
    ));

    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  Future<void> bulkUpdatePrice(String sellerId, List<String> productIds,
      {required double newPrice,
      double? discountPercent,
      bool percentageIncrease = false}) {
    return _runMockOperation('price_update', productIds, {
      'newPrice': newPrice,
      'discountPercent': discountPercent,
      'percentageIncrease': percentageIncrease,
    });
  }

  @override
  Future<void> bulkUpdateInventory(String sellerId, List<String> productIds,
      {required int newStock, bool increaseBy = false}) {
    return _runMockOperation('inventory_update', productIds, {
      'newStock': newStock,
      'increaseBy': increaseBy,
    });
  }

  @override
  Future<void> bulkUpdateProductStatus(
      String sellerId, List<String> productIds, String newStatus) {
    return _runMockOperation(
        'status_change', productIds, {'newStatus': newStatus});
  }

  @override
  Future<void> bulkDeleteProducts(String sellerId, List<String> productIds) {
    return _runMockOperation('delete_products', productIds, {});
  }

  @override
  BulkOperation? getOperationById(String operationId) {
    try {
      return _mockOperations.firstWhere((o) => o.id == operationId);
    } catch (_) {
      return null;
    }
  }

  @override
  List<BulkOperation> getOperationsByStatus(String status) {
    return _mockOperations.where((o) => o.status == status).toList();
  }

  @override
  void clearCompleted() {
    _mockOperations.removeWhere((o) => o.isCompleted);
    notifyListeners();
  }

  @override
  void clearError() {
    _mockError = null;
    notifyListeners();
  }
}

/// Mock for [CommissionProvider]. Loads a fixed set of commissions and a
/// statement without the real provider's `Future.delayed` calls.
class MockCommissionProvider extends CommissionProvider {
  List<CommissionModel> _mockCommissions = [];
  CommissionStatementModel? _mockStatement;
  double _mockPendingBalance = 0;
  double _mockPaidBalance = 0;
  bool _mockIsLoading = false;
  String? _mockError;

  @override
  List<CommissionModel> get commissions => _mockCommissions;

  @override
  CommissionStatementModel? get currentStatement => _mockStatement;

  @override
  double get pendingBalance => _mockPendingBalance;

  @override
  double get paidBalance => _mockPaidBalance;

  @override
  double get totalEarnings => _mockPendingBalance + _mockPaidBalance;

  @override
  bool get isLoading => _mockIsLoading;

  @override
  String? get error => _mockError;

  @override
  Future<void> getCommissions(String sellerId) async {
    _mockIsLoading = true;
    notifyListeners();

    _mockCommissions = [
      CommissionModel(
        id: 'mock_comm_001',
        sellerId: sellerId,
        orderId: 'mock_ord_001',
        orderAmount: 1000.0,
        commissionRate: 10.0,
        commissionAmount: 100.0,
        discountAmount: 0.0,
        netAmount: 900.0,
        status: CommissionStatus.paid,
        createdAt: DateTime(2026, 1, 1),
        paidAt: DateTime(2026, 1, 3),
      ),
      CommissionModel(
        id: 'mock_comm_002',
        sellerId: sellerId,
        orderId: 'mock_ord_002',
        orderAmount: 2000.0,
        commissionRate: 10.0,
        commissionAmount: 200.0,
        discountAmount: 0.0,
        netAmount: 1800.0,
        status: CommissionStatus.pending,
        createdAt: DateTime(2026, 1, 5),
      ),
    ];

    _mockPaidBalance = 900.0;
    _mockPendingBalance = 1800.0;
    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  Future<void> getStatement(String sellerId,
      {DateTime? startDate, DateTime? endDate}) async {
    _mockIsLoading = true;
    notifyListeners();

    _mockStatement = CommissionStatementModel(
      id: 'mock_stmt_001',
      sellerId: sellerId,
      periodStart: startDate ?? DateTime(2026, 1, 1),
      periodEnd: endDate ?? DateTime(2026, 1, 31),
      totalSales: 3000.0,
      totalCommission: 300.0,
      totalDiscount: 0.0,
      netEarnings: 2700.0,
      totalOrders: 2,
      commissions: _mockCommissions,
      generatedAt: DateTime.now(),
    );

    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  List<CommissionModel> getCommissionsByStatus(CommissionStatus status) {
    return _mockCommissions.where((c) => c.status == status).toList();
  }

  @override
  int getPendingCommissionCount() {
    return _mockCommissions.where((c) => c.isPending).length;
  }

  @override
  double getAverageCommissionPerOrder() {
    if (_mockCommissions.isEmpty) return 0;
    final total = _mockCommissions.fold<double>(
        0, (sum, c) => sum + c.commissionAmount);
    return total / _mockCommissions.length;
  }

  @override
  void clearError() {
    _mockError = null;
    notifyListeners();
  }
}

/// Mock for [FeedProvider]. Avoids the real provider's dependency on
/// `DatabaseService.getAllProducts()` (Hive) by seeding a fixed, empty feed
/// that tests can populate/manipulate directly if needed.
class MockFeedProvider extends FeedProvider {
  List<FeedItemModel> _mockFeedItems = [];
  List<StoryModel> _mockStories = [];
  bool _mockIsLoading = false;
  bool _mockHasMore = true;

  @override
  List<FeedItemModel> get feedItems => _mockFeedItems;

  @override
  List<StoryModel> get stories => _mockStories;

  @override
  bool get isLoading => _mockIsLoading;

  @override
  bool get hasMore => _mockHasMore;

  @override
  Future<void> refresh() async {
    _mockIsLoading = true;
    notifyListeners();

    _mockFeedItems = [];
    _mockStories = [];
    _mockHasMore = true;

    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  Future<void> loadMore() async {
    if (_mockIsLoading || !_mockHasMore) return;
    _mockIsLoading = true;
    notifyListeners();

    // No more mock pages beyond the seeded feed.
    _mockHasMore = false;

    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  void toggleLike(String feedItemId) {
    final index = _mockFeedItems.indexWhere((item) => item.id == feedItemId);
    if (index == -1) return;
    final item = _mockFeedItems[index];
    _mockFeedItems[index] = item.copyWith(
      isLiked: !item.isLiked,
      likes: item.isLiked ? item.likes - 1 : item.likes + 1,
    );
    notifyListeners();
  }

  @override
  void toggleSave(String feedItemId) {
    final index = _mockFeedItems.indexWhere((item) => item.id == feedItemId);
    if (index == -1) return;
    final item = _mockFeedItems[index];
    _mockFeedItems[index] = item.copyWith(isSaved: !item.isSaved);
    notifyListeners();
  }

  @override
  void markStoryViewed(String storyId) {
    final index = _mockStories.indexWhere((s) => s.id == storyId);
    if (index == -1) return;
    _mockStories[index] = _mockStories[index].copyWith(viewed: true);
    notifyListeners();
  }
}

/// Mock for [NotificationProvider]. Seeds two deterministic notifications and
/// overrides persistence-touching methods so no `SharedPreferences` I/O
/// occurs during tests.
class MockNotificationProvider extends NotificationProvider {
  final List<NotificationModel> _mockNotifications = [
    NotificationModel(
      id: 'mock_notif_1',
      title: 'Order Confirmed',
      subtitle: 'Your order MOCK-001 has been confirmed',
      timestamp: DateTime(2026, 1, 1),
      icon: '✅',
    ),
    NotificationModel(
      id: 'mock_notif_2',
      title: 'Order Shipped',
      subtitle: 'Your order MOCK-002 has been shipped',
      timestamp: DateTime(2026, 1, 2),
      icon: '📦',
    ),
  ];

  @override
  List<NotificationModel> get notifications =>
      _mockNotifications.where((n) => !n.isDismissed).toList();

  @override
  Future<void> dismissNotification(String id) async {
    final index = _mockNotifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _mockNotifications[index].isDismissed = true;
      notifyListeners();
    }
  }

  @override
  void addNotification({
    required String title,
    required String subtitle,
    String? icon,
  }) {
    _mockNotifications.insert(
      0,
      NotificationModel(
        id: 'mock_notif_${_mockNotifications.length + 1}',
        title: title,
        subtitle: subtitle,
        timestamp: DateTime.now(),
        icon: icon,
      ),
    );
    notifyListeners();
  }

  @override
  Future<void> clearAllNotifications() async {
    _mockNotifications.clear();
    notifyListeners();
  }

  @override
  int getNotificationCount() => notifications.length;

  @override
  int getUnreadCount() => notifications.length;
}

/// Mock for [PromotionProvider]. Loads two deterministic promotions and one
/// analytics entry, without the real provider's `Future.delayed` calls.
class MockPromotionProvider extends PromotionProvider {
  List<PromotionModel> _mockPromotions = [];
  final Map<String, PromotionAnalyticsModel> _mockAnalytics = {};
  bool _mockIsLoading = false;
  String? _mockError;

  @override
  List<PromotionModel> get promotions => _mockPromotions;

  @override
  Map<String, PromotionAnalyticsModel> get analytics => _mockAnalytics;

  @override
  bool get isLoading => _mockIsLoading;

  @override
  String? get error => _mockError;

  @override
  Future<void> getPromotions(String sellerId) async {
    _mockIsLoading = true;
    notifyListeners();

    _mockPromotions = [
      PromotionModel(
        id: 'mock_promo_001',
        sellerId: sellerId,
        title: 'Mock Sale - 20% Off',
        description: 'Mock discount for testing',
        type: PromotionType.percentage,
        discountValue: 20.0,
        usageLimit: 100,
        usedCount: 10,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 2, 1),
        status: PromotionStatus.active,
        isActive: true,
      ),
      PromotionModel(
        id: 'mock_promo_002',
        sellerId: sellerId,
        title: 'Mock Scheduled Promo',
        description: 'Mock scheduled promotion for testing',
        type: PromotionType.fixed,
        discountValue: 500.0,
        usageLimit: 50,
        usedCount: 0,
        startDate: DateTime(2026, 3, 1),
        endDate: DateTime(2026, 4, 1),
        status: PromotionStatus.scheduled,
        isActive: false,
      ),
    ];

    _mockIsLoading = false;
    notifyListeners();
  }

  @override
  Future<void> createPromotion(PromotionModel promotion) async {
    _mockPromotions.add(promotion);
    notifyListeners();
  }

  @override
  Future<void> updatePromotion(PromotionModel promotion) async {
    final index = _mockPromotions.indexWhere((p) => p.id == promotion.id);
    if (index >= 0) {
      _mockPromotions[index] = promotion;
      notifyListeners();
    }
  }

  @override
  Future<void> deletePromotion(String promotionId) async {
    _mockPromotions.removeWhere((p) => p.id == promotionId);
    _mockAnalytics.remove(promotionId);
    notifyListeners();
  }

  @override
  Future<void> getPromotionAnalytics(String promotionId) async {
    _mockAnalytics[promotionId] = PromotionAnalyticsModel(
      promotionId: promotionId,
      sellerId: 'mock_seller_001',
      totalViews: 1000,
      totalClicks: 200,
      totalConversions: 40,
      totalRevenue: 20000.0,
      conversionRate: 20.0,
      roas: 5.0,
      dailyClicks: [20, 25, 30, 28, 32, 35, 30],
      dailyRevenue: [2000.0, 2500.0, 3000.0, 2800.0, 3200.0, 3500.0, 3000.0],
      topProductIds: ['mock_prod_001'],
    );
    notifyListeners();
  }

  @override
  List<PromotionModel> getActivePromotions() {
    return _mockPromotions.where((p) => p.isActive).toList();
  }

  @override
  List<PromotionModel> getScheduledPromotions() {
    return _mockPromotions
        .where((p) => p.status == PromotionStatus.scheduled)
        .toList();
  }

  @override
  double getTotalDiscountAmount() {
    return _mockPromotions.fold<double>(
      0,
      (sum, p) => sum + (p.discountValue * p.usedCount),
    );
  }

  @override
  double getAverageUsageRate() {
    if (_mockPromotions.isEmpty) return 0;
    final totalUsed =
        _mockPromotions.fold<int>(0, (sum, p) => sum + p.usedCount);
    final totalLimit =
        _mockPromotions.fold<int>(0, (sum, p) => sum + p.usageLimit);
    return totalLimit > 0 ? (totalUsed / totalLimit) * 100 : 0;
  }

  @override
  Future<void> pausePromotion(String promotionId) async {
    final index = _mockPromotions.indexWhere((p) => p.id == promotionId);
    if (index >= 0) {
      _mockPromotions[index] = _mockPromotions[index].copyWith(
        status: PromotionStatus.paused,
        isActive: false,
      );
      notifyListeners();
    }
  }

  @override
  Future<void> resumePromotion(String promotionId) async {
    final index = _mockPromotions.indexWhere((p) => p.id == promotionId);
    if (index >= 0) {
      _mockPromotions[index] = _mockPromotions[index].copyWith(
        status: PromotionStatus.active,
        isActive: true,
      );
      notifyListeners();
    }
  }

  @override
  void clearError() {
    _mockError = null;
    notifyListeners();
  }
}
