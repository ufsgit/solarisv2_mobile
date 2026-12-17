import 'package:flutter/material.dart';

/// Global [MediaQuery] metrics initialized once in [MaterialApp.builder].
class Responsive {
  const Responsive._();

  static double width = 390;
  static double height = 844;
  static EdgeInsets padding = EdgeInsets.zero;

  static double get safeTop => padding.top;
  static double get safeBottom => padding.bottom;
  static bool get isCompact => width < 360;
  static bool get isTablet => width >= 600;

  static void init(BuildContext context) {
    final mq = MediaQuery.of(context);
    width = mq.size.width;
    height = mq.size.height;
    padding = mq.padding;
  }

  static double w(double fraction, {double? min, double? max}) {
    var value = width * fraction;
    if (min != null && value < min) value = min;
    if (max != null && value > max) value = max;
    return value;
  }

  static double h(double fraction, {double? min, double? max}) {
    var value = height * fraction;
    if (min != null && value < min) value = min;
    if (max != null && value > max) value = max;
    return value;
  }

  static double sp(double base, {double? min, double? max}) {
    var value = base * (width / 390.0);
    if (min != null && value < min) value = min;
    if (max != null && value > max) value = max;
    return value;
  }

  /// Scales fixed-design dimensions (icons, radii, spacing) proportionally.
  static double r(double base, {double? min, double? max}) =>
      sp(base, min: min, max: max);
}
