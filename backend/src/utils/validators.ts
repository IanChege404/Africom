export class Validators {
  static isValidPhone(phone: string): boolean {
    const phoneRegex = /^\+?[\d\s\-()]{10,}$/;
    return phoneRegex.test(phone);
  }

  static isValidOTP(otp: string): boolean {
    return /^\d{6}$/.test(otp);
  }

  static isValidEmail(email: string): boolean {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  }

  static isValidPrice(price: any): boolean {
    const num = Number(price);
    return !isNaN(num) && num >= 0;
  }

  static isValidQuantity(quantity: any): boolean {
    const num = Number(quantity);
    return Number.isInteger(num) && num > 0;
  }
}
