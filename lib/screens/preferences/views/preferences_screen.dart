import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';
import 'package:afri_commerce/providers/locale_provider.dart';
import 'package:afri_commerce/providers/settings_provider.dart';
import 'package:afri_commerce/providers/theme_provider.dart';

class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AfriLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(defaultPadding),
        children: [
          Text(
            'Personalize your app experience',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          const SizedBox(height: defaultPadding * 1.5),
          _SectionCard(
            title: 'Language',
            child: Consumer<LocaleProvider>(
              builder: (context, localeProvider, _) {
                return Row(
                  children: [
                    Expanded(
                      child: _ChoiceButton(
                        label: 'English',
                        selected: localeProvider.isEnglish,
                        onTap: () => localeProvider.setLocale('en'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ChoiceButton(
                        label: 'Kiswahili',
                        selected: localeProvider.isSwahili,
                        onTap: () => localeProvider.setLocale('sw'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: defaultPadding),
          _SectionCard(
            title: 'Currency',
            child: Consumer<SettingsProvider>(
              builder: (context, settingsProvider, _) {
                return DropdownButtonFormField<String>(
                  initialValue: settingsProvider.currencyCode,
                  decoration: InputDecoration(
                    labelText: 'Display Currency',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'KES', child: Text('KES')),
                    DropdownMenuItem(value: 'UGX', child: Text('UGX')),
                    DropdownMenuItem(value: 'TZS', child: Text('TZS')),
                    DropdownMenuItem(value: 'USD', child: Text('USD')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      settingsProvider.setCurrencyCode(value);
                    }
                  },
                );
              },
            ),
          ),
          const SizedBox(height: defaultPadding),
          _SectionCard(
            title: 'Appearance',
            child: Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) {
                return SegmentedButton<ThemeMode>(
                  segments: const <ButtonSegment<ThemeMode>>[
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode),
                    ),
                  ],
                  selected: <ThemeMode>{themeProvider.themeMode},
                  onSelectionChanged: (Set<ThemeMode> selection) {
                    themeProvider.setThemeMode(selection.first);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: defaultPadding),
          _SectionCard(
            title: 'Security',
            child: Consumer<SettingsProvider>(
              builder: (context, settingsProvider, _) {
                return SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Biometric login'),
                  subtitle:
                      const Text('Use fingerprint or Face ID when available'),
                  value: settingsProvider.biometricEnabled,
                  onChanged: settingsProvider.setBiometricEnabled,
                );
              },
            ),
          ),
          const SizedBox(height: defaultPadding),
          _SectionCard(
            title: 'Data & App',
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Clear cache'),
                  subtitle: const Text('Current cache size: -- MB'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Cache clear not yet available')),
                    );
                  },
                ),
                const Divider(height: 1),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('App version'),
                  subtitle: Text('1.0.0+1'),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Check for updates'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('You are on the latest version')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline,
          width: selected ? 2 : 1,
        ),
        backgroundColor: selected
            ? Theme.of(context).colorScheme.primaryContainer
            : Colors.transparent,
      ),
      child: Text(label),
    );
  }
}
