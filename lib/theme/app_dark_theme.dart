import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

ThemeData darkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,
    primaryColor: AppColors.primary,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      primaryContainer: AppColors.primaryLight,
      secondary: AppColors.secondary,
      secondaryContainer: AppColors.secondaryLight,
      surface: AppColors.darkSurface,
      surfaceContainerHighest: AppColors.darkSurfaceVariant,
      error: AppColors.error,
      outline: AppColors.grey600,
      outlineVariant: AppColors.grey700,
      scrim: AppColors.black,
      inverseSurface: AppColors.grey100,
      inversePrimary: AppColors.primaryLight,
    ),
    textTheme: TextTheme(
      displayLarge:
          AppTextStyles.displayLarge.withColor(AppColors.darkTextPrimary),
      displayMedium:
          AppTextStyles.displayMedium.withColor(AppColors.darkTextPrimary),
      displaySmall:
          AppTextStyles.displaySmall.withColor(AppColors.darkTextPrimary),
      headlineLarge:
          AppTextStyles.headlineLarge.withColor(AppColors.darkTextPrimary),
      headlineMedium:
          AppTextStyles.headlineMedium.withColor(AppColors.darkTextPrimary),
      headlineSmall:
          AppTextStyles.headlineSmall.withColor(AppColors.darkTextPrimary),
      titleLarge: AppTextStyles.titleLarge.withColor(AppColors.darkTextPrimary),
      titleMedium:
          AppTextStyles.titleMedium.withColor(AppColors.darkTextSecondary),
      titleSmall:
          AppTextStyles.titleSmall.withColor(AppColors.darkTextSecondary),
      bodyLarge: AppTextStyles.bodyLarge.withColor(AppColors.darkTextPrimary),
      bodyMedium:
          AppTextStyles.bodyMedium.withColor(AppColors.darkTextSecondary),
      bodySmall: AppTextStyles.bodySmall.withColor(AppColors.darkTextTertiary),
      labelLarge: AppTextStyles.labelLarge.withColor(AppColors.darkTextPrimary),
      labelMedium:
          AppTextStyles.labelMedium.withColor(AppColors.darkTextSecondary),
      labelSmall:
          AppTextStyles.labelSmall.withColor(AppColors.darkTextTertiary),
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: AppColors.darkSurface,
      foregroundColor: AppColors.darkTextPrimary,
      titleTextStyle:
          AppTextStyles.headlineSmall.withColor(AppColors.darkTextPrimary),
    ),
    cardTheme: CardThemeData(
      color: AppColors.darkSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.grey600),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.grey600),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: AppTextStyles.bodyMedium.withColor(AppColors.darkTextTertiary),
      labelStyle:
          AppTextStyles.bodyMedium.withColor(AppColors.darkTextSecondary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryButton,
        foregroundColor: AppColors.textOnPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppTextStyles.labelLarge.withColor(AppColors.textOnPrimary),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppTextStyles.labelLarge.withColor(AppColors.primary),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: AppTextStyles.labelLarge.withColor(AppColors.primary),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary;
        }
        return AppColors.darkSurfaceVariant;
      }),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary;
        }
        return AppColors.darkTextTertiary;
      }),
    ),
    dividerColor: AppColors.grey700,
    dividerTheme:
        const DividerThemeData(color: AppColors.grey700, thickness: 1),
  );
}
