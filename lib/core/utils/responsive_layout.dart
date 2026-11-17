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
