import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_map_colors.dart';

/// Short ways to read the theme inside `build`.
///
/// ```dart
/// final c = context.colors;
/// Container(color: c.bgSurface);
/// ```
extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);

  /// The Khatwa palette of the current mode (light or dark).
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  /// Map colors of the current mode.
  AppMapColors get mapColors => Theme.of(this).extension<AppMapColors>()!;

  TextTheme get textTheme => Theme.of(this).textTheme;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
