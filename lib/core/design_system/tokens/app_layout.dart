import 'package:flutter/widgets.dart';

abstract final class AppLayout {
  /// The Figma frame: iPhone 16, 393 x 852. ScreenUtil scales every
  /// `AppSizes` value from this size to the real screen.
  static const Size designSize = Size(393, 852);

  /// Text can grow up to 150% with the phone's text size setting.
  /// More than this breaks the fixed-height parts of the design
  /// (bottom nav, OTP cells).
  static const double maxTextScale = 1.5;
}
