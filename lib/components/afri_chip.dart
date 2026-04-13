import 'package:flutter/material.dart';

enum AfriChipVariant { filter, category, status }

class AfriChip extends StatelessWidget {
  const AfriChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.variant = AfriChipVariant.filter,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final AfriChipVariant variant;

  @override
  Widget build(BuildContext context) {
    Color? selectedColor;
    switch (variant) {
      case AfriChipVariant.filter:
        selectedColor = Theme.of(context).colorScheme.primaryContainer;
        break;
      case AfriChipVariant.category:
        selectedColor = Theme.of(context).colorScheme.secondaryContainer;
        break;
      case AfriChipVariant.status:
        selectedColor = Colors.green.withValues(alpha: 0.2);
        break;
    }

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: selectedColor,
    );
  }
}
