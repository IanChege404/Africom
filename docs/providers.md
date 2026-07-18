# Providers

All state management uses `ChangeNotifier` via Provider 6.1.0. Registered in `lib/app.dart` MultiProvider.

## Provider Registry (app.dart)

| # | Provider | Registered |
|---|----------|-----------|
| 1 | LocaleProvider | Yes |
| 2 | ThemeProvider | Yes |
| 3 | AuthProvider | Yes |
| 4 | CartProvider | Yes |
| 5 | ProductProvider | Yes |
| 6 | WalletProvider | Yes |
| 7 | AddressProvider | Yes |
| 8 | OrdersProvider | Yes |
| 9 | PaymentProvider | Yes |
| 10 | NotificationProvider | Yes |
| 11 | SettingsProvider | Yes |
| 12 | UserProvider | **No** — exists but not in MultiProvider |

---

## AuthProvider

**File:** `lib/providers/auth_provider.dart`

**State:**

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| _user | User? | null | Current authenticated user |
| _token | String? | null | Mock JWT token |
| _isLoading | bool | false | Loading state |
| _error | String? | null | Error message |
| _tempPhone | String? | null | Phone pending OTP verification |
| _countryCode | String? | '+255' | Default country code (Tanzania) |
| _tempOtp | String? | null | Mock OTP code |
| _otpResendCountdown | int | 0 | Seconds until OTP resend allowed |
| _isPhoneChangeFlow | bool | false | True when verifying phone change |
| _phoneChangeVerified | bool | false | True after phone change verified |

**Public API:**

| Method | Returns | Description |
|--------|---------|-------------|
| `login(email, password)` | Future<void> | Mock email login |
| `loginWithPhone(phone, password)` | Future<void> | Mock phone login → triggers OTP |
| `signup(name, phone, password)` | Future<void> | Mock signup → triggers OTP |
| `verifyOtp(otp)` | Future<void> | Verify OTP, authenticate user |
| `resendOtp()` | Future<void> | Resend OTP (respects countdown) |
| `requestPhoneChangeOtp(phone)` | Future<void> | OTP for phone number change |
| `logout()` | Future<void> | Clear session |
| `updateProfile(name, phone, address)` | Future<void> | Update user profile |
| `setCountryCode(code)` | void | Set country code |
| `clearError()` | void | Clear error state |

**Note:** `User` class is defined inline in this file (lines 3-41), not in `lib/models/`.

---

## ProductProvider

**File:** `lib/providers/product_provider.dart`

**State:**

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| _favorites | List\<String\> | [] | Favorited product IDs |
| _wishlisted | List\<String\> | [] | Wishlisted product IDs |
| _recentSearches | List\<String\> | [] | Recent search queries (max 10) |
| _filteredProducts | List\<ProductModel\> | [] | Current filtered results |
| _minPrice | double | 0 | Filter min price |
| _maxPrice | double | 2000 | Filter max price |
| _selectedCategories | List\<String\> | [] | Active category filters |
| _selectedRatings | List\<int\> | [] | Active rating filters |
| _searchQuery | String | '' | Current search query |

**Public API:**

| Method | Returns | Description |
|--------|---------|-------------|
| `search(query)` | void | Search products, update recent searches |
| `toggleFavorite(id)` | void | Toggle favorite status |
| `toggleWishlist(id)` | void | Toggle wishlist status |
| `applyFilters(min, max, categories, ratings)` | void | Apply all filters at once |
| `clearFilters()` | void | Reset all filters |
| `getAllProducts()` | List\<ProductModel\> | Deduplicated list from all mock sources |
| `getProductById(id)` | ProductModel? | Find product by generated ID |
| `getFlashSaleProducts()` | List\<ProductModel\> | Flash sale products |
| `getProductsByCategory(cat)` | List\<ProductModel\> | Products by category (mock) |

**Mock data sources:** `demoPopularProducts`, `demoFlashSaleProducts`, `demoBestSellersProducts`, `kidsProducts`

---

## CartProvider

**File:** `lib/providers/cart_provider.dart`

**State:**

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| _items | List\<CartItem\> | [] | Cart items |
| _couponCode | String? | null | Applied coupon code |
| _discountAmount | double | 0.0 | Coupon discount |
| _shippingCost | double | 0.0 | Delivery cost |
| _taxAmount | double | 0.0 | Tax amount |
| _selectedDeliveryMethod | DeliveryMethodModel? | null | Selected delivery |

**Computed:**

| Getter | Formula |
|--------|---------|
| `subtotal` | sum of item.subtotal |
| `total` | subtotal - discount + shipping + tax |

**Public API:**

| Method | Description |
|--------|-------------|
| `addItem(item)` | Add item (merges if same productId+size+color) |
| `removeItem(id)` | Remove by item ID |
| `updateQuantity(id, qty)` | Set quantity (removes if ≤ 0) |
| `applyCoupon(code)` | Apply coupon (SAVE10 = 10%, SAVE20 = 20%) |
| `removeCoupon()` | Remove coupon |
| `setDeliveryMethod(method)` | Set delivery, update shipping cost |
| `clear()` | Clear cart entirely |

---

## OrdersProvider

**File:** `lib/providers/orders_provider.dart`

**Persistence:** SharedPreferences (JSON serialization)

**State:**

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| _orders | List\<OrderModel\> | 5 mock orders | All orders |
| _selectedStatus | String | 'All' | Active status filter |

**Public API:**

| Method | Returns | Description |
|--------|---------|-------------|
| `createOrder(order)` | Future\<String\> | Create order, persist, return orderId |
| `cancelOrder(id)` | Future\<void\> | Cancel processing orders |
| `reorder(id)` | Future\<String?\> | Create new order from existing |
| `returnOrder(id, reason)` | Future\<void\> | Log return request (stub) |
| `filterByStatus(status)` | void | Filter orders by status |
| `getOrderById(id)` | OrderModel? | Find order |
| `updateOrderStatus(id, status)` | Future\<void\> | Update status |

**Order statuses:** Processing, Shipped, Delivered, Cancelled

---

## PaymentProvider

**File:** `lib/providers/payment_provider.dart`

**Persistence:** SharedPreferences

**State:**

| Field | Type | Description |
|-------|------|-------------|
| _paymentMethods | List\<PaymentMethodModel\> | Saved payment methods |
| _selectedPaymentMethod | PaymentMethodModel? | Currently selected |

**Public API:**

| Method | Description |
|--------|-------------|
| `addPaymentMethod(...)` | Add new payment (mpesa/airtel/card/wallet) |
| `updatePaymentMethod(id, ...)` | Update existing |
| `deletePaymentMethod(id)` | Remove |
| `selectPaymentMethod(id)` | Select by ID |
| `selectPaymentByType(type)` | Select first of type |
| `validateCard(number, expiry, cvv)` | Basic card validation |
| `clearAll()` | Remove all methods |

---

## WalletProvider

**File:** `lib/providers/wallet_provider.dart`

**Persistence:** SharedPreferences (balance only)

**State:**

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| _balance | double | 15000.0 | Wallet balance |
| _transactions | List\<Transaction\> | 8 mock | Transaction history |
| _selectedFilter | String | 'All' | Filter: All/Credits/Debits |

**Public API:**

| Method | Description |
|--------|-------------|
| `addCredit(amount, desc, method)` | Add funds |
| `debit(amount, desc)` | Deduct funds (checks balance) |
| `filterTransactions(filter)` | Filter by type |
| `getGroupedTransactions()` | Grouped by date (Today/Yesterday/...) |

---

## AddressProvider

**File:** `lib/providers/address_provider.dart`

**Persistence:** SharedPreferences

**State:**

| Field | Type | Description |
|-------|------|-------------|
| _addresses | List\<AddressModel\> | Saved addresses |
| _selectedAddress | AddressModel? | Currently selected |

**Public API:**

| Method | Description |
|--------|-------------|
| `addAddress(...)` | Add new address (first becomes default) |
| `updateAddress(id, ...)` | Update existing |
| `deleteAddress(id)` | Remove |
| `selectAddress(id)` | Select by ID |
| `clearAll()` | Remove all |

---

## NotificationProvider

**File:** `lib/providers/notifications_provider.dart`

**Persistence:** SharedPreferences (dismissed IDs only)

**State:**

| Field | Type | Description |
|-------|------|-------------|
| _notifications | List\<NotificationModel\> | 8 mock notifications |

**Public API:**

| Method | Description |
|--------|-------------|
| `dismissNotification(id)` | Mark as dismissed |
| `addNotification(title, subtitle, icon)` | Add new notification |
| `clearAllNotifications()` | Remove all |
| `getGroupedNotifications()` | Grouped by date |

---

## SettingsProvider

**File:** `lib/providers/settings_provider.dart`

**Persistence:** SharedPreferences

**State:** Notification channel toggles (orders/promotions/messages/system × push/sms/email), onboarding state, biometric, terms, currency code.

**Key getters:** `onboardingCompleted`, `biometricEnabled`, `termsAccepted`, `currencyCode`

---

## ThemeProvider

**File:** `lib/providers/theme_provider.dart`

**Persistence:** SharedPreferences

Manages ThemeMode (light/dark/system). Used by MaterialApp for theme switching.

---

## LocaleProvider

**File:** `lib/providers/locale_provider.dart`

**Persistence:** SharedPreferences

Manages app locale. Currently supports 'en' and 'sw'.

---

## UserProvider

**File:** `lib/providers/user_provider.dart`

**Not registered in MultiProvider.** Defines `UserProfile` model and profile management methods (update, verify phone/email). Exists but unused in the app's provider tree.

---

## Local Storage Keys

| Key | Provider | Type | Description |
|-----|----------|------|-------------|
| `user_orders` | OrdersProvider | String (JSON) | Serialized orders |
| `payment_methods` | PaymentProvider | String (JSON) | Serialized payment methods |
| `selected_payment_id` | PaymentProvider | String | Selected payment method ID |
| `saved_addresses` | AddressProvider | String (JSON) | Serialized addresses |
| `selected_address_id` | AddressProvider | String | Selected address ID |
| `wallet_balance` | WalletProvider | double | Wallet balance |
| `dismissed_notifications` | NotificationProvider | List\<String\> | Dismissed notification IDs |
| `selected_locale` | LocaleProvider | String | Language code |
| `theme_mode` | ThemeProvider | String | light/dark/system |
| `onboarding_completed` | SettingsProvider | bool | Onboarding done |
| `biometric_enabled` | SettingsProvider | bool | Biometric enabled |
| `terms_accepted` | SettingsProvider | bool | Terms accepted |
| `currency_code` | SettingsProvider | String | Currency code |
