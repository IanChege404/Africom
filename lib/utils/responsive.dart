/// Responsive design utilities for the e-commerce app
/// Provides helpers for adapting layouts to different screen sizes
library responsive;

import 'package:flutter/material.dart';

/// Helper class for responsive design breakpoints
class ResponsiveBreakpoints {
  // Standard breakpoints (in logical pixels)
  static const double mobile = 480;
  static const double smallPhone = 360;
  static const double largePhone = 414;
  static const double tablet = 600;
  static const double desktop = 1200;
}

/// Responsive utilities extension methods
class ResponsiveUtils {
  /// Get screen width in logical pixels
  static double screenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Get screen height in logical pixels
  static double screenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// Get screen size
  static Size screenSize(BuildContext context) {
    return MediaQuery.of(context).size;
  }

  /// Get device pixel ratio (for high DPI devices)
  static double devicePixelRatio(BuildContext context) {
    return MediaQuery.of(context).devicePixelRatio;
  }

  /// Check if device is in landscape orientation
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Check if device is in portrait orientation
  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  /// Check if screen is small (< 480px)
  static bool isSmallScreen(BuildContext context) {
    return screenWidth(context) < ResponsiveBreakpoints.mobile;
  }

  /// Check if screen is medium (480px - 600px)
  static bool isMediumScreen(BuildContext context) {
    final width = screenWidth(context);
    return width >= ResponsiveBreakpoints.mobile &&
        width < ResponsiveBreakpoints.tablet;
  }

  /// Check if screen is large (>= 600px)
  static bool isLargeScreen(BuildContext context) {
    return screenWidth(context) >= ResponsiveBreakpoints.tablet;
  }

  /// Check if screen is very large/desktop (>= 1200px)
  static bool isDesktopScreen(BuildContext context) {
    return screenWidth(context) >= ResponsiveBreakpoints.desktop;
  }

  /// Get safe area padding (accounts for notch, home indicator, etc.)
  static EdgeInsets safeAreaPadding(BuildContext context) {
    return MediaQuery.of(context).padding;
  }

  /// Get safe area only top padding (notch)
  static double safeAreaTopPadding(BuildContext context) {
    return MediaQuery.of(context).padding.top;
  }

  /// Get safe area bottom padding (home indicator)
  static double safeAreaBottomPadding(BuildContext context) {
    return MediaQuery.of(context).padding.bottom;
  }

  /// Check if device has notch
  static bool hasNotch(BuildContext context) {
    return safeAreaTopPadding(context) > 0;
  }

  /// Get responsive padding based on screen size
  static EdgeInsets responsivePadding(BuildContext context) {
    if (isSmallScreen(context)) {
      return const EdgeInsets.all(12.0);
    } else if (isMediumScreen(context)) {
      return const EdgeInsets.all(16.0);
    } else {
      return const EdgeInsets.all(20.0);
    }
  }

  /// Get responsive padding horizontal (left/right only)
  static EdgeInsets responsivePaddingHorizontal(BuildContext context) {
    if (isSmallScreen(context)) {
      return const EdgeInsets.symmetric(horizontal: 12.0);
    } else if (isMediumScreen(context)) {
      return const EdgeInsets.symmetric(horizontal: 16.0);
    } else {
      return const EdgeInsets.symmetric(horizontal: 20.0);
    }
  }

  /// Get responsive padding vertical (top/bottom only)
  static EdgeInsets responsivePaddingVertical(BuildContext context) {
    if (isSmallScreen(context)) {
      return const EdgeInsets.symmetric(vertical: 12.0);
    } else if (isMediumScreen(context)) {
      return const EdgeInsets.symmetric(vertical: 16.0);
    } else {
      return const EdgeInsets.symmetric(vertical: 20.0);
    }
  }

  /// Get responsive font size
  /// Scales font size based on screen width
  static double responsiveFontSize(
    BuildContext context, {
    required double smallScreenSize,
    required double largeScreenSize,
  }) {
    final width = screenWidth(context);
    if (isSmallScreen(context)) {
      return smallScreenSize;
    } else if (isDesktopScreen(context)) {
      return largeScreenSize;
    } else {
      // Linear interpolation for medium screens
      final ratio = (width - ResponsiveBreakpoints.mobile) /
          (ResponsiveBreakpoints.tablet - ResponsiveBreakpoints.mobile);
      return smallScreenSize + (largeScreenSize - smallScreenSize) * ratio;
    }
  }

  /// Get grid column count based on screen size
  static int gridColumnCount(BuildContext context) {
    if (isSmallScreen(context)) {
      return 2; // 2 columns on small screens
    } else if (isMediumScreen(context)) {
      return 2; // 2 columns on medium screens
    } else if (isLargeScreen(context)) {
      return 3; // 3 columns on large screens
    } else {
      return 4; // 4 columns on desktop
    }
  }

  /// Get responsive button height
  static double buttonHeight(BuildContext context) {
    return isSmallScreen(context) ? 44.0 : 48.0;
  }

  /// Get responsive icon size
  static double iconSize(BuildContext context) {
    return isSmallScreen(context) ? 20.0 : 24.0;
  }

  /// Get responsive card elevation
  static double cardElevation(BuildContext context) {
    return isSmallScreen(context) ? 2.0 : 4.0;
  }

  /// Get responsive border radius
  static double borderRadius(BuildContext context) {
    return isSmallScreen(context) ? 8.0 : 12.0;
  }

  /// Get responsive maximum width for content on large screens
  /// Helps prevent content from stretching too much on desktop
  static double maxContentWidth(BuildContext context) {
    if (isDesktopScreen(context)) {
      return 1000.0; // Max width for content on desktop
    }
    return double.infinity;
  }

  /// Check if device has physical back button (Android)
  static bool hasPhysicalBackButton(BuildContext context) {
    return Theme.of(context).platform == TargetPlatform.android;
  }

  /// Check if device is iOS
  static bool isIOS(BuildContext context) {
    return Theme.of(context).platform == TargetPlatform.iOS;
  }

  /// Get keyboard height
  static double keyboardHeight(BuildContext context) {
    return MediaQuery.of(context).viewInsets.bottom;
  }

  /// Check if keyboard is visible
  static bool isKeyboardVisible(BuildContext context) {
    return MediaQuery.of(context).viewInsets.bottom > 0;
  }

  /// Get responsive list item height
  static double listItemHeight(BuildContext context) {
    return isSmallScreen(context) ? 60.0 : 72.0;
  }

  /// Get responsive app bar height
  static double appBarHeight(BuildContext context) {
    return isSmallScreen(context) ? 56.0 : 64.0;
  }
}

/// Widget builder for responsive layouts
/// Usage:
/// ResponsiveBuilder(
///   smallScreen: (context) => MobileLayout(),
///   largeScreen: (context) => TabletLayout(),
/// )
class ResponsiveBuilder extends StatelessWidget {
  final WidgetBuilder smallScreen;
  final WidgetBuilder? mediumScreen;
  final WidgetBuilder? largeScreen;

  const ResponsiveBuilder({
    super.key,
    required this.smallScreen,
    this.mediumScreen,
    this.largeScreen,
  });

  @override
  Widget build(BuildContext context) {
    if (ResponsiveUtils.isSmallScreen(context)) {
      return smallScreen(context);
    } else if (ResponsiveUtils.isMediumScreen(context)) {
      return (mediumScreen ?? smallScreen)(context);
    } else {
      return (largeScreen ?? smallScreen)(context);
    }
  }
}

/// Screen orientation builder
/// Usage:
/// OrientationBuilder(
///   portrait: (context) => PortraitLayout(),
///   landscape: (context) => LandscapeLayout(),
/// )
class ScreenOrientationBuilder extends StatelessWidget {
  final WidgetBuilder portrait;
  final WidgetBuilder? landscape;

  const ScreenOrientationBuilder({
    super.key,
    required this.portrait,
    this.landscape,
  });

  @override
  Widget build(BuildContext context) {
    if (ResponsiveUtils.isPortrait(context)) {
      return portrait(context);
    } else {
      return (landscape ?? portrait)(context);
    }
  }
}

/// Adaptive spacing - returns different values based on screen size
double adaptiveSpacing(
  BuildContext context, {
  double small = 8.0,
  double medium = 16.0,
  double large = 24.0,
}) {
  if (ResponsiveUtils.isSmallScreen(context)) {
    return small;
  } else if (ResponsiveUtils.isMediumScreen(context)) {
    return medium;
  } else {
    return large;
  }
}

/// Adaptive width - for responsive column/row sizing
double adaptiveWidth(
  BuildContext context, {
  double fraction = 0.9,
}) {
  return ResponsiveUtils.screenWidth(context) * fraction;
}

/// Adaptive height - for responsive container sizing
double adaptiveHeight(
  BuildContext context, {
  double fraction = 0.5,
}) {
  return ResponsiveUtils.screenHeight(context) * fraction;
}
