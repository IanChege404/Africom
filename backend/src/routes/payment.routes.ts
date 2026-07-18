import { Router } from 'express';
import { PaymentController } from '../controllers/payment.controller';
import { authMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.post('/stripe', authMiddleware, PaymentController.processStripe);
router.post('/mpesa', authMiddleware, PaymentController.processMpesa);
router.get('/:orderId', authMiddleware, PaymentController.getPayment);

export default router;
