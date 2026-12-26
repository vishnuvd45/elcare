import 'package:flutter/material.dart';

/// Responsive breakpoints and helpers for ElCare.
/// Mobile: < 600, Tablet: 600–1024, Desktop: > 1024
class Responsive {
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w >= mobileBreakpoint && w < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletBreakpoint;

  /// Returns 2 for mobile, 3 for tablet, 4 for desktop
  static int gridColumns(BuildContext context) {
    if (isDesktop(context)) return 4;
    if (isTablet(context)) return 3;
    return 2;
  }

  /// Content max width to prevent ultra-wide layouts
  static double contentMaxWidth(BuildContext context) {
    if (isDesktop(context)) return 900;
    if (isTablet(context)) return 700;
    return double.infinity;
  }

  /// Horizontal padding based on screen width
  static double horizontalPadding(BuildContext context) {
    if (isDesktop(context)) return 40;
    if (isTablet(context)) return 32;
    return 20;
  }

  /// Font scale for elder-friendly sizing on larger screens
  static double fontScale(BuildContext context) {
    if (isDesktop(context)) return 1.1;
    if (isTablet(context)) return 1.05;
    return 1.0;
  }
}

/// Wraps content in a centered, max-width constrained container.
class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final double? maxWidth;

  const ResponsiveContent({super.key, required this.child, this.maxWidth});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? Responsive.contentMaxWidth(context),
        ),
        child: child,
      ),
    );
  }
}
