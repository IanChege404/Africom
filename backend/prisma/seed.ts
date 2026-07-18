import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';
import fs from 'fs';
import path from 'path';
import { S3Client, PutObjectCommand, CreateBucketCommand, ListBucketsCommand } from '@aws-sdk/client-s3';

const prisma = new PrismaClient();

const s3Client = new S3Client({
  region: process.env.AWS_S3_REGION || 'us-east-1',
  endpoint: process.env.AWS_S3_ENDPOINT || 'http://localhost:4566',
  credentials: {
    accessKeyId: process.env.AWS_ACCESS_KEY_ID || 'test',
    secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY || 'test',
  },
  forcePathStyle: true,
});

const bucketName = process.env.AWS_S3_BUCKET || 'afri-commerce-local';

const TEST_PASSWORD = 'Test@1234';
const testPasswordHash = bcrypt.hashSync(TEST_PASSWORD, 10);

async function ensureBucket() {
  const { Buckets } = await s3Client.send(new ListBucketsCommand({}));
  if (!Buckets?.some((b) => b.Name === bucketName)) {
    await s3Client.send(new CreateBucketCommand({ Bucket: bucketName }));
  }
}

async function uploadAsset(localPath: string, key: string): Promise<string> {
  const body = fs.readFileSync(localPath);
  await s3Client.send(
    new PutObjectCommand({
      Bucket: bucketName,
      Key: key,
      Body: body,
      ContentType: 'image/jpeg',
    })
  );
  return `${process.env.AWS_S3_ENDPOINT || 'http://localhost:4566'}/${bucketName}/${key}`;
}

const testProducts = [
  {
    title: 'Premium Cotton T-Shirt',
    description: 'Comfortable and durable cotton t-shirt',
    price: 24.99,
    priceAfterDiscount: 19.99,
    discountPercent: 20,
    brandName: 'LINDEX',
    image: 'productimg1.jpg',
    rating: 4.5,
    numOfReviews: 128,
  },
  {
    title: 'Sleeveless Tiered Dobby Swing Dress',
    description: 'Elegant sleeveless dress perfect for any occasion',
    price: 49.99,
    priceAfterDiscount: 39.99,
    discountPercent: 20,
    brandName: 'LIPSY LONDON',
    image: 'productimg2.jpg',
    rating: 4.7,
    numOfReviews: 95,
  },
  {
    title: 'Classic Denim Jeans',
    description: 'Timeless denim jeans for everyday wear',
    price: 59.99,
    priceAfterDiscount: null,
    discountPercent: null,
    brandName: 'LEVI',
    image: 'productimg3.jpg',
    rating: 4.4,
    numOfReviews: 234,
  },
  {
    title: 'Cozy Winter Sweater',
    description: 'Warm and comfortable winter sweater',
    price: 45.00,
    priceAfterDiscount: 31.50,
    discountPercent: 30,
    brandName: 'UNIQLO',
    image: 'productimg4.jpg',
    rating: 4.6,
    numOfReviews: 156,
  },
  {
    title: 'Casual Summer Shorts',
    description: 'Perfect shorts for summer activities',
    price: 29.99,
    priceAfterDiscount: 22.49,
    discountPercent: 25,
    brandName: 'GAP',
    image: 'productimg5.jpg',
    rating: 4.3,
    numOfReviews: 87,
  },
];

const testUsers = [
  {
    phone: '+255123456789',
    email: 'user1@example.com',
    name: 'John Doe',
    profileImage: 'avatar1.jpg',
    passwordHash: testPasswordHash,
    isPhoneVerified: true,
    isEmailVerified: true,
  },
  {
    phone: '+254712345678',
    email: 'user2@example.com',
    name: 'Jane Smith',
    profileImage: 'avatar2.jpg',
    passwordHash: testPasswordHash,
    isPhoneVerified: true,
    isEmailVerified: false,
  },
  {
    phone: '+255987654321',
    email: 'user3@example.com',
    name: 'Test User',
    profileImage: 'avatar3.jpg',
    passwordHash: testPasswordHash,
    isPhoneVerified: false,
    isEmailVerified: true,
  },
];

async function main() {
  console.log('🌱 Seeding database...');

  // Clear existing data
  await prisma.review.deleteMany({});
  await prisma.orderItem.deleteMany({});
  await prisma.payment.deleteMany({});
  await prisma.order.deleteMany({});
  await prisma.address.deleteMany({});
  await prisma.wallet.deleteMany({});
  await prisma.product.deleteMany({});
  await prisma.user.deleteMany({});

  // Upload real images to S3 and resolve their URLs
  console.log('🖼️  Uploading images to S3...');
  await ensureBucket();
  const assetsDir = path.join(__dirname, 'assets');
  for (const product of testProducts) {
    const localPath = path.join(assetsDir, 'products', product.image);
    product.image = await uploadAsset(localPath, `products/${product.image}`);
  }
  for (const user of testUsers) {
    const localPath = path.join(assetsDir, 'avatars', user.profileImage);
    user.profileImage = await uploadAsset(localPath, `avatars/${user.profileImage}`);
  }
  console.log('✓ Images uploaded');

  // Create products
  console.log('📦 Creating products...');
  const products = await Promise.all(
    testProducts.map((product) =>
      prisma.product.create({
        data: product,
      })
    )
  );
  console.log(`✓ Created ${products.length} products`);

  // Create users
  console.log('👥 Creating users...');
  const users = await Promise.all(
    testUsers.map((user) =>
      prisma.user.create({
        data: user,
      })
    )
  );
  console.log(`✓ Created ${users.length} users`);

  // Create addresses for users
  console.log('🏠 Creating addresses...');
  for (const user of users) {
    await prisma.address.create({
      data: {
        userId: user.id,
        street: '123 Main Street',
        city: 'Nairobi',
        state: 'Nairobi',
        postalCode: '00100',
        country: 'Kenya',
        isDefault: true,
      },
    });
  }
  console.log(`✓ Created addresses for users`);

  // Create wallets for users
  console.log('💰 Creating wallets...');
  for (const user of users) {
    await prisma.wallet.create({
      data: {
        userId: user.id,
        balance: 50.0,
        currency: 'USD',
      },
    });
  }
  console.log(`✓ Created wallets`);

  // Create sample orders
  console.log('📋 Creating sample orders...');
  const address = await prisma.address.findFirst({
    where: { userId: users[0].id },
  });

  if (address) {
    const order = await prisma.order.create({
      data: {
        userId: users[0].id,
        addressId: address.id,
        totalAmount: 99.98,
        status: 'delivered',
        paymentStatus: 'completed',
        paymentMethod: 'card',
        trackingNumber: 'TRACK123456789',
      },
    });

    // Add order items
    await prisma.orderItem.create({
      data: {
        orderId: order.id,
        productId: products[0].id,
        quantity: 2,
        price: 19.99,
      },
    });
  }
  console.log(`✓ Created sample orders`);

  console.log('✅ Database seeding completed!');
}

main()
  .catch((e) => {
    console.error('❌ Seed error:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
