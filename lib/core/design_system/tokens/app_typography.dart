import 'package:flutter/painting.dart';

import 'app_sizes.dart';

/// The ten text styles of the Figma file, with the same names.
///
/// One family for English and Arabic: Readex Pro, bundled in the app.
/// Font sizes use `.sp` (ScreenUtil), so text follows the screen size
/// like every other value.
///
/// Styles have no color on purpose: a [Text] takes its color from the
/// theme (`text/primary`). Give another color with `copyWith(color: ...)`.
///
/// Rules from the design:
/// * `height` is line height divided by font size (Figma 32/44 is 44 / 32).
///   It is a ratio, so it stays right after scaling.
/// * `letterSpacing` stays 0, because spacing breaks joined Arabic letters.
/// * [TextLeadingDistribution.even] centers the text in its line,
///   the way Figma does.
///
/// Getters, not constants: `.sp` needs ScreenUtil to be ready.
abstract final class AppTypography {
  /// The family name declared in `pubspec.yaml`.
  static const String fontFamily = 'ReadexPro';

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;

  /// Builds one style. [size] and [line] are the Figma pixel values.
  static TextStyle _style({
    required double fontSize,
    required double size,
    required double line,
    required FontWeight weight,
    List<FontFeature>? features,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      height: line / size,
      fontWeight: weight,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
      fontFeatures: features,
    );
  }

  /// Number 40 (40/48 SemiBold): distance, timer. Digits keep one width.
  static TextStyle get number40 => _style(
    fontSize: AppSizes.sp40,
    size: 40,
    line: 48,
    weight: semiBold,
    features: const [FontFeature.tabularFigures()],
  );

  /// Display 32 (32/44 SemiBold): logo, big counts.
  static TextStyle get display32 =>
      _style(fontSize: AppSizes.sp32, size: 32, line: 44, weight: semiBold);

  /// Title 24 (24/34 SemiBold): screen heading.
  static TextStyle get title24 =>
      _style(fontSize: AppSizes.sp24, size: 24, line: 34, weight: semiBold);

  /// Title 20 (20/28 SemiBold): card heading.
  static TextStyle get title20 =>
      _style(fontSize: AppSizes.sp20, size: 20, line: 28, weight: semiBold);

  /// Title 17 (17/26 SemiBold): app bar, section header.
  static TextStyle get title17 =>
      _style(fontSize: AppSizes.sp17, size: 17, line: 26, weight: semiBold);

  /// Body 16 (16/26 Regular): text fields.
  static TextStyle get body16 =>
      _style(fontSize: AppSizes.sp16, size: 16, line: 26, weight: regular);

  /// Body 14 (14/22 Regular): normal text.
  static TextStyle get body14 =>
      _style(fontSize: AppSizes.sp14, size: 14, line: 22, weight: regular);

  /// Label 15 (15/22 Medium): buttons, list titles.
  static TextStyle get label15 =>
      _style(fontSize: AppSizes.sp15, size: 15, line: 22, weight: medium);

  /// Label 13 (13/20 Medium): chips, tabs, small actions.
  static TextStyle get label13 =>
      _style(fontSize: AppSizes.sp13, size: 13, line: 20, weight: medium);

  /// Caption 12 (12/18 Regular): subtitles, helper text.
  static TextStyle get caption12 =>
      _style(fontSize: AppSizes.sp12, size: 12, line: 18, weight: regular);

  /// Caption 12 with digits of one width, for prices and times.
  static TextStyle get caption12Tabular => _style(
    fontSize: AppSizes.sp12,
    size: 12,
    line: 18,
    weight: regular,
    features: const [FontFeature.tabularFigures()],
  );
}
