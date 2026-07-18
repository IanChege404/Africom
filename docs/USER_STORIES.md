# Afri Commerce — User Stories

This is the user-story backlog for Afri Commerce, reverse-engineered from the
screens, providers and routes that actually exist in the codebase, then kept
up to date as gaps get closed. Every story below maps to a real, routed
screen — there are no remaining placeholder or dead-end routes.

---

## Auth & Onboarding
- As a new user, I can view an onboarding carousel before signing up (`onboarding_screen.dart`).
- As a user, I can sign up with name/phone/password (`signup_screen.dart`).
- As a user, I can choose how I want to verify my account — SMS, email or an authenticator app (`verification_method_screen.dart`).
- As a user, I can log in with phone/password or Google/Facebook (`login_screen.dart`); social buttons are UI-only and `AuthProvider` is mock-backed pending real API integration.
- As a user, I can verify my phone via OTP, both at login and during signup (`otp_screen.dart`, reused for `/signup-verification`).
- As a user, I can recover a forgotten password (`password_recovery_screen.dart`).
- As a user, I can confirm my current password before setting a new one (`current_password_screen.dart`).
- As a user, I can set a new password (`new_password_screen.dart`) and see a confirmation once it's done (`done_reset_password_screen.dart`).
- As a user, I can set up fingerprint or Face ID sign-in (`setup_biometric_screen.dart`, shared for both biometric types).
- As a user, I can read and accept the Terms of Service before continuing (`terms_of_service_screen.dart`).

## Home & Discovery
- As a shopper, I see a storefront with categories, flash sale, best sellers and popular products (`home_screen.dart`).
- As a shopper, I can browse categories and drill into sub-categories to see matching products (`discover_screen.dart` → `sub_discover_screen.dart`).
- As a shopper, I can search visually by uploading a photo to find similar items (`discover_with_image_screen.dart`).
- As a shopper, I can view a Kids collection landing page (`kids_screen.dart`).
- As a shopper, I can view on-sale/discounted products (`on_sale_screen.dart`).
- As a shopper, I can search for products with filters (`search_screen.dart`) and revisit my recent searches (`search_history_screen.dart`).

## Product
- As a shopper, I can view full product details and add an item to my cart (`product_details_screen.dart`).
- As a shopper, I can tap "Buy Now" on a product to go straight into a guided size/color/quantity selection flow and add-to-cart (`product_buy_now_screen.dart`, reached via `/product/buy-now/:id`).
- As a shopper, I can consult a size guide from within the Buy Now flow (`size_guide_screen.dart`).
- As a shopper, I can read the returns policy on a product page (`product_returns_screen.dart`, embedded inline by design).
- As a shopper, I can check in-store stock/location availability (`location_permission_store_availability_screen.dart`).
- As a shopper, I can read product reviews and write my own (`reviews_screen.dart` → `add_review_screen.dart`, sharing one in-memory review list so a submitted review shows up immediately).

## Cart & Checkout
- As a shopper, I can view/edit my cart (`cart_screen.dart`); coupon logic is mock pending a real promotions backend.
- As a shopper, I can select or add a delivery address during checkout (`address_screen.dart`, `add_address_bottom_sheet.dart`).
- As a shopper, I can choose a delivery method (`delivery_method_screen.dart`).
- As a shopper, I can review my order and place it (`review_payment_screen.dart`).
- As a shopper, I can pay via M-Pesa and see STK-push processing status (`mpesa_processing_screen.dart`).
- As a shopper, I see an order confirmation after checkout (`order_confirmation_screen.dart`), backed by the single `OrdersProvider`.
- As a shopper, I can view, add and remove saved payment methods (`payment_method_screen.dart`, `add_new_card_screen.dart`), with an empty state when none are saved yet (`empty_payment_screen.dart`).

## Orders
- As a shopper, I can view my order history, filterable by status (`orders_list_screen.dart`).
- As a shopper, I can jump straight to my delivered or cancelled orders from elsewhere in the app (`orders_list_screen.dart` reused with an `initialFilter`, routed at `/delivered-orders` and `/canceled-orders`).
- As a shopper, I can view a single order's detail (`order_detail_screen.dart`) and track its delivery status (`order_tracking_screen.dart`).
- As a shopper, I can cancel an order that's still processing, with a reason (`cancel_order_screen.dart`, reachable from a "Cancel" action on processing orders in the orders list).
- Orders are backed by a single `OrdersProvider` (list, detail, tracking, cancel, reorder, and order creation on checkout), persisted locally via `SharedPreferences`.

## Wishlist / Bookmarks
- As a shopper, I can save products to a wishlist and view them (`bookmark_screen.dart`), backed by `ProductProvider`.

## Wallet
- As a user, I can view my wallet balance and transaction history, and top up (`wallet_screen.dart`), with an empty state (`empty_wallet_screen.dart`).

## Notifications
- As a user, I can view a notifications list and clear all (`notifications_list_screen.dart`).
- As a user, I can manage notification preferences (`notification_settings_screen.dart`).
- As a user, I'm prompted to allow OS-level notifications (`notification_permission_screen.dart`).

## Profile & Support
- As a user, I can view/edit my profile (`profile_screen.dart`, `edit_profile_screen.dart`).
- As a user, I can view a help centre / FAQ (`help_centre_screen.dart`) and chat with support (`support_chat_screen.dart`).
- As a user, I can change app language and currency (`preferences_screen.dart`, `language_selection_screen.dart`).
- As a user, I can read about the Afri Commerce brand (`brand_screen.dart`).
- As a user, I can enter/see saved user info during setup (`user_info_screen.dart`).
- As a user, I can add/manage delivery addresses from my profile (`addresses_screen.dart`, `add_new_address_screen.dart`), with an empty state when none exist yet (`no_address_screen.dart`).

## System / Error States
- Empty cart, empty orders, no internet, no notifications, no search results, out of stock, server error — all implemented as illustrated placeholder screens (`lib/screens/states/`).

---

## Resolved since the last audit

These were gaps in a prior pass over the codebase; all have since been closed:

- **Two competing order data models.** `OrderProvider` and `OrdersProvider` were both live, feeding different screens with inconsistent (lowercase vs. capitalized) status strings. Resolved by merging onto a single `OrdersProvider` — it gained `SharedPreferences` persistence and `createOrder`, and all screens now agree on capitalized status strings (`'Processing'`, `'Shipped'`, `'Delivered'`, `'Cancelled'`).
- **Two dead/orphaned screens.** `OrdersScreen` was an unused wrapper — deleted. `ProductBuyNowScreen` had a fully-built UI but no route or entry point — it's now wired up behind a "Buy Now" button on the product page, and driven by the real selected product instead of hardcoded demo data.
- **~23 placeholder routes** (password reset, biometric setup, Terms of Service, add-review, payment cards, order cancel/filter, visual search, etc.) rendered a generic "(placeholder)" screen. All now route to real, functional screens — either purpose-built or, where one already existed, reused (`preferred-language` → `LanguageSelectionScreen`, `signup-verification` → `OtpScreen`, `delivered/canceled-orders` → `OrdersListScreen` with a filter).
- **Four screens were double-routed** to the same destination (`/preferences` + `/settings`, `/get-help` + `/help-centre`, `/chat` + `/support-chat`, `/enable-notification` + `/notification-options`). The unused alias in each pair was removed; the path actually used by the app's own navigation calls was kept.
- **Typo'd identifiers**: `onbording_screnn.dart` → `onbording_screen.dart`, `LocationPermissonStoreAvailabilityScreen` → `LocationPermissionStoreAvailabilityScreen`, and the route constants `current_passowrd`/`cancle_order`/`cancled_orders`/`preferredLanuageScreenRoute` were fixed.
