/// Form validation utilities for the e-commerce app
/// Provides validators for email, password, phone, card numbers, etc.

/// Validates email format
String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return 'Email is required';
  }
  
  final emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  
  if (!emailRegex.hasMatch(value)) {
    return 'Please enter a valid email address';
  }
  
  return null;
}

/// Validates password strength (min 8 chars, uppercase, lowercase, number)
String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Password is required';
  }
  
  if (value.length < 8) {
    return 'Password must be at least 8 characters long';
  }
  
  if (!value.contains(RegExp(r'[A-Z]'))) {
    return 'Password must contain at least one uppercase letter';
  }
  
  if (!value.contains(RegExp(r'[a-z]'))) {
    return 'Password must contain at least one lowercase letter';
  }
  
  if (!value.contains(RegExp(r'[0-9]'))) {
    return 'Password must contain at least one number';
  }
  
  return null;
}

/// Validates password confirmation matches original password
String? validatePasswordConfirm(String? value, String? originalPassword) {
  if (value == null || value.isEmpty) {
    return 'Please confirm your password';
  }
  
  if (value != originalPassword) {
    return 'Passwords do not match';
  }
  
  return null;
}

/// Validates phone number (East African format)
String? validatePhone(String? value) {
  if (value == null || value.isEmpty) {
    return 'Phone number is required';
  }
  
  // Clean phone: remove spaces, dashes, +
  final cleaned = value.replaceAll(RegExp(r'[\s\-\+]'), '');
  
  if (cleaned.length < 9 || cleaned.length > 13) {
    return 'Please enter a valid phone number';
  }
  
  if (!cleaned.contains(RegExp(r'^[0-9]+$'))) {
    return 'Phone number must contain only digits';
  }
  
  return null;
}

/// Validates card number using Luhn algorithm
String? validateCardNumber(String? value) {
  if (value == null || value.isEmpty) {
    return 'Card number is required';
  }
  
  final cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');
  
  if (cleaned.length < 13 || cleaned.length > 19) {
    return 'Please enter a valid card number';
  }
  
  if (!cleaned.contains(RegExp(r'^[0-9]+$'))) {
    return 'Card number must contain only digits';
  }
  
  if (!_luhnCheck(cleaned)) {
    return 'Please enter a valid card number';
  }
  
  return null;
}

/// Validates card expiry in MM/YY format
String? validateCardExpiry(String? value) {
  if (value == null || value.isEmpty) {
    return 'Expiry date is required';
  }
  
  if (value.length != 5 || value[2] != '/') {
    return 'Expiry date must be in MM/YY format';
  }
  
  try {
    final month = int.parse(value.substring(0, 2));
    final year = int.parse(value.substring(3, 5));
    
    if (month < 1 || month > 12) {
      return 'Please enter a valid month (01-12)';
    }
    
    // Check if expiry is in future
    final now = DateTime.now();
    final expiryDate = DateTime(2000 + year, month);
    
    if (expiryDate.isBefore(now)) {
      return 'Card has expired';
    }
    
    return null;
  } catch (e) {
    return 'Please enter a valid expiry date';
  }
}

/// Validates CVV (3 or 4 digits)
String? validateCVV(String? value) {
  if (value == null || value.isEmpty) {
    return 'CVV is required';
  }
  
  if (value.length < 3 || value.length > 4) {
    return 'CVV must be 3 or 4 digits';
  }
  
  if (!value.contains(RegExp(r'^[0-9]{3,4}$'))) {
    return 'CVV must contain only digits';
  }
  
  return null;
}

/// Validates card holder name
String? validateCardHolder(String? value) {
  if (value == null || value.isEmpty) {
    return 'Card holder name is required';
  }
  
  if (value.length < 3) {
    return 'Please enter a valid name';
  }
  
  return null;
}

/// Validates name field
String? validateName(String? value) {
  if (value == null || value.isEmpty) {
    return 'Name is required';
  }
  
  if (value.length < 2) {
    return 'Name must be at least 2 characters long';
  }
  
  return null;
}

/// Validates address field
String? validateAddress(String? value) {
  if (value == null || value.isEmpty) {
    return 'Address is required';
  }
  
  if (value.length < 5) {
    return 'Please enter a complete address';
  }
  
  return null;
}

/// Validates city/town field
String? validateCity(String? value) {
  if (value == null || value.isEmpty) {
    return 'City is required';
  }
  
  if (value.length < 2) {
    return 'Please enter a valid city name';
  }
  
  return null;
}

/// Validates postal code field
String? validatePostalCode(String? value) {
  if (value == null || value.isEmpty) {
    return 'Postal code is required';
  }
  
  if (value.length < 3) {
    return 'Please enter a valid postal code';
  }
  
  return null;
}

/// Validates coupon code
String? validateCouponCode(String? value) {
  if (value == null || value.isEmpty) {
    return 'Coupon code is required';
  }
  
  if (value.length < 3) {
    return 'Coupon code must be at least 3 characters';
  }
  
  return null;
}

/// Validates search query
String? validateSearchQuery(String? value) {
  if (value == null || value.isEmpty) {
    return 'Please enter a search term';
  }
  
  if (value.length < 2) {
    return 'Search term must be at least 2 characters';
  }
  
  return null;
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

/// Password strength checker (returns score 0-4)
int checkPasswordStrength(String password) {
  int strength = 0;
  
  if (password.length >= 8) strength++;
  if (password.contains(RegExp(r'[A-Z]'))) strength++;
  if (password.contains(RegExp(r'[0-9]'))) strength++;
  if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength++;
  
  return strength;
}

/// Get password strength label
String getPasswordStrengthLabel(int strength) {
  switch (strength) {
    case 0:
    case 1:
      return 'Weak';
    case 2:
      return 'Fair';
    case 3:
      return 'Good';
    case 4:
      return 'Strong';
    default:
      return 'Unknown';
  }
}
