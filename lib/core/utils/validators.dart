bool isValidPhoneNumber(String value) {
  final cleaned = value.replaceAll(RegExp(r'[\s\-+]'), '');
  return cleaned.length >= 9 && cleaned.length <= 13;
}

bool isValidOtp(String value) {
  return RegExp(r'^\d{6}$').hasMatch(value);
}

bool isRequired(String value) => value.trim().isNotEmpty;
