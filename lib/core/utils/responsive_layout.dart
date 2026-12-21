import 'package:flutter/material.dart';

/// Responsive layout utilities and breakpoint definitions.
class ResponsiveLayout {
  const ResponsiveLayout._();

  static const double mobileBreakpoint = 640;
  static const double tabletBreakpoint = 1024;
  static const double maxContentWidth = 840;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  /// Returns value according to current screen width breakpoint.
  static T valueForWidth<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width >= tabletBreakpoint && desktop != null) return desktop;
    if (width >= mobileBreakpoint && tablet != null) return tablet;
    return mobile;
  }

  /// Calculates dynamic grid column count based on screen width.
  static int gridCrossAxisCount(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
  }) {
    return valueForWidth<int>(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  /// Responsive padding for screen edges.
  static EdgeInsets responsivePadding(
    BuildContext context, {
    double mobileHorizontal = 20,
    double tabletHorizontal = 32,
    double vertical = 16,
  }) {
    final double h = valueForWidth<double>(
      context,
      mobile: mobileHorizontal,
      tablet: tabletHorizontal,
      desktop: tabletHorizontal,
    );
    return EdgeInsets.symmetric(horizontal: h, vertical: vertical);
  }

  /// Restrains child widget width for larger screens (tablet/desktop) while
  /// remaining full width on mobile devices.
  static Widget constrainWidth(
    BuildContext context, {
    required Widget child,
    double maxWidth = maxContentWidth,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

