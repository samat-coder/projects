import 'dart:math' as math;

import 'package:flutter/material.dart';

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  double get shortestSide => math.min(screenWidth, screenHeight);
  bool get isCompactPhone => screenWidth < 360;
  bool get isPhone => screenWidth < 600;
  bool get isTablet => screenWidth >= 600;
  bool get isLargeTablet => screenWidth >= 900;

  double wp(double percent) => screenWidth * percent;
  double hp(double percent) => screenHeight * percent;

  double scale(
    double base, {
    double min = 0.85,
    double max = 1.25,
  }) {
    final factor = (screenWidth / 390).clamp(min, max);
    return base * factor;
  }

  double inset([double phone = 16, double tablet = 24, double large = 32]) {
    if (isLargeTablet) return large;
    if (isTablet) return tablet;
    return isCompactPhone ? phone - 2 : phone;
  }

  double gap([double base = 16]) => scale(base, min: 0.8, max: 1.35);

  double radius([double base = 20]) => scale(base, min: 0.9, max: 1.2);

  int adaptiveColumns({
    int phone = 2,
    int tablet = 3,
    int largeTablet = 4,
  }) {
    if (isLargeTablet) return largeTablet;
    if (isTablet) return tablet;
    return phone;
  }

  double contentMaxWidth([double maxWidth = 860]) {
    return math.min(screenWidth, maxWidth);
  }
}

class ResponsiveWrap extends StatelessWidget {
  const ResponsiveWrap({
    super.key,
    required this.child,
    this.maxWidth = 860,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.contentMaxWidth(maxWidth)),
        child: child,
      ),
    );
  }
}
