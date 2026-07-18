import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';
import 'package:afri_commerce/components/network_image_with_loader.dart';
import 'package:afri_commerce/providers/cart_provider.dart';
import 'package:afri_commerce/models/cart_item_model.dart';
import 'package:afri_commerce/models/location_model.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _couponController = TextEditingController();
  bool _couponApplied = false;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        if (cartProvider.items.isEmpty) {
          return _buildEmptyCart(context);
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Cart (${cartProvider.items.length})'),
            centerTitle: true,
            actions: [
              if (cartProvider.savedForLater.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: defaultPadding / 2),
                  child: Center(
                    child: GestureDetector(
                      onTap: () => context.push('/saved-for-later'),
                      child: Semantics(
                        button: true,
                        label: 'View saved items',
                        child: Row(
                          children: [
                            const Icon(Icons.bookmark),
                            const SizedBox(width: 4),
                            Text(
                              '${cartProvider.savedForLater.length}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: Column(
            children: [
              // Location Selector
              _buildLocationSection(context, cartProvider),
              // Cart Items List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(defaultPadding),
                  itemCount: cartProvider.items.length,
                  itemBuilder: (context, index) {
                    final item = cartProvider.items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: defaultPadding),
                      child: Slidable(
                        key: Key(item.id),
                        endActionPane: ActionPane(
                          motion: const ScrollMotion(),
                          dismissible: DismissiblePane(
                            onDismissed: () {
                              _removeCartItem(context, cartProvider, item);
                            },
                          ),
                          children: [
                            SlidableAction(
                              onPressed: (context) {
                                _removeCartItem(context, cartProvider, item);
                              },
                              backgroundColor:
                                  Theme.of(context).colorScheme.error,
                              foregroundColor: Colors.white,
                              icon: Icons.delete_outline,
                              label: 'Delete',
                            ),
                            SlidableAction(
                              onPressed: (context) {
                                cartProvider.saveForLater(item.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Saved for later'),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () {
                                        cartProvider
                                            .moveFromSavedToCart(item.id);
                                      },
                                    ),
                                  ),
                                );
                              },
                              backgroundColor:
                                  Theme.of(context).colorScheme.secondary,
                              foregroundColor: Colors.white,
                              icon: Icons.bookmark_outline,
                              label: 'Save',
                            ),
                          ],
                        ),
                        child: _buildCartItemCard(
                          context,
                          item,
                          cartProvider,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Coupon Section (hidden on iOS per App Store guidelines)
              if (!Platform.isIOS) _buildCouponSection(context, cartProvider),
              // Order Summary and Proceed Button
              _buildOrderSummary(context, cartProvider),
            ],
          ),
        );
      },
    );
  }

  void _removeCartItem(
    BuildContext context,
    CartProvider cartProvider,
    CartItem item,
  ) {
    cartProvider.removeItem(item.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Item removed from cart'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            cartProvider.addItem(item);
          },
        ),
      ),
    );
  }

  Widget _buildCartItemCard(
    BuildContext context,
    CartItem item,
    CartProvider cartProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(defaultBorderRadious),
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          SizedBox(
            width: 100,
            height: 100,
            child: NetworkImageWithLoader(
              item.image,
              radius: defaultBorderRadious,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: defaultPadding),
          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                Text(
                  item.name,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: defaultPadding / 4),
                // Size and Color if available
                if (item.size != null || item.color != null)
                  Text(
                    [
                      if (item.size != null) 'Size: ${item.size}',
                      if (item.color != null) 'Color: ${item.color}',
                    ].join(' • '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const SizedBox(height: defaultPadding / 2),
                // Price
                Text(
                  'KES ${item.price.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
          // Quantity Controls
          Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(defaultBorderRadious / 2),
                ),
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Decrease quantity',
                      enabled: item.quantity > 1,
                      onTap: item.quantity > 1
                          ? () => cartProvider.updateQuantity(
                              item.id, item.quantity - 1)
                          : null,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: item.quantity > 1
                              ? () => cartProvider.updateQuantity(
                                  item.id, item.quantity - 1)
                              : null,
                          borderRadius:
                              BorderRadius.circular(defaultBorderRadious / 2),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Icon(
                              Icons.remove,
                              size: 16,
                              color: item.quantity > 1
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.outline,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        '${item.quantity}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Increase quantity',
                      enabled: true,
                      onTap: () => cartProvider.updateQuantity(
                          item.id, item.quantity + 1),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => cartProvider.updateQuantity(
                              item.id, item.quantity + 1),
                          borderRadius:
                              BorderRadius.circular(defaultBorderRadious / 2),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Icon(
                              Icons.add,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: defaultPadding / 2),
              Text(
                'KES ${item.subtotal.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection(
    BuildContext context,
    CartProvider cartProvider,
  ) {
    return Padding(
      padding: const EdgeInsets.all(defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delivery Location',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: defaultPadding / 2),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).dividerColor),
              borderRadius: BorderRadius.circular(defaultBorderRadious),
            ),
            child: DropdownButton<LocationModel>(
              value: cartProvider.selectedLocation ?? demoLocations.first,
              isExpanded: true,
              underline: const SizedBox(),
              onChanged: (LocationModel? value) {
                if (value != null) {
                  cartProvider.setLocation(value);
                }
              },
              items: demoLocations.map((location) {
                return DropdownMenuItem(
                  value: location,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: defaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${location.name}, ${location.country}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          'Delivery: ${location.deliveryEstimate} • Shipping: KES ${location.shippingCost.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCouponSection(
    BuildContext context,
    CartProvider cartProvider,
  ) {
    return Padding(
      padding: const EdgeInsets.all(defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Promo Code',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: defaultPadding / 2),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  onChanged: (value) {
                    setState(() => _couponApplied = false);
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter coupon code',
                    hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline),
                    prefixIcon: const Icon(Icons.local_offer_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                  ),
                  textCapitalization: TextCapitalization.characters,
                ),
              ),
              const SizedBox(width: defaultPadding / 2),
              ElevatedButton(
                onPressed: _couponController.text.isNotEmpty
                    ? () {
                        final code =
                            _couponController.text.trim().toUpperCase();
                        cartProvider.applyCoupon(code);
                        setState(() => _couponApplied = true);

                        if (cartProvider.discountAmount == 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                cartProvider.couponError ??
                                    'Invalid coupon code',
                              ),
                              duration: const Duration(seconds: 2),
                              backgroundColor:
                                  Theme.of(context).colorScheme.error,
                            ),
                          );
                          setState(() => _couponApplied = false);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Coupon applied! You saved KES ${cartProvider.discountAmount.toStringAsFixed(2)}',
                              ),
                              backgroundColor:
                                  Theme.of(context).colorScheme.secondary,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                      }
                    : null,
                child: const Text('Apply'),
              ),
            ],
          ),
          if (cartProvider.couponCode != null && _couponApplied)
            Padding(
              padding: const EdgeInsets.only(top: defaultPadding / 2),
              child: Chip(
                label: Text(
                  '${cartProvider.couponCode} - KES ${cartProvider.discountAmount.toStringAsFixed(2)} off',
                ),
                onDeleted: () {
                  cartProvider.removeCoupon();
                  _couponController.clear();
                  setState(() => _couponApplied = false);
                },
                avatar: const Icon(Icons.check_circle, size: 20),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(
    BuildContext context,
    CartProvider cartProvider,
  ) {
    return Container(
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
          // Subtotal
          _buildSummaryRow(
            context,
            'Subtotal',
            'KES ${cartProvider.subtotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: defaultPadding / 2),
          // Discount
          if (cartProvider.discountAmount > 0)
            _buildSummaryRow(
              context,
              'Discount',
              'KES -${cartProvider.discountAmount.toStringAsFixed(2)}',
              isDiscount: true,
            ),
          if (cartProvider.discountAmount > 0)
            const SizedBox(height: defaultPadding / 2),
          // Delivery Fee
          if (cartProvider.shippingCost > 0)
            _buildSummaryRow(
              context,
              'Delivery Fee',
              'KES ${cartProvider.shippingCost.toStringAsFixed(2)}',
            ),
          if (cartProvider.shippingCost > 0)
            const SizedBox(height: defaultPadding / 2),
          // Tax (if applicable)
          if (cartProvider.taxAmount > 0)
            _buildSummaryRow(
              context,
              'Tax',
              'KES ${cartProvider.taxAmount.toStringAsFixed(2)}',
            ),
          if (cartProvider.taxAmount > 0)
            const SizedBox(height: defaultPadding / 2),
          // Total
          Divider(
            color: Theme.of(context).dividerColor,
            height: defaultPadding,
          ),
          _buildSummaryRow(
            context,
            'Total',
            'KES ${cartProvider.total.toStringAsFixed(2)}',
            isTotal: true,
          ),
          const SizedBox(height: defaultPadding),
          // Proceed to Checkout Button
          ElevatedButton(
            onPressed: () {
              context.push('/checkout/address');
            },
            child: Text(AfriLocalizations.of(context).continueCheckout),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String amount, {
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isTotal
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).textTheme.bodyMedium?.color,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
        ),
        Text(
          amount,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDiscount
                    ? Theme.of(context).colorScheme.secondary
                    : (isTotal
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).textTheme.bodyMedium?.color),
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
        ),
      ],
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        centerTitle: true,
      ),
      body: AfriEmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'Your Cart is Empty',
        subtitle: 'Add products to your cart to get started',
        ctaText: 'Continue Shopping',
        onCtaPressed: () {
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
