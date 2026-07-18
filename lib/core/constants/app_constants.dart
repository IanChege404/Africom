import 'package:flutter/material.dart';

class AppConstants {
  static const List<double> spacing = [4, 8, 12, 16, 20, 24, 32, 40, 48];

  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  static const Duration fastAnimation = Duration(milliseconds: 150);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  static const EdgeInsets screenPadding = EdgeInsets.all(16);

  // Web account deletion URL (required for Google Play Data Safety form)
  // Update this URL with your actual web deletion page
  static const String accountDeletionUrl =
      'https://africommerce.com/account/delete';

  // Privacy policy URL
  static const String privacyPolicyUrl = 'https://africommerce.com/privacy';

  // Terms of service URL
  static const String termsOfServiceUrl = 'https://africommerce.com/terms';
}
