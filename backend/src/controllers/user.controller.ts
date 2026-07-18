import { Request, Response } from 'express';
import { UserService } from '../services/user.service';
import { uploadToS3 } from '../utils/s3-upload';
import { AuthRequest } from '../middleware/auth.middleware';

export class UserController {
  static async getProfile(req: AuthRequest, res: Response) {
    try {
      if (!req.userId) return res.status(401).json({ error: 'Unauthorized' });
      const profile = await UserService.getUserProfile(req.userId);
      res.json(profile);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async updateProfile(req: AuthRequest, res: Response) {
    try {
      if (!req.userId) return res.status(401).json({ error: 'Unauthorized' });
      const updated = await UserService.updateProfile(req.userId, req.body);
      res.json(updated);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async uploadProfileImage(req: AuthRequest, res: Response) {
    try {
      if (!req.userId) return res.status(401).json({ error: 'Unauthorized' });
      if (!req.file) return res.status(400).json({ error: 'No file provided' });

      const imageUrl = await uploadToS3(req.file, 'profile-images');
      const updated = await UserService.updateProfileImage(req.userId, imageUrl);
      res.json({ imageUrl, user: updated });
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async getAddresses(req: AuthRequest, res: Response) {
    try {
      if (!req.userId) return res.status(401).json({ error: 'Unauthorized' });
      const addresses = await UserService.getAddresses(req.userId);
      res.json(addresses);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async createAddress(req: AuthRequest, res: Response) {
    try {
      if (!req.userId) return res.status(401).json({ error: 'Unauthorized' });
      const address = await UserService.createAddress(req.userId, req.body);
      res.status(201).json(address);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async updateAddress(req: Request, res: Response) {
    try {
      const address = await UserService.updateAddress(req.params.id, req.body);
      res.json(address);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async deleteAddress(req: Request, res: Response) {
    try {
      await UserService.deleteAddress(req.params.id);
      res.json({ message: 'Address deleted' });
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }

  static async getWallet(req: AuthRequest, res: Response) {
    try {
      if (!req.userId) return res.status(401).json({ error: 'Unauthorized' });
      const wallet = await UserService.getWallet(req.userId);
      res.json(wallet);
    } catch (error: any) {
      res.status(500).json({ error: error.message });
    }
  }
}
