import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/address_provider.dart';
import 'package:afri_commerce/models/address_model.dart';
import 'add_address_bottom_sheet.dart';
import 'delivery_method_screen.dart';

class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Address'),
        centerTitle: true,
      ),
      body: Consumer<AddressProvider>(
        builder: (context, addressProvider, _) {
          return Column(
            children: [
              // Address List
              Expanded(
                child: addressProvider.hasAddresses
                    ? ListView.builder(
                        padding: const EdgeInsets.all(defaultPadding),
                        itemCount: addressProvider.addresses.length,
                        itemBuilder: (context, index) {
                          final address = addressProvider.addresses[index];
                          final isSelected =
                              addressProvider.selectedAddress?.id == address.id;

                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: defaultPadding),
                            child: _buildAddressCard(
                              context,
                              address,
                              isSelected,
                              addressProvider,
                            ),
                          );
                        },
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.location_off_outlined,
                                size: 80,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall!
                                    .color!
                                    .withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: defaultPadding),
                              Text(
                                'No Addresses Yet',
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: defaultPadding / 2),
                              Text(
                                'Add a delivery address to proceed',
                                style: Theme.of(context).textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              // Add Address Button and Continue Button
              Container(
                padding: const EdgeInsets.all(defaultPadding),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        _showAddAddressSheet(context, addressProvider);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add New Address'),
                    ),
                    const SizedBox(height: defaultPadding),
                    ElevatedButton(
                      onPressed: addressProvider.selectedAddress != null
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const DeliveryMethodScreen(),
                                ),
                              );
                            }
                          : null,
                      child: const Text('Continue to Delivery'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAddressCard(
    BuildContext context,
    AddressModel address,
    bool isSelected,
    AddressProvider addressProvider,
  ) {
    return GestureDetector(
      onTap: () {
        addressProvider.selectAddress(address.id);
      },
      child: Container(
        padding: const EdgeInsets.all(defaultPadding),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(defaultBorderRadious),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).dividerColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with checkbox and name
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check,
                          size: 14,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                ),
                const SizedBox(width: defaultPadding / 2),
                Expanded(
                  child: Text(
                    address.fullName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding),
            // Address Details
            _buildAddressDetail(context, Icons.phone, address.phone),
            const SizedBox(height: defaultPadding / 2),
            _buildAddressDetail(
              context,
              Icons.location_on,
              address.toString(),
            ),
            if (address.landmark != null && address.landmark!.isNotEmpty) ...[
              const SizedBox(height: defaultPadding / 2),
              _buildAddressDetail(context, Icons.bookmark, address.landmark!),
            ],
            const SizedBox(height: defaultPadding),
            // Edit and Delete Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showEditAddressSheet(
                        context,
                        addressProvider,
                        address,
                      );
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: defaultPadding / 2),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showDeleteConfirmation(
                          context, addressProvider, address);
                    },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressDetail(
    BuildContext context,
    IconData icon,
    String text,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.outline),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  void _showAddAddressSheet(
    BuildContext context,
    AddressProvider addressProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddAddressBottomSheet(
        onAddAddress:
            (fullName, phone, country, region, town, street, landmark) {
          addressProvider.addAddress(
            fullName,
            phone,
            country,
            region,
            town,
            street,
            landmark,
          );
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Address added successfully')),
          );
        },
      ),
    );
  }

  void _showEditAddressSheet(
    BuildContext context,
    AddressProvider addressProvider,
    AddressModel address,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddAddressBottomSheet(
        initialAddress: address,
        onAddAddress:
            (fullName, phone, country, region, town, street, landmark) {
          addressProvider.updateAddress(
            address.id,
            fullName,
            phone,
            country,
            region,
            town,
            street,
            landmark,
          );
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Address updated successfully')),
          );
        },
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    AddressProvider addressProvider,
    AddressModel address,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Address?'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              addressProvider.deleteAddress(address.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Address deleted')),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
