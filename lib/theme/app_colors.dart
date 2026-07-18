import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFFC8442A); // Terracotta
  static const Color primaryLight = Color(0xFFE8B5A9);
  static const Color primaryDark = Color(0xFF8B2F1F);

  // Darkened terracotta used specifically wherever textOnPrimary (white)
  // text sits directly on the primary color (e.g. ElevatedButton /
  // FilledButton backgrounds). White-on-#C8442A measures ~4.87:1 which
  // technically clears WCAG AA (4.5:1) but with little margin; this
  // variant measures ~5.96:1 against pure white for a safer buffer.
  // See app_theme.dart / app_dark_theme.dart button themes.
  static const Color primaryButton = Color(0xFFB23A22);

  // Secondary Colors
  static const Color secondary = Color(0xFFF4A535); // Kente Gold
  static const Color secondaryLight = Color(0xFFFAD6A5);
  static const Color secondaryDark = Color(0xFFD97E0A);

  // Background Colors
  static const Color background = Color(0xFFFAF7F2); // Warm Cream
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);

  // Text Colors
  static const Color textPrimary = Color(0xFF2C2C2C);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textTertiary = Color(0xFFB0B0B0);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // Status Colors
  static const Color success = Color(0xFF2ED573);
  static const Color error = Color(0xFFEA5B5B);
  static const Color warning = Color(0xFFFFBE21);
  static const Color info = Color(0xFF2196F3);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF16161E);
  static const Color grey50 = Color(0xFFF9F9F9);
  static const Color grey100 = Color(0xFFF3F3F4);
  static const Color grey200 = Color(0xFFE8E8E9);
  static const Color grey300 = Color(0xFFD0D0D2);
  static const Color grey400 = Color(0xFFA2A2A5);
  static const Color grey500 = Color(0xFF737378);
  static const Color grey600 = Color(0xFF45454B);
  static const Color grey700 = Color(0xFF2C2C2C);
  static const Color grey800 = Color(0xFF1F1F27);
  static const Color grey900 = Color(0xFF16161E);

  // Border Colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderLight = Color(0xFFF0F0F0);
  static const Color borderDark = Color(0xFFD0D0D0);

  // Disabled Color
  static const Color disabled = Color(0xFFF3F3F4);
  static const Color disabledContent = Color(0xFFB0B0B0);

  // Dark Mode Colors
  static const Color darkBackground = Color(0xFF121218);
  static const Color darkSurface = Color(0xFF1F1F27);
  static const Color darkSurfaceVariant = Color(0xFF2C2C34);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB0B0B0);
  static const Color darkTextTertiary = Color(0xFF757575);

  // Gradient Colors
  static const Gradient primaryGradient = LinearGradient(
    colors: [Color(0xFFC8442A), Color(0xFF8B2F1F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient secondaryGradient = LinearGradient(
    colors: [Color(0xFFF4A535), Color(0xFFD97E0A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Utility
  static const Color transparent = Color(0x00000000);
  static const Color overlay = Color(0x4D000000); // 30% black overlay
  static const Color overlayLight = Color(0x1AFFFFFF); // 10% white overlay
}
