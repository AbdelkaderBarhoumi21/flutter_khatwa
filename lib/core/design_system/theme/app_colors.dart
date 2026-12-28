import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// Builds Material's [ColorScheme] from the Khatwa palette.
///
/// Our own widgets read [AppColors]. This scheme exists so Material
/// widgets we do not rebuild (date picker, dialogs, text selection,
/// scroll glow) use the same colors.
abstract final class AppColorScheme {
  static ColorScheme from(AppColors c, Brightness brightness) {
    return ColorScheme(
      brightness: brightness,
      primary: c.brandPrimary,
      onPrimary: c.brandOnPrimary,
      primaryContainer: c.brandTint,
      onPrimaryContainer: c.brandOnTint,
      secondary: c.brandDeep,
      onSecondary: c.brandOnDeep,
      secondaryContainer: c.brandDeepRaised,
      onSecondaryContainer: c.brandOnDeep,
      tertiary: c.statusInfo,
      onTertiary: c.bgPage,
      tertiaryContainer: c.statusInfoTint,
      onTertiaryContainer: c.statusInfo,
      error: c.statusError,
      onError: c.bgPage,
      errorContainer: c.statusErrorTint,
      onErrorContainer: c.statusError,
      surface: c.bgPage,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.bgPage,
      surfaceContainerLow: c.bgSurface,
      surfaceContainer: c.bgSurface,
      surfaceContainerHigh: c.bgRaised,
      surfaceContainerHighest: c.bgField,
      outline: c.borderStrong,
      outlineVariant: c.borderHairline,
      shadow: const Color(0xFF0D1712),
      scrim: c.fixedScrim,
      inverseSurface: c.textPrimary,
      onInverseSurface: c.bgPage,
      inversePrimary: c.brandTint,
      // Material 3 tints raised surfaces with primary. The design does not.
      surfaceTint: Colors.transparent,
    );
  }
}
