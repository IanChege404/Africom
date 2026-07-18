// Country + dial code data for the in-house country picker.
// Replaces the third-party country_code_picker package, which opened its
// dialog on the root Navigator and desynced GoRouter's redirect logic.

class CountryDialCode {
  const CountryDialCode({
    required this.name,
    required this.iso2,
    required this.dialCode,
  });

  final String name;
  final String iso2;
  final String dialCode;

  /// Renders the ISO 3166-1 alpha-2 code as a flag emoji using Unicode
  /// regional indicator symbols (no bundled flag image assets needed).
  String get flagEmoji {
    final code = iso2.toUpperCase().codeUnits;
    return String.fromCharCodes(
      code.map((c) => 0x1F1E6 + (c - 0x41)),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CountryDialCode && other.iso2 == iso2;

  @override
  int get hashCode => iso2.hashCode;
}

/// ISO2 codes shown pinned at the top of the picker.
const List<String> favoriteCountryCodes = ['TZ', 'KE', 'UG', 'NG', 'GH'];

const List<CountryDialCode> countryDialCodes = [
  // Favorites (East & West Africa) first, then the rest alphabetically.
  CountryDialCode(name: 'Tanzania', iso2: 'TZ', dialCode: '+255'),
  CountryDialCode(name: 'Kenya', iso2: 'KE', dialCode: '+254'),
  CountryDialCode(name: 'Uganda', iso2: 'UG', dialCode: '+256'),
  CountryDialCode(name: 'Nigeria', iso2: 'NG', dialCode: '+234'),
  CountryDialCode(name: 'Ghana', iso2: 'GH', dialCode: '+233'),

  CountryDialCode(name: 'Algeria', iso2: 'DZ', dialCode: '+213'),
  CountryDialCode(name: 'Angola', iso2: 'AO', dialCode: '+244'),
  CountryDialCode(name: 'Benin', iso2: 'BJ', dialCode: '+229'),
  CountryDialCode(name: 'Botswana', iso2: 'BW', dialCode: '+267'),
  CountryDialCode(name: 'Burkina Faso', iso2: 'BF', dialCode: '+226'),
  CountryDialCode(name: 'Burundi', iso2: 'BI', dialCode: '+257'),
  CountryDialCode(name: 'Cabo Verde', iso2: 'CV', dialCode: '+238'),
  CountryDialCode(name: 'Cameroon', iso2: 'CM', dialCode: '+237'),
  CountryDialCode(name: 'Chad', iso2: 'TD', dialCode: '+235'),
  CountryDialCode(name: 'Congo (DRC)', iso2: 'CD', dialCode: '+243'),
  CountryDialCode(name: 'Congo (Republic)', iso2: 'CG', dialCode: '+242'),
  CountryDialCode(name: "Côte d'Ivoire", iso2: 'CI', dialCode: '+225'),
  CountryDialCode(name: 'Djibouti', iso2: 'DJ', dialCode: '+253'),
  CountryDialCode(name: 'Egypt', iso2: 'EG', dialCode: '+20'),
  CountryDialCode(name: 'Equatorial Guinea', iso2: 'GQ', dialCode: '+240'),
  CountryDialCode(name: 'Eritrea', iso2: 'ER', dialCode: '+291'),
  CountryDialCode(name: 'Eswatini', iso2: 'SZ', dialCode: '+268'),
  CountryDialCode(name: 'Ethiopia', iso2: 'ET', dialCode: '+251'),
  CountryDialCode(name: 'Gabon', iso2: 'GA', dialCode: '+241'),
  CountryDialCode(name: 'Gambia', iso2: 'GM', dialCode: '+220'),
  CountryDialCode(name: 'Guinea', iso2: 'GN', dialCode: '+224'),
  CountryDialCode(name: 'Guinea-Bissau', iso2: 'GW', dialCode: '+245'),
  CountryDialCode(name: 'Lesotho', iso2: 'LS', dialCode: '+266'),
  CountryDialCode(name: 'Liberia', iso2: 'LR', dialCode: '+231'),
  CountryDialCode(name: 'Libya', iso2: 'LY', dialCode: '+218'),
  CountryDialCode(name: 'Madagascar', iso2: 'MG', dialCode: '+261'),
  CountryDialCode(name: 'Malawi', iso2: 'MW', dialCode: '+265'),
  CountryDialCode(name: 'Mali', iso2: 'ML', dialCode: '+223'),
  CountryDialCode(name: 'Mauritania', iso2: 'MR', dialCode: '+222'),
  CountryDialCode(name: 'Mauritius', iso2: 'MU', dialCode: '+230'),
  CountryDialCode(name: 'Morocco', iso2: 'MA', dialCode: '+212'),
  CountryDialCode(name: 'Mozambique', iso2: 'MZ', dialCode: '+258'),
  CountryDialCode(name: 'Namibia', iso2: 'NA', dialCode: '+264'),
  CountryDialCode(name: 'Niger', iso2: 'NE', dialCode: '+227'),
  CountryDialCode(name: 'Rwanda', iso2: 'RW', dialCode: '+250'),
  CountryDialCode(name: 'Senegal', iso2: 'SN', dialCode: '+221'),
  CountryDialCode(name: 'Sierra Leone', iso2: 'SL', dialCode: '+232'),
  CountryDialCode(name: 'Somalia', iso2: 'SO', dialCode: '+252'),
  CountryDialCode(name: 'South Africa', iso2: 'ZA', dialCode: '+27'),
  CountryDialCode(name: 'South Sudan', iso2: 'SS', dialCode: '+211'),
  CountryDialCode(name: 'Sudan', iso2: 'SD', dialCode: '+249'),
  CountryDialCode(name: 'Togo', iso2: 'TG', dialCode: '+228'),
  CountryDialCode(name: 'Tunisia', iso2: 'TN', dialCode: '+216'),
  CountryDialCode(name: 'Zambia', iso2: 'ZM', dialCode: '+260'),
  CountryDialCode(name: 'Zimbabwe', iso2: 'ZW', dialCode: '+263'),

  CountryDialCode(name: 'Australia', iso2: 'AU', dialCode: '+61'),
  CountryDialCode(name: 'Brazil', iso2: 'BR', dialCode: '+55'),
  CountryDialCode(name: 'Canada', iso2: 'CA', dialCode: '+1'),
  CountryDialCode(name: 'China', iso2: 'CN', dialCode: '+86'),
  CountryDialCode(name: 'France', iso2: 'FR', dialCode: '+33'),
  CountryDialCode(name: 'Germany', iso2: 'DE', dialCode: '+49'),
  CountryDialCode(name: 'India', iso2: 'IN', dialCode: '+91'),
  CountryDialCode(name: 'Italy', iso2: 'IT', dialCode: '+39'),
  CountryDialCode(name: 'Japan', iso2: 'JP', dialCode: '+81'),
  CountryDialCode(name: 'Netherlands', iso2: 'NL', dialCode: '+31'),
  CountryDialCode(name: 'Portugal', iso2: 'PT', dialCode: '+351'),
  CountryDialCode(name: 'Saudi Arabia', iso2: 'SA', dialCode: '+966'),
  CountryDialCode(name: 'Spain', iso2: 'ES', dialCode: '+34'),
  CountryDialCode(name: 'Turkey', iso2: 'TR', dialCode: '+90'),
  CountryDialCode(name: 'United Arab Emirates', iso2: 'AE', dialCode: '+971'),
  CountryDialCode(name: 'United Kingdom', iso2: 'GB', dialCode: '+44'),
  CountryDialCode(name: 'United States', iso2: 'US', dialCode: '+1'),
];

CountryDialCode countryByIso2(String iso2) => countryDialCodes.firstWhere(
      (c) => c.iso2 == iso2.toUpperCase(),
      orElse: () => countryDialCodes.first,
    );
