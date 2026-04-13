import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/models/delivery_method_model.dart';
import 'review_payment_screen.dart';

class DeliveryMethodScreen extends StatefulWidget {
  const DeliveryMethodScreen({super.key});

  @override
  State<DeliveryMethodScreen> createState() => _DeliveryMethodScreenState();
}

class _DeliveryMethodScreenState extends State<DeliveryMethodScreen> {
  late DeliveryMethodModel _selectedMethod;

  @override
  void initState() {
    super.initState();
    // Check if a delivery method is already selected
    final cartProvider = context.read<CartProvider>();
    _selectedMethod =
        cartProvider.selectedDeliveryMethod ?? deliveryMethods.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Method'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(defaultPadding),
              itemCount: deliveryMethods.length,
              itemBuilder: (context, index) {
                final method = deliveryMethods[index];
                final isSelected = _selectedMethod.id == method.id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: defaultPadding),
                  child: _buildDeliveryMethodCard(
                    context,
                    method,
                    isSelected,
                  ),
                );
              },
            ),
          ),
          // Continue Button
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
            child: ElevatedButton(
              onPressed: () {
                // Save selected delivery method to cart provider
                context.read<CartProvider>().setDeliveryMethod(_selectedMethod);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReviewPaymentScreen(),
                  ),
                );
              },
              child: const Text('Continue to Review'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryMethodCard(
    BuildContext context,
    DeliveryMethodModel method,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = method;
        });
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
            // Top Row: Radio, Icon, Name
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
                Text(
                  method.icon,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: defaultPadding / 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.name,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        method.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                      ),
                    ],
                  ),
                ),
                // Cost
                Text(
                  method.costKES == 0
                      ? 'Free'
                      : 'KES ${method.costKES.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding),
            // Details Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDetailChip(
                  context,
                  Icons.schedule,
                  method.estimatedDays == 0
                      ? 'Same day'
                      : method.estimatedDays == 1
                          ? 'Next day'
                          : '${method.estimatedDays} days',
                ),
                _buildDetailChip(
                  context,
                  Icons.location_on,
                  method.id == 'pickup'
                      ? 'In-store'
                      : method.id == 'boda'
                          ? 'Urban areas'
                          : 'Nationwide',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailChip(
    BuildContext context,
    IconData icon,
    String text,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: defaultPadding / 2,
        vertical: defaultPadding / 4,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.outlineVariant,
        borderRadius: BorderRadius.circular(defaultBorderRadious / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
