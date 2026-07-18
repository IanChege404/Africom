# Contributing to Afri Commerce

Thank you for your interest in contributing! This guide will help you get started.

## Development Setup

### Prerequisites
- Flutter 3.2.0+
- Dart 3.0.0+
- Android Studio 2022.1+ or VS Code with Flutter extension
- Xcode 14.0+ (for iOS)

### Getting Started

```bash
# Clone the repo
git clone <repo-url>
cd Africom

# Install dependencies
flutter pub get

# Copy environment variables
cp .env.example .env

# Run the app
flutter run
```

## Project Structure

```
lib/
├── screens/          # Feature-based UI (22 features)
├── providers/        # State management (12 providers)
├── models/           # Data models (7 models)
├── components/       # Reusable widgets (55+)
├── route/            # GoRouter navigation
├── theme/            # Material 3 theming
├── utils/            # Utilities (accessibility, responsive, validators)
├── core/             # Shared utilities (secondary location)
└── constants/        # App constants
```

See [docs/architecture.md](docs/architecture.md) for full architecture details.

## Code Style

### Dart/Flutter
- Follow official [Dart style guide](https://dart.dev/guides/language/effective-dart/style)
- Use `dart format lib/ --line-length 80`
- Run `flutter analyze` — zero errors expected
- 100% null safety

### Naming Conventions
- **Files:** `snake_case.dart` (e.g., `product_details_screen.dart`)
- **Classes:** `PascalCase` (e.g., `ProductDetailsScreen`)
- **Variables/functions:** `camelCase` (e.g., `getProductById`)
- **Constants:** `camelCase` for variables, `SCREAMING_CAPS` for top-level (e.g., `defaultPadding`)
- **Route names:** `camelCase` with `ScreenRoute` suffix (e.g., `productDetailsScreenRoute`)

### Widget Structure
Each screen follows this pattern:
```
screens/{feature}/
├── views/
│   ├── {feature}_screen.dart       # Main screen widget
│   └── components/                 # Screen-specific sub-components
├── data/                           # Screen-specific data (optional)
└── models/                         # Screen-specific models (optional)
```

### Provider Pattern
```dart
class MyProvider extends ChangeNotifier {
  // Private state
  final List<Item> _items = [];

  // Public getters
  List<Item> get items => _items;

  // Public methods (state mutations)
  void addItem(Item item) {
    _items.add(item);
    notifyListeners(); // Always notify after state change
  }
}
```

## Adding a New Screen

1. Create the screen file:
   ```
   lib/screens/my_feature/views/my_feature_screen.dart
   ```

2. Create the screen widget:
   ```dart
   class MyFeatureScreen extends StatelessWidget {
     const MyFeatureScreen({super.key});

     @override
     Widget build(BuildContext context) {
       return Scaffold(
         appBar: AppBar(title: const Text('My Feature')),
         body: const Center(child: Text('Hello')),
       );
     }
   }
   ```

3. Add route constant in `lib/route/route_constants.dart`:
   ```dart
   const String myFeatureScreenRoute = "my_feature";
   ```

4. Add route in `lib/route/app_routes.dart`:
   ```dart
   GoRoute(
     path: '/my-feature',
     name: myFeatureScreenRoute,
     pageBuilder: (context, state) => _buildSlidePage(
       state: state,
       child: const MyFeatureScreen(),
     ),
   ),
   ```

5. Export in `lib/route/screen_export.dart`:
   ```dart
   export 'package:afri_commerce/screens/my_feature/views/my_feature_screen.dart';
   ```

## Adding a New Provider

1. Create `lib/providers/my_provider.dart`:
   ```dart
   class MyProvider extends ChangeNotifier {
     // State
     // Getters
     // Methods
   }
   ```

2. Register in `lib/app.dart`:
   ```dart
   ChangeNotifierProvider(create: (_) => MyProvider()),
   ```

3. Access in widgets:
   ```dart
   // Read once
   final provider = context.read<MyProvider>();

   // Watch for changes
   final provider = context.watch<MyProvider>();
   ```

## Adding a New Model

1. Create `lib/models/my_model.dart`
2. Implement `copyWith()`, `toJson()`, `fromJson()`
3. Use `const` constructors where possible
4. Add tests in `test/models/my_model_test.dart`

## Testing

### Running Tests
```bash
flutter test                              # All tests
flutter test test/providers/              # Provider tests only
flutter test --name "cart"                # Tests matching pattern
flutter test --coverage                   # With coverage report
```

### Writing Tests
- Unit tests: `test()` for pure functions and provider logic
- Widget tests: `testWidgets()` for UI components
- Use mock providers from `test/fixtures/`
- See [docs/testing.md](docs/testing.md) for examples

### Test Checklist
- [ ] New providers have unit tests
- [ ] New models have serialization tests
- [ ] New validators have edge case tests
- [ ] Widget tests for critical user flows

## Localization

- Source language: English (`l10n/en.arb`)
- Add translations to `l10n/sw.arb` for Swahili
- Follow key naming: `{feature}_{action}` (e.g., `auth_login`, `cart_add`)
- Never hardcode strings in widgets
- See [docs/localization.md](docs/localization.md)

## Accessibility

- Use `Semantics` widgets for all interactive elements
- Minimum touch target: 48×48 logical pixels
- Use theme colors, never hardcoded colors
- Test with screen reader (VoiceOver/TalkBack)
- See [docs/accessibility.md](docs/accessibility.md)

## Pull Request Process

1. Create a feature branch from `main`
2. Make your changes following the guidelines above
3. Run `flutter analyze` — fix any issues
4. Run `flutter test` — all tests must pass
5. Run `dart format lib/ --line-length 80`
6. Update docs if adding new features
7. Submit PR with clear description of changes

### PR Description Template
```markdown
## Changes
- What was added/changed/fixed

## Testing
- How was this tested?
- [ ] flutter analyze passes
- [ ] flutter test passes
- [ ] Tested on [device/emulator]

## Screenshots (if UI changed)
```

## Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add product search filter
fix: resolve cart quantity calculation bug
docs: update API contract documentation
refactor: extract skeleton widgets to components
test: add CartProvider unit tests
```

## Questions?

Open an issue or start a discussion in the repository.
