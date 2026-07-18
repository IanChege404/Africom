# Routes

All routing uses GoRouter 13.0.0. Config in `lib/route/app_routes.dart`. Constants in `lib/route/route_constants.dart`.

## Auth Guard

The router has a `redirect` function that checks:
1. If onboarding not done → redirect to `/onboarding`
2. If onboarding done but on `/onboarding` → redirect to `/` or `/login`
3. If not authenticated and not on auth/public route → redirect to `/login`
4. If authenticated and on auth route → redirect to `/`

**Auth routes:** `/login`, `/signup`, `/password-recovery`, `/profile-setup`, `/otp`
**Public routes:** `/splash`, `/onboarding`, `/select-language`, `/terms-of-service`

## Route Map

### Splash & Onboarding

| Path | Name | Screen | Auth Required |
|------|------|--------|---------------|
| `/splash` | splash | _SplashScreen (inline) | No |
| `/onboarding` | onbording | OnBordingScreen | No |
| `/select-language` | select_language | LanguageSelectionScreen | No |
| `/terms-of-service` | terms_of_services | TermsOfServiceScreen | No |

### Authentication

| Path | Name | Screen | Auth Required |
|------|------|--------|---------------|
| `/login` | login | LoginScreen | No |
| `/signup` | signup | SignUpScreen | No |
| `/profile-setup` | profile_setup | ProfileSetupScreen | No |
| `/signup-verification` | signup_verification | OtpScreen | No |
| `/otp` | otp | OtpScreen | No |
| `/password-recovery` | password_recovery | PasswordRecoveryScreen | No |
| `/verification-method` | verification_method | VerificationMethodScreen | No |
| `/new-password` | new_password | NewPasswordScreen | No |
| `/done-reset-password` | done_reset_password | DoneResetPasswordScreen | No |

### Main App (Bottom Nav)

| Path | Name | Screen | Auth Required |
|------|------|--------|---------------|
| `/` | entry_point | EntryPoint (bottom nav shell) | Yes |
| `/home` | home | HomeScreen | Yes |
| `/discover` | discover | DiscoverScreen | Yes |
| `/bookmark` | bookmark | BookmarkScreen | Yes |
| `/cart` | cart | CartScreen | Yes |
| `/profile` | profile | ProfileScreen | Yes |

### Product

| Path | Name | Screen | Params |
|------|------|--------|--------|
| `/product-details/:id` | product_details | ProductDetailsScreen | `:id` product ID |
| `/product/buy-now/:id` | buy_now | ProductBuyNowScreen | `:id` product ID |
| `/reviews/:productId` | product_reviews | ReviewsScreen | `:productId` |
| `/add-reviews/:productId` | add_reviews | AddReviewScreen | `:productId` |

### Search

| Path | Name | Screen |
|------|------|--------|
| `/search` | search | SearchScreen |
| `/search-history` | search_history | SearchHistoryScreen |

### Discover

| Path | Name | Screen | Params |
|------|------|--------|--------|
| `/sub-discover/:categoryName` | sub_discover | SubDiscoverScreen | `:categoryName` |
| `/discover-with-image` | discover_with_image | DiscoverWithImageScreen | — |

### Checkout Flow

| Path | Name | Screen |
|------|------|--------|
| `/checkout` | checkout | CheckoutScreen |
| `/checkout/address` | checkout_address | AddressScreen |
| `/checkout/delivery` | checkout_delivery | DeliveryMethodScreen |
| `/checkout/review` | checkout_review | ReviewPaymentScreen |
| `/checkout/mpesa-processing` | checkout_mpesa_processing | MPesaProcessingScreen |
| `/checkout/confirmation` | thanks_order | OrderConfirmationScreen |

**MPesa processing params:** `extra: { phone: String, amount: double }`
**Confirmation params:** `extra: { paymentMethod: String, success: bool }`

### Orders

| Path | Name | Screen | Params |
|------|------|--------|--------|
| `/orders` | orders | OrdersListScreen | — |
| `/orders/:id` | order_details | OrderDetailScreen | `:id` order ID |
| `/orders/:id/tracking` | order_processing | OrderTrackingScreen | `:id` order ID |
| `/orders/:id/cancel` | cancel_order | CancelOrderScreen | `:id` order ID |
| `/delivered-orders` | delivered_orders | OrdersListScreen(initialFilter: 'Delivered') | — |
| `/canceled-orders` | canceled_orders | OrdersListScreen(initialFilter: 'Cancelled') | — |

### Wallet

| Path | Name | Screen |
|------|------|--------|
| `/wallet` | wallet | WalletScreen |
| `/empty-wallet` | empty_wallet | EmptyWalletScreen |

### Payment Methods

| Path | Name | Screen |
|------|------|--------|
| `/payment-method` | payment_method | PaymentMethodScreen |
| `/add-new-card` | add_new_card | AddNewCardScreen |
| `/empty-payment` | empty_payment | EmptyPaymentScreen |

### Address

| Path | Name | Screen |
|------|------|--------|
| `/addresses` | addresses | AddressesScreen |
| `/add-new-addresses` | add_new_addresses | AddNewAddressScreen |
| `/no-address` | no_address | NoAddressScreen |

### Profile & Settings

| Path | Name | Screen |
|------|------|--------|
| `/settings` | settings | PreferencesScreen |
| `/user-info` | user_info | UserInfoScreen |
| `/edit-user-info` | edit_user_info | EditProfileScreen |
| `/current-password` | current_password | CurrentPasswordScreen |
| `/help-centre` | help_centre | HelpCentreScreen |
| `/support-chat` | support_chat | SupportChatScreen |
| `/brand` | brand | BrandScreen |
| `/setup-fingerprint` | setup_fingerprint | SetupBiometricScreen(type: fingerprint) |
| `/setup-faceid` | setup_faceid | SetupBiometricScreen(type: faceId) |

### Notifications

| Path | Name | Screen |
|------|------|--------|
| `/notifications` | notifications | NotificationsListScreen |
| `/notification-permission` | notification_permission | NotificationPermissionScreen |
| `/notification-options` | notification_options | NotificationSettingsScreen |
| `/no-notification` | no_notifications | NoNotificationsScreen |

### Other

| Path | Name | Screen |
|------|------|--------|
| `/on-sale` | on_sale | OnSaleScreen |
| `/kids` | kids | KidsScreen |
| `/preferred-language` | preferred_language | LanguageSelectionScreen |

### Error & State Screens

| Path | Name | Screen |
|------|------|--------|
| `/no-internet` | no_internet | NoInternetScreen |
| `/server-error` | server_error | ServerErrorScreen |
| `/empty-cart` | empty_cart | EmptyCartScreen |
| `/empty-orders` | empty_orders | EmptyOrdersScreen |
| `/no-search-results` | no_search_results | NoSearchResultsScreen |
| `/out-of-stock` | out_of_stock | OutOfStockScreen |
| `/location-permission-state` | location_permission_state | LocationPermissionStoreAvailabilityScreen |

## Navigation Patterns

### Push (new page on stack)
```dart
context.push('/product-details/$productId');
```

### Go (replace stack)
```dart
context.go('/');
```

### With extra data
```dart
context.push('/checkout/mpesa-processing', extra: {
  'phone': '+254712345678',
  'amount': 1500.0,
});
```

### Named route constants
```dart
import 'package:afri_commerce/route/route_constants.dart';
context.pushNamed(productDetailsScreenRoute, extra: productId);
```
