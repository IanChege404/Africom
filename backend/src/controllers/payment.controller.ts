import { Request, Response } from 'express';
import { PaymentService } from '../services/payment.service';
import { AuthRequest } from '../middleware/auth.middleware';

export class PaymentController {
  static async processStripe(req: Request, res: Response) {
    try {
      const { orderId, amount, token } = req.body;
      const payment = await PaymentService.processStripePayment(orderId, amount, token);
      res.json(payment);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async processMpesa(req: Request, res: Response) {
    try {
      const { orderId, amount, phoneNumber } = req.body;
      const payment = await PaymentService.processMpesaPayment(orderId, amount, phoneNumber);
      res.json(payment);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async getPayment(req: Request, res: Response) {
    try {
      const payment = await PaymentService.getPayment(req.params.orderId);
      res.json(payment);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }
}
