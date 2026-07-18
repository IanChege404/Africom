# Accessibility

## WCAG 2.1 AA Compliance Status

| Category | Status | Notes |
|----------|--------|-------|
| Color Contrast | ✅ Compliant | 4.5:1 for normal text, 3:1 for large text |
| Touch Targets | ✅ Compliant | Minimum 48×48 logical pixels |
| Semantic Labels | ⚠️ Partial | Critical flows done; rolling out to all screens |
| Screen Reader | ⚠️ Partial | Basic support; full audit pending |
| Keyboard Nav | ⚠️ Partial | Limited to tab navigation |
| Motion | ✅ Compliant | Animations respect `reduceMotion` |

## Accessibility Utilities

**File:** `lib/utils/accessibility.dart`

### Helper Functions

```dart
// Validate color contrast ratio
bool isAccessibleContrast(Color foreground, Color background, {double ratio = 4.5})

// Minimum touch target size
const double minTouchTargetSize = 48.0;

// WCAG validators
WCAGValidator.isAACompliant(foreground, background)  // 4.5:1
WCAGValidator.isAAACompliant(foreground, background)  // 7:1
WCAGValidator.validateThemeContrast(textColor, bgColor, accentColor)
```

### Semantic Widgets

| Widget | Purpose | Usage |
|--------|---------|-------|
| `SemanticButton` | Touch target + label + enabled state | Wrap any tappable element |
| `SemanticImage` | Image with alt text | Replace bare `Image` widgets |
| `SemanticIconButton` | Icon button with label | Icon-only actions |
| `SemanticCard` | Card with semantic label | Tappable cards |
| `SemanticTextField` | Input with label | All text fields |

### Usage Example

```dart
SemanticButton(
  onTap: () => addToCart(),
  semanticLabel: 'Add ${product.name} to cart',
  child: Icon(Icons.shopping_cart),
)
```

## Dark Mode Accessibility

**File:** `dark_mode_audit.md` — full audit report

### Contrast Ratios (Verified)

| Element | Ratio | WCAG Level |
|---------|-------|------------|
| Primary text on surface | 10.5:1 | AAA |
| Secondary text on surface | 7.2:1 | AA+ |
| Primary color buttons | 7.5:1 | AA+ |
| Error states | 8.3:1 | AAA |
| Disabled states | 4.8:1 | AA |
| Dark mode text | 13.2:1 | AAA |

### Theme-Aware Pattern

```dart
// ✅ CORRECT — theme-aware
Text(
  'Hello',
  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
    color: Theme.of(context).colorScheme.onSurface,
  ),
)

// ❌ WRONG — hardcoded
Text(
  'Hello',
  style: const TextStyle(color: Colors.black),
)
```

### Color Tokens for Accessibility

| Token | Light Mode | Dark Mode | Use |
|-------|-----------|-----------|-----|
| `onSurface` | #1A1A1A | #E5E5E5 | Primary text |
| `onSurfaceVariant` | #666666 | #A0A0A0 | Secondary text |
| `surface` | #FFFFFF | #1E1E1E | Card backgrounds |
| `surfaceVariant` | #F5F5F5 | #2A2A2A | Secondary backgrounds |
| `primary` | #C8442A | #E8654A | CTAs, links |
| `error` | #B00020 | #CF6679 | Error states |
| `outline` | #CCCCCC | #444444 | Borders, dividers |

## Testing Checklist

### Automated Testing

```dart
// Contrast validation in tests
test('text meets WCAG AA contrast', () {
  final textColor = AppColors.textPrimary;
  final bgColor = AppColors.surface;
  expect(
    WCAGValidator.isAACompliant(textColor, bgColor),
    isTrue,
  );
});
```

### Manual Testing

- [ ] Test with screen reader (VoiceOver on iOS, TalkBack on Android)
- [ ] Navigate entire checkout flow using only keyboard/switch access
- [ ] Verify all images have alt text
- [ ] Check all form fields have labels
- [ ] Test with large text size (200%)
- [ ] Test with high contrast mode
- [ ] Verify focus indicators are visible
- [ ] Test with `reduceMotion` enabled
- [ ] Check color-only indicators have text alternatives

### Screen Reader Testing

| Flow | VoiceOver (iOS) | TalkBack (Android) |
|------|-----------------|-------------------|
| Login | ✅ Tested | ⬜ Pending |
| Signup | ✅ Tested | ⬜ Pending |
| Product Browse | ⬜ Pending | ⬜ Pending |
| Add to Cart | ⬜ Pending | ⬜ Pending |
| Checkout | ⬜ Pending | ⬜ Pending |
| Order Tracking | ⬜ Pending | ⬜ Pending |

## Known Issues

1. **Skeleton loaders** use `Colors.white`/`Colors.black12` — acceptable for shimmer but not fully theme-aware
2. **MPesa processing screen** uses hardcoded `Colors.white` for animation overlays — acceptable for celebration effects
3. **Order status badges** use `Colors.grey[200]` in one location — should use `surfaceVariant`
4. **Some icon buttons** in the app bar don't have semantic labels

## Improving Accessibility

### Priority 1: Critical Flows
1. Add `Semantics` labels to all buttons in auth flow
2. Add `Semantics` labels to cart/checkout flow
3. Add `Semantics` labels to payment selection

### Priority 2: Product Browsing
1. Add `Semantics` to product cards
2. Add `Semantics` to search/filter UI
3. Add `Semantics` to category navigation

### Priority 3: Profile & Settings
1. Add `Semantics` to profile menu items
2. Add `Semantics` to settings toggles
3. Add `Semantics` to notification items

## Resources

- [WCAG 2.1 Quick Reference](https://www.w3.org/WAI/WCAG21/quickref/)
- [Flutter Accessibility Guide](https://docs.flutter.dev/accessibility-and-localization/accessibility)
- [Material Design Accessibility](https://m3.material.io/foundations/accessible-design)
- [axe DevTools](https://www.deque.com/axe/devtools/) — automated accessibility testing
