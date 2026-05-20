import 'package:flutter/material.dart';

class ResponsiveHelper {
  final BuildContext context;

  ResponsiveHelper(this.context);

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;
  double get shortestSide => MediaQuery.of(context).size.shortestSide;

  bool get isSmallScreen => screenWidth < 360 || screenHeight < 640;
  bool get isMediumScreen => screenWidth >= 360 && screenWidth < 600;
  bool get isLargeScreen => screenWidth >= 600;

  double get horizontalPadding => isSmallScreen ? 12.0 : 16.0;
  double get verticalPadding => isSmallScreen ? 12.0 : 16.0;

  double scale(double size) {
    if (isSmallScreen) return size * 0.85;
    if (isMediumScreen) return size * 0.95;
    return size;
  }

  double scaleFont(double size) {
    if (isSmallScreen) return size * 0.85;
    if (isMediumScreen) return size * 0.95;
    return size;
  }

  EdgeInsets get cardPadding => EdgeInsets.symmetric(
    vertical: isSmallScreen ? 20.0 : 32.0,
    horizontal: isSmallScreen ? 16.0 : 24.0,
  );

  EdgeInsets get cardInternalPadding => EdgeInsets.all(isSmallScreen ? 12.0 : 14.0);

  double get balanceFontSize => isSmallScreen ? 32.0 : (isMediumScreen ? 40.0 : 48.0);
  double get titleFontSize => scaleFont(20.0);
  double get subtitleFontSize => scaleFont(14.0);
  double get bodyFontSize => scaleFont(14.0);
  double get smallFontSize => scaleFont(11.0);
}

extension ResponsiveExtension on BuildContext {
  ResponsiveHelper get responsive => ResponsiveHelper(this);
}