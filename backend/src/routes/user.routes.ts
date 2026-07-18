import { Router } from 'express';
import multer from 'multer';
import { UserController } from '../controllers/user.controller';
import { authMiddleware } from '../middleware/auth.middleware';

const router = Router();
const upload = multer({ storage: multer.memoryStorage() });

router.get('/profile', authMiddleware, UserController.getProfile);
router.put('/profile', authMiddleware, UserController.updateProfile);
router.post('/profile-image', authMiddleware, upload.single('image'), UserController.uploadProfileImage);

router.get('/addresses', authMiddleware, UserController.getAddresses);
router.post('/addresses', authMiddleware, UserController.createAddress);
router.put('/addresses/:id', authMiddleware, UserController.updateAddress);
router.delete('/addresses/:id', authMiddleware, UserController.deleteAddress);

router.get('/wallet', authMiddleware, UserController.getWallet);

export default router;
