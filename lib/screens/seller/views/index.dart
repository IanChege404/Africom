// Seller Management Screens - Central Export

// Dashboard
export 'seller_dashboard_screen.dart';

// Core Features
export 'seller_reviews_screen.dart';
export 'seller_chat_screen.dart';
export 'seller_analytics_screen.dart';
export 'seller_verification_screen.dart';

// Operations
export 'commission_screen.dart';
export 'promotions_screen.dart';
export 'bulk_operations_screen.dart';

// Feature: 1. Connect products to sellers
// Files: lib/models/product_model.dart
// Changes: Added sellerId, sellerName, description, stock, rating, reviewCount fields
// Provides: Product-Seller association, seller info in product cards

// Feature: 2. Implement seller messaging/chat
// Files: lib/models/chat_message_model.dart
//        lib/providers/seller_chat_provider.dart
//        lib/screens/seller/views/seller_chat_screen.dart
// Provides: Real-time messaging between buyers and sellers

// Feature: 3. Add seller reviews
// Files: lib/models/seller_review_model.dart
//        lib/providers/seller_review_provider.dart
//        lib/screens/seller/views/seller_reviews_screen.dart
// Provides: Separate seller ratings, reviews, and analytics

// Feature: 4. Seller analytics dashboard
// Files: lib/providers/seller_analytics_provider.dart
//        lib/screens/seller/views/seller_analytics_screen.dart
// Provides: Sales metrics, inventory tracking, order analytics

// Feature: 5. Bulk seller operations
// Files: lib/providers/bulk_operations_provider.dart
//        lib/screens/seller/views/bulk_operations_screen.dart
// Provides: Bulk price updates, inventory updates, product status changes

// Feature: 6. Seller verification
// Files: lib/models/seller_verification_model.dart
//        lib/providers/seller_verification_provider.dart
//        lib/screens/seller/views/seller_verification_screen.dart
// Provides: KYC/verification workflow, document management

// Feature: 7. Commission tracking
// Files: lib/models/commission_model.dart
//        lib/providers/commission_provider.dart
//        lib/screens/seller/views/commission_screen.dart
// Provides: Commission calculations, payout tracking, earnings statements

// Feature: 8. Promotions & campaigns
// Files: lib/models/promotion_model.dart
//        lib/providers/promotion_provider.dart
//        lib/screens/seller/views/promotions_screen.dart
// Provides: Campaign management, discount rules, analytics
