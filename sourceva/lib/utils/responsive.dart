import 'package:material_ui/material_ui.dart';

/// Responsive breakpoints and layout helpers for phones and tablets.
class Responsive {
  Responsive._();

  static const double compactBreakpoint = 600;
  static const double mediumBreakpoint = 840;
  static const double maxContentWidth = 960;

  static bool isCompact(double width) => width < compactBreakpoint;

  static bool isMedium(double width) =>
      width >= compactBreakpoint && width < mediumBreakpoint;

  static bool isExpanded(double width) => width >= mediumBreakpoint;

  static int gridColumns(double width) {
    if (width >= mediumBreakpoint) {
      return 3;
    }
    if (width >= compactBreakpoint) {
      return 2;
    }
    return 1;
  }

  static EdgeInsets pagePadding(double width) {
    if (width >= mediumBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 24);
    }
    if (width >= compactBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 24, vertical: 20);
    }
    return const EdgeInsets.symmetric(horizontal: 16, vertical: 16);
  }
}

/// Constrains page content width and centers it cleanly on larger screens.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = Responsive.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
