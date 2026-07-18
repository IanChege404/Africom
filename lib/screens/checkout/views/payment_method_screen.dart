import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/payment_provider.dart';

class PaymentMethodScreen extends StatelessWidget {
  const PaymentMethodScreen({super.key});

  IconData _iconFor(String type) {
    switch (type) {
      case 'card':
        return Icons.credit_card;
      case 'mpesa':
      case 'airtel':
        return Icons.phone_android;
      case 'wallet':
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.payments_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PaymentProvider>(
      builder: (context, paymentProvider, _) {
        final methods = paymentProvider.paymentMethods;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Payment Methods'),
            centerTitle: true,
          ),
          body: methods.isEmpty
              ? AfriEmptyState(
                  icon: Icons.credit_card_off_outlined,
                  title: 'No payment methods',
                  subtitle:
                      'Add a card, M-Pesa or Airtel Money to check out faster.',
                  ctaText: 'Add Card',
                  onCtaPressed: () => context.push('/add-new-card'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(defaultPadding),
                  itemCount: methods.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: defaultPadding / 2),
                  itemBuilder: (context, index) {
                    final method = methods[index];
                    final isSelected =
                        paymentProvider.selectedPaymentMethod?.id == method.id;
                    return Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).dividerColor,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                      ),
                      child: ListTile(
                        leading: Icon(_iconFor(method.type)),
                        title: Text(method.displayValue),
                        subtitle:
                            method.isDefault ? const Text('Default') : null,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'select') {
                              paymentProvider.selectPaymentMethod(method.id);
                            } else if (value == 'delete') {
                              paymentProvider.deletePaymentMethod(method.id);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'select',
                              child: Text('Set as default'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Remove'),
                            ),
                          ],
                        ),
                        onTap: () =>
                            paymentProvider.selectPaymentMethod(method.id),
                      ),
                    );
                  },
                ),
          floatingActionButton: methods.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => context.push('/add-new-card'),
                  icon: const Icon(Icons.add),
                  label: const Text('Add New'),
                ),
        );
      },
    );
  }
}
