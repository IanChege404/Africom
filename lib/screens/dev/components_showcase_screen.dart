import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/afri_bottom_nav.dart';
import 'package:afri_commerce/components/afri_button.dart';
import 'package:afri_commerce/components/afri_chip.dart';
import 'package:afri_commerce/components/afri_country_picker.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';
import 'package:afri_commerce/components/afri_product_card.dart';
import 'package:afri_commerce/components/afri_text_field.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/providers/locale_provider.dart';
import 'package:afri_commerce/providers/theme_provider.dart';

class ComponentsShowcaseScreen extends StatefulWidget {
  const ComponentsShowcaseScreen({super.key});

  @override
  State<ComponentsShowcaseScreen> createState() =>
      _ComponentsShowcaseScreenState();
}

class _ComponentsShowcaseScreenState extends State<ComponentsShowcaseScreen> {
  int _selectedTab = 0;
  bool _chipSelected = true;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Components Showcase (Dev)')),
      bottomNavigationBar: AfriBottomNav(
        currentIndex: _selectedTab,
        cartBadgeCount: 3,
        onTap: (index) => setState(() => _selectedTab = index),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            value: themeProvider.isDarkMode,
            onChanged: (_) => themeProvider.toggleTheme(),
            title: const Text('Toggle theme'),
          ),
          Row(
            children: [
              ElevatedButton(
                onPressed: () => localeProvider.setLocale('en'),
                child: const Text('English'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => localeProvider.setLocale('sw'),
                child: const Text('Swahili'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const AfriButton(label: 'Primary'),
          const SizedBox(height: 8),
          const AfriButton(
              label: 'Secondary', variant: AfriButtonVariant.secondary),
          const SizedBox(height: 8),
          const AfriButton(label: 'Ghost', variant: AfriButtonVariant.ghost),
          const SizedBox(height: 8),
          const AfriButton(label: 'Loading', isLoading: true),
          const SizedBox(height: 16),
          const AfriTextField(hintText: 'Email'),
          const SizedBox(height: 8),
          const AfriTextField(hintText: 'Password', obscureText: true),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              AfriChip(
                label: 'Filter Chip',
                selected: _chipSelected,
                variant: AfriChipVariant.filter,
                onSelected: (value) => setState(() => _chipSelected = value),
              ),
              const AfriChip(
                label: 'Status Chip',
                selected: true,
                variant: AfriChipVariant.status,
                onSelected: _noop,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const AfriCountryPicker(),
          const SizedBox(height: 16),
          AfriProductCard(
            variant: AfriProductCardVariant.grid,
            product: demoPopularProducts.first,
          ),
          const SizedBox(height: 8),
          AfriProductCard(
            variant: AfriProductCardVariant.list,
            product: demoPopularProducts.last,
          ),
          const SizedBox(height: 8),
          const AfriProductCard(variant: AfriProductCardVariant.skeleton),
          const SizedBox(height: 16),
          const AfriEmptyState(
            title: 'Nothing here yet',
            subtitle: 'Start by adding products to your list.',
            ctaText: 'Reload',
            onCtaPressed: _noop,
          ),
        ],
      ),
    );
  }
}

void _noop([bool _ = false]) {}
