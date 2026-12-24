# 03. Typography

## The ten text styles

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

## Three details that make Flutter match Figma

1. **Line height.** Figma gives pixels (`32/44`). Flutter's `height` is a multiple of the font size: `height: 44 / 32`.
2. **Text centered in its line.** Figma puts the extra line space half above, half below. Flutter does that with `leadingDistribution: TextLeadingDistribution.even`. Without it, text sits a little low in buttons and chips.
3. **No letter spacing.** Spacing breaks joined Arabic letters.

For timers and prices, `number40` and `caption12Tabular` use `FontFeature.tabularFigures()`, so digits keep the same width and do not jump while they change.

## `AppTypography`

The styles have **no color**. A `Text` takes its color from the theme (`text/primary`), or you give one with `copyWith`.

`lib/core/design_system/tokens/app_typography.dart`

```dart
import 'package:flutter/painting.dart';

/// The ten text styles of the Figma file, with the same names.
///
/// One family for English and Arabic: Readex Pro, bundled in the app.
/// Styles have no color on purpose: a [Text] takes its color from the
/// theme (`text/primary`). Give another color with `copyWith(color: ...)`.
///
/// Rules from the design:
/// * `height` is line height divided by font size (Figma 32/44 is 44 / 32).
/// * `letterSpacing` stays 0, because spacing breaks joined Arabic letters.
/// * [TextLeadingDistribution.even] centers the text in its line,
///   the way Figma does.
abstract final class AppTypography {
  /// The family name declared in `pubspec.yaml`.
  static const String fontFamily = 'ReadexPro';

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;

  /// Number 40: distance, timer. Digits keep the same width.
  static const TextStyle number40 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    height: 48 / 40,
    fontWeight: semiBold,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Display 32: logo, big counts.
  static const TextStyle display32 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 44 / 32,
    fontWeight: semiBold,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Title 24: screen heading.
  static const TextStyle title24 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 34 / 24,
    fontWeight: semiBold,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Title 20: card heading.
  static const TextStyle title20 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: semiBold,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Title 17: app bar, section header.
  static const TextStyle title17 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 26 / 17,
    fontWeight: semiBold,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Body 16: text fields.
  static const TextStyle body16 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 26 / 16,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Body 14: normal text.
  static const TextStyle body14 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 22 / 14,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Label 15: buttons, list titles.
  static const TextStyle label15 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: medium,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Label 13: chips, tabs, small actions.
  static const TextStyle label13 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 20 / 13,
    fontWeight: medium,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Caption 12: subtitles, helper text.
  static const TextStyle caption12 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 18 / 12,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Same as [caption12] with digits of equal width, for prices and times.
  static const TextStyle caption12Tabular = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 18 / 12,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
```

## Using text styles

```dart
Text(title, style: AppTypography.title24);    // color from the theme

Text(
  subtitle,
  style: AppTypography.caption12.copyWith(color: context.colors.textSecondary),
);
```

The ten styles are also mapped into Material's `TextTheme` in [06-theme-data.md](06-theme-data.md), so Material widgets (dialogs, date picker, snack bars) use Readex Pro and the same sizes.

## Large text

Users can make text bigger in the phone settings. The app lets it grow to 150% (`AppLayout.maxTextScale`, applied in `KhatwaApp`). Rows, cards and buttons use **minimum** heights, so they grow with the text instead of cutting it. Test every screen at 130%.
