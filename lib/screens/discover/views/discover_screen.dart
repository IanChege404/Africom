import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/category_model.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';
import 'package:afri_commerce/screens/search/views/components/search_form.dart';

import 'components/expansion_category.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AfriLocalizations.of(context);
    final categories = demoCategories
        .where((c) => c.svgSrc != null && c.subCategories != null)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Row(
                children: [
                  const Expanded(child: SearchForm()),
                  const SizedBox(width: defaultPadding / 2),
                  Semantics(
                    button: true,
                    label: 'Search using camera',
                    enabled: true,
                    child: IconButton(
                      tooltip: 'Search using camera',
                      onPressed: () => context.push('/discover-with-image'),
                      icon: const Icon(Icons.camera_alt_outlined),
                    ),
                  ),
                ],
              ),
            ),
            if (categories.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding, vertical: defaultPadding / 2),
                child: Text(
                  'Categories',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            if (categories.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.category_outlined,
                          size: 48, color: Theme.of(context).disabledColor),
                      const SizedBox(height: defaultPadding),
                      Text('No categories available',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) => ExpansionCategory(
                    svgSrc: categories[index].svgSrc!,
                    title: categories[index].title,
                    subCategory: categories[index].subCategories!,
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}
