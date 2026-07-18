# Afri Commerce - Complete Setup Guide

## Prerequisites
- Docker & Docker Compose installed
- Node.js 18+ (for local development)
- Flutter SDK installed
- LocalStack running locally (already set up)

## Quick Start

### 1. Start Backend Services with Docker Compose

```bash
cd /home/kernelghost/Parrot-Dev/Dev/Done/Africom
docker-compose up -d
```

This starts:
- PostgreSQL (port 5432)
- Redis (port 6379)
- LocalStack S3 (port 4566)
- Express API (port 3000)

### 2. Initialize Database

```bash
cd backend
npm install
npx prisma migrate dev
npm run seed
```

### 3. Run Backend (if not using Docker)

```bash
cd backend
npm run dev
```

### 4. Run Flutter App

```bash
cd /home/kernelghost/Parrot-Dev/Dev/Done/Africom
flutter pub get
flutter run
```

## API Endpoints

### Authentication
- `POST /api/auth/login` - Login with phone
- `POST /api/auth/verify-otp` - Verify OTP
- `POST /api/auth/refresh-token` - Refresh token
- `POST /api/auth/logout` - Logout

### Products
- `GET /api/products` - List all products
- `GET /api/products?skip=0&take=20` - Paginated products
- `GET /api/products/search?q=query` - Search products
- `GET /api/products/:id` - Get product details
- `POST /api/products` - Create product (admin)
- `PUT /api/products/:id` - Update product (admin)
- `DELETE /api/products/:id` - Delete product (admin)

### Orders
- `POST /api/orders` - Create order
- `GET /api/orders/user` - Get user's orders
- `GET /api/orders/:id` - Get order details
- `PATCH /api/orders/:id/status` - Update status
- `PATCH /api/orders/:id/payment-status` - Update payment status

### User Profile
- `GET /api/users/profile` - Get profile
- `PUT /api/users/profile` - Update profile
- `POST /api/users/profile-image` - Upload profile image

### Addresses
- `GET /api/users/addresses` - List addresses
- `POST /api/users/addresses` - Create address
- `PUT /api/users/addresses/:id` - Update address
- `DELETE /api/users/addresses/:id` - Delete address

### Wallet
- `GET /api/users/wallet` - Get wallet balance

### Payments
- `POST /api/payments/stripe` - Process Stripe payment
- `POST /api/payments/mpesa` - Process M-Pesa payment
- `GET /api/payments/:orderId` - Get payment status

## Test Flow

1. **Login**: 
   - POST to `/api/auth/login` with phone number
   - Receive OTP confirmation

2. **Verify OTP**:
   - POST to `/api/auth/verify-otp` with OTP (any 6 digits for testing)
   - Receive JWT token

3. **Fetch Products**:
   - GET `/api/products`
   - Uses mock data seeded in database

4. **Create Order**:
   - GET `/api/users/addresses` to get address ID
   - POST to `/api/orders` with addressId and items

5. **Profile Updates**:
   - PUT `/api/users/profile` with name, email, etc.
   - Data persists in PostgreSQL & Hive (Flutter)

## Database Schema

- **User** - Authentication & profile data
- **Product** - Product catalog
- **Order** - Order history
- **OrderItem** - Line items in orders
- **Address** - Delivery addresses
- **Payment** - Payment records
- **Wallet** - User wallet balance
- **Review** - Product reviews

## LocalStack S3

Access via: `http://localhost:4566/afri-commerce-local/`

Bucket: `afri-commerce-local`
Upload path: `profile-images/`, `products/`

## Troubleshooting

### Database Connection Error
```bash
docker-compose logs postgres
```

### API Not Responding
```bash
docker-compose logs backend
```

### LocalStack S3 Issues
```bash
docker-compose logs localstack
```

## Performance Notes

- Products load in ~200ms
- Profile updates persist to Hive instantly
- Images stored in LocalStack S3
- JWT tokens expire in 7 days
- Refresh tokens expire in 30 days

## Production Deployment

1. Update `.env` with real credentials
2. Use managed PostgreSQL (RDS, Heroku Postgres)
3. Replace LocalStack with real AWS S3
4. Configure Stripe & M-Pesa keys
5. Deploy to Railway, Render, or AWS
