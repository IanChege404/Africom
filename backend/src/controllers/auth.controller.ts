import { Request, Response } from 'express';
import { AuthService } from '../services/auth.service';
import { Validators } from '../utils/validators';

export class AuthController {
  static async signup(req: Request, res: Response) {
    try {
      const { name, phone, password } = req.body;

      if (!name || !phone || !password) {
        return res.status(400).json({ error: 'Name, phone, and password are required' });
      }

      if (!Validators.isValidPhone(phone)) {
        return res.status(400).json({ error: 'Invalid phone number format' });
      }

      if (!password || password.length < 6) {
        return res.status(400).json({ error: 'Password must be at least 6 characters' });
      }

      const result = await AuthService.signup(name, phone, password);
      res.json(result);
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }

  static async login(req: Request, res: Response) {
    try {
      const { phone, password } = req.body;

      if (!phone) {
        return res.status(400).json({ error: 'Phone number is required' });
      }

      if (!Validators.isValidPhone(phone)) {
        return res.status(400).json({ error: 'Invalid phone number format' });
      }

      const result = await AuthService.loginWithPhone(phone, password);
      res.json(result);
    } catch (error: any) {
      res.status(401).json({ error: error.message });
    }
  }

  static async verifyOtp(req: Request, res: Response) {
    try {
      const { phone, otp } = req.body;

      if (!phone || !otp) {
        return res.status(400).json({ error: 'Phone and OTP are required' });
      }

      if (!Validators.isValidPhone(phone)) {
        return res.status(400).json({ error: 'Invalid phone number format' });
      }

      if (!Validators.isValidOTP(otp)) {
        return res.status(400).json({ error: 'OTP must be a 6-digit number' });
      }

      const result = await AuthService.verifyOTP(phone, otp);
      res.json(result);
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }

  static async refreshToken(req: Request, res: Response) {
    try {
      const { refreshToken } = req.body;

      if (!refreshToken) {
        return res.status(400).json({ error: 'Refresh token is required' });
      }

      const tokens = await AuthService.refreshAccessToken(refreshToken);
      res.json({ tokens });
    } catch (error: any) {
      res.status(401).json({ error: error.message });
    }
  }

  static logout(req: Request, res: Response) {
    res.json({ message: 'Logged out successfully' });
  }
}
