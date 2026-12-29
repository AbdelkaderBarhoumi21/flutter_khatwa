import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_sizes.dart';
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
      toolbarHeight: AppSizes.appBarHeight,
      titleTextStyle: AppTypography.title17.copyWith(color: c.textPrimary),
      iconTheme: IconThemeData(color: c.textPrimary, size: AppSizes.icon20),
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
        minimumSize: Size(AppSizes.buttonHeight, AppSizes.buttonHeight),
        padding: EdgeInsets.symmetric(horizontal: AppSizes.w20),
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
        minimumSize: Size(AppSizes.buttonHeight, AppSizes.buttonHeight),
        padding: EdgeInsets.symmetric(horizontal: AppSizes.w20),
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
        minimumSize: Size(AppSizes.buttonHeight, AppSizes.buttonHeight),
        padding: EdgeInsets.symmetric(horizontal: AppSizes.w20),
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
        minimumSize: Size(AppSizes.iconButton, AppSizes.iconButton),
        padding: EdgeInsets.symmetric(horizontal: AppSizes.w12),
        shape: const StadiumBorder(),
        textStyle: AppTypography.label13,
      ),
    );
  }

  static IconButtonThemeData iconButton(AppColors c) {
    return IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: c.textPrimary,
        minimumSize: Size.square(AppSizes.iconButton),
        iconSize: AppSizes.icon20,
        shape: RoundedRectangleBorder(borderRadius: AppSizes.borderRadiusSm),
      ),
    );
  }

  /// Text fields: pill shape, `bg/field`, outline only on focus and error.
  static InputDecorationTheme inputDecoration(AppColors c) {
    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: AppSizes.borderRadiusFull,
        borderSide: width == 0
            ? BorderSide.none
            : BorderSide(color: color, width: width),
      );
    }

    return InputDecorationTheme(
      filled: true,
      fillColor: c.bgField,
      isDense: true,
      constraints: BoxConstraints(minHeight: AppSizes.fieldHeight),
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppSizes.w20,
        vertical: (AppSizes.fieldHeight - 26) / 2,
      ),
      hintStyle: AppTypography.body16.copyWith(color: c.textMuted),
      helperStyle: AppTypography.caption12.copyWith(color: c.textMuted),
      errorStyle: AppTypography.caption12.copyWith(color: c.statusError),
      prefixIconColor: c.textMuted,
      suffixIconColor: c.textMuted,
      prefixIconConstraints: BoxConstraints(
        minWidth: AppSizes.w20 + AppSizes.icon20 + AppSizes.w8,
        minHeight: AppSizes.icon20,
      ),
      border: border(c.borderStrong, 0),
      enabledBorder: border(c.borderStrong, 0),
      disabledBorder: border(c.borderStrong, 0),
      focusedBorder: border(c.brandPrimary, AppSizes.stroke2),
      errorBorder: border(c.statusError, AppSizes.stroke2),
      focusedErrorBorder: border(c.statusError, AppSizes.stroke2),
    );
  }

  static CardThemeData card(AppColors c) {
    return CardThemeData(
      color: c.bgRaised,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppSizes.borderRadiusLg,
        side: BorderSide(color: c.borderHairline),
      ),
    );
  }

  static DividerThemeData divider(AppColors c) {
    return DividerThemeData(
      color: c.borderHairline,
      thickness: AppSizes.stroke1,
      space: AppSizes.stroke1,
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
      shape: RoundedRectangleBorder(borderRadius: AppSizes.sheetTop),
    );
  }

  static DialogThemeData dialog(AppColors c) {
    return DialogThemeData(
      backgroundColor: c.bgRaised,
      barrierColor: c.fixedScrim,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppSizes.borderRadiusLg),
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
      shape: RoundedRectangleBorder(borderRadius: AppSizes.borderRadiusMd),
    );
  }

  static ProgressIndicatorThemeData progressIndicator(AppColors c) {
    return ProgressIndicatorThemeData(
      color: c.brandPrimary,
      linearTrackColor: c.borderHairline,
      circularTrackColor: Colors.transparent,
      linearMinHeight: AppSizes.h8,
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
      side: BorderSide(color: c.borderStrong, width: AppSizes.stroke2),
      shape: RoundedRectangleBorder(borderRadius: AppSizes.borderRadiusXs),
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
      minVerticalPadding: AppSizes.h12,
      horizontalTitleGap: AppSizes.w12,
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
        borderRadius: AppSizes.borderRadiusSm,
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
