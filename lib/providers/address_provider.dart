import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:afri_commerce/models/address_model.dart';
import 'package:uuid/uuid.dart';

class AddressProvider extends ChangeNotifier {
  final List<AddressModel> _addresses = [];
  AddressModel? _selectedAddress;
  bool _isLoading = false;
  String? _error;

  static const String _storageKey = 'saved_addresses';
  static const String _selectedAddressKey = 'selected_address_id';

  // Getters
  List<AddressModel> get addresses => _addresses;
  AddressModel? get selectedAddress => _selectedAddress;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get hasAddresses => _addresses.isNotEmpty;

  AddressProvider() {
    _loadAddresses();
  }

  // Load addresses from SharedPreferences
  Future<void> _loadAddresses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final addressesJson = prefs.getString(_storageKey);
      final selectedId = prefs.getString(_selectedAddressKey);

      if (addressesJson != null) {
        final List<dynamic> decoded = jsonDecode(addressesJson);
        _addresses.clear();
        _addresses.addAll(decoded.map(
            (item) => AddressModel.fromJson(item as Map<String, dynamic>)));

        // Restore selected address
        if (selectedId != null) {
          _selectedAddress = _addresses.firstWhere(
            (addr) => addr.id == selectedId,
            orElse: () => _addresses.first,
          );
        } else if (_addresses.isNotEmpty) {
          _selectedAddress = _addresses.firstWhere(
            (addr) => addr.isDefault,
            orElse: () => _addresses.first,
          );
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save addresses to SharedPreferences
  Future<void> _saveAddresses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final addressesJson = jsonEncode(
        _addresses.map((addr) => addr.toJson()).toList(),
      );
      await prefs.setString(_storageKey, addressesJson);
    } catch (e) {
      // Error saving addresses silently
    }
  }

  // Save selected address ID
  Future<void> _saveSelectedAddress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_selectedAddress != null) {
        await prefs.setString(_selectedAddressKey, _selectedAddress!.id);
      }
    } catch (e) {
      // Error saving selected address silently
    }
  }

  // Add new address
  Future<void> addAddress(
    String fullName,
    String phone,
    String country,
    String region,
    String town,
    String street,
    String? landmark,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final address = AddressModel(
        id: const Uuid().v4(),
        fullName: fullName,
        phone: phone,
        country: country,
        region: region,
        town: town,
        street: street,
        landmark: landmark,
        isDefault: _addresses.isEmpty, // Make first address default
        createdAt: DateTime.now(),
      );

      _addresses.add(address);

      // If first address, set as selected and default
      if (_addresses.length == 1) {
        _selectedAddress = address;
        await _saveSelectedAddress();
      }

      await _saveAddresses();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update existing address
  Future<void> updateAddress(
    String id,
    String fullName,
    String phone,
    String country,
    String region,
    String town,
    String street,
    String? landmark,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _addresses.indexWhere((addr) => addr.id == id);
      if (index != -1) {
        _addresses[index] = _addresses[index].copyWith(
          fullName: fullName,
          phone: phone,
          country: country,
          region: region,
          town: town,
          street: street,
          landmark: landmark,
        );

        // Update selected if it was the updated one
        if (_selectedAddress?.id == id) {
          _selectedAddress = _addresses[index];
          await _saveSelectedAddress();
        }

        await _saveAddresses();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete address
  Future<void> deleteAddress(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _addresses.removeWhere((addr) => addr.id == id);

      // If deleted address was selected, select the first remaining one
      if (_selectedAddress?.id == id) {
        if (_addresses.isNotEmpty) {
          _selectedAddress = _addresses.first;
          await _saveSelectedAddress();
        } else {
          _selectedAddress = null;
        }
      }

      await _saveAddresses();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Select address
  Future<void> selectAddress(String id) async {
    _error = null;
    try {
      final address = _addresses.firstWhere(
        (addr) => addr.id == id,
        orElse: () => _addresses.first,
      );
      _selectedAddress = address;
      await _saveSelectedAddress();
    } catch (e) {
      _error = e.toString();
    } finally {
      notifyListeners();
    }
  }

  // Get address by ID
  AddressModel? getAddressById(String id) {
    try {
      return _addresses.firstWhere((addr) => addr.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear all addresses
  Future<void> clearAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _addresses.clear();
      _selectedAddress = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      await prefs.remove(_selectedAddressKey);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
