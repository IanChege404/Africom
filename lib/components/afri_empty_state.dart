import 'package:flutter/material.dart';

class AfriEmptyState extends StatelessWidget {
  const AfriEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.illustrationAsset,
    this.icon,
    this.ctaText,
    this.onCtaPressed,
  });

  final String title;
  final String subtitle;
  final String? illustrationAsset;
  final IconData? icon;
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
              Image.asset(illustrationAsset!,
                  height: 120, fit: BoxFit.contain, excludeFromSemantics: true)
            else if (icon != null)
              Icon(
                icon,
                size: 80,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            if (illustrationAsset != null || icon != null)
              const SizedBox(height: 16),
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
