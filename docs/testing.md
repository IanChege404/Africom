# Testing

## Current State

| Metric | Value |
|--------|-------|
| Test files | 4 (`*_test.dart`) |
| Test fixture files | 4 (mock_providers.dart, mock_providers_clean.dart, mock_providers_simplified.dart, test_data.dart) |
| Total test lines | ~1,449 |
| Widget tests | 1 (placeholder) |
| Integration tests | 0 |
| Coverage target | 70%+ |
| Current coverage | ~15% (estimated) |

## Test Directory Structure

```
test/
├── fixtures/
│   ├── mock_providers.dart          # Full mock providers (479 lines)
│   ├── mock_providers_clean.dart    # Cleaned mock providers (148 lines)
│   ├── mock_providers_simplified.dart  # Simplified mocks (211 lines)
│   └── test_data.dart              # Shared test data (141 lines)
├── models/
│   └── cart_item_model_test.dart    # CartItem unit tests (108 lines)
├── providers/
│   └── cart_provider_test.dart      # CartProvider unit tests (158 lines)
├── utils/
│   └── validators_test.dart         # Validator function tests (204 lines)
└── widget_test.dart                 # Placeholder (1 line)
```

## Running Tests

```bash
# All tests
flutter test

# Specific file
flutter test test/providers/cart_provider_test.dart

# With coverage
flutter test --coverage

# View coverage report
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html

# Run tests matching pattern
flutter test --name "cart"
```

## Test Conventions

### Unit Tests
- Test pure functions and business logic
- Use `test()` not `testWidgets()`
- Mock external dependencies (SharedPreferences, HTTP)
- Test both success and error paths

### Widget Tests
- Use `testWidgets()` with `MaterialApp` wrapper
- Mock providers with `ChangeNotifierProvider`
- Use `find.byType()`, `find.byKey()`, `find.text()` for assertions

### Test Naming
```dart
test('should return empty list when no products match query', () { ... });
test('should throw when cart item ID does not exist', () { ... });
testWidgets('should display empty state when cart is empty', (tester) async { ... });
```

## Mock Inventory

### mock_providers.dart
Full mock implementations of all providers with hardcoded test data. Used for widget tests and integration testing.

### mock_providers_clean.dart
Refactored version with cleaner separation. Recommended for new tests.

### mock_providers_simplified.dart
Minimal mocks for quick unit tests where only specific provider behavior is needed.

### test_data.dart
Shared test constants:
- Sample products (various categories, prices, discounts)
- Sample orders (all statuses)
- Sample addresses
- Sample cart items
- Sample payment methods

## Adding New Tests

### 1. Unit Test for a Provider
```dart
// test/providers/my_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:afri_commerce/providers/my_provider.dart';

void main() {
  group('MyProvider', () {
    late MyProvider provider;

    setUp(() {
      provider = MyProvider();
    });

    test('should have initial state', () {
      expect(provider.items, isEmpty);
    });

    test('should add item', () {
      provider.addItem('test');
      expect(provider.items, contains('test'));
    });
  });
}
```

### 2. Unit Test for a Model
```dart
// test/models/my_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:afri_commerce/models/my_model.dart';

void main() {
  group('MyModel', () {
    test('copyWith should preserve unchanged fields', () {
      final original = MyModel(id: '1', name: 'Test');
      final copy = original.copyWith(name: 'Updated');
      expect(copy.id, '1');
      expect(copy.name, 'Updated');
    });

    test('toJson/fromJson roundtrip', () {
      final model = MyModel(id: '1', name: 'Test');
      final json = model.toJson();
      final restored = MyModel.fromJson(json);
      expect(restored.id, model.id);
    });
  });
}
```

### 3. Widget Test
```dart
// test/screens/my_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/providers/my_provider.dart';
import 'package:afri_commerce/screens/my_feature/views/my_screen.dart';

void main() {
  testWidgets('should display content', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => MyProvider(),
        child: const MaterialApp(home: MyScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expected Text'), findsOneWidget);
  });
}
```

## Coverage Targets

| Area | Target | Priority |
|------|--------|----------|
| Models | 90% | High — pure data, easy to test |
| Utils/Validators | 95% | High — pure functions |
| Providers | 80% | High — core business logic |
| Components | 50% | Medium — visual, harder to test |
| Screens | 30% | Low — mostly UI composition |

## Testing Roadmap

### Phase 1: Model & Validator Tests (Quick Wins)
- [ ] Add `order_model_test.dart` — toJson/fromJson, copyWith, status transitions
- [ ] Add `address_model_test.dart` — toJson/fromJson, copyWith
- [ ] Add `payment_method_model_test.dart` — toJson/fromJson, copyWith
- [ ] Add `delivery_method_model_test.dart` — getCost with different currencies
- [ ] Add `category_model_test.dart` — subcategory nesting

### Phase 2: Provider Tests
- [ ] Add `auth_provider_test.dart` — login, signup, OTP flow, logout
- [ ] Add `product_provider_test.dart` — search, filter, favorites, wishlist
- [ ] Add `orders_provider_test.dart` — create, cancel, reorder, filter
- [ ] Add `payment_provider_test.dart` — add, delete, select, validate
- [ ] Add `address_provider_test.dart` — add, delete, select, default
- [ ] Add `wallet_provider_test.dart` — credit, debit, balance, filter
- [ ] Add `settings_provider_test.dart` — toggles, persistence
- [ ] Add `notifications_provider_test.dart` — dismiss, clear, group

### Phase 3: Widget Tests
- [ ] Add `afri_button_test.dart` — tap, loading state, disabled
- [ ] Add `afri_empty_state_test.dart` — icon, text, action button
- [ ] Add `afri_product_card_test.dart` — display, tap, favorite toggle
- [ ] Add `cart_screen_test.dart` — empty state, item list, total calculation
- [ ] Add `product_details_screen_test.dart` — display, add to cart
