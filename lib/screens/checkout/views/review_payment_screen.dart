import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/providers/address_provider.dart';
import 'package:afri_commerce/providers/wallet_provider.dart';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/screens/checkout/views/mpesa_processing_screen.dart';
import 'package:afri_commerce/screens/checkout/views/order_confirmation_screen.dart';

class ReviewPaymentScreen extends StatefulWidget {
  const ReviewPaymentScreen({super.key});

  @override
  State<ReviewPaymentScreen> createState() => _ReviewPaymentScreenState();
}

class _ReviewPaymentScreenState extends State<ReviewPaymentScreen> {
  late String _selectedPaymentMethod;

  // M-Pesa fields
  late TextEditingController _mpesaPhoneController;

  // Airtel Money fields
  late TextEditingController _airtelPhoneController;

  // Card fields
  late TextEditingController _cardNumberController;
  late TextEditingController _cardHolderController;
  late TextEditingController _expiryController;
  late TextEditingController _cvvController;

  final List<String> paymentMethods = [
    'mpesa',
    'airtel',
    'card',
    'cod',
    'wallet'
  ];

  @override
  void initState() {
    super.initState();
    _selectedPaymentMethod = 'mpesa';

    final authProvider = context.read<AuthProvider>();
    _mpesaPhoneController =
        TextEditingController(text: authProvider.user?.phone ?? '');
    _airtelPhoneController = TextEditingController();
    _cardNumberController = TextEditingController();
    _cardHolderController = TextEditingController();
    _expiryController = TextEditingController();
    _cvvController = TextEditingController();
  }

  @override
  void dispose() {
    _mpesaPhoneController.dispose();
    _airtelPhoneController.dispose();
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          label: 'Review and Payment Screen',
          child: const Text('Review & Payment'),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                children: [
                  // Delivery Address Section
                  _buildCollapsibleSection(
                    context,
                    title: 'Delivery Address',
                    icon: Icons.location_on,
                    child: _buildAddressSection(),
                  ),
                  const SizedBox(height: defaultPadding),

                  // Order Items Section
                  _buildCollapsibleSection(
                    context,
                    title: 'Order Items',
                    icon: Icons.shopping_bag,
                    child: _buildItemsSection(),
                  ),
                  const SizedBox(height: defaultPadding),

                  // Delivery Method Section
                  _buildCollapsibleSection(
                    context,
                    title: 'Delivery Method',
                    icon: Icons.local_shipping,
                    child: _buildDeliveryMethodSection(),
                  ),
                  const SizedBox(height: defaultPadding),

                  // Price Breakdown Section
                  _buildCollapsibleSection(
                    context,
                    title: 'Price Breakdown',
                    icon: Icons.receipt_long,
                    child: _buildPriceBreakdownSection(),
                  ),
                  const SizedBox(height: defaultPadding),

                  // Payment Method Section
                  _buildPaymentMethodSection(context),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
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
          onPressed: _validateAndProceed,
          child: Semantics(
            button: true,
            label:
                'Place Order. Total amount: KES ${context.watch<CartProvider>().total.toStringAsFixed(2)}',
            child: const Text('Place Order'),
          ),
        ),
      ),
    );
  }

  Widget _buildCollapsibleSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Semantics(
      label: '$title section',
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(defaultBorderRadious),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: ExpansionTile(
          title: Row(
            children: [
              Semantics(
                label: title,
                child: Icon(icon, size: 24),
              ),
              const SizedBox(width: defaultPadding / 2),
              Semantics(
                label: title,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          initiallyExpanded: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Semantics(
                label: '$title details',
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressSection() {
    return Consumer<AddressProvider>(
      builder: (context, addressProvider, _) {
        final address = addressProvider.selectedAddress;
        return address != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAddressLine('Name', address.fullName),
                  const SizedBox(height: defaultPadding / 2),
                  _buildAddressLine('Phone', address.phone),
                  const SizedBox(height: defaultPadding / 2),
                  _buildAddressLine(
                      'Location', '${address.region}, ${address.country}'),
                  const SizedBox(height: defaultPadding / 2),
                  _buildAddressLine('Address', address.toString()),
                  if (address.landmark != null &&
                      address.landmark!.isNotEmpty) ...[
                    const SizedBox(height: defaultPadding / 2),
                    _buildAddressLine('Landmark', address.landmark!),
                  ],
                ],
              )
            : const Text('No address selected');
      },
    );
  }

  Widget _buildAddressLine(String label, String value) {
    return Semantics(
      label: '$label: $value',
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSection() {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        return Semantics(
          label: 'Order items list. Total ${cartProvider.items.length} items',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...cartProvider.items.asMap().entries.map((entry) {
                final item = entry.value;
                final index = entry.key;
                return Semantics(
                  label:
                      'Item ${index + 1}: ${item.name}, Quantity: ${item.quantity}, Price: KES ${item.subtotal.toStringAsFixed(2)}',
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: defaultPadding / 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Qty: ${item.quantity}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.outline,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'KES ${item.subtotal.toStringAsFixed(2)}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDeliveryMethodSection() {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        final method = cartProvider.selectedDeliveryMethod;
        return method != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.name,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      Text(
                        method.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                      ),
                    ],
                  ),
                  Text(
                    'KES ${method.costKES.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              )
            : const Text('No delivery method selected');
      },
    );
  }

  Widget _buildPriceBreakdownSection() {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        return Column(
          children: [
            _buildSummaryRow(
                'Subtotal', 'KES ${cartProvider.subtotal.toStringAsFixed(2)}'),
            const SizedBox(height: defaultPadding / 2),
            if (cartProvider.discountAmount > 0)
              _buildSummaryRow(
                'Discount',
                'KES -${cartProvider.discountAmount.toStringAsFixed(2)}',
                isDiscount: true,
              ),
            if (cartProvider.discountAmount > 0)
              const SizedBox(height: defaultPadding / 2),
            _buildSummaryRow('Delivery Fee',
                'KES ${cartProvider.shippingCost.toStringAsFixed(2)}'),
            const SizedBox(height: defaultPadding / 2),
            Divider(color: Theme.of(context).dividerColor),
            const SizedBox(height: defaultPadding / 2),
            _buildSummaryRow(
              'Total',
              'KES ${cartProvider.total.toStringAsFixed(2)}',
              isTotal: true,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isDiscount = false, bool isTotal = false}) {
    return Semantics(
      label: '$label: $value',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDiscount
                      ? Theme.of(context).colorScheme.secondary
                      : (isTotal
                          ? Theme.of(context).colorScheme.primary
                          : null),
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(defaultBorderRadious),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      padding: const EdgeInsets.all(defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Method',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: defaultPadding),
          // M-Pesa
          _buildPaymentOption(
            'mpesa',
            'M-Pesa',
            '📱',
            'Mobile Money',
          ),
          if (_selectedPaymentMethod == 'mpesa') ...[
            const SizedBox(height: defaultPadding / 2),
            Semantics(
              label: 'M-Pesa phone number input field',
              child: TextField(
                controller: _mpesaPhoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '+254 712 345 678',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: defaultPadding),
          // Airtel Money
          _buildPaymentOption(
            'airtel',
            'Airtel Money',
            '📱',
            'Mobile Money',
          ),
          if (_selectedPaymentMethod == 'airtel') ...[
            const SizedBox(height: defaultPadding / 2),
            Semantics(
              label: 'Airtel Money phone number input field',
              child: TextField(
                controller: _airtelPhoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '+254 712 345 678',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: defaultPadding),
          // Card Payment
          _buildPaymentOption(
            'card',
            'Debit/Credit Card',
            '💳',
            'Card Payment',
          ),
          if (_selectedPaymentMethod == 'card') ...[
            const SizedBox(height: defaultPadding / 2),
            Semantics(
              label: 'Card number input field',
              child: TextField(
                controller: _cardNumberController,
                decoration: InputDecoration(
                  labelText: 'Card Number',
                  hintText: '1234 5678 9012 3456',
                  prefixIcon: const Icon(Icons.credit_card),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                inputFormatters: const [],
              ),
            ),
            const SizedBox(height: defaultPadding / 2),
            Semantics(
              label: 'Card holder name input field',
              child: TextField(
                controller: _cardHolderController,
                decoration: InputDecoration(
                  labelText: 'Card Holder Name',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
              ),
            ),
            const SizedBox(height: defaultPadding / 2),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: 'Card expiry date input field in MM/YY format',
                    child: TextField(
                      controller: _expiryController,
                      decoration: InputDecoration(
                        labelText: 'Expiry (MM/YY)',
                        prefixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(defaultBorderRadious),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: defaultPadding / 2),
                Expanded(
                  child: Semantics(
                    label: 'Card CVV input field',
                    child: TextField(
                      controller: _cvvController,
                      decoration: InputDecoration(
                        labelText: 'CVV',
                        prefixIcon: const Icon(Icons.lock),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(defaultBorderRadious),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: defaultPadding),
          // Cash on Delivery
          _buildPaymentOption(
            'cod',
            'Cash on Delivery',
            '💵',
            'Pay when you receive',
          ),
          const SizedBox(height: defaultPadding),
          // Afri Wallet
          _buildWalletOption(),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(
    String id,
    String title,
    String icon,
    String subtitle,
  ) {
    final isSelected = _selectedPaymentMethod == id;
    return Semantics(
      button: true,
      enabled: true,
      selected: isSelected,
      label: '$title. $subtitle. ${isSelected ? "Selected" : "Not selected"}',
      onTap: () {
        setState(() {
          _selectedPaymentMethod = id;
        });
        HapticFeedback.lightImpact();
      },
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPaymentMethod = id;
          });
          HapticFeedback.lightImpact();
        },
        child: Container(
          padding: const EdgeInsets.all(defaultPadding / 2),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primaryContainer
                : Theme.of(context).colorScheme.outlineVariant,
            borderRadius: BorderRadius.circular(defaultBorderRadious),
          ),
          child: Row(
            children: [
              Radio<String>(
                value: id,
                groupValue: _selectedPaymentMethod,
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedPaymentMethod = value;
                    });
                    HapticFeedback.lightImpact();
                  }
                },
              ),
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: defaultPadding / 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletOption() {
    return Consumer<WalletProvider>(
      builder: (context, walletProvider, _) {
        final hasBalance = walletProvider.balance > 0;
        return Semantics(
          button: true,
          enabled: hasBalance,
          selected: _selectedPaymentMethod == 'wallet',
          label:
              'Afri Wallet. Balance: KES ${walletProvider.balance.toStringAsFixed(2)}. ${_selectedPaymentMethod == "wallet" ? "Selected" : "Not selected"}. ${!hasBalance ? "Insufficient balance" : ""}',
          onTap: hasBalance
              ? () {
                  setState(() {
                    _selectedPaymentMethod = 'wallet';
                  });
                  HapticFeedback.lightImpact();
                }
              : null,
          child: GestureDetector(
            onTap: hasBalance
                ? () {
                    setState(() {
                      _selectedPaymentMethod = 'wallet';
                    });
                    HapticFeedback.lightImpact();
                  }
                : null,
            child: Opacity(
              opacity: hasBalance ? 1.0 : 0.5,
              child: Container(
                padding: const EdgeInsets.all(defaultPadding / 2),
                decoration: BoxDecoration(
                  color: _selectedPaymentMethod == 'wallet'
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                ),
                child: Row(
                  children: [
                    Radio<String>(
                      value: 'wallet',
                      groupValue: _selectedPaymentMethod,
                      onChanged: hasBalance
                          ? (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedPaymentMethod = value;
                                });
                                HapticFeedback.lightImpact();
                              }
                            }
                          : null,
                    ),
                    const Text('🏦', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: defaultPadding / 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Afri Wallet',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                          ),
                          Text(
                            'Balance: KES ${walletProvider.balance.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: hasBalance
                                      ? Theme.of(context).colorScheme.secondary
                                      : Theme.of(context).colorScheme.outline,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _validateAndProceed() {
    // Basic validation based on payment method
    bool isValid = true;
    String errorMessage = '';

    switch (_selectedPaymentMethod) {
      case 'mpesa':
        if (_mpesaPhoneController.text.isEmpty) {
          isValid = false;
          errorMessage = 'Please enter your M-Pesa phone number';
        }
        break;
      case 'airtel':
        if (_airtelPhoneController.text.isEmpty) {
          isValid = false;
          errorMessage = 'Please enter your Airtel Money phone number';
        }
        break;
      case 'card':
        if (_cardNumberController.text.isEmpty ||
            _cardHolderController.text.isEmpty ||
            _expiryController.text.isEmpty ||
            _cvvController.text.isEmpty) {
          isValid = false;
          errorMessage = 'Please fill in all card details';
        }
        break;
      case 'cod':
      case 'wallet':
        // No additional validation needed
        break;
    }

    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
      return;
    }

    // Proceed based on payment method
    if (_selectedPaymentMethod == 'mpesa') {
      final cartProvider = context.read<CartProvider>();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MPesaProcessingScreen(
            phone: _mpesaPhoneController.text,
            amount: cartProvider.total,
          ),
        ),
      );
    } else if (_selectedPaymentMethod == 'cod') {
      // For COD, go directly to confirmation
      _processOrder();
    } else {
      // For other methods, show processing (simplified)
      _processOrder();
    }
  }

  void _processOrder() {
    // Navigate to confirmation with payment method
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderConfirmationScreen(
          paymentMethod: _selectedPaymentMethod,
          success: true,
        ),
      ),
    );
  }
}
