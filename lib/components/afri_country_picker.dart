import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';

class AfriCountryPicker extends StatelessWidget {
  const AfriCountryPicker({
    super.key,
    this.initialSelection = 'TZ',
    this.onChanged,
  });

  final String initialSelection;
  final ValueChanged<CountryCode>? onChanged;

  @override
  Widget build(BuildContext context) {
    return CountryCodePicker(
      onChanged: onChanged,
      initialSelection: initialSelection,
      favorite: const ['TZ', 'KE', 'UG', 'NG', 'GH'],
      showCountryOnly: false,
      showOnlyCountryWhenClosed: false,
      alignLeft: false,
      searchDecoration: InputDecoration(
        hintText: 'Search country',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
