import 'package:flutter/material.dart';

import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/constants/country_dial_codes.dart';

/// In-house country/dial-code picker.
///
/// Replaces the third-party `country_code_picker` package, which opened its
/// selection dialog on the root Navigator and desynced GoRouter's
/// `refreshListenable` redirect logic, kicking the whole app back to the
/// splash route whenever a country was selected. This widget opens its
/// bottom sheet on the local Navigator instead, so it never interacts with
/// route-level redirects.
class AfriCountryPicker extends StatefulWidget {
  const AfriCountryPicker({
    super.key,
    this.initialSelection = 'TZ',
    this.onChanged,
  });

  final String initialSelection;
  final ValueChanged<CountryDialCode>? onChanged;

  @override
  State<AfriCountryPicker> createState() => _AfriCountryPickerState();
}

class _AfriCountryPickerState extends State<AfriCountryPicker> {
  late CountryDialCode _selected;

  @override
  void initState() {
    super.initState();
    _selected = countryByIso2(widget.initialSelection);
  }

  Future<void> _openPicker() async {
    final result = await showModalBottomSheet<CountryDialCode>(
      context: context,
      useRootNavigator: false,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(defaultBorderRadious),
        ),
      ),
      builder: (context) => const _CountryPickerSheet(),
    );

    if (result == null || !mounted) return;
    setState(() => _selected = result);
    widget.onChanged?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(defaultBorderRadious),
      onTap: _openPicker,
      child: InputDecorator(
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        ),
        child: Semantics(
          button: true,
          label: 'Country code, ${_selected.name} ${_selected.dialCode}',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_selected.flagEmoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  _selected.dialCode,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const Icon(Icons.arrow_drop_down, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet();

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  final _searchController = TextEditingController();
  late List<CountryDialCode> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = countryDialCodes;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    final normalized = query.trim().toLowerCase();
    setState(() {
      _filtered = normalized.isEmpty
          ? countryDialCodes
          : countryDialCodes
              .where((c) =>
                  c.name.toLowerCase().contains(normalized) ||
                  c.dialCode.contains(normalized))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final favorites = countryDialCodes
        .where((c) => favoriteCountryCodes.contains(c.iso2))
        .toList();
    final showFavorites = _searchController.text.trim().isEmpty;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    defaultPadding,
                    defaultPadding,
                    defaultPadding,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Select Country',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding,
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: false,
                    onChanged: _onSearchChanged,
                    decoration: const InputDecoration(
                      hintText: 'Search country',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(height: defaultPadding / 2),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      if (showFavorites) ...[
                        ...favorites.map(_buildTile),
                        const Divider(),
                      ],
                      ..._filtered.map(_buildTile),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTile(CountryDialCode country) {
    return ListTile(
      leading: Text(
        country.flagEmoji,
        style: const TextStyle(fontSize: 24),
      ),
      title: Text(country.name),
      trailing: Text(country.dialCode),
      onTap: () => Navigator.of(context).pop(country),
    );
  }
}
