import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/constants.dart';

class FaqItem {
  final String question;
  final String answer;
  final String category;
  bool isExpanded;

  FaqItem({
    required this.question,
    required this.answer,
    required this.category,
    this.isExpanded = false,
  });
}

class HelpCentreScreen extends StatefulWidget {
  const HelpCentreScreen({super.key});

  @override
  State<HelpCentreScreen> createState() => _HelpCentreScreenState();
}

class _HelpCentreScreenState extends State<HelpCentreScreen> {
  late TextEditingController _searchController;
  late List<FaqItem> _allFaqs;
  late List<FaqItem> _filteredFaqs;
  String _selectedTopic = 'All';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _initializeFaqs();
    _filteredFaqs = List.from(_allFaqs);
  }

  void _initializeFaqs() {
    _allFaqs = [
      // Payment FAQs
      FaqItem(
        question: 'What payment methods do you accept?',
        answer:
            'We accept M-Pesa, Airtel Money, debit/credit cards, cash on delivery, and wallet payments.',
        category: 'Payment',
      ),
      FaqItem(
        question: 'Is my payment information secure?',
        answer:
            'Yes, we use industry-standard encryption and PCI compliance to protect your payment information.',
        category: 'Payment',
      ),
      FaqItem(
        question: 'Can I save my payment methods?',
        answer:
            'Yes, you can save multiple payment methods to your account for faster checkout.',
        category: 'Payment',
      ),
      FaqItem(
        question: 'Do you offer installment payments?',
        answer:
            'Currently, we offer direct payments. Installment options may be available soon.',
        category: 'Payment',
      ),

      // Delivery FAQs
      FaqItem(
        question: 'How long does delivery take?',
        answer:
            'Standard delivery takes 2-5 business days. Express delivery is available for select areas.',
        category: 'Delivery',
      ),
      FaqItem(
        question: 'Do you deliver to my area?',
        answer:
            'We deliver to most areas in Kenya. Enter your postcode during checkout to verify delivery availability.',
        category: 'Delivery',
      ),
      FaqItem(
        question: 'What is the delivery fee?',
        answer:
            'Delivery fees vary by location and order size. You can see the exact fee before confirming your order.',
        category: 'Delivery',
      ),
      FaqItem(
        question: 'Can I track my order?',
        answer:
            'Yes, you can track your order in real-time from the "My Orders" section of your account.',
        category: 'Delivery',
      ),

      // Returns FAQs
      FaqItem(
        question: 'What is your return policy?',
        answer:
            'You can return items within 30 days of delivery for a full refund or exchange.',
        category: 'Returns',
      ),
      FaqItem(
        question: 'How do I initiate a return?',
        answer:
            'Go to "My Orders", select the item, and click "Return". Follow the instructions to arrange pickup.',
        category: 'Returns',
      ),
      FaqItem(
        question: 'How long does a refund take?',
        answer:
            'Refunds are processed within 7-10 business days after we receive your return.',
        category: 'Returns',
      ),
      FaqItem(
        question: 'Do I have to pay for return shipping?',
        answer:
            'We cover return shipping for defective items. Regular returns may have a small fee.',
        category: 'Returns',
      ),

      // Account FAQs
      FaqItem(
        question: 'How do I create an account?',
        answer:
            'Download our app and sign up with your phone number. You\'ll receive an OTP to verify your account.',
        category: 'Account',
      ),
      FaqItem(
        question: 'How do I reset my password?',
        answer:
            'Use the "Forgot Password" option on the login screen. You\'ll receive a reset link via email.',
        category: 'Account',
      ),
      FaqItem(
        question: 'Can I have multiple accounts?',
        answer:
            'It\'s recommended to use one account per person. Multiple accounts may be flagged as fraud.',
        category: 'Account',
      ),
      FaqItem(
        question: 'How do I delete my account?',
        answer:
            'Contact our support team via the Help Centre chat to request account deletion.',
        category: 'Account',
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterFaqs(String query) {
    final normalizedQuery = query.toLowerCase();
    setState(() {
      _filteredFaqs = _allFaqs.where((faq) {
        final matchesTopic =
            _selectedTopic == 'All' || faq.category == _selectedTopic;
        final matchesQuery = normalizedQuery.isEmpty ||
            faq.question.toLowerCase().contains(normalizedQuery) ||
            faq.answer.toLowerCase().contains(normalizedQuery);
        return matchesTopic && matchesQuery;
      }).toList();
    });
  }

  void _applyTopic(String topic) {
    _selectedTopic = topic;
    _filterFaqs(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help Centre'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: TextField(
                controller: _searchController,
                onChanged: _filterFaqs,
                decoration: InputDecoration(
                  hintText: 'Search FAQs...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: defaultPadding / 2,
                  ),
                ),
              ),
            ),

            // Quick topics
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                children: [
                  'All',
                  'Orders',
                  'Payment',
                  'Returns',
                  'Account',
                  'Delivery'
                ]
                    .map(
                      (topic) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(topic),
                          selected: _selectedTopic == topic,
                          onSelected: (_) {
                            setState(() {
                              _applyTopic(topic);
                            });
                          },
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: defaultPadding / 2),

            // FAQs list
            if (_filteredFaqs.isEmpty)
              Padding(
                padding: const EdgeInsets.all(defaultPadding * 2),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 60,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: defaultPadding),
                    Text(
                      'No results found',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _filteredFaqs.length,
                itemBuilder: (context, index) {
                  final faq = _filteredFaqs[index];
                  return ExpansionTile(
                    title: Text(
                      faq.question,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          faq.category,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer,
                                  ),
                        ),
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(defaultPadding),
                        child: Text(
                          faq.answer,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  );
                },
              ),

            const SizedBox(height: defaultPadding * 2),

            // Can't find answer button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    context.push('/support-chat');
                  },
                  child: const Text("Can't find an answer?"),
                ),
              ),
            ),

            const SizedBox(height: defaultPadding * 2),
          ],
        ),
      ),
    );
  }
}
