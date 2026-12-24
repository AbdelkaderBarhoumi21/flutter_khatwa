# 11. Logo

Figma (Brand): *Three steps and a dot: a staircase that also reads as the Arabic letter kha. No background, one flat color.* 16 variants.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/brand/khatwa_logo.dart` | new |
| `assets/brand/khatwa_mark.svg` | exported from Figma (doc 02) |

## Figma spec

| Figma property | Values | Dart |
|---|---|---|
| Language | EN, AR | the `wordmark` text: `context.l10n.appName` ("khatwa" / "خطوة") |
| Tone | Light, Deep | `KhatwaLogoTone.onLight`, `KhatwaLogoTone.onDeep` |
| Layout | Horizontal, Stacked, Mark only | `KhatwaLogoLayout.horizontal`, `.stacked`, `.markOnly` |
| Size | Header, Small, Large | `KhatwaLogoSize.header`, `.small`, `.large` |

| Tone | Mark | Word | Where |
|---|---|---|---|
| `onLight` | `brand/primary` | `text/primary` | White screens |
| `onDeep` | `fixed/white` | `fixed/white` | Green Home header, splash |

| Size | Mark | Word style | Gap | Where |
|---|---|---|---|---|
| `header` | 24 (`r24`) | Title 24 | 8 across | Home app bar |
| `small` | 32 (`r32`) | Title 20 | 8 across | Sign-in, sheets |
| `large` | 88 (`r88`) | Display 32 | 16 down (stacked) | Splash, welcome |

## Why
- **The mark is an SVG, the word is text.** The word follows the language and the font, and screen readers read it.
- **One flat color, applied with `ColorFilter`.** One file serves every tone.
- **Sizes are enum getters.** `AppSizes` values are getters (ScreenUtil), so they cannot be enum constructor arguments. A `switch` in a getter keeps each size in one place.
- **`markOnly`** is for tight spaces (loading, app icon preview). The `wordmark` is still required: it becomes the screen-reader label.

### `lib/core/design_system/widgets/brand/khatwa_logo.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// Where the logo sits. Decides its colors.
enum KhatwaLogoTone {
  /// On white or `bg/page`: green mark, dark text.
  onLight,

  /// On `brand/deep`: white mark and text.
  onDeep,
}

/// Size of the logo. Mark size and text style come from Figma.
enum KhatwaLogoSize {
  /// Home app bar: mark 24, Title 24.
  header,

  /// Sign-in and sheets: mark 32, Title 20.
  small,

  /// Splash and welcome: mark 88, Display 32.
  large;

  /// Scaled with `.r`: the mark stays square.
  double get markSize => switch (this) {
    header => AppSizes.r24,
    small => AppSizes.r32,
    large => AppSizes.r88,
  };

  TextStyle get textStyle => switch (this) {
    header => AppTypography.title24,
    small => AppTypography.title20,
    large => AppTypography.display32,
  };
}

/// Figma `Logo` layout property.
enum KhatwaLogoLayout {
  /// Mark beside the word: app bars, sign-in.
  horizontal,

  /// Mark above the word: splash, welcome.
  stacked,

  /// The mark alone: app icon, loading, tight spaces.
  markOnly,
}

/// Figma `Logo`: three steps and a dot, a staircase that also reads as
/// the Arabic letter kha. No background, one flat color.
///
/// Export the mark from Figma as SVG to `assets/brand/khatwa_mark.svg`.
/// The word is text, so it follows the language: pass the localized
/// app name as [wordmark]. It is also the screen-reader label.
class KhatwaLogo extends StatelessWidget {
  const KhatwaLogo({
    required this.wordmark,
    super.key,
    this.tone = KhatwaLogoTone.onLight,
    this.size = KhatwaLogoSize.small,
    this.layout = KhatwaLogoLayout.horizontal,
  });

  static const String markAsset = 'assets/brand/khatwa_mark.svg';

  final String wordmark;
  final KhatwaLogoTone tone;
  final KhatwaLogoSize size;
  final KhatwaLogoLayout layout;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (markColor, textColor) = switch (tone) {
      KhatwaLogoTone.onLight => (c.brandPrimary, c.textPrimary),
      KhatwaLogoTone.onDeep => (c.fixedWhite, c.fixedWhite),
    };

    final mark = SvgPicture.asset(
      markAsset,
      width: size.markSize,
      height: size.markSize,
      colorFilter: ColorFilter.mode(markColor, BlendMode.srcIn),
      excludeFromSemantics: true,
    );

    final Widget child = switch (layout) {
      KhatwaLogoLayout.markOnly => mark,
      KhatwaLogoLayout.horizontal => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.w8,
        children: [mark, _word(textColor)],
      ),
      KhatwaLogoLayout.stacked => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.h16,
        children: [mark, _word(textColor)],
      ),
    };

    return Semantics(label: wordmark, excludeSemantics: true, child: child);
  }

  Widget _word(Color color) =>
      Text(wordmark, style: size.textStyle.copyWith(color: color));
}
```

## Usage

```dart
// Home header
KhatwaLogo(
  wordmark: context.l10n.appName,
  tone: KhatwaLogoTone.onDeep,
  size: KhatwaLogoSize.header,
)

// Splash
KhatwaLogo(
  wordmark: context.l10n.appName,
  tone: KhatwaLogoTone.onDeep,
  size: KhatwaLogoSize.large,
  layout: KhatwaLogoLayout.stacked,
)

// Mark only
KhatwaLogo(
  wordmark: context.l10n.appName,
  layout: KhatwaLogoLayout.markOnly,
)
```
