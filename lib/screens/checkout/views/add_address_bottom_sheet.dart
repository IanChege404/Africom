import 'package:flutter/material.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/address_model.dart';
import 'package:afri_commerce/constants/regions_data.dart';

typedef OnAddAddress = void Function(
  String fullName,
  String phone,
  String country,
  String region,
  String town,
  String street,
  String? landmark,
);

class AddAddressBottomSheet extends StatefulWidget {
  final OnAddAddress onAddAddress;
  final AddressModel? initialAddress;

  const AddAddressBottomSheet({
    super.key,
    required this.onAddAddress,
    this.initialAddress,
  });

  @override
  State<AddAddressBottomSheet> createState() => _AddAddressBottomSheetState();
}

class _AddAddressBottomSheetState extends State<AddAddressBottomSheet> {
  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  late TextEditingController _townController;
  late TextEditingController _streetController;
  late TextEditingController _landmarkController;

  late String _selectedCountry;
  late String _selectedRegion;
  late List<String> _availableRegions;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(
      text: widget.initialAddress?.fullName ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.initialAddress?.phone ?? '',
    );
    _townController = TextEditingController(
      text: widget.initialAddress?.town ?? '',
    );
    _streetController = TextEditingController(
      text: widget.initialAddress?.street ?? '',
    );
    _landmarkController = TextEditingController(
      text: widget.initialAddress?.landmark ?? '',
    );

    _selectedCountry = widget.initialAddress?.country ?? 'Kenya';
    _selectedRegion = widget.initialAddress?.region ?? '';
    _availableRegions = RegionData.getRegionsForCountry(_selectedCountry);

    // If initial region is provided, ensure it's in the available regions
    if (widget.initialAddress?.region != null &&
        !_availableRegions.contains(widget.initialAddress!.region)) {
      _selectedRegion =
          _availableRegions.isNotEmpty ? _availableRegions.first : '';
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _townController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: defaultPadding,
          right: defaultPadding,
          top: defaultPadding,
          bottom: MediaQuery.of(context).viewInsets.bottom + defaultPadding,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Text(
                widget.initialAddress == null
                    ? 'Add New Address'
                    : 'Edit Address',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: defaultPadding),

              // Full Name
              TextFormField(
                controller: _fullNameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'John Doe',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Full name is required';
                  }
                  if (value.length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),

              // Phone Number
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '+254 712 345 678',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Phone number is required';
                  }
                  if (value.length < 10) {
                    return 'Phone number must be at least 10 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),

              // Country Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedCountry,
                decoration: InputDecoration(
                  labelText: 'Country/Region',
                  prefixIcon: const Icon(Icons.public_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCountry = value;
                      _availableRegions =
                          RegionData.getRegionsForCountry(value);
                      _selectedRegion = _availableRegions.first;
                    });
                  }
                },
                items: RegionData.countries.map((country) {
                  return DropdownMenuItem(
                    value: country,
                    child: Text(country),
                  );
                }).toList(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Country is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),

              // Region Dropdown (County/District/Region)
              DropdownButtonFormField<String>(
                initialValue: _selectedRegion,
                decoration: InputDecoration(
                  labelText: _getRegionLabel(_selectedCountry),
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedRegion = value;
                    });
                  }
                },
                items: _availableRegions.map((region) {
                  return DropdownMenuItem(
                    value: region,
                    child: Text(region),
                  );
                }).toList(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '${_getRegionLabel(_selectedCountry)} is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),

              // Town/City
              TextFormField(
                controller: _townController,
                decoration: InputDecoration(
                  labelText: 'Town/City',
                  hintText: 'Nairobi',
                  prefixIcon: const Icon(Icons.location_city_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Town/City is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),

              // Street Address
              TextFormField(
                controller: _streetController,
                decoration: InputDecoration(
                  labelText: 'Street Address',
                  hintText: 'P.O. Box 1234',
                  prefixIcon: const Icon(Icons.map_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Street address is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),

              // Landmark (Optional)
              TextFormField(
                controller: _landmarkController,
                decoration: InputDecoration(
                  labelText: 'Landmark (Optional)',
                  hintText: 'Near the main gate',
                  prefixIcon: const Icon(Icons.bookmark_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
              ),
              const SizedBox(height: defaultPadding),

              // Submit Button
              ElevatedButton(
                onPressed: _submitForm,
                child: Text(
                  widget.initialAddress == null
                      ? 'Add Address'
                      : 'Update Address',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      widget.onAddAddress(
        _fullNameController.text.trim(),
        _phoneController.text.trim(),
        _selectedCountry,
        _selectedRegion,
        _townController.text.trim(),
        _streetController.text.trim(),
        _landmarkController.text.trim().isEmpty
            ? null
            : _landmarkController.text.trim(),
      );
    }
  }

  String _getRegionLabel(String country) {
    switch (country) {
      case 'Kenya':
        return 'County';
      case 'Uganda':
        return 'District';
      case 'Tanzania':
        return 'Region';
      default:
        return 'Region';
    }
  }
}
