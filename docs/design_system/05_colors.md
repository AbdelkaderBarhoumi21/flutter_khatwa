# 05. Colors

## Files
| File | Status |
|---|---|
| `lib/core/design_system/tokens/app_colors.dart` | new |
| `lib/core/design_system/tokens/app_map_colors.dart` | new |
| `lib/core/design_system/tokens/app_illustration_colors.dart` | new |

## Why: how Figma stores colors

The Figma file is on the free plan, which has **one mode** per variable collection. So light and dark are two sets of variables: `light/brand/primary` and `dark/brand/primary`. In Flutter they become **two objects of one class**, `AppColors.light` and `AppColors.dark`, registered in `ThemeData.extensions`.

Why a theme extension and not only `ColorScheme`? Material's `ColorScheme` has about 30 fixed roles. Khatwa has 36 of its own (`brand/deep`, `status/warn-tint`, `wallet/bg`, ...). A theme extension holds them all, switches with the theme, and animates between light and dark (`lerp`). We still fill `ColorScheme` from these colors for Material widgets (doc 09).

## Figma spec: all color tokens

| Figma variable | Dart field | Light | Dark | Use |
|---|---|---|---|---|
| `bg/page` | `bgPage` | `#FFFFFF` | `#0F1211` | Screen background |
| `bg/surface` | `bgSurface` | `#F4F6F4` | `#191D1B` | Lists, icon buttons, quiet areas |
| `bg/raised` | `bgRaised` | `#FFFFFF` | `#1F2422` | Cards, sheets, bottom bar |
| `bg/field` | `bgField` | `#F4F6F4` | `#232926` | Text fields |
| `bg/selected` | `bgSelected` | `#FFFFFF` | `#38423D` | Selected segment |
| `brand/primary` | `brandPrimary` | `#0B7A43` | `#4ACB86` | Main button, selection, progress |
| `brand/on-primary` | `brandOnPrimary` | `#FFFFFF` | `#06240F` | Text and icons on primary |
| `brand/tint` | `brandTint` | `#E3F3E9` | `#17372A` | Secondary button, selected tile |
| `brand/on-tint` | `brandOnTint` | `#0A5C34` | `#A6E9C4` | Text and icons on tint |
| `brand/deep` | `brandDeep` | `#0D3B25` | `#143D29` | Home header, Plus card, pass |
| `brand/deep-raised` | `brandDeepRaised` | `#1F5039` | `#24583E` | Bell circle on the header |
| `brand/on-deep` | `brandOnDeep` | `#FFFFFF` | `#F1F5F2` | Text on deep |
| `brand/deep-muted` | `brandDeepMuted` | `#A9CDB8` | `#A9CDB8` | Quiet text on deep |
| `text/primary` | `textPrimary` | `#141917` | `#F1F5F2` | Titles, body |
| `text/secondary` | `textSecondary` | `#4C5551` | `#B7C0BB` | Subtitles, list icons |
| `text/muted` | `textMuted` | `#69736E` | `#8E9993` | Hints, placeholders |
| `border/hairline` | `borderHairline` | `#E4E8E5` | `#2C3330` | Card outline, divider |
| `border/strong` | `borderStrong` | `#C9D1CC` | `#434C47` | Switch off, input outline |
| `status/ok` | `statusOk` | `#0B7A43` | `#4ACB86` | Done |
| `status/ok-tint` | `statusOkTint` | `#E3F3E9` | `#17372A` | Done background |
| `status/warn` | `statusWarn` | `#8F5200` | `#F5B95C` | Attention |
| `status/warn-tint` | `statusWarnTint` | `#FDF0D9` | `#3A2B12` | Attention background |
| `status/error` | `statusError` | `#BF2A2A` | `#FF8E86` | Error |
| `status/error-tint` | `statusErrorTint` | `#FCE9E8` | `#3E1E1D` | Error background |
| `status/info` | `statusInfo` | `#1F5FBF` | `#8DB8FF` | Information |
| `status/info-tint` | `statusInfoTint` | `#E7EFFC` | `#1B2B47` | Information background |
| `fixed/night` | `fixedNight` | `#101513` | `#101513` | Camera and call background |
| `fixed/night-raised` | `fixedNightRaised` | `#242B28` | `#242B28` | Buttons on camera and call |
| `fixed/white` | `fixedWhite` | `#FFFFFF` | `#FFFFFF` | White in both modes |
| `fixed/pose` | `fixedPose` | `#7CF2B0` | `#7CF2B0` | Pose lines, steps on deep |
| `fixed/scrim` | `fixedScrim` | `#101513` 55% | `#000000` 55% | Behind sheets and dialogs |
| `fixed/star` | `fixedStar` | `#D98A0B` | `#F0AE3C` | Rating star |
| `fixed/step-empty` | `fixedStepEmpty` | `#FFFFFF` 20% | `#FFFFFF` 20% | Empty step on deep |
| `fixed/call-end` | `fixedCallEnd` | `#D93636` | `#D93636` | End call button |
| `wallet/bg` | `walletBg` | `#101513` | `#FFFFFF` | Apple Pay, Google Pay buttons |
| `wallet/on-bg` | `walletOnBg` | `#FFFFFF` | `#101513` | Text on wallet buttons |

### Converting Figma hex to Flutter

Figma writes alpha **last**: `#1015138C` is red `10`, green `15`, blue `13`, alpha `8C`. Flutter's `Color(0xAARRGGBB)` puts alpha **first**. So it becomes `Color(0x8C101513)`. Opaque colors get `FF` in front: `#0B7A43` is `Color(0xFF0B7A43)`.

## `AppColors`

This file is long because a theme extension needs every field four times: the field, `light`, `dark`, `copyWith` and `lerp`. Type it carefully; a missing line in `lerp` makes that color stop changing between light and dark.

### `lib/core/design_system/tokens/app_colors.dart`

```dart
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
```

## `AppMapColors`

| Figma variable | Dart field | Light | Dark |
|---|---|---|---|
| `map/land` | `land` | `#ECEFEA` | `#1B211E` |
| `map/water` | `water` | `#CBDFE9` | `#17272F` |
| `map/park` | `park` | `#D3E7D2` | `#1D3528` |
| `map/building` | `building` | `#E1E6DF` | `#232A27` |
| `map/road` | `road` | `#FFFFFF` | `#2F3834` |
| `map/route` | `route` | `#0B7A43` | `#4ACB86` |
| `map/zone` | `zone` | `#0B7A43` 14% | `#4ACB86` 14% |

### `lib/core/design_system/tokens/app_map_colors.dart`

```dart
import 'package:flutter/material.dart';

/// Colors used only when drawing maps (`map/*` in Figma).
///
/// Kept apart from [AppColors] so map code does not grow the main palette
/// (interface segregation). Read them with `context.mapColors`.
@immutable
class AppMapColors extends ThemeExtension<AppMapColors> {
  const AppMapColors({
    required this.land,
    required this.water,
    required this.park,
    required this.building,
    required this.road,
    required this.route,
    required this.zone,
  });

  /// `map/land`: Land.
  final Color land;

  /// `map/water`: Sea, lakes.
  final Color water;

  /// `map/park`: Parks.
  final Color park;

  /// `map/building`: Buildings.
  final Color building;

  /// `map/road`: Roads.
  final Color road;

  /// `map/route`: Run line, route.
  final Color route;

  /// `map/zone`: Geofence circle.
  final Color zone;

  /// Values of the `light/map/*` variables in Figma.
  static const light = AppMapColors(
    land: Color(0xFFECEFEA),
    water: Color(0xFFCBDFE9),
    park: Color(0xFFD3E7D2),
    building: Color(0xFFE1E6DF),
    road: Color(0xFFFFFFFF),
    route: Color(0xFF0B7A43),
    zone: Color(0x240B7A43),
  );

  /// Values of the `dark/map/*` variables in Figma.
  static const dark = AppMapColors(
    land: Color(0xFF1B211E),
    water: Color(0xFF17272F),
    park: Color(0xFF1D3528),
    building: Color(0xFF232A27),
    road: Color(0xFF2F3834),
    route: Color(0xFF4ACB86),
    zone: Color(0x244ACB86),
  );

  @override
  AppMapColors copyWith({
    Color? land,
    Color? water,
    Color? park,
    Color? building,
    Color? road,
    Color? route,
    Color? zone,
  }) {
    return AppMapColors(
      land: land ?? this.land,
      water: water ?? this.water,
      park: park ?? this.park,
      building: building ?? this.building,
      road: road ?? this.road,
      route: route ?? this.route,
      zone: zone ?? this.zone,
    );
  }

  @override
  AppMapColors lerp(covariant ThemeExtension<AppMapColors>? other, double t) {
    if (other is! AppMapColors) return this;
    return AppMapColors(
      land: Color.lerp(land, other.land, t)!,
      water: Color.lerp(water, other.water, t)!,
      park: Color.lerp(park, other.park, t)!,
      building: Color.lerp(building, other.building, t)!,
      road: Color.lerp(road, other.road, t)!,
      route: Color.lerp(route, other.route, t)!,
      zone: Color.lerp(zone, other.zone, t)!,
    );
  }
}
```

## `AppIllustrationColors`

The drawn people and the training scene use these. They do not change with the theme.

### `lib/core/design_system/tokens/app_illustration_colors.dart`

```dart
import 'package:flutter/painting.dart';

/// Colors of the drawn people and scenes (`illustration/*` in Figma).
///
/// They are the same in light and dark mode, so they are plain constants
/// and not a theme extension. Use them only inside illustration painters.
abstract final class AppIllustrationColors {
  static const Color sceneWall = Color(0xFF18201C);
  static const Color sceneFloor = Color(0xFF232D28);
  static const Color sceneEquipment = Color(0xFF2D3933);
  static const Color bodyFar = Color(0xFF5F7168);
  static const Color bodyNear = Color(0xFF7C9086);

  static const Color skin1 = Color(0xFFE3B08F);
  static const Color skin2 = Color(0xFFD9A07C);
  static const Color skin3 = Color(0xFFB98A6B);
  static const Color skin4 = Color(0xFFB97C57);
  static const Color skin5 = Color(0xFF8F5A3C);

  static const Color hair1 = Color(0xFF4A2E20);
  static const Color hair2 = Color(0xFF2B211C);
  static const Color hair3 = Color(0xFF1E1A18);
  static const Color hair4 = Color(0xFF15110F);

  static const Color shirtGreen = Color(0xFF0B7A43);
  static const Color shirtBlue = Color(0xFF2F4A63);
  static const Color shirtAmber = Color(0xFF8F5200);
  static const Color shirtViolet = Color(0xFF5B3A6B);

  static const Color backdropGreen = Color(0xFFDDE9E0);
  static const Color backdropSand = Color(0xFFE8E3D8);
  static const Color backdropSky = Color(0xFFDCE4EA);
  static const Color backdropRose = Color(0xFFE6DDDC);

  static const Color faceLine = Color(0xFF1B1614);
  static const Color shade = Color(0x1F000000);
}
```

## Usage

```dart
final c = context.colors;               // from theme_context.dart (doc 09)

Container(color: c.bgSurface);
Text('...', style: AppTypography.body14.copyWith(color: c.textSecondary));
```

Never compare against `Brightness` to pick a color in a widget. If light and dark need different colors, it is a token: add it to `AppColors`.
