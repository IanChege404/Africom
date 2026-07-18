import { prisma } from '../server';
import { Validators } from '../utils/validators';

interface UpdateProfileData {
  name?: string;
  email?: string;
  dateOfBirth?: string;
  gender?: string;
}

interface CreateAddressData {
  street: string;
  city: string;
  state: string;
  postalCode: string;
  country: string;
  isDefault?: boolean;
}

export class UserService {
  static async getUserProfile(userId: string) {
    if (!userId) throw new Error('User ID is required');
    return prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        phone: true,
        email: true,
        name: true,
        profileImage: true,
        dateOfBirth: true,
        gender: true,
        isPhoneVerified: true,
        isEmailVerified: true,
        createdAt: true,
      },
    });
  }

  static async updateProfile(userId: string, data: UpdateProfileData) {
    if (!userId) throw new Error('User ID is required');
    if (data.email && !Validators.isValidEmail(data.email)) {
      throw new Error('Invalid email format');
    }
    return prisma.user.update({
      where: { id: userId },
      data,
    });
  }

  static async updateProfileImage(userId: string, imageUrl: string) {
    if (!userId) throw new Error('User ID is required');
    if (!imageUrl) throw new Error('Image URL is required');
    return prisma.user.update({
      where: { id: userId },
      data: { profileImage: imageUrl },
    });
  }

  static async getAddresses(userId: string) {
    if (!userId) throw new Error('User ID is required');
    return prisma.address.findMany({
      where: { userId },
    });
  }

  static async createAddress(userId: string, data: CreateAddressData) {
    if (!userId) throw new Error('User ID is required');
    if (!data.street || !data.city || !data.state || !data.postalCode || !data.country) {
      throw new Error('All address fields are required');
    }
    return prisma.address.create({
      data: { userId, ...data },
    });
  }

  static async updateAddress(addressId: string, data: Partial<CreateAddressData>) {
    if (!addressId) throw new Error('Address ID is required');
    return prisma.address.update({
      where: { id: addressId },
      data,
    });
  }

  static async deleteAddress(addressId: string) {
    if (!addressId) throw new Error('Address ID is required');
    return prisma.address.delete({
      where: { id: addressId },
    });
  }

  static async getWallet(userId: string) {
    if (!userId) throw new Error('User ID is required');
    return prisma.wallet.findUnique({
      where: { userId },
    });
  }

  static async updateWalletBalance(userId: string, amount: number) {
    if (!userId) throw new Error('User ID is required');
    return prisma.wallet.update({
      where: { userId },
      data: { balance: { increment: amount } },
    });
  }
}
