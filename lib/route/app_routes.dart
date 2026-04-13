import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/providers/settings_provider.dart';
import 'package:afri_commerce/route/route_constants.dart';
import 'screen_export.dart';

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
      final isPublicRoute = location == '/splash' ||
          location == '/onboarding' ||
          location == '/select-language' ||
          location == '/terms-of-service';

      if (!isOnboardingDone &&
          location != '/onboarding' &&
          location != '/select-language' &&
          location != '/splash') {
        return '/onboarding';
      }

      if (isOnboardingDone && location == '/onboarding') {
        return isAuthenticated ? '/' : '/login';
      }

      if (!isAuthenticated && !isAuthRoute && !isPublicRoute) {
        return '/login';
      }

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
        name: onbordingScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const OnBordingScreen(),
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
        path: '/preferences',
        name: preferencesScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const PreferencesScreen(),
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
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final phone = extra?['phone'] as String? ?? '';
          final amount = extra?['amount'] as double? ?? 0.0;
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
          final extra = state.extra as Map<String, dynamic>?;
          final paymentMethod = extra?['paymentMethod'] as String? ?? 'mpesa';
          final success = extra?['success'] as bool? ?? true;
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
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Notification Permission'),
      ),
      GoRoute(
        path: '/preferred-language',
        name: preferredLanuageScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Preferred Language'),
      ),
      GoRoute(
        path: '/profile-setup',
        name: profileSetupScreenRoute,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, String>?;
          return _buildSlidePage(
            state: state,
            child: ProfileSetupScreen(
              name: extra?['name'] ?? '',
              phone: extra?['phone'] ?? '',
              password: extra?['password'] ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: '/signup-verification',
        name: signUpVerificationScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Signup Verification'),
      ),
      GoRoute(
        path: '/verification-method',
        name: verificationMethodScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Verification Method'),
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
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'New Password'),
      ),
      GoRoute(
        path: '/done-reset-password',
        name: doneResetPasswordScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Done Reset Password'),
      ),
      GoRoute(
        path: '/terms-of-service',
        name: termsOfServicesScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Terms of Services'),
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
          child: const LocationPermissonStoreAvailabilityScreen(),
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
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Setup Fingerprint'),
      ),
      GoRoute(
        path: '/setup-faceid',
        name: setupFaceIdScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Setup Face ID'),
      ),
      GoRoute(
        path: '/brand',
        name: brandScreenRoute,
        pageBuilder: (context, state) => _placeholderPage(state, 'Brand'),
      ),
      GoRoute(
        path: '/discover-with-image',
        name: discoverWithImageScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Discover with Image'),
      ),
      GoRoute(
        path: '/sub-discover',
        name: subDiscoverScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Sub Discover'),
      ),
      GoRoute(
        path: '/add-reviews',
        name: addReviewsScreenRoute,
        pageBuilder: (context, state) => _placeholderPage(state, 'Add Reviews'),
      ),
      GoRoute(
        path: '/search-history',
        name: searchHistoryScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Search History'),
      ),
      GoRoute(
        path: '/get-help',
        name: getHelpScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const HelpCentreScreen(),
        ),
      ),
      GoRoute(
        path: '/chat',
        name: chatScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const SupportChatScreen(),
        ),
      ),
      GoRoute(
        path: '/current-password',
        name: currentPasswordScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Current Password'),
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
        path: '/enable-notification',
        name: enableNotificationScreenRoute,
        pageBuilder: (context, state) => _buildSlidePage(
          state: state,
          child: const NotificationSettingsScreen(),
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
        pageBuilder: (context, state) => _placeholderPage(state, 'No Address'),
      ),
      GoRoute(
        path: '/add-new-addresses',
        name: addNewAddressesScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Add New Addresses'),
      ),
      GoRoute(
        path: '/cancel-order',
        name: cancleOrderScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Cancel Order'),
      ),
      GoRoute(
        path: '/delivered-orders',
        name: deliveredOrdersScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Delivered Orders'),
      ),
      GoRoute(
        path: '/canceled-orders',
        name: cancledOrdersScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Canceled Orders'),
      ),
      GoRoute(
        path: '/empty-payment',
        name: emptyPaymentScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Empty Payment'),
      ),
      GoRoute(
        path: '/payment-method',
        name: paymentMethodScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Payment Method'),
      ),
      GoRoute(
        path: '/add-new-card',
        name: addNewCardScreenRoute,
        pageBuilder: (context, state) =>
            _placeholderPage(state, 'Add New Card'),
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

CustomTransitionPage<void> _placeholderPage(GoRouterState state, String title) {
  return _buildSlidePage(state: state, child: _PlaceholderScreen(title: title));
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title (placeholder)')),
    );
  }
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  Future<void> _navigateNext() async {
    _navigationTimer = Timer(const Duration(milliseconds: 1200), () {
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
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/logo/Shoplon.svg',
              width: 130,
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.onSurface,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Afri Commerce',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Shop smarter across Africa',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
