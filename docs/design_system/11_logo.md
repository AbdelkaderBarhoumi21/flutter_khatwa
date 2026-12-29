# 11. Logo

Figma (Brand): *Three steps and a dot: a staircase that also reads as the Arabic letter kha. No background, one flat color.* 16 variants.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/brand/app_logo.dart` | new |
| `assets/brand/khatwa_mark.svg` | exported from Figma (doc 02) |
| `lib/core/design_system/assets/app_assets.dart` | from doc 02: the path is `AppAssets.brandMark` |

## Figma spec

| Figma property | Values | Dart |
|---|---|---|
| Dir | LTR, RTL | not a parameter: the `Row` follows `Directionality`; the word is `context.l10n.appName` ("khatwa" / "خطوة") |
| Tone | Brand, Inverse | `AppLogoTone.brand`, `AppLogoTone.inverse` |
| Layout | Row, Row large, Stacked, Mark | `AppLogoLayout.row`, `.rowLarge`, `.stacked`, `.mark` |

| Tone | Mark | Word | Where |
|---|---|---|---|
| `brand` | `brand/primary` | `text/primary` | White screens |
| `inverse` | `fixed/white` | `fixed/white` | Green Home header, splash |

| Layout | Mark | Word style | Gap | Frame | Where |
|---|---|---|---|---|---|
| `row` | 32 (`r32`) | Title 20 | 8 across | height 32 | Sign-in, sheets |
| `rowLarge` | 40 (`r40`) | Title 24 | 12 across | 137 × 40 | Home app bar |
| `stacked` | 88 (`r88`) | Display 32 | 16 down | 114 × 148 | Splash, welcome |
| `mark` | 64 (`r64`) | none | none | 64 × 64 | Loading, app icon preview |

## Why
- **The mark is an SVG, the word is text.** The word follows the language and the font, and screen readers read it.
- **One flat color, applied with `ColorFilter`.** One file serves every tone.
- **Layout carries the size.** Figma ties each mark size to one layout, so there is one enum, not a size enum plus a layout enum that could be mixed wrongly.
- **Sizes are enum getters.** `AppSizes` values are getters (ScreenUtil), so they cannot be enum constructor arguments. A `switch` in a getter keeps each size in one place.
- **`mark`** is for tight spaces. The `wordmark` is still required: it becomes the screen-reader label.

### `lib/core/design_system/widgets/brand/app_logo.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../assets/app_assets.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// Figma `Logo` Tone property. Decides the colors.
enum AppLogoTone {
  /// Brand: green mark, dark text. On white or `bg/page`.
  brand,

  /// Inverse: white mark and text. On `brand/deep`.
  inverse,
}

/// Figma `Logo` Layout property. Each layout has one size in Figma.
enum AppLogoLayout {
  /// Row: mark 32 beside the word in Title 20, gap 8. Sign-in, sheets.
  row,

  /// Row large: mark 40 beside the word in Title 24, gap 12. Home app bar.
  rowLarge,

  /// Stacked: mark 88 above the word in Display 32, gap 16. Splash.
  stacked,

  /// Mark: the mark alone, 64. Loading, app icon preview.
  mark;

  /// Scaled with `.r`: the mark stays square.
  double get markSize => switch (this) {
    row => AppSizes.r32,
    rowLarge => AppSizes.r40,
    stacked => AppSizes.r88,
    mark => AppSizes.r64,
  };

  TextStyle get textStyle => switch (this) {
    row => AppTypography.title20,
    rowLarge => AppTypography.title24,
    stacked => AppTypography.display32,
    mark => AppTypography.title20, // not shown
  };

  /// Gap between the mark and the word.
  double get gap => switch (this) {
    row => AppSizes.w8,
    rowLarge => AppSizes.w12,
    stacked => AppSizes.h16,
    mark => 0,
  };
}

/// Figma `Logo`: three steps and a dot, a staircase that also reads as
/// the Arabic letter kha. No background, one flat color.
///
/// Export the mark from Figma as SVG to `assets/brand/khatwa_mark.svg`.
/// The word is text, so it follows the language: pass the localized
/// app name as [wordmark]. It is also the screen-reader label.
class AppLogo extends StatelessWidget {
  const AppLogo({
    required this.wordmark,
    super.key,
    this.tone = AppLogoTone.brand,
    this.layout = AppLogoLayout.row,
  });

  final String wordmark;
  final AppLogoTone tone;
  final AppLogoLayout layout;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (markColor, textColor) = switch (tone) {
      AppLogoTone.brand => (c.brandPrimary, c.textPrimary),
      AppLogoTone.inverse => (c.fixedWhite, c.fixedWhite),
    };

    final mark = SvgPicture.asset(
      AppAssets.brandMark,
      width: layout.markSize,
      height: layout.markSize,
      colorFilter: ColorFilter.mode(markColor, BlendMode.srcIn),
      excludeFromSemantics: true,
    );

    final Widget child = switch (layout) {
      AppLogoLayout.mark => mark,
      AppLogoLayout.row || AppLogoLayout.rowLarge => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: layout.gap,
        children: [mark, _word(textColor)],
      ),
      AppLogoLayout.stacked => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: layout.gap,
        children: [mark, _word(textColor)],
      ),
    };

    return Semantics(label: wordmark, excludeSemantics: true, child: child);
  }

  Widget _word(Color color) =>
      Text(wordmark, style: layout.textStyle.copyWith(color: color));
}
```

## Usage

```dart
// Home header
AppLogo(
  wordmark: context.l10n.appName,
  tone: AppLogoTone.inverse,
  layout: AppLogoLayout.rowLarge,
)

// Sign-in
AppLogo(wordmark: context.l10n.appName)

// Splash
AppLogo(
  wordmark: context.l10n.appName,
  tone: AppLogoTone.inverse,
  layout: AppLogoLayout.stacked,
)

// Mark only
AppLogo(
  wordmark: context.l10n.appName,
  layout: AppLogoLayout.mark,
)
```
