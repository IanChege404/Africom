import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/providers/address_provider.dart';
import 'package:afri_commerce/screens/checkout/views/add_address_bottom_sheet.dart';

/// Full-page version of [AddAddressBottomSheet], reached directly (e.g. from
/// [NoAddressScreen] or Addresses settings) rather than as a modal sheet.
class AddNewAddressScreen extends StatelessWidget {
  const AddNewAddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Address'), centerTitle: true),
      body: SafeArea(
        child: AddAddressBottomSheet(
          onAddAddress:
              (fullName, phone, country, region, town, street, landmark) async {
            await context.read<AddressProvider>().addAddress(
                  fullName,
                  phone,
                  country,
                  region,
                  town,
                  street,
                  landmark,
                );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Address added')),
              );
              context.canPop() ? context.pop() : context.go('/addresses');
            }
          },
        ),
      ),
    );
  }
}
