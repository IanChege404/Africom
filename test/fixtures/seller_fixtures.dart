import 'package:afri_commerce/models/seller_review_model.dart';
import 'package:afri_commerce/models/chat_message_model.dart';
import 'package:afri_commerce/models/seller_verification_model.dart';
import 'package:afri_commerce/models/commission_model.dart';
import 'package:afri_commerce/models/promotion_model.dart';

// Seller Reviews Mock Data
final List<SellerReviewModel> mockSellerReviews = [
  SellerReviewModel(
    id: 'rev_001',
    sellerId: 'seller_001',
    buyerId: 'buyer_001',
    buyerName: 'Alice Kamau',
    buyerAvatar: 'https://i.imgur.com/dbbT6PA.png',
    rating: 5,
    title: 'Excellent service!',
    review: 'Fast delivery and perfect quality. Highly recommended!',
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    verifiedPurchase: true,
    helpfulCount: 42,
  ),
  SellerReviewModel(
    id: 'rev_002',
    sellerId: 'seller_001',
    buyerId: 'buyer_002',
    buyerName: 'Bob Mwangi',
    buyerAvatar: 'https://i.imgur.com/7fSxC7k.png',
    rating: 4,
    title: 'Good value for money',
    review: 'Product arrived on time but packaging could be better.',
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
    verifiedPurchase: true,
    helpfulCount: 18,
  ),
];

// Chat Conversations Mock Data
final List<ChatConversationModel> mockConversations = [
  ChatConversationModel(
    id: 'conv_001',
    sellerId: 'seller_001',
    sellerName: 'My Shop',
    buyerId: 'buyer_001',
    buyerName: 'Alice Kamau',
    lastMessage: 'When will my order arrive?',
    lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
    unreadCount: 1,
    messages: [
      ChatMessageModel(
        id: 'msg_001',
        conversationId: 'conv_001',
        senderId: 'buyer_001',
        senderName: 'Alice',
        senderAvatar: 'https://i.imgur.com/dbbT6PA.png',
        message: 'Hi, I just bought your product',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      ),
    ],
  ),
];

// Seller Verification Mock Data
final SellerVerificationModel mockVerification = SellerVerificationModel(
  id: 'ver_001',
  sellerId: 'seller_001',
  businessName: 'My Shop Ltd',
  businessRegistration: 'REG-2022-12345',
  taxIdentificationNumber: 'TIN-123456789',
  businessAddress: 'Nairobi, Kenya',
  businessPhone: '+254 712 345678',
  ownerName: 'John Doe',
  ownerIdNumber: 'ID-987654321',
  ownerIdType: 'national_id',
  businessDocuments: ['doc_1', 'doc_2'],
  ownerDocuments: ['doc_3', 'doc_4'],
  status: VerificationStatus.approved,
  submittedAt: DateTime(2024, 1, 15),
  verifiedAt: DateTime(2024, 1, 20),
  bankAccountNumber: '0123456789',
  bankAccountName: 'My Shop Ltd',
  bankCode: 'EQBLKE22',
);

// Commission Mock Data
final List<CommissionModel> mockCommissions = [
  CommissionModel(
    id: 'comm_001',
    sellerId: 'seller_001',
    orderId: 'ord_001',
    orderAmount: 5000.0,
    commissionRate: 10.0,
    commissionAmount: 500.0,
    discountAmount: 300.0,
    netAmount: 4700.0,
    status: CommissionStatus.paid,
    createdAt: DateTime.now().subtract(const Duration(days: 15)),
    paidAt: DateTime.now().subtract(const Duration(days: 10)),
    payoutId: 'payout_001',
  ),
  CommissionModel(
    id: 'comm_002',
    sellerId: 'seller_001',
    orderId: 'ord_002',
    orderAmount: 3500.0,
    commissionRate: 10.0,
    commissionAmount: 350.0,
    discountAmount: 200.0,
    netAmount: 3300.0,
    status: CommissionStatus.pending,
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
];

// Promotions Mock Data
final List<PromotionModel> mockPromotions = [
  PromotionModel(
    id: 'promo_001',
    sellerId: 'seller_001',
    title: 'Summer Sale 30% Off',
    description: 'Get 30% discount on all items',
    type: PromotionType.percentage,
    discountValue: 30.0,
    usageLimit: 500,
    usedCount: 245,
    startDate: DateTime.now().subtract(const Duration(days: 10)),
    endDate: DateTime.now().add(const Duration(days: 20)),
    status: PromotionStatus.active,
    isActive: true,
  ),
  PromotionModel(
    id: 'promo_002',
    sellerId: 'seller_001',
    title: 'Buy 2 Get 1 Free',
    description: 'Limited time offer',
    type: PromotionType.bogo,
    discountValue: 33.33,
    usageLimit: 200,
    usedCount: 156,
    startDate: DateTime.now().subtract(const Duration(days: 2)),
    endDate: DateTime.now().add(const Duration(days: 5)),
    status: PromotionStatus.active,
    isActive: true,
  ),
];

// Promotion Analytics Mock Data
final PromotionAnalyticsModel mockPromotionAnalytics =
    PromotionAnalyticsModel(
  promotionId: 'promo_001',
  sellerId: 'seller_001',
  totalViews: 5420,
  totalClicks: 1240,
  totalConversions: 245,
  totalRevenue: 125000.0,
  conversionRate: 19.76,
  roas: 8.5,
  dailyClicks: [120, 145, 135, 160, 155, 180, 165],
  dailyRevenue: [12000, 14500, 13500, 16000, 15500, 18000, 16500],
  topProductIds: ['prod_001', 'prod_002', 'prod_003'],
);

// Commission Statement Mock Data
final CommissionStatementModel mockStatement = CommissionStatementModel(
  id: 'stmt_001',
  sellerId: 'seller_001',
  periodStart: DateTime(2024, 7, 1),
  periodEnd: DateTime(2024, 7, 31),
  totalSales: 50000.0,
  totalCommission: 5000.0,
  totalDiscount: 2000.0,
  netEarnings: 48000.0,
  totalOrders: 42,
  commissions: mockCommissions,
  generatedAt: DateTime.now(),
);
