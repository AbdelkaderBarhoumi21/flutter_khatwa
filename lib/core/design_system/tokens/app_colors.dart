import 'package:flutter/material.dart';

/// Every UI color of Khatwa, one field per Figma variable.
///
/// Figma keeps light and dark as `light/...` and `dark/...` variables
/// (the free plan has one mode). In Flutter they are two objects of this
/// class, registered in [ThemeData.extensions]. Read them with
/// `context.colors` (see `theme_context.dart`).
///
/// Never write a `Color(0x...)` in a widget. Add a token here instead.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bgPage,
    required this.bgSurface,
    required this.bgRaised,
    required this.bgField,
    required this.bgSelected,
    required this.brandPrimary,
    required this.brandOnPrimary,
    required this.brandTint,
    required this.brandOnTint,
    required this.brandDeep,
    required this.brandDeepRaised,
    required this.brandOnDeep,
    required this.brandDeepMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.borderHairline,
    required this.borderStrong,
    required this.statusOk,
    required this.statusOkTint,
    required this.statusWarn,
    required this.statusWarnTint,
    required this.statusError,
    required this.statusErrorTint,
    required this.statusInfo,
    required this.statusInfoTint,
    required this.fixedNight,
    required this.fixedNightRaised,
    required this.fixedWhite,
    required this.fixedPose,
    required this.fixedScrim,
    required this.fixedStar,
    required this.fixedStepEmpty,
    required this.fixedCallEnd,
    required this.walletBg,
    required this.walletOnBg,
  });

  /// `bg/page`: Screen background.
  final Color bgPage;

  /// `bg/surface`: Lists, icon buttons, quiet areas.
  final Color bgSurface;

  /// `bg/raised`: Cards, sheets, bottom bar.
  final Color bgRaised;

  /// `bg/field`: Text fields.
  final Color bgField;

  /// `bg/selected`: Selected segment.
  final Color bgSelected;

  /// `brand/primary`: Main button, selection, progress.
  final Color brandPrimary;

  /// `brand/on-primary`: Text and icons on primary.
  final Color brandOnPrimary;

  /// `brand/tint`: Secondary button, selected tile.
  final Color brandTint;

  /// `brand/on-tint`: Text and icons on tint.
  final Color brandOnTint;

  /// `brand/deep`: Home header, Plus card, pass.
  final Color brandDeep;

  /// `brand/deep-raised`: Bell circle on the header.
  final Color brandDeepRaised;

  /// `brand/on-deep`: Text on deep.
  final Color brandOnDeep;

  /// `brand/deep-muted`: Quiet text on deep.
  final Color brandDeepMuted;

  /// `text/primary`: Titles, body.
  final Color textPrimary;

  /// `text/secondary`: Subtitles, list icons.
  final Color textSecondary;

  /// `text/muted`: Hints, placeholders.
  final Color textMuted;

  /// `border/hairline`: Card outline, divider.
  final Color borderHairline;

  /// `border/strong`: Switch off, input outline.
  final Color borderStrong;

  /// `status/ok`: Done.
  final Color statusOk;

  /// `status/ok-tint`: Done background.
  final Color statusOkTint;

  /// `status/warn`: Attention.
  final Color statusWarn;

  /// `status/warn-tint`: Attention background.
  final Color statusWarnTint;

  /// `status/error`: Error.
  final Color statusError;

  /// `status/error-tint`: Error background.
  final Color statusErrorTint;

  /// `status/info`: Information.
  final Color statusInfo;

  /// `status/info-tint`: Information background.
  final Color statusInfoTint;

  /// `fixed/night`: Camera and call background.
  final Color fixedNight;

  /// `fixed/night-raised`: Buttons on camera and call.
  final Color fixedNightRaised;

  /// `fixed/white`: White in both modes.
  final Color fixedWhite;

  /// `fixed/pose`: Pose lines, steps on deep.
  final Color fixedPose;

  /// `fixed/scrim`: Behind sheets and dialogs.
  final Color fixedScrim;

  /// `fixed/star`: Rating star.
  final Color fixedStar;

  /// `fixed/step-empty`: Empty step on deep.
  final Color fixedStepEmpty;

  /// `fixed/call-end`: End call button.
  final Color fixedCallEnd;

  /// `wallet/bg`: Apple Pay and Google Pay buttons.
  final Color walletBg;

  /// `wallet/on-bg`: Text on wallet buttons.
  final Color walletOnBg;

  /// Values of the `light/*` variables in Figma.
  static const light = AppColors(
    bgPage: Color(0xFFFFFFFF),
    bgSurface: Color(0xFFF4F6F4),
    bgRaised: Color(0xFFFFFFFF),
    bgField: Color(0xFFF4F6F4),
    bgSelected: Color(0xFFFFFFFF),
    brandPrimary: Color(0xFF0B7A43),
    brandOnPrimary: Color(0xFFFFFFFF),
    brandTint: Color(0xFFE3F3E9),
    brandOnTint: Color(0xFF0A5C34),
    brandDeep: Color(0xFF0D3B25),
    brandDeepRaised: Color(0xFF1F5039),
    brandOnDeep: Color(0xFFFFFFFF),
    brandDeepMuted: Color(0xFFA9CDB8),
    textPrimary: Color(0xFF141917),
    textSecondary: Color(0xFF4C5551),
    textMuted: Color(0xFF69736E),
    borderHairline: Color(0xFFE4E8E5),
    borderStrong: Color(0xFFC9D1CC),
    statusOk: Color(0xFF0B7A43),
    statusOkTint: Color(0xFFE3F3E9),
    statusWarn: Color(0xFF8F5200),
    statusWarnTint: Color(0xFFFDF0D9),
    statusError: Color(0xFFBF2A2A),
    statusErrorTint: Color(0xFFFCE9E8),
    statusInfo: Color(0xFF1F5FBF),
    statusInfoTint: Color(0xFFE7EFFC),
    fixedNight: Color(0xFF101513),
    fixedNightRaised: Color(0xFF242B28),
    fixedWhite: Color(0xFFFFFFFF),
    fixedPose: Color(0xFF7CF2B0),
    fixedScrim: Color(0x8C101513),
    fixedStar: Color(0xFFD98A0B),
    fixedStepEmpty: Color(0x33FFFFFF),
    fixedCallEnd: Color(0xFFD93636),
    walletBg: Color(0xFF101513),
    walletOnBg: Color(0xFFFFFFFF),
  );

  /// Values of the `dark/*` variables in Figma.
  static const dark = AppColors(
    bgPage: Color(0xFF0F1211),
    bgSurface: Color(0xFF191D1B),
    bgRaised: Color(0xFF1F2422),
    bgField: Color(0xFF232926),
    bgSelected: Color(0xFF38423D),
    brandPrimary: Color(0xFF4ACB86),
    brandOnPrimary: Color(0xFF06240F),
    brandTint: Color(0xFF17372A),
    brandOnTint: Color(0xFFA6E9C4),
    brandDeep: Color(0xFF143D29),
    brandDeepRaised: Color(0xFF24583E),
    brandOnDeep: Color(0xFFF1F5F2),
    brandDeepMuted: Color(0xFFA9CDB8),
    textPrimary: Color(0xFFF1F5F2),
    textSecondary: Color(0xFFB7C0BB),
    textMuted: Color(0xFF8E9993),
    borderHairline: Color(0xFF2C3330),
    borderStrong: Color(0xFF434C47),
    statusOk: Color(0xFF4ACB86),
    statusOkTint: Color(0xFF17372A),
    statusWarn: Color(0xFFF5B95C),
    statusWarnTint: Color(0xFF3A2B12),
    statusError: Color(0xFFFF8E86),
    statusErrorTint: Color(0xFF3E1E1D),
    statusInfo: Color(0xFF8DB8FF),
    statusInfoTint: Color(0xFF1B2B47),
    fixedNight: Color(0xFF101513),
    fixedNightRaised: Color(0xFF242B28),
    fixedWhite: Color(0xFFFFFFFF),
    fixedPose: Color(0xFF7CF2B0),
    fixedScrim: Color(0x8C000000),
    fixedStar: Color(0xFFF0AE3C),
    fixedStepEmpty: Color(0x33FFFFFF),
    fixedCallEnd: Color(0xFFD93636),
    walletBg: Color(0xFFFFFFFF),
    walletOnBg: Color(0xFF101513),
  );

  @override
  AppColors copyWith({
    Color? bgPage,
    Color? bgSurface,
    Color? bgRaised,
    Color? bgField,
    Color? bgSelected,
    Color? brandPrimary,
    Color? brandOnPrimary,
    Color? brandTint,
    Color? brandOnTint,
    Color? brandDeep,
    Color? brandDeepRaised,
    Color? brandOnDeep,
    Color? brandDeepMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? borderHairline,
    Color? borderStrong,
    Color? statusOk,
    Color? statusOkTint,
    Color? statusWarn,
    Color? statusWarnTint,
    Color? statusError,
    Color? statusErrorTint,
    Color? statusInfo,
    Color? statusInfoTint,
    Color? fixedNight,
    Color? fixedNightRaised,
    Color? fixedWhite,
    Color? fixedPose,
    Color? fixedScrim,
    Color? fixedStar,
    Color? fixedStepEmpty,
    Color? fixedCallEnd,
    Color? walletBg,
    Color? walletOnBg,
  }) {
    return AppColors(
      bgPage: bgPage ?? this.bgPage,
      bgSurface: bgSurface ?? this.bgSurface,
      bgRaised: bgRaised ?? this.bgRaised,
      bgField: bgField ?? this.bgField,
      bgSelected: bgSelected ?? this.bgSelected,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandOnPrimary: brandOnPrimary ?? this.brandOnPrimary,
      brandTint: brandTint ?? this.brandTint,
      brandOnTint: brandOnTint ?? this.brandOnTint,
      brandDeep: brandDeep ?? this.brandDeep,
      brandDeepRaised: brandDeepRaised ?? this.brandDeepRaised,
      brandOnDeep: brandOnDeep ?? this.brandOnDeep,
      brandDeepMuted: brandDeepMuted ?? this.brandDeepMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      borderHairline: borderHairline ?? this.borderHairline,
      borderStrong: borderStrong ?? this.borderStrong,
      statusOk: statusOk ?? this.statusOk,
      statusOkTint: statusOkTint ?? this.statusOkTint,
      statusWarn: statusWarn ?? this.statusWarn,
      statusWarnTint: statusWarnTint ?? this.statusWarnTint,
      statusError: statusError ?? this.statusError,
      statusErrorTint: statusErrorTint ?? this.statusErrorTint,
      statusInfo: statusInfo ?? this.statusInfo,
      statusInfoTint: statusInfoTint ?? this.statusInfoTint,
      fixedNight: fixedNight ?? this.fixedNight,
      fixedNightRaised: fixedNightRaised ?? this.fixedNightRaised,
      fixedWhite: fixedWhite ?? this.fixedWhite,
      fixedPose: fixedPose ?? this.fixedPose,
      fixedScrim: fixedScrim ?? this.fixedScrim,
      fixedStar: fixedStar ?? this.fixedStar,
      fixedStepEmpty: fixedStepEmpty ?? this.fixedStepEmpty,
      fixedCallEnd: fixedCallEnd ?? this.fixedCallEnd,
      walletBg: walletBg ?? this.walletBg,
      walletOnBg: walletOnBg ?? this.walletOnBg,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bgPage: Color.lerp(bgPage, other.bgPage, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgRaised: Color.lerp(bgRaised, other.bgRaised, t)!,
      bgField: Color.lerp(bgField, other.bgField, t)!,
      bgSelected: Color.lerp(bgSelected, other.bgSelected, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandOnPrimary: Color.lerp(brandOnPrimary, other.brandOnPrimary, t)!,
      brandTint: Color.lerp(brandTint, other.brandTint, t)!,
      brandOnTint: Color.lerp(brandOnTint, other.brandOnTint, t)!,
      brandDeep: Color.lerp(brandDeep, other.brandDeep, t)!,
      brandDeepRaised: Color.lerp(brandDeepRaised, other.brandDeepRaised, t)!,
      brandOnDeep: Color.lerp(brandOnDeep, other.brandOnDeep, t)!,
      brandDeepMuted: Color.lerp(brandDeepMuted, other.brandDeepMuted, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      statusOk: Color.lerp(statusOk, other.statusOk, t)!,
      statusOkTint: Color.lerp(statusOkTint, other.statusOkTint, t)!,
      statusWarn: Color.lerp(statusWarn, other.statusWarn, t)!,
      statusWarnTint: Color.lerp(statusWarnTint, other.statusWarnTint, t)!,
      statusError: Color.lerp(statusError, other.statusError, t)!,
      statusErrorTint: Color.lerp(statusErrorTint, other.statusErrorTint, t)!,
      statusInfo: Color.lerp(statusInfo, other.statusInfo, t)!,
      statusInfoTint: Color.lerp(statusInfoTint, other.statusInfoTint, t)!,
      fixedNight: Color.lerp(fixedNight, other.fixedNight, t)!,
      fixedNightRaised: Color.lerp(
        fixedNightRaised,
        other.fixedNightRaised,
        t,
      )!,
      fixedWhite: Color.lerp(fixedWhite, other.fixedWhite, t)!,
      fixedPose: Color.lerp(fixedPose, other.fixedPose, t)!,
      fixedScrim: Color.lerp(fixedScrim, other.fixedScrim, t)!,
      fixedStar: Color.lerp(fixedStar, other.fixedStar, t)!,
      fixedStepEmpty: Color.lerp(fixedStepEmpty, other.fixedStepEmpty, t)!,
      fixedCallEnd: Color.lerp(fixedCallEnd, other.fixedCallEnd, t)!,
      walletBg: Color.lerp(walletBg, other.walletBg, t)!,
      walletOnBg: Color.lerp(walletOnBg, other.walletOnBg, t)!,
    );
  }
}
