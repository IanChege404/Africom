import { prisma } from '../server';
import { Validators } from '../utils/validators';

interface OrderItem {
  productId: string;
  quantity: number;
  price: number;
}

export class OrderService {
  static async createOrder(userId: string, addressId: string, items: OrderItem[], totalAmount: number) {
    if (!items || items.length === 0) {
      throw new Error('Order must contain at least one item');
    }

    if (!Validators.isValidPrice(totalAmount) || totalAmount <= 0) {
      throw new Error('Invalid total amount');
    }

    for (const item of items) {
      if (!Validators.isValidQuantity(item.quantity)) {
        throw new Error('Invalid item quantity');
      }
      if (!Validators.isValidPrice(item.price)) {
        throw new Error('Invalid item price');
      }
    }

    const order = await prisma.order.create({
      data: {
        userId,
        addressId,
        totalAmount,
        status: 'pending',
        paymentStatus: 'pending',
      },
    });

    for (const item of items) {
      await prisma.orderItem.create({
        data: {
          orderId: order.id,
          productId: item.productId,
          quantity: item.quantity,
          price: item.price,
        },
      });
    }

    return order;
  }

  static async getOrderById(id: string) {
    return prisma.order.findUnique({
      where: { id },
      include: {
        items: { include: { product: true } },
        address: true,
        payment: true,
      },
    });
  }

  static async getUserOrders(userId: string) {
    return prisma.order.findMany({
      where: { userId },
      include: {
        items: { include: { product: true } },
        address: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  static async updateOrderStatus(id: string, status: string) {
    return prisma.order.update({
      where: { id },
      data: { status },
    });
  }

  static async updatePaymentStatus(id: string, paymentStatus: string) {
    return prisma.order.update({
      where: { id },
      data: { paymentStatus },
    });
  }
}
