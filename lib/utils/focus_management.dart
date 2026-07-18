library focus_management;

/// Focus management utilities for improved keyboard navigation
import 'package:flutter/material.dart';

/// Helper to manage focus nodes in forms and complex layouts
class FocusManagement {
  /// Create focus node with optional name for debugging
  static FocusNode createFocusNode({String? debugLabel}) {
    return FocusNode(debugLabel: debugLabel);
  }

  /// Focus on a specific node
  static void focusOn(FocusNode node) {
    FocusScope.of(node.context!).requestFocus(node);
  }

  /// Move to next focus node (useful for form navigation)
  static void moveToNext(BuildContext context) {
    FocusScope.of(context).nextFocus();
  }

  /// Move to previous focus node
  static void moveToPrevious(BuildContext context) {
    FocusScope.of(context).previousFocus();
  }

  /// Unfocus current focus node
  static void unfocus(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  /// Convenient form field with semantic label and focus management
  static Widget accessibleTextField({
    required TextEditingController controller,
    required String label,
    FocusNode? focusNode,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    ValueChanged<String>? onChanged,
    VoidCallback? onEditingComplete,
    int? maxLines,
    int? minLines,
  }) {
    return Semantics(
      label: label,
      textField: true,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onEditingComplete: onEditingComplete,
        maxLines: maxLines,
        minLines: minLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

/// Mixin for managing multiple focus nodes in a StatefulWidget
mixin FocusNodeManager<T extends StatefulWidget> on State<T> {
  final List<FocusNode> _focusNodes = [];

  /// Create and register a new focus node
  FocusNode createFocusNode({String? debugLabel}) {
    final node = FocusNode(debugLabel: debugLabel);
    _focusNodes.add(node);
    return node;
  }

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    _focusNodes.clear();
    super.dispose();
  }
}
