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
      'commonEnglish': 'English',
      'commonSwahili': 'Swahili',
      'themeLabel': 'Toggle theme',
      'languageLabel': 'Toggle language',
      'markOnboardingComplete': 'Mark onboarding complete',
      'showcaseTitle': 'Components Showcase (Dev)',
    },
    'sw': {
      'appTitle': 'Afri Commerce',
      'commonContinue': 'Endelea',
      'commonEnglish': 'Kiingereza',
      'commonSwahili': 'Kiswahili',
      'themeLabel': 'Badilisha mandhari',
      'languageLabel': 'Badilisha lugha',
      'markOnboardingComplete': 'Kamilisha utangulizi',
      'showcaseTitle': 'Mionyesho ya Vipengele (Dev)',
    },
  };

  String _t(String key) =>
      _strings[locale.languageCode]?[key] ?? _strings['en']![key] ?? key;

  String get appTitle => _t('appTitle');
  String get commonContinue => _t('commonContinue');
  String get commonEnglish => _t('commonEnglish');
  String get commonSwahili => _t('commonSwahili');
  String get themeLabel => _t('themeLabel');
  String get languageLabel => _t('languageLabel');
  String get markOnboardingComplete => _t('markOnboardingComplete');
  String get showcaseTitle => _t('showcaseTitle');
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
