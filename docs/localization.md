# Localization

## Overview

Afri Commerce supports **English** and **Swahili** with 310+ localization keys. Uses Flutter's standard ARB (Application Resource Bundle) format.

## File Locations

| File | Purpose |
|------|---------|
| `l10n/en.arb` | English strings (312 lines) |
| `l10n/sw.arb` | Swahili strings (312 lines) |
| `lib/core/l10n/afri_localizations.dart` | Custom localization delegate |
| `lib/core/l10n/en.arb` | Duplicate (imported by app) |
| `lib/core/l10n/sw.arb` | Duplicate (imported by app) |
| `lib/providers/locale_provider.dart` | Locale state management |

## How Localization Works

### Setup in app.dart

```dart
MaterialApp.router(
  locale: localeProvider.locale,
  supportedLocales: AfriLocalizations.supportedLocales,
  localizationsDelegates: const [
    AfriLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
)
```

### Locale Provider

```dart
class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en'); // Default: English

  Future<void> setLocale(String languageCode) async {
    _locale = Locale(languageCode);
    notifyListeners();
  }

  bool get isEnglish => _locale.languageCode == 'en';
  bool get isSwahili => _locale.languageCode == 'sw';
}
```

### Using Localized Strings

```dart
// In widgets
Text(AppLocalizations.of(context)!.auth_login)

// Or with extension
context.l10n.auth_login
```

## Adding a New Language

### Step 1: Create ARB File

Create `l10n/es.arb` (Spanish example):

```json
{
  "@@locale": "es",
  "appTitle": "Tienda",
  "auth_login": "Iniciar sesión",
  "auth_signup": "Registrarse",
  "auth_email": "Correo electrónico",
  "auth_password": "Contraseña",
  "...": "..."
}
```

Copy all keys from `l10n/en.arb` and translate the values.

### Step 2: Update Locale Provider

```dart
// lib/providers/locale_provider.dart
bool get isSpanish => _locale.languageCode == 'es';
```

### Step 3: Add to Supported Locales

```dart
// lib/core/l10n/afri_localizations.dart
static const supportedLocales = [
  Locale('en'),
  Locale('sw'),
  Locale('es'), // Add Spanish
];
```

### Step 4: Add to Language Selection Screen

```dart
// lib/screens/preferences/views/language_selection_screen.dart
// Add Spanish option to the language list
```

### Step 5: Regenerate Localization Files

```bash
flutter gen-l10n
```

## Key Naming Conventions

Keys follow a `{feature}_{action}` pattern:

| Prefix | Feature |
|--------|---------|
| `common_*` | Shared UI strings (OK, Cancel, Save, etc.) |
| `auth_*` | Authentication screens |
| `cart_*` | Shopping cart |
| `checkout_*` | Checkout flow |
| `product_*` | Product screens |
| `order_*` | Order management |
| `profile_*` | User profile |
| `search_*` | Search functionality |
| `wallet_*` | Wallet feature |
| `notification_*` | Notifications |
| `error_*` | Error messages |
| `onboarding_*` | Onboarding flow |

## Currency Formatting

The app supports three East African currencies:

| Code | Currency | Symbol | Example |
|------|----------|--------|---------|
| KES | Kenyan Shilling | KES | KES 1,500.00 |
| UGX | Ugandan Shilling | UGX | UGX 5,000.00 |
| TZS | Tanzanian Shilling | TZS | TZS 4,000.00 |

**File:** `lib/core/utils/currency_formatter.dart`

```dart
String formatCurrency(double amount, String currencyCode) {
  return '$currencyCode ${amount.toStringAsFixed(2)}';
}
```

## Date Formatting

**File:** `lib/core/utils/date_formatter.dart`

Formats dates based on locale. Uses `intl` package for locale-aware formatting.

## RTL Support

Not currently supported. The app is designed for LTR languages only. Adding RTL would require:
- Mirroring layouts for RTL locales
- Updating text alignment
- Testing all screens with RTL text

## Translation Workflow

1. **Source:** `l10n/en.arb` is the source of truth
2. **Translation:** Use a translation service or native speaker
3. **Review:** Verify translations in-app on both themes
4. **Testing:** Check all screens for text overflow with longer translations

### Tips for Translators

- Keep translations concise — mobile screens have limited space
- Test with the actual app to see context
- Swahili translations should use formal register
- Avoid literal translations — adapt for cultural context
- Preserve placeholder variables like `{count}`, `{name}`
