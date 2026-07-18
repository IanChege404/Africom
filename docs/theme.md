# Theme & Design System

## Overview

Afri Commerce uses **Material Design 3** with a dual-theme system (light + dark). The primary theme system lives in `lib/theme/`.

## Color System

### Design Tokens

**File:** `lib/theme/app_colors.dart`

```dart
class AppColors {
  // Primary palette
  static const primary = Color(0xFFC8442A);        // Terracotta
  static const secondary = Color(0xFFF4A535);      // Kente Gold

  // Neutrals
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF666666);
  static const textTertiary = Color(0xFF999999);
  static const border = Color(0xFFE0E0E0);
  static const white = Color(0xFFFFFFFF);

  // Greys
  static const grey50 = Color(0xFFF8F8F8);
  static const grey100 = Color(0xFFF0F0F0);
  static const grey200 = Color(0xFFE0E0E0);
  static const grey300 = Color(0xFFCCCCCC);
  static const grey400 = Color(0xFF999999);
  static const grey500 = Color(0xFF777777);
  static const grey600 = Color(0xFF555555);
  static const grey700 = Color(0xFF444444);
  static const grey800 = Color(0xFF333333);
  static const grey900 = Color(0xFF1A1A1A);

  // Semantic
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFFC107);
  static const error = Color(0xFFB00020);
}
```

### Color Constants (Legacy)

**File:** `lib/constants.dart`

Some screens still use legacy color constants that reference `AppColors`:

```dart
const Color primaryColor = AppColors.primary;
const Color blackColor = AppColors.textPrimary;
const Color whiteColor = AppColors.white;
// ... etc
```

**Recommendation:** Prefer `Theme.of(context).colorScheme` over direct `AppColors` access.

## Typography

### Font Families

| Family | Weights | Usage |
|--------|---------|-------|
| Plus Jakarta | Regular, Medium (500), Bold (700) | Primary body text |
| Grandis Extended | Regular, Thin (300), Medium (500), Bold (700), Black (900) | Display/headline text |
| Sora | Regular, Medium (500), SemiBold (600), Bold (700) | UI elements |
| DM Sans | Regular, Medium (500), Bold (700) | Alternative body text |

**File:** `lib/theme/app_text_styles.dart`

### Text Style Definitions

```dart
class AppTextStyles {
  // Headlines
  static TextStyle headlineLarge(BuildContext context) => ...
  static TextStyle headlineMedium(BuildContext context) => ...
  static TextStyle headlineSmall(BuildContext context) => ...

  // Body
  static TextStyle bodyLarge(BuildContext context) => ...
  static TextStyle bodyMedium(BuildContext context) => ...
  static TextStyle bodySmall(BuildContext context) => ...

  // Labels
  static TextStyle labelLarge(BuildContext context) => ...
  static TextStyle labelMedium(BuildContext context) => ...
  static TextStyle labelSmall(BuildContext context) => ...
}
```

## Light Theme

**File:** `lib/theme/app_theme.dart`

```dart
class AppTheme {
  static ThemeData lightTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.white,
        error: AppColors.error,
      ),
      // ... full theme configuration
    );
  }
}
```

### Light Theme Colors

| Token | Value | Usage |
|-------|-------|-------|
| primary | #C8442A | Buttons, links, active states |
| onPrimary | #FFFFFF | Text on primary |
| secondary | #F4A535 | Accents, badges |
| surface | #FFFFFF | Card backgrounds |
| onSurface | #1A1A1A | Primary text |
| surfaceVariant | #F5F5F5 | Secondary backgrounds |
| onSurfaceVariant | #666666 | Secondary text |
| outline | #E0E0E0 | Borders |
| error | #B00020 | Error states |

## Dark Theme

**File:** `lib/theme/app_dark_theme.dart`

```dart
class AppDarkTheme {
  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: Color(0xFF1E1E1E),
        error: Color(0xFFCF6679),
      ),
      // ... full theme configuration
    );
  }
}
```

### Dark Theme Colors

| Token | Value | Usage |
|-------|-------|-------|
| primary | #C8442A | Buttons, links |
| onPrimary | #FFFFFF | Text on primary |
| surface | #1E1E1E | Card backgrounds |
| onSurface | #E5E5E5 | Primary text |
| surfaceVariant | #2A2A2A | Secondary backgrounds |
| onSurfaceVariant | #A0A0A0 | Secondary text |
| outline | #444444 | Borders |
| error | #CF6679 | Error states |

## Theme Provider

**File:** `lib/providers/theme_provider.dart`

```dart
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system; // Default: follow system

  Future<void> toggleTheme() async { ... }
  Future<void> setDarkMode(bool isDark) async { ... }
  Future<void> setThemeMode(ThemeMode mode) async { ... }
}
```

**Persistence:** Theme choice is saved to SharedPreferences.

## Button Theme

**File:** `lib/theme/button_theme.dart`

Defines consistent button styling:
- Elevated buttons: primary color background
- Outlined buttons: primary color border
- Text buttons: primary color text

## Input Decoration Theme

**File:** `lib/theme/input_decoration_theme.dart`

Consistent text field styling:
- Border: OutlineInputBorder with grey border
- Focus border: primary color
- Error border: error color
- Label style: body medium

## Checkbox Theme

**File:** `lib/theme/checkbox_themedata.dart`

Custom checkbox styling with primary color fill.

## Using the Theme

### In Widgets

```dart
// Access color scheme
final colorScheme = Theme.of(context).colorScheme;
Container(color: colorScheme.surface)

// Access text theme
Text('Hello', style: Theme.of(context).textTheme.headlineSmall)

// Access theme brightness
final isDark = Theme.of(context).brightness == Brightness.dark;
```

### Responsive Theme Overrides

**File:** `lib/theme/theme_data.dart` — light theme overrides for specific widgets.

## Adding New Colors

1. Add token to `AppColors` class
2. Add to both `lightTheme()` and `darkTheme()` color schemes
3. Use `Theme.of(context).colorScheme.newToken` in widgets
4. Never hardcode the color value directly

## Duplicate Theme Locations

| Location | Contents | Status |
|----------|----------|--------|
| `lib/theme/` | Primary theme (7 files) | **Canonical** |
| `lib/core/theme/` | Secondary theme (4 files) | Used by some imports |

Both are imported in different parts of the codebase. The `lib/theme/` system is more complete and should be considered the source of truth.
