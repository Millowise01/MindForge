import 'package:flutter/material.dart';

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;

  static double getWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double getHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static EdgeInsets getSafePadding(BuildContext context) =>
      MediaQuery.of(context).padding;

  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    final width = getWidth(context);
    if (width < 360) return baseSize * 0.9;
    if (width > 600) return baseSize * 1.1;
    return baseSize;
  }

  static double getMaxWidth(BuildContext context) {
    final width = getWidth(context);
    if (width > 600) return 600;
    return width;
  }
}
