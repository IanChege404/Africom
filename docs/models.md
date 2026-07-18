# Models

All models are in `lib/models/`. Each uses immutable fields with `copyWith()` for updates.

## ProductModel

**File:** `lib/models/product_model.dart`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | No | Auto-generated from title+brand+price |
| title | String | Yes | Product name |
| brandName | String | Yes | Brand identifier |
| image | String | Yes | Product image URL |
| price | double | Yes | Original price |
| priceAfetDiscount | double? | No | Discounted price |
| dicountpercent | int? | No | Discount percentage |
| rating | double | No | Product rating (0-5) |
| isFavourite | bool | No | Wishlist status |
| isPopular | bool | No | Popular flag |

**Mock data sources:** `demoPopularProducts`, `demoFlashSaleProducts`, `demoBestSellersProducts`, `kidsProducts`

## CartItem

**File:** `lib/models/cart_item_model.dart`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | Unique cart item ID |
| productId | String | Yes | Reference to ProductModel |
| name | String | Yes | Product name (denormalized) |
| price | double | Yes | Unit price |
| image | String | Yes | Product image URL |
| quantity | int | Yes | Mutable — quantity in cart |
| size | String? | No | Selected size |
| color | String? | No | Selected color |

**Computed properties:** `totalPrice` (price × quantity), `subtotal` (alias)

## OrderModel

**File:** `lib/models/order_model.dart`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| orderId | String | Yes | Format: `ORD-YYYY-NNN` |
| cartItems | List\<CartItem\> | Yes | Items in this order |
| subtotal | double | Yes | Sum of item prices |
| deliveryFee | double | Yes | Shipping cost |
| discount | double | Yes | Coupon discount |
| tax | double | Yes | Tax amount |
| total | double | Yes | Final amount |
| status | String | Yes | `Processing`, `Shipped`, `Delivered`, `Cancelled` |
| deliveryAddress | AddressModel | Yes | Delivery destination |
| paymentMethod | String | Yes | `M-Pesa`, `Card`, `Wallet`, `Cash on Delivery` |
| createdAt | DateTime | Yes | Order timestamp |
| estimatedDelivery | DateTime | Yes | Expected delivery date |
| paymentPhone | String? | No | M-Pesa/Airtel phone number |
| cardLast4 | String? | No | Last 4 digits of card |

**Serialization:** Full `toJson()` / `fromJson()` for SharedPreferences persistence.

## AddressModel

**File:** `lib/models/address_model.dart`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | UUID |
| fullName | String | Yes | Recipient name |
| phone | String | Yes | Contact phone |
| country | String | Yes | Country name |
| region | String | Yes | State/province/region |
| town | String | Yes | City/town |
| street | String | Yes | Street address |
| landmark | String? | No | Nearby landmark |
| isDefault | bool | No | Default address flag |
| createdAt | DateTime | No | Creation timestamp |

**Serialization:** Full `toJson()` / `fromJson()`.

## PaymentMethodModel

**File:** `lib/models/payment_method_model.dart`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | UUID |
| type | String | Yes | `mpesa`, `airtel`, `card`, `wallet` |
| phone | String? | No | Phone for mobile money |
| cardNumber | String? | No | Card number (masked in display) |
| cardholderName | String? | No | Cardholder name |
| expiryDate | String? | No | MM/YY format |
| cvv | String? | No | Card CVV |
| isDefault | bool | No | Default payment method |
| createdAt | DateTime | No | Creation timestamp |

**Serialization:** Full `toJson()` / `fromJson()`.

## DeliveryMethodModel

**File:** `lib/models/delivery_method_model.dart`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | `standard`, `express`, `boda`, `pickup` |
| name | String | Yes | Display name |
| costKES | double | Yes | Cost in Kenyan Shillings |
| costUGX | double | Yes | Cost in Ugandan Shillings |
| costTZS | double | Yes | Cost in Tanzanian Shillings |
| estimatedDays | int | Yes | 0 = same day |
| description | String | Yes | Delivery timeframe text |
| icon | String | Yes | Emoji icon |

**Predefined methods:** Standard (3 days, KES 150), Express (1 day, KES 350), Boda Same-Day (KES 200), Store Pickup (Free)

## CategoryModel

**File:** `lib/models/category_model.dart`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| title | String | Yes | Category name |
| image | String? | No | Category image URL |
| svgSrc | String? | No | SVG icon path |
| subCategories | List\<CategoryModel\>? | No | Nested subcategories |

**Predefined data:** `demoCategories` (4 categories with subcategories), `demoCategoriesWithImage` (4 image categories)
