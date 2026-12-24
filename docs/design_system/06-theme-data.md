# 06. ThemeData: light and dark

All tokens meet here. `AppTheme` builds two `ThemeData` objects from the palettes, and `KhatwaApp` gives them to `MaterialApp`:

```dart
MaterialApp.router(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: themeMode,   // from ThemeModeController
)
```

```mermaid
flowchart TD
  AC[AppColors.light / dark] --> B[AppTheme._build]
  MC[AppMapColors.light / dark] --> B
  B --> CS[AppColorScheme.from]
  B --> TT[AppTextTheme.from]
  B --> CT[AppComponentThemes.*]
  B --> EX[extensions: AppColors, AppMapColors]
  B --> TD[ThemeData]
```

One `_build` method makes both themes. A new token or component theme is written once and works in both modes.

## Reading the theme: `context.colors`

`lib/core/design_system/theme/theme_context.dart`

```dart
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
```

## `ColorScheme` for Material widgets

Our widgets read `AppColors`. Material widgets we do not rebuild (date picker, dialogs, text selection handles, scroll effects) read `ColorScheme`. This maps one to the other.

`surfaceTint` is transparent: Material 3 normally tints raised surfaces green, and the design does not.

`lib/core/design_system/theme/app_color_scheme.dart`

```dart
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
```

## `TextTheme` for Material widgets

`lib/core/design_system/theme/app_text_theme.dart`

```dart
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
```

## Component themes

Each Material widget we still use gets a theme built from the palette. The status bar style is here too: Figma's *Status bar* and *Home indicator* components are drawn by the phone, so we only choose dark or light system icons.

`lib/core/design_system/theme/app_component_themes.dart`

```dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_sizes.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Themes for the Material widgets that Khatwa still uses directly.
///
/// Each method builds one theme from the palette, so the light and dark
/// themes are made by the same code (no copy and paste between modes).
abstract final class AppComponentThemes {
  static AppBarTheme appBar(AppColors c, Brightness brightness) {
    return AppBarTheme(
      backgroundColor: c.bgPage,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      toolbarHeight: AppHeight.appBar,
      titleTextStyle: AppTypography.title17.copyWith(color: c.textPrimary),
      iconTheme: IconThemeData(color: c.textPrimary, size: AppIconSize.s20),
      systemOverlayStyle: systemOverlay(brightness),
    );
  }

  /// Dark status bar icons on light screens, light icons on dark screens.
  static SystemUiOverlayStyle systemOverlay(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );
  }

  static FilledButtonThemeData filledButton(AppColors c) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.brandPrimary,
        foregroundColor: c.brandOnPrimary,
        disabledBackgroundColor: c.bgSurface,
        disabledForegroundColor: c.textMuted,
        minimumSize: const Size(AppHeight.button, AppHeight.button),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s20),
        shape: const StadiumBorder(),
        textStyle: AppTypography.label15,
        elevation: 0,
      ),
    );
  }

  static ElevatedButtonThemeData elevatedButton(AppColors c) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.brandPrimary,
        foregroundColor: c.brandOnPrimary,
        disabledBackgroundColor: c.bgSurface,
        disabledForegroundColor: c.textMuted,
        minimumSize: const Size(AppHeight.button, AppHeight.button),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s20),
        shape: const StadiumBorder(),
        textStyle: AppTypography.label15,
        elevation: 0,
      ),
    );
  }

  static OutlinedButtonThemeData outlinedButton(AppColors c) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.textPrimary,
        disabledForegroundColor: c.textMuted,
        side: BorderSide(color: c.borderStrong),
        minimumSize: const Size(AppHeight.button, AppHeight.button),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s20),
        shape: const StadiumBorder(),
        textStyle: AppTypography.label15,
      ),
    );
  }

  static TextButtonThemeData textButton(AppColors c) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.brandPrimary,
        disabledForegroundColor: c.textMuted,
        minimumSize: const Size(AppHeight.iconButton, AppHeight.iconButton),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s12),
        shape: const StadiumBorder(),
        textStyle: AppTypography.label13,
      ),
    );
  }

  static IconButtonThemeData iconButton(AppColors c) {
    return IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: c.textPrimary,
        minimumSize: const Size.square(AppHeight.iconButton),
        iconSize: AppIconSize.s20,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
      ),
    );
  }

  /// Text fields: pill shape, `bg/field`, outline only on focus and error.
  static InputDecorationTheme inputDecoration(AppColors c) {
    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: AppRadius.fullAll,
        borderSide: width == 0
            ? BorderSide.none
            : BorderSide(color: color, width: width),
      );
    }

    return InputDecorationTheme(
      filled: true,
      fillColor: c.bgField,
      isDense: true,
      constraints: const BoxConstraints(minHeight: AppHeight.field),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s20,
        vertical: (AppHeight.field - 26) / 2,
      ),
      hintStyle: AppTypography.body16.copyWith(color: c.textMuted),
      helperStyle: AppTypography.caption12.copyWith(color: c.textMuted),
      errorStyle: AppTypography.caption12.copyWith(color: c.statusError),
      prefixIconColor: c.textMuted,
      suffixIconColor: c.textMuted,
      prefixIconConstraints: const BoxConstraints(
        minWidth: AppSpace.s20 + AppIconSize.s20 + AppSpace.s8,
        minHeight: AppIconSize.s20,
      ),
      border: border(c.borderStrong, 0),
      enabledBorder: border(c.borderStrong, 0),
      disabledBorder: border(c.borderStrong, 0),
      focusedBorder: border(c.brandPrimary, AppStroke.s2),
      errorBorder: border(c.statusError, AppStroke.s2),
      focusedErrorBorder: border(c.statusError, AppStroke.s2),
    );
  }

  static CardThemeData card(AppColors c) {
    return CardThemeData(
      color: c.bgRaised,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: c.borderHairline),
      ),
    );
  }

  static DividerThemeData divider(AppColors c) {
    return DividerThemeData(
      color: c.borderHairline,
      thickness: AppStroke.s1,
      space: AppStroke.s1,
    );
  }

  static BottomSheetThemeData bottomSheet(AppColors c) {
    return BottomSheetThemeData(
      backgroundColor: c.bgRaised,
      modalBackgroundColor: c.bgRaised,
      modalBarrierColor: c.fixedScrim,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: c.borderStrong,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
    );
  }

  static DialogThemeData dialog(AppColors c) {
    return DialogThemeData(
      backgroundColor: c.bgRaised,
      barrierColor: c.fixedScrim,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      titleTextStyle: AppTypography.title20.copyWith(color: c.textPrimary),
      contentTextStyle: AppTypography.body14.copyWith(color: c.textSecondary),
    );
  }

  static SnackBarThemeData snackBar(AppColors c) {
    return SnackBarThemeData(
      backgroundColor: c.textPrimary,
      contentTextStyle: AppTypography.body14.copyWith(color: c.bgPage),
      actionTextColor: c.brandTint,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
    );
  }

  static ProgressIndicatorThemeData progressIndicator(AppColors c) {
    return ProgressIndicatorThemeData(
      color: c.brandPrimary,
      linearTrackColor: c.borderHairline,
      circularTrackColor: Colors.transparent,
      linearMinHeight: AppSize.s8,
    );
  }

  static SwitchThemeData switchTheme(AppColors c) {
    return SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(c.fixedWhite),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.brandPrimary
            : c.borderStrong,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }

  static RadioThemeData radio(AppColors c) {
    return RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.brandPrimary
            : c.borderStrong,
      ),
    );
  }

  static CheckboxThemeData checkbox(AppColors c) {
    return CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.brandPrimary
            : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(c.brandOnPrimary),
      side: BorderSide(color: c.borderStrong, width: AppStroke.s2),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.xsAll),
    );
  }

  static ListTileThemeData listTile(AppColors c) {
    return ListTileThemeData(
      iconColor: c.textSecondary,
      textColor: c.textPrimary,
      titleTextStyle: AppTypography.label15.copyWith(color: c.textPrimary),
      subtitleTextStyle: AppTypography.caption12.copyWith(
        color: c.textSecondary,
      ),
      contentPadding: EdgeInsets.zero,
      minVerticalPadding: AppSpace.s12,
      horizontalTitleGap: AppSpace.s12,
    );
  }

  static TextSelectionThemeData textSelection(AppColors c) {
    return TextSelectionThemeData(
      cursorColor: c.brandPrimary,
      selectionColor: c.brandTint,
      selectionHandleColor: c.brandPrimary,
    );
  }

  static TooltipThemeData tooltip(AppColors c) {
    return TooltipThemeData(
      decoration: BoxDecoration(
        color: c.textPrimary,
        borderRadius: AppRadius.smAll,
      ),
      textStyle: AppTypography.caption12.copyWith(color: c.bgPage),
    );
  }

  /// Native-feeling page transitions on each platform.
  static const PageTransitionsTheme pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    },
  );
}
```

## `AppTheme`

`lib/core/design_system/theme/app_theme.dart`

```dart
import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_map_colors.dart';
import '../tokens/app_sizes.dart';
import '../tokens/app_typography.dart';
import 'app_color_scheme.dart';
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
      iconTheme: IconThemeData(color: c.textPrimary, size: AppIconSize.s24),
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
```

## Status bar on special screens

The theme sets dark icons on light screens and light icons on dark screens. A screen with a different top (the green Home header, the camera) sets its own:

```dart
AnnotatedRegion<SystemUiOverlayStyle>(
  value: AppComponentThemes.systemOverlay(Brightness.dark),  // white icons
  child: Scaffold(...),
)
```
