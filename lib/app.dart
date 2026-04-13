import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/providers/address_provider.dart';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/providers/locale_provider.dart';
import 'package:afri_commerce/providers/notifications_provider.dart';
import 'package:afri_commerce/providers/order_provider.dart';
import 'package:afri_commerce/providers/orders_provider.dart';
import 'package:afri_commerce/providers/payment_provider.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/providers/settings_provider.dart';
import 'package:afri_commerce/providers/theme_provider.dart';
import 'package:afri_commerce/providers/wallet_provider.dart';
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
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Builder(
        builder: (context) {
          final localeProvider = context.watch<LocaleProvider>();
          final themeProvider = context.watch<ThemeProvider>();
          final authProvider = context.watch<AuthProvider>();
          final settingsProvider = context.watch<SettingsProvider>();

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
            routerConfig: createAppRouter(
              authProvider: authProvider,
              settingsProvider: settingsProvider,
            ),
          );
        },
      ),
    );
  }
}
