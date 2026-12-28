import 'package:flutter/painting.dart';

/// Effect styles of Figma (`Shadow/*`).
///
/// Figma `#0D17120D` is RGBA. Flutter's `Color(0xAARRGGBB)` puts alpha
/// first, so it becomes `Color(0x0D0D1712)`.
abstract final class AppShadows {
  /// Shadow/Card: 0, 2, blur 8, 5% of #0D1712.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0D0D1712), offset: Offset(0, 2), blurRadius: 8),
  ];

  /// Shadow/Floating: 0, 8, blur 24, 12% of #0D1712. Bottom nav, sheets.
  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x1F0D1712), offset: Offset(0, 8), blurRadius: 24),
  ];
}