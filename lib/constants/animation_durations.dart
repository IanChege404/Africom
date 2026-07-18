import 'package:flutter/material.dart';

/// Standard animation durations for consistent UX across the app
class AnimationDurations {
  /// Quick micro-interactions (buttons, toggles)
  static const Duration quick = Duration(milliseconds: 150);

  /// Standard transitions (page changes, card animations)
  static const Duration standard = Duration(milliseconds: 300);

  /// Slow, deliberate animations (modals, important transitions)
  static const Duration slow = Duration(milliseconds: 500);

  /// Very fast feedback (ripples, hover effects)
  static const Duration instant = Duration(milliseconds: 100);

  /// Long animations (progress bars, skeleton loading)
  static const Duration extended = Duration(milliseconds: 800);
}

/// Standard animation curves for consistent feel
class AnimationCurves {
  /// Default curve for most animations
  static const curve = Curves.easeOut;

  /// For entrance animations
  static const entrance = Curves.easeOutBack;

  /// For exit animations
  static const exit = Curves.easeInBack;

  /// For smooth, linear transitions
  static const linear = Curves.linear;

  /// For bouncy/playful animations
  static const bouncy = Curves.elasticOut;
}
