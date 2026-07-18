# API Contracts

Currently mock-only. This document defines the expected shapes when swapping to a real backend.

## Mock Data Sources

All providers use hardcoded mock data. Key locations:

| Provider | Mock Data Location |
|----------|-------------------|
| ProductProvider | `lib/models/product_model.dart` — `demoPopularProducts`, `demoFlashSaleProducts`, `demoBestSellersProducts`, `kidsProducts` |
| OrdersProvider | `lib/providers/orders_provider.dart` — `_initializeMockData()` |
| WalletProvider | `lib/providers/wallet_provider.dart` — `_initializeMockData()` |
| NotificationProvider | `lib/providers/notifications_provider.dart` — `_initializeMockData()` |
| CategoryModel | `lib/models/category_model.dart` — `demoCategories`, `demoCategoriesWithImage` |

## Target API Endpoints

### Auth

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| POST | `/auth/signup` | `{ name, phone, password, countryCode }` | `{ user, token }` |
| POST | `/auth/login` | `{ email, password }` | `{ user, token }` |
| POST | `/auth/login-phone` | `{ phone, password, countryCode }` | `{ otpRequired: true }` |
| POST | `/auth/verify-otp` | `{ phone, otp }` | `{ user, token }` |
| POST | `/auth/resend-otp` | `{ phone }` | `{ success }` |
| POST | `/auth/forgot-password` | `{ email }` | `{ success }` |
| POST | `/auth/reset-password` | `{ token, newPassword }` | `{ success }` |
| POST | `/auth/logout` | — | `{ success }` |

### Products

| Method | Endpoint | Query Params | Response |
|--------|----------|-------------|----------|
| GET | `/products` | `?search=&category=&minPrice=&maxPrice=&rating=&page=&limit=` | `{ products: [...], total, page }` |
| GET | `/products/:id` | — | `{ product }` |
| GET | `/products/flash-sale` | — | `{ products: [...] }` |
| GET | `/products/best-sellers` | — | `{ products: [...] }` |
| GET | `/products/kids` | — | `{ products: [...] }` |
| GET | `/categories` | — | `{ categories: [...] }` |
| GET | `/categories/:name/products` | — | `{ products: [...] }` |

### Cart

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| POST | `/cart/items` | `{ productId, quantity, size, color }` | `{ cart }` |
| PUT | `/cart/items/:id` | `{ quantity }` | `{ cart }` |
| DELETE | `/cart/items/:id` | — | `{ cart }` |
| POST | `/cart/coupon` | `{ code }` | `{ discount, total }` |

### Orders

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| GET | `/orders` | `?status=` | `{ orders: [...] }` |
| GET | `/orders/:id` | — | `{ order }` |
| POST | `/orders` | `{ cartItems, deliveryAddress, paymentMethod, deliveryMethod }` | `{ order }` |
| POST | `/orders/:id/cancel` | `{ reason }` | `{ order }` |
| GET | `/orders/:id/tracking` | — | `{ tracking: { status, steps, estimatedDelivery } }` |
| POST | `/orders/:id/reorder` | — | `{ order }` |

### Payment

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| GET | `/payment/methods` | — | `{ methods: [...] }` |
| POST | `/payment/methods` | `{ type, phone/cardNumber, ... }` | `{ method }` |
| PUT | `/payment/methods/:id` | `{ ... }` | `{ method }` |
| DELETE | `/payment/methods/:id` | — | `{ success }` |
| POST | `/payment/mpesa/stk-push` | `{ phone, amount }` | `{ transactionId }` |
| GET | `/payment/mpesa/status/:id` | — | `{ status }` |

### Addresses

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| GET | `/addresses` | — | `{ addresses: [...] }` |
| POST | `/addresses` | `{ fullName, phone, country, region, town, street, landmark }` | `{ address }` |
| PUT | `/addresses/:id` | `{ ... }` | `{ address }` |
| DELETE | `/addresses/:id` | — | `{ success }` |

### Wallet

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| GET | `/wallet` | — | `{ balance, transactions: [...] }` |
| POST | `/wallet/topup` | `{ amount, paymentMethod }` | `{ balance, transaction }` |
| POST | `/wallet/pay` | `{ amount, orderId }` | `{ balance, transaction }` |

### Notifications

| Method | Endpoint | Response |
|--------|----------|----------|
| GET | `/notifications` | `{ notifications: [...] }` |
| PUT | `/notifications/:id/dismiss` | `{ success }` |
| DELETE | `/notifications` | `{ success }` |

### User Profile

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| GET | `/user/profile` | — | `{ user }` |
| PUT | `/user/profile` | `{ name, email, phone, dateOfBirth, gender }` | `{ user }` |
| POST | `/user/profile/image` | FormData (image) | `{ imageUrl }` |
| POST | `/user/verify-phone` | `{ phone }` | `{ otpSent: true }` |
| POST | `/user/verify-email` | — | `{ success }` |

## Mock Validation Rules

| Field | Rule | Error Message |
|-------|------|---------------|
| Phone | ≥ 9 digits | "Phone number must be at least 9 digits" |
| Email | Valid format | "Enter a valid email address" |
| Password | ≥ 8 chars, 1 special char | "Password must be at least 8 digits long" |
| OTP | Exactly 6 digits | "OTP must be 6 digits" |
| Card | 16 digits, MM/YY, 3+ CVV | Basic validation in PaymentProvider |
