// Unit tests for form validation utilities
// Tests email, password, phone, card number validation

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Email Validation Tests', () {
    test('Valid email addresses pass validation', () {
      expect(isValidEmail('user@example.com'), isTrue);
      expect(isValidEmail('john.doe@company.co.uk'), isTrue);
      expect(isValidEmail('test+tag@domain.org'), isTrue);
    });

    test('Invalid email addresses fail validation', () {
      expect(isValidEmail('invalid.email'), isFalse);
      expect(isValidEmail('user@'), isFalse);
      expect(isValidEmail('@example.com'), isFalse);
      expect(isValidEmail('user @example.com'), isFalse);
      expect(isValidEmail(''), isFalse);
    });

    test('Email validation handles edge cases', () {
      expect(isValidEmail('a@b.co'), isTrue);
      expect(isValidEmail('user+123@test.com'), isTrue);
      expect(isValidEmail('test@localhost'), isFalse); // No TLD
    });
  });

  group('Password Validation Tests', () {
    test('Strong passwords pass validation', () {
      expect(isValidPassword('SecurePass123!'), isTrue);
      expect(isValidPassword('MyPassword@456'), isTrue);
    });

    test('Weak passwords fail validation', () {
      expect(isValidPassword('weak'), isFalse); // Too short
      expect(isValidPassword('12345678'), isFalse); // No letters
      expect(isValidPassword('abcdefgh'), isFalse); // No numbers
    });

    test('Password minimum length requirement', () {
      expect(isValidPassword('Pass1!'), isFalse); // 6 chars
      expect(isValidPassword('Pass123!'), isTrue); // 8 chars
    });
  });

  group('Phone Number Validation Tests', () {
    test('Valid Kenyan phone numbers pass', () {
      expect(isValidPhone('+254712345678'), isTrue);
      expect(isValidPhone('0712345678'), isTrue);
      expect(isValidPhone('+254 712 345 678'), isTrue); // With spaces
    });

    test('Invalid phone numbers fail', () {
      expect(isValidPhone('123'), isFalse);
      expect(isValidPhone('abc123'), isFalse);
      expect(isValidPhone(''), isFalse);
    });

    test('Phone validation accepts common formats', () {
      expect(isValidPhone('+255 22 1234567'), isTrue); // Tanzania
      expect(isValidPhone('+256 7 12345678'), isTrue); // Uganda
    });
  });

  group('Card Number Validation Tests', () {
    test('Valid card numbers pass Luhn check', () {
      expect(isValidCardNumber('4111111111111111'), isTrue); // Visa test
      expect(isValidCardNumber('5555555555554444'), isTrue); // Mastercard test
    });

    test('Invalid card numbers fail', () {
      expect(isValidCardNumber('1234567890123456'), isFalse);
      expect(isValidCardNumber('4111111111111112'), isFalse); // Bad check
      expect(isValidCardNumber('123'), isFalse); // Too short
    });

    test('Card number validation ignores spaces', () {
      expect(isValidCardNumber('4111 1111 1111 1111'), isTrue);
      expect(isValidCardNumber('5555 5555 5555 4444'), isTrue);
    });
  });

  group('Expiry Date Validation Tests', () {
    test('Valid expiry dates pass validation', () {
      expect(isValidExpiry('12/25'), isTrue); // MM/YY format
      expect(isValidExpiry('01/26'), isTrue);
    });

    test('Invalid expiry dates fail', () {
      expect(isValidExpiry('13/25'), isFalse); // Invalid month
      expect(isValidExpiry('12/20'), isFalse); // Past date
      expect(isValidExpiry('12-25'), isFalse); // Wrong format
    });
  });

  group('CVV Validation Tests', () {
    test('Valid CVV codes pass validation', () {
      expect(isValidCVV('123'), isTrue); // 3 digits
      expect(isValidCVV('1234'), isTrue); // 4 digits (Amex)
    });

    test('Invalid CVV codes fail', () {
      expect(isValidCVV('12'), isFalse); // Too short
      expect(isValidCVV('abcd'), isFalse); // Non-numeric
      expect(isValidCVV(''), isFalse);
    });
  });
}

// ============================================================================
// VALIDATOR FUNCTIONS
// ============================================================================

/// Validates email format using regex
bool isValidEmail(String email) {
  if (email.isEmpty) return false;
  final emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  return emailRegex.hasMatch(email);
}

/// Validates password: min 8 chars, at least 1 uppercase, 1 lowercase, 1 number
bool isValidPassword(String password) {
  if (password.length < 8) return false;
  if (!password.contains(RegExp(r'[a-z]'))) return false;
  if (!password.contains(RegExp(r'[A-Z]'))) return false;
  if (!password.contains(RegExp(r'[0-9]'))) return false;
  return true;
}

/// Validates East African phone numbers
bool isValidPhone(String phone) {
  if (phone.isEmpty) return false;
  // Clean phone: remove spaces, dashes, +
  final cleaned = phone.replaceAll(RegExp(r'[\s\-\+]'), '');

  // Check length and numeric
  if (cleaned.length < 9 || cleaned.length > 13) return false;
  if (!cleaned.contains(RegExp(r'^[0-9]+$'))) return false;

  return true;
}

/// Validates card number using Luhn algorithm
bool isValidCardNumber(String cardNumber) {
  final cleaned = cardNumber.replaceAll(RegExp(r'[\s\-]'), '');

  if (cleaned.isEmpty || cleaned.length < 13 || cleaned.length > 19) {
    return false;
  }

  if (!cleaned.contains(RegExp(r'^[0-9]+$'))) {
    return false;
  }

  return _luhnCheck(cleaned);
}

/// Luhn algorithm for card validation
bool _luhnCheck(String cardNum) {
  int sum = 0;
  bool isEven = false;

  for (int i = cardNum.length - 1; i >= 0; i--) {
    int digit = int.parse(cardNum[i]);

    if (isEven) {
      digit *= 2;
      if (digit > 9) digit -= 9;
    }

    sum += digit;
    isEven = !isEven;
  }

  return sum % 10 == 0;
}

/// Validates card expiry in MM/YY format
bool isValidExpiry(String expiry) {
  if (expiry.length != 5 || expiry[2] != '/') return false;

  try {
    final month = int.parse(expiry.substring(0, 2));
    final year = int.parse(expiry.substring(3, 5));

    if (month < 1 || month > 12) return false;

    // Check if expiry is in future (add 2000 to year for comparison)
    final now = DateTime.now();
    final expiryDate = DateTime(2000 + year, month);

    return expiryDate.isAfter(now);
  } catch (e) {
    return false;
  }
}

/// Validates CVV: 3 or 4 digits
bool isValidCVV(String cvv) {
  if (cvv.isEmpty) return false;
  if (cvv.length < 3 || cvv.length > 4) return false;
  return cvv.contains(RegExp(r'^[0-9]{3,4}$'));
}
