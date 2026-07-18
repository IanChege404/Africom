import { Request, Response } from 'express';
import { OrderService } from '../services/order.service';
import { AuthRequest } from '../middleware/auth.middleware';

export class OrderController {
  static async create(req: AuthRequest, res: Response) {
    try {
      const { addressId, items, totalAmount } = req.body;
      if (!req.userId) return res.status(401).json({ error: 'Unauthorized' });

      const order = await OrderService.createOrder(req.userId, addressId, items, totalAmount);
      res.status(201).json(order);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async getById(req: Request, res: Response) {
    try {
      const order = await OrderService.getOrderById(req.params.id);
      if (!order) return res.status(404).json({ error: 'Order not found' });
      res.json(order);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async getUserOrders(req: AuthRequest, res: Response) {
    try {
      if (!req.userId) return res.status(401).json({ error: 'Unauthorized' });
      const orders = await OrderService.getUserOrders(req.userId);
      res.json(orders);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async updateStatus(req: Request, res: Response) {
    try {
      const { status } = req.body;
      const order = await OrderService.updateOrderStatus(req.params.id, status);
      res.json(order);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async updatePaymentStatus(req: Request, res: Response) {
    try {
      const { paymentStatus } = req.body;
      const order = await OrderService.updatePaymentStatus(req.params.id, paymentStatus);
      res.json(order);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }
}
