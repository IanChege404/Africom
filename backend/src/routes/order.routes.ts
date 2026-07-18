import { Router } from 'express';
import { OrderController } from '../controllers/order.controller';
import { authMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.post('/', authMiddleware, OrderController.create);
router.get('/user', authMiddleware, OrderController.getUserOrders);
router.get('/:id', authMiddleware, OrderController.getById);
router.patch('/:id/status', authMiddleware, OrderController.updateStatus);
router.patch('/:id/payment-status', authMiddleware, OrderController.updatePaymentStatus);

export default router;
