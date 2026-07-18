import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';

class VerificationMethodScreen extends StatefulWidget {
  const VerificationMethodScreen({super.key});

  @override
  State<VerificationMethodScreen> createState() =>
      _VerificationMethodScreenState();
}

class _VerificationMethodScreenState extends State<VerificationMethodScreen> {
  String _selected = 'sms';

  static const List<Map<String, String>> _methods = [
    {
      'id': 'sms',
      'title': 'Text message',
      'subtitle': 'We’ll send a code via SMS to your phone.',
      'icon': 'sms',
    },
    {
      'id': 'email',
      'title': 'Email',
      'subtitle': 'We’ll send a code to your registered email.',
      'icon': 'email',
    },
    {
      'id': 'authenticator',
      'title': 'Authenticator app',
      'subtitle': 'Use a code from your authenticator app.',
      'icon': 'authenticator',
    },
  ];

  IconData _iconFor(String id) {
    switch (id) {
      case 'sms':
        return Icons.sms_outlined;
      case 'email':
        return Icons.email_outlined;
      default:
        return Icons.security_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AfriLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verification Method'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(defaultPadding),
              itemCount: _methods.length,
              itemBuilder: (context, index) {
                final method = _methods[index];
                final isSelected = _selected == method['id'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: defaultPadding / 2),
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    label: method['title'],
                    child: GestureDetector(
                      onTap: () => setState(() => _selected = method['id']!),
                      child: Container(
                        padding: const EdgeInsets.all(defaultPadding),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Theme.of(context).colorScheme.surface,
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).dividerColor,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius:
                              BorderRadius.circular(defaultBorderRadious),
                        ),
                        child: Row(
                          children: [
                            Icon(_iconFor(method['id']!),
                                color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: defaultPadding),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    method['title']!,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    method['subtitle']!,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Radio<String>(
                              value: method['id']!,
                              groupValue: _selected,
                              onChanged: (value) =>
                                  setState(() => _selected = value!),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: ElevatedButton(
                onPressed: () => context.push('/signup-verification'),
                child: Text(loc.commonContinue),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
