import { prisma } from '../server';
import { Validators } from '../utils/validators';

export class PaymentService {
  static async createPayment(orderId: string, amount: number) {
    if (!orderId) throw new Error('Order ID is required');
    if (!Validators.isValidPrice(amount)) throw new Error('Invalid amount');

    return prisma.payment.create({
      data: {
        orderId,
        amount,
        status: 'pending',
      },
    });
  }

  static async getPayment(orderId: string) {
    if (!orderId) throw new Error('Order ID is required');
    return prisma.payment.findUnique({
      where: { orderId },
    });
  }

  static async updatePaymentStatus(orderId: string, status: string, transactionId?: string) {
    if (!orderId) throw new Error('Order ID is required');
    const validStatuses = ['pending', 'processing', 'completed', 'failed', 'cancelled'];
    if (!validStatuses.includes(status)) {
      throw new Error('Invalid payment status');
    }

    return prisma.payment.update({
      where: { orderId },
      data: {
        status,
        transactionId,
      },
    });
  }

  static async processStripePayment(orderId: string, amount: number, token: string) {
    if (!orderId || !amount || !token) {
      throw new Error('Order ID, amount, and token are required');
    }
    if (!Validators.isValidPrice(amount)) {
      throw new Error('Invalid amount');
    }

    try {
      const payment = await this.updatePaymentStatus(orderId, 'completed', `stripe_${Date.now()}`);
      await prisma.order.update({
        where: { id: orderId },
        data: { paymentStatus: 'completed' },
      });
      return payment;
    } catch (error) {
      throw new Error(`Stripe payment processing failed: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  static async processMpesaPayment(orderId: string, amount: number, phoneNumber: string) {
    if (!orderId || !amount || !phoneNumber) {
      throw new Error('Order ID, amount, and phone number are required');
    }
    if (!Validators.isValidPrice(amount)) {
      throw new Error('Invalid amount');
    }

    try {
      const payment = await this.updatePaymentStatus(orderId, 'completed', `mpesa_${Date.now()}`);
      await prisma.order.update({
        where: { id: orderId },
        data: { paymentStatus: 'completed' },
      });
      return payment;
    } catch (error) {
      throw new Error(`M-Pesa payment processing failed: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }
}
