import 'package:flutter/material.dart';

enum AfriButtonVariant { primary, secondary, ghost }

class AfriButton extends StatelessWidget {
  const AfriButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AfriButtonVariant.primary,
    this.isLoading = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AfriButtonVariant variant;
  final bool isLoading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || isLoading;
    final child = isLoading
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label);

    Widget button;
    switch (variant) {
      case AfriButtonVariant.primary:
        button = ElevatedButton(
            onPressed: disabled ? null : onPressed, child: child);
        break;
      case AfriButtonVariant.secondary:
        button = OutlinedButton(
            onPressed: disabled ? null : onPressed, child: child);
        break;
      case AfriButtonVariant.ghost:
        button =
            TextButton(onPressed: disabled ? null : onPressed, child: child);
        break;
    }

    if (!expanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
