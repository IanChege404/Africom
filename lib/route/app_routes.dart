import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/providers/settings_provider.dart';
import 'package:afri_commerce/route/route_constants.dart';
import 'screen_export.dart';

/// Safely casts a GoRouterState.extra payload to a typed map.
///
/// Never throws: returns null if [extra] is null or is not actually a
/// `Map<String, dynamic>` (e.g. a malformed/forged deep link payload),
/// instead of letting an unsafe `as` cast crash the screen.
Map<String, dynamic>? _safeExtraMap(Object? extra) {
  if (extra is Map<String, dynamic>) return extra;
  return null;
}

/// Extracts a non-empty [String] value for [key] from [map], or null if
/// the key is absent, the value isn't a String, or it's blank.
String? _extraString(Map<String, dynamic>? map, String key) {
  final value = map?[key];
  if (value is String && value.trim().isNotEmpty) return value;
  return null;
}

/// Extracts a [bool] value for [key] from [map], or null if absent/invalid.
bool? _extraBool(Map<String, dynamic>? map, String key) {
  final value = map?[key];
  return value is bool ? value : null;
}

/// Extracts a positive [double] value for [key] from [map], or null if
/// absent, not numeric, or not greater than zero.
double? _extraPositiveDouble(Map<String, dynamic>? map, String key) {
  final value = map?[key];
  if (value is num && value > 0) return value.toDouble();
  return null;
}

GoRouter createAppRouter({
  required AuthProvider authProvider,
  required SettingsProvider settingsProvider,
}) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: Listenable.merge([authProvider, settingsProvider]),
    redirect: (context, state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final isOnboardingDone = settingsProvider.onboardingCompleted;
      final location = state.matchedLocation;

      final isAuthRoute = location == '/login' ||
          location == '/signup' ||
          location == '/password-recovery' ||
          location == '/profile-setup' ||
          location == '/otp';

      // Routes accessible without login (browsing allowed)
      final isBrowseableRoute = location == '/' ||
          location == '/home' ||
          location.startsWith('/product-details/') ||
          location.startsWith('/shop/') ||
          location == '/search' ||
          location == '/discover' ||
          location == '/kids' ||
          location == '/mens' ||
          location == '/womans' ||
          location == '/on-sale' ||
          location == '/brand' ||
          location.startsWith('/reviews/') ||
          location == '/notifications' ||
          location == '/no-notification' ||
          location == '/notification-options';

      // Routes that require authentication
      final isProtectedRoute = location == '/cart' ||
          location == '/checkout' ||
          location.startsWith('/checkout/') ||
          location == '/orders' ||
          location.startsWith('/orders/') ||
          location == '/profile' ||
          location == '/wallet' ||
          location == '/empty-wallet' ||
          location == '/addresses' ||
          location == '/edit-user-info' ||
          location == '/saved-for-later' ||
          location == '/user-info' ||
          location == '/setup-fingerprint' ||
          location == '/setup-faceid' ||
          location == '/current-password';

      if (!isOnboardingDone &&
          location != '/onboarding' &&
          location != '/select-language' &&
          location != '/splash') {
        return '/onboarding';
      }

      if (isOnboardingDone && location == '/onboarding') {
        return isAuthenticated ? '/' : '/';
      }

      // Allow browsing without login
      if (!isAuthenticated && isBrowseableRoute) {
        return null; // Allow access without login
      }

      // Redirect to login only when trying to access protected routes
      if (!isAuthenticated && isProtectedRoute) {
        return '/login';
      }

      // Redirect away from auth routes if already logged in
      if (isAuthenticated && isAuthRoute) {
        if (location == '/otp' && authProvider.isPhoneChangeFlow) {
          return null;
        }
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const _SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        name: onboardingScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        name: logInScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/signup',
        name: signUpScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const SignUpScreen(),
        ),
      ),
      GoRoute(
        path: '/password-recovery',
        name: passwordRecoveryScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const PasswordRecoveryScreen(),
        ),
      ),
      GoRoute(
        path: '/',
        name: entryPointScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const EntryPoint(),
        ),
      ),
      GoRoute(
        path: '/home',
        name: homeScreenRoute,
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/discover',
        name: discoverScreenRoute,
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const DiscoverScreen(),
        ),
      ),
      GoRoute(
        path: '/bookmark',
        name: bookmarkScreenRoute,
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const BookmarkScreen(),
        ),
      ),
      GoRoute(
        path: '/cart',
        name: cartScreenRoute,
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const CartScreen(),
        ),
      ),
      GoRoute(
        path: '/saved-for-later',
        name: 'savedForLater',
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const SavedForLaterScreen(),
        ),
      ),
      GoRoute(
        path: '/shop/:id',
        name: 'shop',
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: ShopScreen(
            sellerId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: '/profile',
        name: profileScreenRoute,
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const ProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/product-details/:id',
        name: productDetailsScreenRoute,
        pageBuilder: (context, state) {
          final productId = state.pathParameters['id'] ?? 'fallback';
          return _buildSlidePage(
            state: state,
            child: ProductDetailsScreen(productId: productId),
          );
        },
      ),
      GoRoute(
        path: '/product/buy-now/:id',
        name: buyNowScreenRoute,
        pageBuilder: (context, state) {
          final productId = state.pathParameters['id'] ?? 'fallback';
          return _buildSlidePage(
            state: state,
            child: ProductBuyNowScreen(productId: productId),
          );
        },
      ),
      GoRoute(
        path: '/search',
        name: searchScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const SearchScreen(),
        ),
      ),
      GoRoute(
        path: '/notifications',
        name: notificationsScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const NotificationsListScreen(),
        ),
      ),
      GoRoute(
        path: '/settings',
        name: settingsScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const PreferencesScreen(),
        ),
      ),
      GoRoute(
        path: '/select-language',
        name: selectLanguageScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const LanguageSelectionScreen(),
        ),
      ),
      GoRoute(
        path: '/addresses',
        name: addressesScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const AddressesScreen(),
        ),
      ),
      GoRoute(
        path: '/orders',
        name: ordersScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const OrdersListScreen(),
        ),
      ),
      GoRoute(
        path: '/orders/:id',
        name: orderDetailsScreenRoute,
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '';
          return _buildSlidePage(
            state: state,
            child: OrderDetailScreen(orderId: orderId),
          );
        },
      ),
      GoRoute(
        path: '/orders/:id/tracking',
        name: orderProcessingScreenRoute,
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '';
          return _buildSlidePage(
            state: state,
            child: OrderTrackingScreen(orderId: orderId),
          );
        },
      ),
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const CheckoutScreen(),
        ),
      ),
      GoRoute(
        path: '/checkout/address',
        name: 'checkout_address',
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const AddressScreen(),
        ),
      ),
      GoRoute(
        path: '/checkout/delivery',
        name: 'checkout_delivery',
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const DeliveryMethodScreen(),
        ),
      ),
      GoRoute(
        path: '/checkout/review',
        name: 'checkout_review',
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const ReviewPaymentScreen(),
        ),
      ),
      GoRoute(
        path: '/checkout/mpesa-processing',
        name: 'checkout_mpesa_processing',
        redirect: (context, state) {
          final data = _safeExtraMap(state.extra);
          final phone = _extraString(data, 'phone');
          final amount = _extraPositiveDouble(data, 'amount');
          // Payment details are required for this screen to make sense;
          // a missing/malformed payload sends the user back to checkout
          // instead of crashing on a null/invalid phone or amount.
          if (phone == null || amount == null) return '/checkout';
          return null;
        },
        pageBuilder: (context, state) {
          final data = _safeExtraMap(state.extra);
          final phone = _extraString(data, 'phone') ?? '';
          final amount = _extraPositiveDouble(data, 'amount') ?? 0.0;
          return _buildSlidePage(
            state: state,
            child: MPesaProcessingScreen(phone: phone, amount: amount),
          );
        },
      ),
      GoRoute(
        path: '/checkout/confirmation',
        name: thanksForOrderScreenRoute,
        pageBuilder: (context, state) {
          // paymentMethod/success are cosmetic and have safe defaults, so a
          // malformed or absent extra payload falls back gracefully instead
          // of throwing on an unsafe cast.
          final data = _safeExtraMap(state.extra);
          final paymentMethod = _extraString(data, 'paymentMethod') ?? 'mpesa';
          final success = _extraBool(data, 'success') ?? true;
          return _buildSlidePage(
            state: state,
            child: OrderConfirmationScreen(
              paymentMethod: paymentMethod,
              success: success,
            ),
          );
        },
      ),
      GoRoute(
        path: '/wallet',
        name: walletScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const WalletScreen(),
        ),
      ),
      GoRoute(
        path: '/empty-wallet',
        name: emptyWalletScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const EmptyWalletScreen(),
        ),
      ),
      GoRoute(
        path: '/user-info',
        name: userInfoScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const UserInfoScreen(),
        ),
      ),
      GoRoute(
        path: '/on-sale',
        name: onSaleScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const OnSaleScreen(),
        ),
      ),
      GoRoute(
        path: '/kids',
        name: kidsScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const KidsScreen(),
        ),
      ),
      GoRoute(
        path: '/mens',
        name: mensScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const MensScreen(),
        ),
      ),
      GoRoute(
        path: '/womans',
        name: womensScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const WomansScreen(),
        ),
      ),
      GoRoute(
        path: '/reviews/:productId',
        name: productReviewsScreenRoute,
        pageBuilder: (context, state) {
          final productId = state.pathParameters['productId'] ?? '1';
          return _buildSlidePage(
            state: state,
            child: ReviewsScreen(productId: productId),
          );
        },
      ),
      GoRoute(
        path: '/help-centre',
        name: helpCentreScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const HelpCentreScreen(),
        ),
      ),
      GoRoute(
        path: '/support-chat',
        name: supportChatScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const SupportChatScreen(),
        ),
      ),
      GoRoute(
        path: '/notification-permission',
        name: notificationPermissionScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const NotificationPermissionScreen(),
        ),
      ),
      GoRoute(
        path: '/preferred-language',
        name: preferredLanguageScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const LanguageSelectionScreen(),
        ),
      ),
      GoRoute(
        path: '/profile-setup',
        name: profileSetupScreenRoute,
        redirect: (context, state) {
          // This screen only makes sense as a continuation of the signup
          // flow. If extra is present but isn't the expected map shape
          // (e.g. a forged/garbled deep link), bounce back to signup
          // instead of letting a bad cast crash the screen.
          if (state.extra != null && _safeExtraMap(state.extra) == null) {
            return '/signup';
          }
          return null;
        },
        pageBuilder: (context, state) {
          final data = _safeExtraMap(state.extra);
          return _buildSlidePage(
            state: state,
            child: ProfileSetupScreen(
              name: _extraString(data, 'name') ?? '',
              phone: _extraString(data, 'phone') ?? '',
              password: _extraString(data, 'password') ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: '/signup-verification',
        name: signUpVerificationScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const OtpScreen(),
        ),
      ),
      GoRoute(
        path: '/verification-method',
        name: verificationMethodScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const VerificationMethodScreen(),
        ),
      ),
      GoRoute(
        path: '/otp',
        name: otpScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const OtpScreen(),
        ),
      ),
      GoRoute(
        path: '/new-password',
        name: newPasswordScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const NewPasswordScreen(),
        ),
      ),
      GoRoute(
        path: '/done-reset-password',
        name: doneResetPasswordScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const DoneResetPasswordScreen(),
        ),
      ),
      GoRoute(
        path: '/terms-of-service',
        name: termsOfServicesScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const TermsOfServiceScreen(),
        ),
      ),
      GoRoute(
        path: '/no-internet',
        name: noInternetScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const NoInternetScreen(),
        ),
      ),
      GoRoute(
        path: '/server-error',
        name: serverErrorScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const ServerErrorScreen(),
        ),
      ),
      GoRoute(
        path: '/empty-cart',
        name: emptyCartScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const EmptyCartScreen(),
        ),
      ),
      GoRoute(
        path: '/empty-orders',
        name: emptyOrdersScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const EmptyOrdersScreen(),
        ),
      ),
      GoRoute(
        path: '/no-search-results',
        name: noSearchResultsScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const NoSearchResultsScreen(),
        ),
      ),
      GoRoute(
        path: '/location-permission-state',
        name: locationPermissionStateScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const LocationPermissionStoreAvailabilityScreen(),
        ),
      ),
      GoRoute(
        path: '/out-of-stock',
        name: outOfStockScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const OutOfStockScreen(),
        ),
      ),
      GoRoute(
        path: '/setup-fingerprint',
        name: setupFingerprintScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const SetupBiometricScreen(type: BiometricType.fingerprint),
        ),
      ),
      GoRoute(
        path: '/setup-faceid',
        name: setupFaceIdScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const SetupBiometricScreen(type: BiometricType.faceId),
        ),
      ),
      GoRoute(
        path: '/brand',
        name: brandScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const BrandScreen(),
        ),
      ),
      GoRoute(
        path: '/discover-with-image',
        name: discoverWithImageScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const DiscoverWithImageScreen(),
        ),
      ),
      GoRoute(
        path: '/sub-discover/:categoryName',
        name: subDiscoverScreenRoute,
        pageBuilder: (context, state) {
          final categoryName =
              state.pathParameters['categoryName'] ?? 'Category';
          return _buildSlidePage(
            state: state,
            child: SubDiscoverScreen(categoryName: categoryName),
          );
        },
      ),
      GoRoute(
        path: '/add-reviews/:productId',
        name: addReviewsScreenRoute,
        pageBuilder: (context, state) {
          final productId = state.pathParameters['productId'] ?? '1';
          return _buildSlidePage(
            state: state,
            child: AddReviewScreen(productId: productId),
          );
        },
      ),
      GoRoute(
        path: '/search-history',
        name: searchHistoryScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const SearchHistoryScreen(),
        ),
      ),
      GoRoute(
        path: '/current-password',
        name: currentPasswordScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const CurrentPasswordScreen(),
        ),
      ),
      GoRoute(
        path: '/edit-user-info',
        name: editUserInfoScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const EditProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/no-notification',
        name: noNotificationScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const NoNotificationsScreen(),
        ),
      ),
      GoRoute(
        path: '/notification-options',
        name: notificationOptionsScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const NotificationSettingsScreen(),
        ),
      ),
      GoRoute(
        path: '/no-address',
        name: noAddressScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const NoAddressScreen(),
        ),
      ),
      GoRoute(
        path: '/add-new-addresses',
        name: addNewAddressesScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const AddNewAddressScreen(),
        ),
      ),
      GoRoute(
        path: '/orders/:id/cancel',
        name: cancelOrderScreenRoute,
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '';
          return _buildSlidePage(
            state: state,
            child: CancelOrderScreen(orderId: orderId),
          );
        },
      ),
      GoRoute(
        path: '/delivered-orders',
        name: deliveredOrdersScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const OrdersListScreen(initialFilter: 'Delivered'),
        ),
      ),
      GoRoute(
        path: '/canceled-orders',
        name: canceledOrdersScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const OrdersListScreen(initialFilter: 'Cancelled'),
        ),
      ),
      GoRoute(
        path: '/empty-payment',
        name: emptyPaymentScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const EmptyPaymentScreen(),
        ),
      ),
      GoRoute(
        path: '/payment-method',
        name: paymentMethodScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const PaymentMethodScreen(),
        ),
      ),
      GoRoute(
        path: '/add-new-card',
        name: addNewCardScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const AddNewCardScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Error: ${state.error}')),
    ),
  );
}

CustomTransitionPage<void> _buildSlidePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final offsetAnimation = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation);
      return SlideTransition(position: offsetAnimation, child: child);
    },
  );
}

CustomTransitionPage<void> _buildFadePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen>
    with SingleTickerProviderStateMixin {
  Timer? _navigationTimer;
  late AnimationController _animationController;
  late Animation<double> _logoScale;
  late Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _navigateNext();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _navigateNext() async {
    _navigationTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;

      final settings = context.read<SettingsProvider>();
      if (!settings.onboardingCompleted) {
        context.go('/select-language');
        return;
      }

      context.go('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF1F1F27),
                    const Color(0xFF2C2C34),
                  ]
                : [
                    const Color(0xFFC8442A),
                    const Color(0xFF8B2F1F),
                  ],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _logoScale,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.1),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 2,
                        ),
                      ),
                      child: Image.asset(
                        'assets/logo.png',
                        width: 100,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  FadeTransition(
                    opacity: _textOpacity,
                    child: Column(
                      children: [
                        Text(
                          'Afri Commerce',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Shop smarter across Africa',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontWeight: FontWeight.w500,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _textOpacity,
                child: Center(
                  child: _LoadingIndicator(isDark: isDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingIndicator extends StatefulWidget {
  final bool isDark;

  const _LoadingIndicator({required this.isDark});

  @override
  State<_LoadingIndicator> createState() => _LoadingIndicatorState();
}

class _LoadingIndicatorState extends State<_LoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: RotationTransition(
            turns: _controller,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 3,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Loading...',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
