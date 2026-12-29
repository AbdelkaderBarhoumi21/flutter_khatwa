import 'package:flutter/material.dart';
import 'package:khatwa/core/design_system/theme/app_colors.dart';
import 'package:khatwa/core/design_system/tokens/app_colors.dart';
import 'package:khatwa/core/design_system/tokens/app_map_colors.dart';
import 'package:khatwa/core/design_system/tokens/app_sizes.dart';
import 'package:khatwa/core/design_system/tokens/app_typography.dart';

import 'app_component_themes.dart';
import 'app_text_theme.dart';

/// The two [ThemeData] objects of the app.
///
/// Both are built by [_build] from a palette, so a new token is added
/// once and works in light and dark mode (open/closed principle).
abstract final class AppTheme {
  static ThemeData light() => _build(
    colors: AppColors.light,
    mapColors: AppMapColors.light,
    brightness: Brightness.light,
  );

  static ThemeData dark() => _build(
    colors: AppColors.dark,
    mapColors: AppMapColors.dark,
    brightness: Brightness.dark,
  );

  static ThemeData _build({
    required AppColors colors,
    required AppMapColors mapColors,
    required Brightness brightness,
  }) {
    final c = colors;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: AppColorScheme.from(c, brightness),
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTextTheme.from(c),
      scaffoldBackgroundColor: c.bgPage,
      canvasColor: c.bgPage,
      dividerColor: c.borderHairline,
      splashFactory: InkRipple.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      iconTheme: IconThemeData(color: c.textPrimary, size: AppSizes.icon24),
      extensions: <ThemeExtension<dynamic>>[c, mapColors],
      appBarTheme: AppComponentThemes.appBar(c, brightness),
      filledButtonTheme: AppComponentThemes.filledButton(c),
      elevatedButtonTheme: AppComponentThemes.elevatedButton(c),
      outlinedButtonTheme: AppComponentThemes.outlinedButton(c),
      textButtonTheme: AppComponentThemes.textButton(c),
      iconButtonTheme: AppComponentThemes.iconButton(c),
      inputDecorationTheme: AppComponentThemes.inputDecoration(c),
      cardTheme: AppComponentThemes.card(c),
      dividerTheme: AppComponentThemes.divider(c),
      bottomSheetTheme: AppComponentThemes.bottomSheet(c),
      dialogTheme: AppComponentThemes.dialog(c),
      snackBarTheme: AppComponentThemes.snackBar(c),
      progressIndicatorTheme: AppComponentThemes.progressIndicator(c),
      switchTheme: AppComponentThemes.switchTheme(c),
      radioTheme: AppComponentThemes.radio(c),
      checkboxTheme: AppComponentThemes.checkbox(c),
      listTileTheme: AppComponentThemes.listTile(c),
      textSelectionTheme: AppComponentThemes.textSelection(c),
      tooltipTheme: AppComponentThemes.tooltip(c),
      pageTransitionsTheme: AppComponentThemes.pageTransitions,
    );
  }
}
