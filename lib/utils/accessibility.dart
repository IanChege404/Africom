/// Accessibility utilities and helpers for the e-commerce app
/// Provides helpers for semantic labeling, contrast validation, and accessibility features
library accessibility;

import 'package:flutter/material.dart';

/// Helper to validate color contrast ratio (WCAG 2.1 AA standard)
/// Returns true if contrast ratio is >= 4.5:1 (WCAG AA for normal text)
bool isAccessibleContrast(Color foreground, Color background,
    {double ratio = 4.5}) {
  final foregroundLum = foreground.computeLuminance();
  final backgroundLum = background.computeLuminance();

  final lighter = foregroundLum > backgroundLum ? foregroundLum : backgroundLum;
  final darker = foregroundLum < backgroundLum ? foregroundLum : backgroundLum;

  final contrastRatio = (lighter + 0.05) / (darker + 0.05);
  return contrastRatio >= ratio;
}

/// Standard minimum touch target size (Material Design 3 / WCAG 2.1)
const double minTouchTargetSize = 48.0;

/// Creates a semantic button wrapper with minimum touch target size
/// Use this to wrap interactive elements that might be too small
class SemanticButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final String semanticLabel;
  final bool enabled;
  final bool selected;
  final EdgeInsets padding;

  const SemanticButton({
    super.key,
    required this.child,
    required this.onTap,
    required this.semanticLabel,
    this.enabled = true,
    this.selected = false,
    this.padding = const EdgeInsets.all(8.0),
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: semanticLabel,
      onTap: enabled ? onTap : null,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: padding,
          child: SizedBox(
            width: minTouchTargetSize,
            height: minTouchTargetSize,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

/// Creates a semantic image with accessibility label
/// Use this instead of bare Image widgets
class SemanticImage extends StatelessWidget {
  final ImageProvider image;
  final String semanticLabel;
  final double width;
  final double height;
  final BoxFit fit;
  final bool isDecorative;

  const SemanticImage({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.width = 100,
    this.height = 100,
    this.fit = BoxFit.cover,
    this.isDecorative = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: isDecorative ? null : semanticLabel,
      child: Image(
        image: image,
        width: width,
        height: height,
        fit: fit,
        semanticLabel: isDecorative ? null : semanticLabel,
      ),
    );
  }
}

/// Creates a semantic icon button with proper labeling and size
class SemanticIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String label;
  final Color? color;
  final Color? splashColor;
  final bool enabled;

  const SemanticIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.label,
    this.color,
    this.splashColor,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: enabled ? onPressed : null,
      child: SizedBox(
        width: minTouchTargetSize,
        height: minTouchTargetSize,
        child: IconButton(
          icon: Icon(icon),
          onPressed: enabled ? onPressed : null,
          color: color,
          splashColor: splashColor,
        ),
      ),
    );
  }
}

/// Creates a accessible card with proper semantic labeling
class SemanticCard extends StatelessWidget {
  final Widget child;
  final String semanticLabel;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final EdgeInsets padding;
  final ShapeBorder? shape;

  const SemanticCard({
    super.key,
    required this.child,
    required this.semanticLabel,
    this.onTap,
    this.backgroundColor,
    this.padding = const EdgeInsets.all(16.0),
    this.shape,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          color: backgroundColor,
          shape: shape,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Creates accessible text field with semantic labels
class SemanticTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String labelText;
  final String semanticLabel;
  final String? hintText;
  final TextInputType keyboardType;
  final IconData? prefixIcon;
  final int? maxLines;
  final int? minLines;

  const SemanticTextField({
    super.key,
    this.controller,
    required this.labelText,
    required this.semanticLabel,
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.maxLines,
    this.minLines,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      textField: true,
      enabled: true,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        minLines: minLines,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}

/// Accessibility audit log entry
class AccessibilityIssue {
  final String screen;
  final String component;
  final String issue;
  final String severity; // 'critical', 'high', 'medium', 'low'
  final String? solution;
  final bool resolved;

  AccessibilityIssue({
    required this.screen,
    required this.component,
    required this.issue,
    required this.severity,
    this.solution,
    this.resolved = false,
  });

  @override
  String toString() => '''
AccessibilityIssue:
  Screen: $screen
  Component: $component
  Issue: $issue
  Severity: $severity
  Solution: ${solution ?? 'N/A'}
  Resolved: $resolved
  ''';
}

/// Mock WCAG contrast validator helper
class WCAGValidator {
  /// Returns true if contrast meets WCAG AA standard (4.5:1)
  static bool isAACompliant(Color foreground, Color background) {
    return isAccessibleContrast(foreground, background, ratio: 4.5);
  }

  /// Returns true if contrast meets WCAG AAA standard (7:1)
  static bool isAAACompliant(Color foreground, Color background) {
    return isAccessibleContrast(foreground, background, ratio: 7.0);
  }

  /// Validates all app colors meet AA standard
  static List<String> validateThemeContrast({
    required Color textColor,
    required Color backgroundColor,
    required Color accentColor,
  }) {
    final issues = <String>[];

    if (!isAACompliant(textColor, backgroundColor)) {
      issues.add(
          'Text contrast against background: ${(textColor.computeLuminance()).toStringAsFixed(2)} - FAILS AA');
    }

    if (!isAACompliant(accentColor, backgroundColor)) {
      issues.add('Accent contrast against background: FAILS AA');
    }

    return issues;
  }
}
