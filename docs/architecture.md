# Architecture

## Overview

Afri Commerce follows a **feature-based architecture** with Provider state management, GoRouter navigation, and Material Design 3 theming. The codebase is organized by domain, not by layer.

## Directory Structure

```
lib/
├── main.dart                    # Entry point — runs AfriCommerceApp
├── app.dart                     # MultiProvider setup, MaterialApp.router config
├── entry_point.dart             # Bottom nav shell (5 tabs: Home, Discover, Bookmark, Cart, Profile)
├── constants.dart               # App-wide constants (colors, padding, validators)
│
├── core/                        # Shared utilities (secondary location — see note below)
│   ├── constants/               # app_constants.dart, currencies.dart
│   ├── l10n/                    # afri_localizations.dart, en.arb, sw.arb
│   ├── theme/                   # app_theme.dart, app_colors.dart, app_text_styles.dart, app_theme_dark.dart
│   └── utils/                   # validators.dart, currency_formatter.dart, date_formatter.dart
│
├── theme/                       # Primary theme system (canonical)
│   ├── app_theme.dart           # Light & dark ThemeData builders
│   ├── app_dark_theme.dart      # Dark theme tokens
│   ├── app_colors.dart          # Design token colors (AppColors)
│   ├── app_text_styles.dart     # Text style definitions
│   ├── theme_data.dart          # Light theme overrides
│   ├── button_theme.dart        # Button theming
│   ├── checkbox_themedata.dart  # Checkbox theming
│   └── input_decoration_theme.dart
│
├── models/                      # 7 data models with copyWith + JSON serialization
├── providers/                   # 12 ChangeNotifier providers (state management)
├── route/                       # GoRouter config + route constants
├── screens/                     # 22 feature modules
├── components/                  # 55+ reusable widgets
├── constants/                   # animation_durations.dart, regions_data.dart
└── utils/                       # accessibility.dart, responsive.dart, validators.dart, focus_management.dart
```

## Data Flow

```
┌─────────────┐    ┌──────────────┐    ┌─────────────┐
│   Screens   │───▶│  Providers   │───▶│   Models    │
│  (UI Layer) │◀───│ (State Mgmt) │◀───│ (Data Layer)│
└─────────────┘    └──────────────┘    └─────────────┘
       │                  │
       │                  ▼
       │           ┌──────────────┐
       │           │  Local Storage│
       │           │  (Hive + SP)  │
       │           └──────────────┘
       ▼
┌─────────────┐
│   Router    │  GoRouter with auth guards
│  (Navigation│  Redirects based on auth state
│   Layer)    │
└─────────────┘
```

### Provider Dependency Chain

```
SettingsProvider ──┐
                  ├──▶ GoRouter (refreshListenable)
AuthProvider ─────┘
     │
     ▼
┌─────────────────────────────────────────────────────┐
│  CartProvider ──▶ OrdersProvider (checkout flow)    │
│  ProductProvider (search, filter, wishlist)         │
│  AddressProvider (checkout, profile)                │
│  PaymentProvider (checkout, wallet)                 │
│  WalletProvider (payment, top-up)                   │
│  NotificationProvider (push, in-app)                │
│  ThemeProvider ──▶ MaterialApp (theme mode)         │
│  LocaleProvider ──▶ MaterialApp (locale)            │
│  UserProvider (profile management)                  │
└─────────────────────────────────────────────────────┘
```

## Navigation Architecture

### Auth Guard Flow

```
App Start
    │
    ▼
Splash Screen (1.2s timer)
    │
    ├─ Onboarding NOT done ──▶ /select-language ──▶ /onboarding ──▶ /login
    │
    └─ Onboarding done
         │
         ├─ Not authenticated ──▶ /login
         │    │
         │    └─ Auth routes only (/login, /signup, /password-recovery, /otp, /profile-setup)
         │
         └─ Authenticated ──▶ / (EntryPoint with bottom nav)
              │
              ├─ Tab 0: /home (HomeScreen)
              ├─ Tab 1: /discover (DiscoverScreen)
              ├─ Tab 2: /bookmark (BookmarkScreen)
              ├─ Tab 3: /cart (CartScreen)
              └─ Tab 4: /profile (ProfileScreen)
```

### Route Count

- **Total routes:** 56
- **Auth routes:** 8 (login, signup, profile-setup, signup-verification, otp, password-recovery, verification-method, new-password, done-reset-password)
- **Main app routes:** 5 (one per bottom nav tab)
- **Feature routes:** 35+ (product, checkout, orders, wallet, etc.)
- **Error/state routes:** 7 (no-internet, server-error, empty-cart, etc.)

## Screen Feature Map

| Feature | Directory | Screens |
|---------|-----------|---------|
| Onboarding | `screens/onboarding/` | onboarding_screen, onboarding_content |
| Auth | `screens/auth/` | login, signup, profile_setup, otp, password_recovery, verification_method, new_password, done_reset_password |
| Home | `screens/home/` | home_screen + 6 components (flash_sale, best_sellers, popular_products, offers_carousel, categories, most_popular) |
| Discover | `screens/discover/` | discover_screen, sub_discover_screen, discover_with_image_screen |
| Product | `screens/product/` | product_details, product_buy_now, size_guide, product_returns, location_permission_store_availability, added_to_cart_message + 10 components |
| Search | `screens/search/` | search_screen, search_history_screen + search_form, filter_sheet |
| Cart/Checkout | `screens/checkout/` | cart, checkout, address, delivery_method, review_payment, mpesa_processing, order_confirmation, payment_method, add_new_card, empty_payment, add_address_bottom_sheet |
| Orders | `screens/orders/` | orders_list, order_detail, order_tracking, cancel_order |
| Profile | `screens/profile/` | profile, edit_profile, help_centre, support_chat, brand, terms_of_service, setup_biometric, current_password |
| Preferences | `screens/preferences/` | preferences_screen, language_selection |
| Notifications | `screens/notification/` | notifications_list, notification_permission, notification_settings |
| Wallet | `screens/wallet/` | wallet_screen, empty_wallet + components |
| Bookmark | `screens/bookmark/` | bookmark_screen |
| On Sale | `screens/on_sale/` | on_sale_screen |
| Kids | `screens/kids/` | kids_screen |
| Reviews | `screens/reviews/` | reviews_screen, add_review_screen |
| Address | `screens/address/` | addresses, add_new_address, no_address |
| User Info | `screens/user_info/` | user_info_screen |
| States | `screens/states/` | no_internet, server_error, empty_cart, empty_orders, no_search_results, out_of_stock, no_notifications |

## Local Storage Strategy

| Store | Library | Data |
|-------|---------|------|
| Orders | SharedPreferences | Order JSON (serialized) |
| Payment Methods | SharedPreferences | Card/wallet JSON |
| Addresses | SharedPreferences | Address JSON |
| Wallet Balance | SharedPreferences | Double value |
| Dismissed Notifications | SharedPreferences | List of IDs |
| Theme Mode | SharedPreferences | String (light/dark/system) |
| Locale | SharedPreferences | String (en/sw) |
| Onboarding State | SharedPreferences | Bool |
| Biometric Setting | SharedPreferences | Bool |
| Currency Code | SharedPreferences | String |

**Note:** Hive is declared as a dependency but not actively used in the current codebase. All persistence goes through SharedPreferences. Consider migrating to Hive for better performance with larger datasets.

## Duplicate Code Locations

| Concern | Location 1 | Location 2 | Canonical |
|---------|-----------|-----------|-----------|
| Theme | `lib/theme/` | `lib/core/theme/` | `lib/theme/` |
| Validators | `lib/utils/validators.dart` | `lib/core/utils/validators.dart` | Both used |
| L10N | `l10n/` (root) | `lib/core/l10n/` | `lib/core/l10n/` (imported by app) |
| Colors | `lib/theme/app_colors.dart` | `lib/core/theme/app_colors.dart` | `lib/theme/app_colors.dart` |

## Key Architectural Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| State Management | Provider 6.1.0 | Simple, proven, sufficient for app complexity |
| Navigation | GoRouter 13.0.0 | Declarative routing with auth guards, deep linking |
| Local Storage | SharedPreferences | Simple key-value, sufficient for current data volume |
| Theming | Material Design 3 | Modern, accessible, dynamic color support |
| Localization | ARB files + custom delegate | Standard Flutter approach, easy to add languages |
| Image Loading | CachedNetworkImage | Cached HTTP images, placeholder support |
| Skeleton Loading | Custom shimmer | Branded loading states matching UI |
