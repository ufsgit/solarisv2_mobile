import 'package:flutter/material.dart';

class Responsive {
  const Responsive._();

  static double width = 390;
  static double height = 844;

  static void init(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    width = size.width;
    height = size.height;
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
}
