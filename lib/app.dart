import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/providers/address_provider.dart';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/providers/locale_provider.dart';
import 'package:afri_commerce/providers/notifications_provider.dart';
import 'package:afri_commerce/providers/orders_provider.dart';
import 'package:afri_commerce/providers/payment_provider.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/providers/seller_provider.dart';
import 'package:afri_commerce/providers/settings_provider.dart';
import 'package:afri_commerce/providers/theme_provider.dart';
import 'package:afri_commerce/providers/user_provider.dart';
import 'package:afri_commerce/providers/wallet_provider.dart';
import 'package:afri_commerce/providers/seller_review_provider.dart';
import 'package:afri_commerce/providers/seller_chat_provider.dart';
import 'package:afri_commerce/providers/seller_analytics_provider.dart';
import 'package:afri_commerce/providers/seller_verification_provider.dart';
import 'package:afri_commerce/providers/commission_provider.dart';
import 'package:afri_commerce/providers/promotion_provider.dart';
import 'package:afri_commerce/providers/bulk_operations_provider.dart';
import 'package:afri_commerce/providers/feed_provider.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';
import 'package:afri_commerce/route/app_routes.dart';
import 'package:afri_commerce/theme/app_theme.dart';

class AfriCommerceApp extends StatelessWidget {
  const AfriCommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (context) {
            final provider = UserProvider();
            provider.initialize();
            return provider;
          },
        ),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => SellerProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => SellerReviewProvider()),
        ChangeNotifierProvider(create: (_) => SellerChatProvider()),
        ChangeNotifierProvider(create: (_) => SellerAnalyticsProvider()),
        ChangeNotifierProvider(create: (_) => SellerVerificationProvider()),
        ChangeNotifierProvider(create: (_) => CommissionProvider()),
        ChangeNotifierProvider(create: (_) => PromotionProvider()),
        ChangeNotifierProvider(create: (_) => BulkOperationsProvider()),
        ChangeNotifierProvider(create: (_) => FeedProvider()),
      ],
      child: const _AppRouterHost(),
    );
  }
}

/// Builds the [GoRouter] exactly once and keeps it alive for the app's
/// lifetime. GoRouter's own `refreshListenable` already reacts to auth /
/// settings changes and re-evaluates redirects — it must not be recreated
/// on every rebuild, since [createAppRouter] resets `initialLocation` back
/// to `/splash` and discards the entire navigation stack. Previously this
/// was built inline inside a `Builder` that watched `AuthProvider` and
/// `SettingsProvider`, so any `notifyListeners()` call from either (e.g.
/// clearing a form error) blew away the current route stack.
class _AppRouterHost extends StatefulWidget {
  const _AppRouterHost();

  @override
  State<_AppRouterHost> createState() => _AppRouterHostState();
}

class _AppRouterHostState extends State<_AppRouterHost> {
  late final GoRouter _router = createAppRouter(
    authProvider: context.read<AuthProvider>(),
    settingsProvider: context.read<SettingsProvider>(),
  );

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Afri Commerce',
      locale: localeProvider.locale,
      supportedLocales: AfriLocalizations.supportedLocales,
      localizationsDelegates: const [
        AfriLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme(context),
      darkTheme: AppTheme.darkTheme(),
      themeMode: themeProvider.themeMode,
      routerConfig: _router,
    );
  }
}
