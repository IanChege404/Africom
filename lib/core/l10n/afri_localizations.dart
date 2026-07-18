import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AfriLocalizations {
  AfriLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('en'), Locale('sw')];

  static const LocalizationsDelegate<AfriLocalizations> delegate =
      _AfriLocalizationsDelegate();

  static AfriLocalizations of(BuildContext context) {
    return Localizations.of<AfriLocalizations>(context, AfriLocalizations)!;
  }

  static const _strings = <String, Map<String, String>>{
    'en': {
      'appTitle': 'Afri Commerce',
      'commonContinue': 'Continue',
      'commonSkip': 'Skip',
      'commonSave': 'Save',
      'commonEnglish': 'English',
      'commonSwahili': 'Swahili',
      'selectLanguageTitle': 'Select Language',
      'settingsTitle': 'Settings',
      'loginTitle': 'Log in',
      'loginSubtitle': 'Log in with your phone number to continue shopping.',
      'signupTitle': 'Create Account',
      'signupSubtitle':
          'Create an account with your phone number to start shopping.',
      'forgotPasswordTitle': 'Forgot Password',
      'recoverAccountTitle': 'Recover your account',
      'verifyOtpTitle': 'Verify OTP',
      'profileSetupTitle': 'Profile Setup',
      'passwordResetSuccess': 'Password reset successful',
      'phoneRequired': 'Phone is required',
      'passwordRequired': 'Password is required',
      'nameRequired': 'Full name is required',
      'continueToVerification': 'Continue to Verification',
      'sendOtp': 'Send OTP',
      'resetPassword': 'Reset Password',
      'logInAction': 'Log in',
      'orContinueWith': 'or continue with',
      'themeLabel': 'Toggle theme',
      'languageLabel': 'Toggle language',
      'markOnboardingComplete': 'Mark onboarding complete',
      'showcaseTitle': 'Components Showcase (Dev)',
      // Cart & Checkout
      'addToCart': 'Add to Cart',
      'viewCart': 'View Cart',
      'checkout': 'Checkout',
      'cartEmpty': 'Your cart is empty',
      'subtotal': 'Subtotal',
      'shipping': 'Shipping',
      'total': 'Total',
      'quantity': 'Quantity',
      'remove': 'Remove',
      'continueCheckout': 'Continue to Checkout',
      'selectPaymentMethod': 'Select Payment Method',
      'enterCardDetails': 'Enter Card Details',
      // Product
      'addedToCart': 'Added to cart',
      'removeFromWishlist': 'Remove from Wishlist',
      'addToWishlist': 'Add to Wishlist',
      'price': 'Price',
      'outOfStock': 'Out of Stock',
      'inStock': 'In Stock',
      // Common actions
      'cancel': 'Cancel',
      'delete': 'Delete',
      'edit': 'Edit',
      'back': 'Back',
      'next': 'Next',
      'submit': 'Submit',
      'confirm': 'Confirm',
      'loading': 'Loading...',
      'error': 'Error',
      'success': 'Success',
      'tryAgain': 'Try Again',
    },
    'sw': {
      'appTitle': 'Afri Commerce',
      'commonContinue': 'Endelea',
      'commonSkip': 'Ruka',
      'commonSave': 'Hifadhi',
      'commonEnglish': 'Kiingereza',
      'commonSwahili': 'Kiswahili',
      'selectLanguageTitle': 'Chagua Lugha',
      'settingsTitle': 'Mipangilio',
      'loginTitle': 'Ingia',
      'loginSubtitle': 'Ingia kwa nambari yako ya simu kuendelea na ununuzi.',
      'signupTitle': 'Fungua Akaunti',
      'signupSubtitle':
          'Fungua akaunti kwa nambari yako ya simu kuanza kununua.',
      'forgotPasswordTitle': 'Umesahau Nenosiri',
      'recoverAccountTitle': 'Rejesha akaunti yako',
      'verifyOtpTitle': 'Thibitisha OTP',
      'profileSetupTitle': 'Usanidi wa Wasifu',
      'passwordResetSuccess': 'Nenosiri limesetiwa upya kwa mafanikio',
      'phoneRequired': 'Simu inahitajika',
      'passwordRequired': 'Nenosiri linahitajika',
      'nameRequired': 'Jina kamili linahitajika',
      'continueToVerification': 'Endelea Kuthibitisha',
      'sendOtp': 'Tuma OTP',
      'resetPassword': 'Weka Nenosiri Jipya',
      'logInAction': 'Ingia',
      'orContinueWith': 'au endelea kwa',
      'themeLabel': 'Badilisha mandhari',
      'languageLabel': 'Badilisha lugha',
      'markOnboardingComplete': 'Kamilisha utangulizi',
      'showcaseTitle': 'Mionyesho ya Vipengele (Dev)',
      // Cart & Checkout
      'addToCart': 'Ongeza kwenye Karata',
      'viewCart': 'Tazama Karata',
      'checkout': 'Malipo',
      'cartEmpty': 'Karata yako ni tupu',
      'subtotal': 'Jumla ya Sehemu',
      'shipping': 'Utoaji',
      'total': 'Jumla',
      'quantity': 'Kiasi',
      'remove': 'Ondoa',
      'continueCheckout': 'Endelea kwenye Malipo',
      'selectPaymentMethod': 'Chagua Njia ya Malipo',
      'enterCardDetails': 'Ingiza Maelezo ya Kadi',
      // Product
      'addedToCart': 'Imeongezwa kwenye karata',
      'removeFromWishlist': 'Ondoa kwenye Orodha ya Matakano',
      'addToWishlist': 'Ongeza kwenye Orodha ya Matakano',
      'price': 'Bei',
      'outOfStock': 'Hakuna Stoki',
      'inStock': 'Ipo Stoki',
      // Common actions
      'cancel': 'Ghairi',
      'delete': 'Futa',
      'edit': 'Hariri',
      'back': 'Rudi',
      'next': 'Inayofuata',
      'submit': 'Wasilisha',
      'confirm': 'Thibitisha',
      'loading': 'Inapakia...',
      'error': 'Hitilafu',
      'success': 'Mafanikio',
      'tryAgain': 'Jaribu Tena',
    },
  };

  String _t(String key) =>
      _strings[locale.languageCode]?[key] ?? _strings['en']![key] ?? key;

  String get appTitle => _t('appTitle');
  String get commonContinue => _t('commonContinue');
  String get commonSkip => _t('commonSkip');
  String get commonSave => _t('commonSave');
  String get commonEnglish => _t('commonEnglish');
  String get commonSwahili => _t('commonSwahili');
  String get selectLanguageTitle => _t('selectLanguageTitle');
  String get settingsTitle => _t('settingsTitle');
  String get loginTitle => _t('loginTitle');
  String get loginSubtitle => _t('loginSubtitle');
  String get signupTitle => _t('signupTitle');
  String get signupSubtitle => _t('signupSubtitle');
  String get forgotPasswordTitle => _t('forgotPasswordTitle');
  String get recoverAccountTitle => _t('recoverAccountTitle');
  String get verifyOtpTitle => _t('verifyOtpTitle');
  String get profileSetupTitle => _t('profileSetupTitle');
  String get passwordResetSuccess => _t('passwordResetSuccess');
  String get phoneRequired => _t('phoneRequired');
  String get passwordRequired => _t('passwordRequired');
  String get nameRequired => _t('nameRequired');
  String get continueToVerification => _t('continueToVerification');
  String get sendOtp => _t('sendOtp');
  String get resetPassword => _t('resetPassword');
  String get logInAction => _t('logInAction');
  String get orContinueWith => _t('orContinueWith');
  String get themeLabel => _t('themeLabel');
  String get languageLabel => _t('languageLabel');
  String get markOnboardingComplete => _t('markOnboardingComplete');
  String get showcaseTitle => _t('showcaseTitle');
  String get addToCart => _t('addToCart');
  String get viewCart => _t('viewCart');
  String get checkout => _t('checkout');
  String get cartEmpty => _t('cartEmpty');
  String get subtotal => _t('subtotal');
  String get shipping => _t('shipping');
  String get total => _t('total');
  String get quantity => _t('quantity');
  String get remove => _t('remove');
  String get continueCheckout => _t('continueCheckout');
  String get selectPaymentMethod => _t('selectPaymentMethod');
  String get enterCardDetails => _t('enterCardDetails');
  String get addedToCart => _t('addedToCart');
  String get removeFromWishlist => _t('removeFromWishlist');
  String get addToWishlist => _t('addToWishlist');
  String get price => _t('price');
  String get outOfStock => _t('outOfStock');
  String get inStock => _t('inStock');
  String get cancel => _t('cancel');
  String get delete => _t('delete');
  String get edit => _t('edit');
  String get back => _t('back');
  String get next => _t('next');
  String get submit => _t('submit');
  String get confirm => _t('confirm');
  String get loading => _t('loading');
  String get error => _t('error');
  String get success => _t('success');
  String get tryAgain => _t('tryAgain');
}

class _AfriLocalizationsDelegate
    extends LocalizationsDelegate<AfriLocalizations> {
  const _AfriLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AfriLocalizations.supportedLocales.any(
        (supported) => supported.languageCode == locale.languageCode,
      );

  @override
  Future<AfriLocalizations> load(Locale locale) {
    return SynchronousFuture(AfriLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AfriLocalizations> old) =>
      false;
}
