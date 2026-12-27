import 'package:flutter/widgets.dart';

/// Shared design tokens: ek jagah radius, heights aur breakpoint,
/// taaki poora app same feel de.
class Ui {
  Ui._();

  /// Isse chhoti width pe phone layout use hota hai.
  static const double mobileMax = 600;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileMax;

  // Corner radii
  static const double rSm = 8;
  static const double rMd = 12;
  static const double rLg = 16;

  // Control heights
  static const double hSm = 32;
  static const double hMd = 40;

  // Type scale
  static const double fsXs = 10.5;
  static const double fsSm = 12;
  static const double fsMd = 13;
}