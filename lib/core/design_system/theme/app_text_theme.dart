import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';

/// Maps the ten Figma styles onto Material's [TextTheme] slots,
/// so Material widgets use Readex Pro and our sizes.
///
/// | Material slot   | Figma style |
/// |-----------------|-------------|
/// | displayLarge    | Number 40   |
/// | displayMedium   | Display 32  |
/// | headlineSmall   | Title 24    |
/// | titleLarge      | Title 20    |
/// | titleMedium     | Title 17    |
/// | bodyLarge       | Body 16     |
/// | bodyMedium      | Body 14     |
/// | labelLarge      | Label 15    |
/// | labelMedium     | Label 13    |
/// | bodySmall       | Caption 12  |
/// | labelSmall      | Caption 12  |
///
/// In our own widgets, use [AppTypography] directly: the names match Figma.
abstract final class AppTextTheme {
  static TextTheme from(AppColors c) {
    return TextTheme(
      displayLarge: AppTypography.number40.copyWith(color: c.textPrimary),
      displayMedium: AppTypography.display32.copyWith(color: c.textPrimary),
      displaySmall: AppTypography.display32.copyWith(color: c.textPrimary),
      headlineLarge: AppTypography.title24.copyWith(color: c.textPrimary),
      headlineMedium: AppTypography.title24.copyWith(color: c.textPrimary),
      headlineSmall: AppTypography.title24.copyWith(color: c.textPrimary),
      titleLarge: AppTypography.title20.copyWith(color: c.textPrimary),
      titleMedium: AppTypography.title17.copyWith(color: c.textPrimary),
      titleSmall: AppTypography.label15.copyWith(color: c.textPrimary),
      bodyLarge: AppTypography.body16.copyWith(color: c.textPrimary),
      bodyMedium: AppTypography.body14.copyWith(color: c.textPrimary),
      bodySmall: AppTypography.caption12.copyWith(color: c.textSecondary),
      labelLarge: AppTypography.label15.copyWith(color: c.textPrimary),
      labelMedium: AppTypography.label13.copyWith(color: c.textPrimary),
      labelSmall: AppTypography.caption12.copyWith(color: c.textSecondary),
    );
  }
}
