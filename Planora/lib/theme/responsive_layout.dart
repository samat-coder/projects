import 'dart:math' as math;

class ResponsiveLayout {
  static const double tabletBreakpoint = 900;
  static const double desktopContentWidth = 900;

  static double maxContentWidth(double viewportWidth) {
    if (viewportWidth < tabletBreakpoint) return viewportWidth;
    return math.min(viewportWidth, desktopContentWidth);
  }

  static double maxFormWidth(double viewportWidth) {
    if (viewportWidth < tabletBreakpoint) return viewportWidth;
    return math.min(viewportWidth, desktopContentWidth);
  }
}
