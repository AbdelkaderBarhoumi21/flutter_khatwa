import 'package:flutter/material.dart';
import 'package:khatwa/core/design_system/assets/app_assets.dart';
import 'package:khatwa/core/design_system/theme/theme_context.dart';
import 'package:khatwa/core/design_system/tokens/app_sizes.dart';
import 'package:khatwa/core/design_system/tokens/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
    this.tone = AppLogoTone.brand,
    this.layout = AppLogoLayout.row,
    super.key,
  });

  final AppLogoTone tone;
  final AppLogoLayout layout;
  final String wordmark;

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
        children: [mark, _logoText(textColor)],
      ),
      AppLogoLayout.stacked => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: layout.gap,
        children: [mark, _logoText(textColor)],
      ),
    };
    return Semantics(label: wordmark, child: child);
  }

  Widget _logoText(Color color) =>
      Text(wordmark, style: layout.textStyle.copyWith(color: color));
}
