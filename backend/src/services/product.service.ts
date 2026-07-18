import { prisma } from '../server';
import { Validators } from '../utils/validators';

interface CreateProductData {
  title: string;
  description?: string;
  price: number;
  priceAfterDiscount?: number;
  discountPercent?: number;
  brandName?: string;
  image?: string;
  inStock?: boolean;
}

export class ProductService {
  static async getAllProducts(skip = 0, take = 20) {
    const normalizedTake = Math.min(take, 100);
    const normalizedSkip = Math.max(skip, 0);
    return prisma.product.findMany({
      skip: normalizedSkip,
      take: normalizedTake,
      orderBy: { createdAt: 'desc' },
    });
  }

  static async getProductById(id: string) {
    if (!id) throw new Error('Product ID is required');
    return prisma.product.findUnique({
      where: { id },
      include: { reviews: true },
    });
  }

  static async createProduct(data: CreateProductData) {
    if (!data.title) throw new Error('Product title is required');
    if (!Validators.isValidPrice(data.price)) throw new Error('Invalid product price');

    return prisma.product.create({
      data: {
        title: data.title,
        description: data.description,
        price: data.price,
        priceAfterDiscount: data.priceAfterDiscount,
        discountPercent: data.discountPercent,
        brandName: data.brandName,
        image: data.image,
        inStock: data.inStock ?? true,
      },
    });
  }

  static async updateProduct(id: string, data: Partial<CreateProductData>) {
    if (!id) throw new Error('Product ID is required');

    if (data.price && !Validators.isValidPrice(data.price)) {
      throw new Error('Invalid product price');
    }

    return prisma.product.update({
      where: { id },
      data,
    });
  }

  static async deleteProduct(id: string) {
    if (!id) throw new Error('Product ID is required');
    return prisma.product.delete({
      where: { id },
    });
  }

  static async searchProducts(query: string) {
    if (!query || query.trim().length === 0) {
      throw new Error('Search query cannot be empty');
    }

    return prisma.product.findMany({
      where: {
        OR: [
          { title: { contains: query, mode: 'insensitive' } },
          { description: { contains: query, mode: 'insensitive' } },
          { brandName: { contains: query, mode: 'insensitive' } },
        ],
      },
      take: 20,
    });
  }
}
