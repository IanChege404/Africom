import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/settings_provider.dart';

class TermsOfServiceScreen extends StatefulWidget {
  const TermsOfServiceScreen({super.key});

  @override
  State<TermsOfServiceScreen> createState() => _TermsOfServiceScreenState();
}

class _TermsOfServiceScreenState extends State<TermsOfServiceScreen> {
  bool _accepted = false;

  static const List<MapEntry<String, String>> _sections = [
    MapEntry(
      '1. Using Afri Commerce',
      'By creating an account or placing an order you agree to these terms. '
          'You must be at least 18 years old, or have a parent/guardian\'s '
          'consent, to make purchases.',
    ),
    MapEntry(
      '2. Orders and Payment',
      'All prices are shown in Kenyan Shillings (KES) unless stated '
          'otherwise. Orders are confirmed once payment (M-Pesa, card or '
          'wallet) is successfully processed.',
    ),
    MapEntry(
      '3. Delivery',
      'Delivery timeframes shown at checkout are estimates. Afri Commerce '
          'is not liable for delays caused by circumstances outside our '
          'control, such as courier disruptions.',
    ),
    MapEntry(
      '4. Returns and Refunds',
      'Items may be returned within 7 days of delivery if unused and in '
          'original packaging. Refunds are issued to the original payment '
          'method within 5-10 business days.',
    ),
    MapEntry(
      '5. Privacy',
      'We only collect the information needed to fulfil your orders and '
          'improve your shopping experience. We never sell your personal '
          'data to third parties.',
    ),
    MapEntry(
      '6. Changes to These Terms',
      'We may update these terms from time to time. Continued use of the '
          'app after a change means you accept the updated terms.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(defaultPadding),
              children: [
                Text(
                  'Please read these terms carefully before using '
                  'Afri Commerce.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: defaultPadding),
                for (final section in _sections)
                  Padding(
                    padding: const EdgeInsets.only(bottom: defaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.key,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          section.value,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    button: true,
                    checked: _accepted,
                    label: 'I agree to the Terms of Service',
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _accepted,
                      onChanged: (value) =>
                          setState(() => _accepted = value ?? false),
                      title: const Text('I agree to the Terms of Service'),
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  ElevatedButton(
                    onPressed: _accepted
                        ? () async {
                            await context
                                .read<SettingsProvider>()
                                .setTermsAccepted(true);
                            if (context.mounted) {
                              context.canPop()
                                  ? context.pop()
                                  : context.go('/');
                            }
                          }
                        : null,
                    child: const Text('Continue'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
