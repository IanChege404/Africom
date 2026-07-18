import jwt, { SignOptions } from 'jsonwebtoken';
import bcrypt from 'bcryptjs';
import { prisma } from '../server';

interface TokenPayload {
  userId: string;
  phone: string;
  iat?: number;
  exp?: number;
}

export class AuthService {
  static generateTokens(userId: string, phone: string) {
    const payload: TokenPayload = { userId, phone };
    const jwtSecret = process.env.JWT_SECRET || 'secret';
    const jwtRefreshSecret = process.env.JWT_REFRESH_SECRET || 'refresh-secret';

    const accessToken = jwt.sign(
      payload,
      jwtSecret,
      { expiresIn: process.env.JWT_EXPIRE || '7d' } as SignOptions
    );
    const refreshToken = jwt.sign(
      payload,
      jwtRefreshSecret,
      { expiresIn: process.env.JWT_REFRESH_EXPIRE || '30d' } as SignOptions
    );

    return { accessToken, refreshToken };
  }

  static verifyToken(token: string, isRefresh: boolean = false) {
    try {
      const secret = isRefresh
        ? process.env.JWT_REFRESH_SECRET || 'refresh-secret'
        : process.env.JWT_SECRET || 'secret';

      const decoded = jwt.verify(token, secret) as TokenPayload;
      return decoded;
    } catch (error) {
      return null;
    }
  }

  static async signup(name: string, phone: string, password: string) {
    const existingUser = await prisma.user.findUnique({
      where: { phone },
    });

    if (existingUser) {
      throw new Error('User with this phone number already exists');
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const user = await prisma.user.create({
      data: {
        name,
        phone,
        passwordHash,
      },
    });

    await prisma.wallet.create({
      data: {
        userId: user.id,
        balance: 0,
      },
    });

    const tokens = this.generateTokens(user.id, user.phone);
    const { passwordHash: _, ...safeUser } = user;
    return { user: safeUser, tokens };
  }

  static async loginWithPhone(phone: string, password?: string) {
    let user = await prisma.user.findUnique({
      where: { phone },
    });

    if (!user) {
      if (!password) {
        throw new Error('Password is required');
      }

      const passwordHash = await bcrypt.hash(password, 10);
      user = await prisma.user.create({
        data: {
          phone,
          name: 'User',
          passwordHash,
        },
      });

      // Create default wallet
      await prisma.wallet.create({
        data: {
          userId: user.id,
          balance: 0,
        },
      });
    } else {
      if (!password || !user.passwordHash) {
        throw new Error('Invalid phone number or password');
      }

      const passwordMatches = await bcrypt.compare(password, user.passwordHash);
      if (!passwordMatches) {
        throw new Error('Invalid phone number or password');
      }
    }

    const tokens = this.generateTokens(user.id, user.phone);
    const { passwordHash, ...safeUser } = user;
    return { user: safeUser, tokens, success: true };
  }

  static async verifyOTP(phone: string, otp: string) {
    // In a real app, verify OTP from SMS service
    // For now, accept any 6-digit OTP
    if (otp.length !== 6 || isNaN(Number(otp))) {
      throw new Error('Invalid OTP format');
    }

    const user = await prisma.user.findUnique({
      where: { phone },
    });

    if (!user) {
      throw new Error('User not found');
    }

    // Mark phone as verified
    await prisma.user.update({
      where: { id: user.id },
      data: { isPhoneVerified: true },
    });

    const tokens = this.generateTokens(user.id, user.phone);
    const { passwordHash, ...safeUser } = user;
    return { user: safeUser, tokens };
  }

  static async refreshAccessToken(refreshToken: string) {
    const decoded = this.verifyToken(refreshToken, true);
    if (!decoded) {
      throw new Error('Invalid refresh token');
    }

    const tokens = this.generateTokens(decoded.userId, decoded.phone);
    return tokens;
  }
}
