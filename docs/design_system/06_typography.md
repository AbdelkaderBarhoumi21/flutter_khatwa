# 06. Typography

## Files
| File | Status |
|---|---|
| `lib/core/design_system/tokens/app_typography.dart` | new |

## Figma spec: the ten text styles

One family for English and Arabic: **Readex Pro**. Letter spacing is 0 in every style.

| Figma style | Dart | Size / line | Weight | Use |
|---|---|---|---|---|
| Number 40 | `AppTypography.number40` | 40 / 48 | SemiBold 600 | Distance, timer |
| Display 32 | `AppTypography.display32` | 32 / 44 | SemiBold 600 | Logo on splash, big counts |
| Title 24 | `AppTypography.title24` | 24 / 34 | SemiBold 600 | Screen heading |
| Title 20 | `AppTypography.title20` | 20 / 28 | SemiBold 600 | Card heading |
| Title 17 | `AppTypography.title17` | 17 / 26 | SemiBold 600 | App bar, section |
| Body 16 | `AppTypography.body16` | 16 / 26 | Regular 400 | Text fields |
| Body 14 | `AppTypography.body14` | 14 / 22 | Regular 400 | Normal text |
| Label 15 | `AppTypography.label15` | 15 / 22 | Medium 500 | Buttons, list titles |
| Label 13 | `AppTypography.label13` | 13 / 20 | Medium 500 | Chips, tabs |
| Caption 12 | `AppTypography.caption12` | 12 / 18 | Regular 400 | Subtitles, helper text |

## Why
1. **Font size in `.sp`.** Text follows the screen size like every other value (`AppSizes.sp14` is `14.sp`).
2. **Line height as a ratio.** Figma gives pixels (`32/44`). Flutter's `height` is a multiple of the font size: `44 / 32`. A ratio stays right after scaling.
3. **Text centered in its line.** Figma puts the extra line space half above, half below. Flutter does that with `leadingDistribution: TextLeadingDistribution.even`. Without it, text sits low in buttons and chips.
4. **No letter spacing.** Spacing breaks joined Arabic letters.
5. **No color.** A `Text` takes its color from the theme (`text/primary`), or you give one with `copyWith`.
6. **Getters.** `.sp` needs ScreenUtil, so the styles are getters, not `const`.

For timers and prices, `number40` and `caption12Tabular` use `FontFeature.tabularFigures()`: digits keep one width and do not jump while they change.

### `lib/core/design_system/tokens/app_typography.dart`

```dart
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
```

## Usage

```dart
Text(title, style: AppTypography.title24);    // color from the theme

Text(
  subtitle,
  style: AppTypography.caption12.copyWith(color: context.colors.textSecondary),
);
```

The ten styles are also mapped into Material's `TextTheme` (doc 09), so dialogs, date pickers and snack bars use Readex Pro and the same sizes.

## Large text

The app lets text grow to 150% (`AppLayout.maxTextScale`, doc 03). Rows, cards and buttons use **minimum** heights, so they grow with the text instead of cutting it. Test every screen at 130%.
