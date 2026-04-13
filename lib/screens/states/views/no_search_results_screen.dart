import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/components/afri_empty_state.dart';

class NoSearchResultsScreen extends StatelessWidget {
  const NoSearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: AfriEmptyState(
        title: 'Nothing found',
        subtitle: 'Try a different keyword or clear your current filters.',
        ctaText: 'Clear filters',
        onCtaPressed: () => context.pop(),
      ),
    );
  }
}
