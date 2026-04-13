import 'package:flutter/material.dart';

class AfriEmptyState extends StatelessWidget {
  const AfriEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.illustrationAsset,
    this.ctaText,
    this.onCtaPressed,
  });

  final String title;
  final String subtitle;
  final String? illustrationAsset;
  final String? ctaText;
  final VoidCallback? onCtaPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (illustrationAsset != null)
              Image.asset(illustrationAsset!, height: 120, fit: BoxFit.contain),
            if (illustrationAsset != null) const SizedBox(height: 16),
            Text(title,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center),
            if (ctaText != null && onCtaPressed != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(onPressed: onCtaPressed, child: Text(ctaText!)),
            ],
          ],
        ),
      ),
    );
  }
}
