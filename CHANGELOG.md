# Changelog

All notable changes to Afri Commerce are documented here.

Format based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
Versioning follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2024-01-01

### Added

#### Core
- Feature-based project architecture with Provider state management
- GoRouter navigation with auth guards and deep linking
- Material Design 3 theming (light + dark modes)
- Localization support (English + Swahili, 310+ keys)
- Responsive design (360px–768px+ tested)
- WCAG 2.1 AA accessibility utilities

#### Authentication
- Phone + OTP login flow with country code picker
- Email/password login (mock)
- Signup with profile setup
- Password recovery flow
- Biometric setup screen (fingerprint / Face ID)
- Terms of service screen

#### Product Browsing
- Home screen with flash sale, best sellers, popular products, offers carousel
- Product details with images, sizes, colors, quantity selector
- Buy Now flow with guided size/color selection
- Size guide screen
- Product returns policy
- Store pickup availability
- Added to cart confirmation message
- Product reviews and add review

#### Discovery
- Category browsing with expandable subcategories
- Visual search (image upload)
- Kids collection landing page
- On-sale/discounted products page
- Bookmark/wishlist

#### Search
- Full-text search by product name and brand
- Search history (recent searches)
- Filter by size, color, brand, price, rating
- Sort options
- Empty search results state

#### Cart & Checkout
- Cart with quantity editing, item removal
- Coupon system (mock: SAVE10, SAVE20)
- Delivery address selection (add/edit/delete)
- Delivery method selection (Standard, Express, Boda Same-Day, Store Pickup)
- Multi-currency delivery costs (KES, UGX, TZS)
- Payment method selection (M-Pesa, Card, Wallet, Cash on Delivery)
- M-Pesa STK push processing screen
- Order confirmation

#### Orders
- Order history with status filters (All, Processing, Shipped, Delivered, Cancelled)
- Order detail view
- Order tracking with timeline
- Cancel order with reason
- Reorder functionality
- Order persistence via SharedPreferences

#### Profile & Settings
- Profile view and edit
- Help centre / FAQ
- Support chat
- Language selection (English / Swahili)
- Notification settings (push/SMS/email per category)
- Preferences screen
- Brand information screen

#### Wallet
- Wallet balance display
- Transaction history (grouped by date)
- Credit/debit tracking
- Multi-filter (All, Credits, Debits)

#### Notifications
- In-app notification list
- Notification dismissal
- Notification permissions screen
- Notification settings

#### Address Management
- Add/edit/delete delivery addresses
- Default address selection
- Empty address state

#### Error & State Screens
- No internet connection
- Server error
- Empty cart
- Empty orders
- No search results
- Out of stock
- No notifications

#### UI Components
- 55+ reusable components
- Skeleton loading animations (shimmer)
- Custom modal bottom sheets
- Network image with loader
- Product cards (standard + compact)
- Banner system (L/M/S sizes with variants)
- Empty state and error state widgets
- Custom text fields, chips, buttons

#### Testing
- Unit tests for CartProvider, CartItem model, Validators
- Mock provider implementations (3 variants)
- Test fixtures and shared test data

#### Theming
- Full Material 3 light theme with terracotta primary
- Full Material 3 dark theme
- Design token system (AppColors)
- Custom typography (Plus Jakarta, Grandis Extended, Sora, DM Sans)

### Known Limitations
- All providers use mock data — no real API integration yet
- Cart persistence not implemented (in-memory only)
- UserProvider exists but is not registered in MultiProvider
- Duplicate theme/validator/localization files across `lib/theme/` and `lib/core/`
- ~~Skeleton directory misspelled as `skleton`~~ (fixed)
- ~~Onboarding directory misspelled as `onbording`~~ (fixed)
- Duplicate `lib/core/theme/` directory (removed)
- Duplicate `lib/core/utils/validators.dart` (removed)
