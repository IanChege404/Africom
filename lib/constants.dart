import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:afri_commerce/theme/app_colors.dart';

// Just for demo
const productDemoImg1 = "https://i.imgur.com/CGCyp1d.png";
const productDemoImg2 = "https://i.imgur.com/AkzWQuJ.png";
const productDemoImg3 = "https://i.imgur.com/J7mGZ12.png";
const productDemoImg4 = "https://i.imgur.com/q9oF9Yq.png";
const productDemoImg5 = "https://i.imgur.com/MsppAcx.png";
const productDemoImg6 = "https://i.imgur.com/JfyZlnO.png";

// End For demo

const grandisExtendedFont = "Grandis Extended";

// Color constants using design tokens
const Color primaryColor = AppColors.primary;
const Color secondaryColor = AppColors.secondary;

const MaterialColor primaryMaterialColor =
    MaterialColor(0xFFC8442A, <int, Color>{
  50: Color(0xFFE8B5A9),
  100: Color(0xFFE8B5A9),
  200: Color(0xFFD89E8B),
  300: Color(0xFFC8442A),
  400: Color(0xFFB8351F),
  500: Color(0xFFC8442A),
  600: Color(0xFF8B2F1F),
  700: Color(0xFF7B2416),
  800: Color(0xFF6B1A0D),
  900: Color(0xFF5B0F04),
});

const Color blackColor = AppColors.textPrimary;
const Color blackColor80 = AppColors.textSecondary;
const Color blackColor60 = AppColors.textTertiary;
const Color blackColor40 = AppColors.grey400;
const Color blackColor20 = AppColors.grey300;
const Color blackColor10 = AppColors.grey200;
const Color blackColor5 = AppColors.grey100;

const Color whiteColor = AppColors.white;
const Color whileColor80 = Color(0xFFCCCCCC);
const Color whileColor60 = Color(0xFF999999);
const Color whileColor40 = Color(0xFF666666);
const Color whileColor20 = Color(0xFF333333);
const Color whileColor10 = Color(0xFF191919);
const Color whileColor5 = Color(0xFF0D0D0D);

const Color greyColor = AppColors.border;
const Color lightGreyColor = AppColors.grey50;
const Color darkGreyColor = AppColors.grey900;

const Color purpleColor = AppColors.primary;
const Color successColor = AppColors.success;
const Color warningColor = AppColors.warning;
const Color errorColor = AppColors.error;

const double defaultPadding = 16.0;
const double defaultBorderRadious = 12.0;
const Duration defaultDuration = Duration(milliseconds: 300);

final passwordValidator = MultiValidator([
  RequiredValidator(errorText: 'Password is required'),
  MinLengthValidator(8, errorText: 'password must be at least 8 digits long'),
  PatternValidator(r'(?=.*?[#?!@$%^&*-])',
      errorText: 'passwords must have at least one special character')
]);

final emaildValidator = MultiValidator([
  RequiredValidator(errorText: 'Email is required'),
  EmailValidator(errorText: "Enter a valid email address"),
]);

const pasNotMatchErrorText = "passwords do not match";
