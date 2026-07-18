# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Afri Commerce** is a production-ready Flutter e-commerce app template (70% complete) featuring 100+ screens covering authentication, product browsing, cart management, checkout, and order tracking. It supports both light and dark themes, localization in English and Swahili, responsive design across Android and iOS, and WCAG 2.1 AA accessibility compliance.

**Tech Stack:**
- **Framework:** Flutter 3.2.0+, Dart 3.0.0+
- **State Management:** Provider 6.1.0
- **Navigation:** GoRouter 13.0.0
- **Local Storage:** Hive 2.2.3, SharedPreferences 2.2.0
- **UI:** Material Design 3, Flutter SVG, Cached Network Image, Animations

## Architecture & Project Structure

```
lib/
├── main.dart                 # Entry point
├── app.dart                  # App configuration with MultiProvider setup
├── entry_point.dart          # Navigation entry logic based on auth state
├── screens/                  # Feature-based UI screens
│   ├── auth/                 # Authentication flows
│   ├── home/                 # Home and product browsing
│   ├── product/              # Product details
│   ├── checkout/             # Cart and payment flows
│   ├── orders/               # Order history and tracking
│   ├── profile/              # User profile
│   └── [other features]/     # Additional screens
├── providers/                # State management (13 providers)
│   ├── auth_provider.dart
│   ├── product_provider.dart
│   ├── cart_provider.dart
│   ├── order_provider.dart
│   ├── payment_provider.dart
│   └── [other providers]/
├── models/                   # Data models with copyWith & serialization
├── components/               # Reusable UI widgets
├── route/                    # GoRouter navigation configuration
├── theme/                    # Material 3 themes (light & dark)
├── core/                     # Core utilities
│   ├── constants/
│   ├── l10n/                 # Localization files
│   ├── theme/
│   └── utils/
└── utils/                    # Utilities for accessibility, responsive design, validation

test/
├── fixtures/                 # Test data and mock providers
├── providers/                # Provider unit tests
├── models/                   # Model validation tests
└── utils/                    # Validator function tests
```

### Key Architecture Patterns

1. **Feature-Based Organization:** Each major feature (auth, product, cart, etc.) has its own screen folder with views and state logic
2. **Provider Pattern:** All state is managed via `ChangeNotifier` providers. Each provider represents a distinct domain (auth, cart, products, etc.)
3. **Mock-First Approach:** All providers have mock implementations for offline testing. Easy to swap with real API calls by replacing the fetch methods
4. **Responsive Design:** `lib/utils/responsive.dart` provides utilities for adaptive layouts across different screen sizes
5. **Custom Components:** Reusable widgets in `lib/components/` follow a naming convention `Afri*` for consistency

## Common Development Tasks

### Setup & Installation
```bash
# Install dependencies
flutter pub get

# Run code generation (if using any build_runner packages)
flutter pub run build_runner build --delete-conflicting-outputs

# Run the app in debug mode
flutter run

# Run on specific device
flutter run -d <device_id>
```

### Running Tests
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/providers/product_provider_test.dart

# Run with coverage report
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html  # View coverage in browser

# Run tests matching a pattern
flutter test --name "product"
```

### Code Quality & Analysis
```bash
# Analyze code for errors and warnings
flutter analyze

# Apply lints automatically
dart fix --apply

# Format code with standard 80-character line length
dart format lib/ --line-length 80

# Format a specific file
dart format lib/screens/home/views/home_screen.dart --line-length 80
```

### Building for Production
```bash
# Clean build artifacts
flutter clean

# Build APK for Android
flutter build apk --release

# Build AAB (Google Play) for Android
flutter build appbundle --release

# Build IPA for iOS
flutter build ios --release

# Build web
flutter build web --release
```

## Key Files & Customization Points

### Theme & Branding
- **File:** `lib/theme/app_theme.dart`
- **Task:** Change app colors, typography, or Material 3 design tokens
- **Method:** Edit color constants like `terracottaPrimary`, `kenteGoldSecondary`, and `creamBackground`

### Localization
- **Files:** `l10n/en.arb`, `l10n/sw.arb`
- **Provider:** `lib/providers/locale_provider.dart`
- **Method:** To add a new language, create a new `.arb` file, translate keys, and update `supportedLocales` in locale_provider

### Navigation
- **File:** `lib/route/app_routes.dart`
- **Method:** GoRouter configuration; add new routes here and export screen names from `lib/route/route_constants.dart`
- **Pattern:** Use named routes like `context.pushNamed(RouteConstants.productDetails, extra: productId)`

### State Management
- **Location:** `lib/providers/`
- **Pattern:** Create a new `ChangeNotifier` extending class for each domain
- **Method:** Use `notifyListeners()` after state changes; watch providers in widgets with `context.watch<ProviderName>()`

### API Integration
- **Mock Provider:** Each provider has hardcoded mock data
- **Real API:** Create a service class (e.g., `lib/services/api_service.dart`) and swap mock calls in the provider's fetch methods
- **Example flow:** Instead of mock data in `ProductProvider.getProducts()`, call `ApiService().fetchProducts()`

### Form Validation
- **File:** `lib/utils/validators.dart`
- **Usage:** Use validators for email, password, phone, card numbers, etc.
- **Example:** `FormFieldValidator.email(email)` or `FormFieldValidator.password(password)`

## Testing & Mocks

### Test Setup
- **Test fixtures** in `test/fixtures/` provide mock providers and sample data
- **Mock providers** are named `Mock{ProviderName}` and extend the real provider classes
- **Test data** includes realistic product, order, and user models for testing

### Running a Specific Test Suite
```bash
# Test auth provider
flutter test test/providers/auth_provider_test.dart

# Test cart calculations
flutter test test/providers/cart_provider_test.dart

# Test validators
flutter test test/utils/validators_test.dart
```

### Adding New Tests
1. Create a new `.dart` file in `test/{category}/`
2. Import mock providers and fixtures from `test/fixtures/`
3. Use `testWidgets()` for widget tests or `test()` for unit tests
4. Mock provider state as needed

## Important Patterns & Conventions

### Screen Structure
Each screen folder contains:
- `views/` – Main UI screen widget
- `components/` (optional) – Screen-specific sub-components
- `models/` (optional) – Screen-specific data models

Example: `lib/screens/product/views/product_details_screen.dart`

### Provider Usage in Widgets
```dart
// Read state (one-time)
final cart = context.read<CartProvider>();

// Watch state (rebuilds on change)
final cart = context.watch<CartProvider>();

// Consumer for selective rebuilds
Consumer<ProductProvider>(
  builder: (_, provider, __) => Text('${provider.filteredProducts.length}'),
)
```

### Responsive Layout Helpers
- Use `ResponsiveUtil.isMobile(context)`, `ResponsiveUtil.isTablet(context)` to detect screen size
- Use `MediaQuery.sizeOf(context).width` for exact width-based logic
- Leverage `LayoutBuilder` for more granular control

### Accessibility
- All interactive elements should have semantic labels via `Semantics` or `GestureDetector.semanticLabel`
- Text contrast must meet 4.5:1 for normal text, 3:1 for large text
- Touch targets should be minimum 48×48 logical pixels
- Use `Semantics.button` and `Semantics.link` appropriately

## Common Patterns to Follow

1. **Null Safety:** All code is 100% null-safe; use `?` and `!` operators sparingly and only when certain
2. **Immutability:** Models use `copyWith()` and `const` constructors for performance
3. **Error Handling:** Providers expose an `_error` state; UI reads it via `provider.error` or similar getter
4. **Loading States:** Most providers have `_isLoading` to show spinners during data fetches
5. **Clean Code:** No hardcoded strings in logic; use localization keys from `l10n/en.arb`

## Debugging Tips

- **Enable debug logs:** Add `debugPrintBeginFrameBanner = true;` in `main()` to see frame timing
- **Check provider state:** Use DevTools' Provider extension to inspect provider values
- **Hot reload issues:** If hot reload doesn't work, use `flutter run` with `--hot` and `--verbose`
- **Theme issues:** Check both `AppTheme.lightTheme()` and `AppTheme.darkTheme()` if colors look wrong
- **Navigation issues:** Enable GoRouter debugging with `debugLogDiagnostics: true` in GoRouter config

## Production Readiness Checklist

- [ ] Replace all mock providers with real API implementations
- [ ] Set up Firebase or chosen authentication backend
- [ ] Integrate payment provider (Stripe, M-Pesa, etc.)
- [ ] Enable push notifications via Firebase Cloud Messaging
- [ ] Add rollout of WCAG accessibility to all remaining screens
- [ ] Increase test coverage to 70%+ (currently at 50%)
- [ ] Set environment variables for API endpoints (use `.env` via flutter_dotenv)
- [ ] Configure signing for Android (keystore) and iOS (certificates)
- [ ] Test on real devices (not just emulator)
- [ ] Verify app size is under limits (currently ~85 MB)

## Performance Notes

Tested on Pixel 4a (mid-range Android):
- Home screen loads in ~1.2s (target: <2s) ✅
- Product grid scrolls at 60fps ✅
- Cart calculations take ~45ms (target: <100ms) ✅
- Image load time ~0.8s on 5G (target: <1.5s) ✅
- APK size ~85 MB (target: <100 MB) ✅

Use `flutter run --profile` to profile performance, or `flutter run --trace-startup` to trace startup time.
