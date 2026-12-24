# 04. Spacing, radius, sizes, shadows and motion

## Spacing (`space/*`)

| Figma | Dart | Value |
|---|---|---|
| `space/2` | `AppSpace.s2` | 2 |
| `space/4` | `AppSpace.s4` | 4 |
| `space/8` | `AppSpace.s8` | 8 |
| `space/12` | `AppSpace.s12` | 12 |
| `space/16` | `AppSpace.s16` | 16 |
| `space/20` | `AppSpace.s20` | 20 |
| `space/24` | `AppSpace.s24` | 24 (screen side padding) |
| `space/32` | `AppSpace.s32` | 32 |
| `space/40` | `AppSpace.s40` | 40 |
| `space/64` | `AppSpace.s64` | 64 |
| `space/96` | `AppSpace.s96` | 96 |

`lib/core/design_system/tokens/app_spacing.dart`

```dart
/// Spacing scale (`space/*` in Figma). Use for padding, gaps and margins.
///
/// Write `AppSpace.s16`, never `16`.
abstract final class AppSpace {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s64 = 64;
  static const double s96 = 96;
}
```

For gaps between children, use the `spacing:` parameter of `Row`, `Column` and `Flex` (Flutter 3.27 and later) instead of `SizedBox` between every child:

```dart
Column(spacing: AppSpace.s12, children: [...]);
```

## Radius (`radius/*`)

| Figma | Dart | Value | Used by |
|---|---|---|---|
| `radius/xs` | `AppRadius.xs` | 6 | Step bars, skeleton lines |
| `radius/sm` | `AppRadius.sm` | 12 | Icon buttons, icon tiles |
| `radius/md` | `AppRadius.md` | 16 | Banners, OTP cells |
| `radius/lg` | `AppRadius.lg` | 20 | Cards, chat bubbles |
| `radius/sheet` | `AppRadius.sheet` | 28 | Bottom sheets |
| `radius/xl` | `AppRadius.xl` | 32 | Bottom nav, state message tile |
| `radius/full` | `AppRadius.full` | 999 | Buttons, fields, chips, circles |

`lib/core/design_system/tokens/app_radius.dart`

```dart
import 'package:flutter/painting.dart';

/// Corner radius scale (`radius/*` in Figma).
abstract final class AppRadius {
  /// 6: step bars, skeleton lines.
  static const double xs = 6;

  /// 12: icon buttons, icon tiles.
  static const double sm = 12;

  /// 16: banners, OTP cells.
  static const double md = 16;

  /// 20: cards, chat bubbles.
  static const double lg = 20;

  /// 28: bottom sheets (top corners only).
  static const double sheet = 28;

  /// 32: bottom nav, state message tile, home header bottom.
  static const double xl = 32;

  /// 999: pills and circles. Figma's `radius/full`.
  static const double full = 999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));

  /// Top corners of a bottom sheet.
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}
```

## Heights, sizes, icon sizes, strokes

| Figma | Dart | Value | Used by |
|---|---|---|---|
| `height/chip` | `AppHeight.chip` | 28 | Status chips |
| `height/home-indicator` | `AppHeight.homeIndicator` | 34 | System area (drawn by the phone) |
| `height/filter-chip` | `AppHeight.filterChip` | 36 | Filter chips |
| `height/icon-tile` | `AppHeight.iconTile` | 40 | Icon tile in rows and choice cards |
| `height/icon-button` | `AppHeight.iconButton` | 44 | Icon buttons |
| `height/segmented` | `AppHeight.segmented` | 44 | Segmented control |
| `height/button` | `AppHeight.button` | 45 | All buttons |
| `height/field` | `AppHeight.field` | 45 | Text fields (see note) |
| `height/app-bar` | `AppHeight.appBar` | 48 | Top bar |
| `height/nav-item` | `AppHeight.navItem` | 50 | Active pill in the bottom nav |
| `height/status-bar` | `AppHeight.statusBar` | 54 | System status bar (drawn by the phone) |
| `height/composer` | `AppHeight.composer` | 56 | Chat input |
| `height/otp-cell` | `AppHeight.otpCell` | 56 | Code cells |
| `height/nav-bar` | `AppHeight.navBar` | 66 | Bottom navigation |

**Note on `height/field`.** In Figma the variable `height/field` is still **52**, but the heights table on the Design System page and the Text field component both say **45** ("same height and shape as Button"). The code uses 45. Ask the designer to update the variable.

`size/*` is the general size scale for photos, icons and drawings: 1, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 56, 64, 72, 88, 96, 120, 136, 144, 200, 240, 260, 300, 380, 430.

`stroke/*`: 1 (hairlines), 2 (focus outline, selected card), 3, 10 (route on the map).

`lib/core/design_system/tokens/app_sizes.dart`

```dart
/// Fixed heights of components (`height/*` in Figma).
///
/// Use them as minimum heights (`BoxConstraints(minHeight: ...)`), not
/// fixed heights, so large text is not cut.
abstract final class AppHeight {
  static const double chip = 28;
  static const double homeIndicator = 34;
  static const double filterChip = 36;
  static const double iconTile = 40;
  static const double iconButton = 44;
  static const double segmented = 44;
  static const double button = 45;

  /// Figma's table says 45 (same as Button). The `height/field`
  /// variable still says 52: the table and component are right.
  static const double field = 45;
  static const double appBar = 48;
  static const double navItem = 50;
  static const double statusBar = 54;
  static const double composer = 56;
  static const double otpCell = 56;
  static const double navBar = 66;
}

/// Size scale (`size/*` in Figma) for icons, photos and drawings.
abstract final class AppSize {
  static const double s1 = 1;
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s28 = 28;
  static const double s32 = 32;
  static const double s36 = 36;
  static const double s40 = 40;
  static const double s44 = 44;
  static const double s48 = 48;
  static const double s56 = 56;
  static const double s64 = 64;
  static const double s72 = 72;
  static const double s88 = 88;
  static const double s96 = 96;
  static const double s120 = 120;
  static const double s136 = 136;
  static const double s144 = 144;
  static const double s200 = 200;
  static const double s240 = 240;
  static const double s260 = 260;
  static const double s300 = 300;
  static const double s380 = 380;
  static const double s430 = 430;
}

/// Icon sizes. Figma text styles `Icon/16` to `Icon/64`.
abstract final class AppIconSize {
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s40 = 40;
  static const double s64 = 64;
}

/// Line widths (`stroke/*` in Figma).
abstract final class AppStroke {
  static const double s1 = 1;
  static const double s2 = 2;
  static const double s3 = 3;

  /// Route line on the map.
  static const double s10 = 10;
}
```

## Layout (`layout/*`)

| Figma | Value | In code |
|---|---|---|
| `layout/screen-width` | 393 | `AppLayout.designSize.width`. Tests and previews only |
| `layout/screen-height` | 852 | `AppLayout.designSize.height`. Tests and previews only |
| `layout/content-width` | 345 | Not a constant. It is 393 minus 2 × 24 padding. Content **stretches** |
| `layout/card-content-width` | 305 | Not a constant. It is 345 minus 2 × 20 card padding |

Never write 345 or 305 in a widget. Phones have different widths. Use padding and let content stretch.

`lib/core/design_system/tokens/app_layout.dart`

```dart
import 'package:flutter/widgets.dart';

import 'app_spacing.dart';

/// Screen-level measures (`layout/*` in Figma) and layout limits.
abstract final class AppLayout {
  /// The Figma frame is an iPhone 16: 393 x 852.
  /// Use these only for golden tests and previews, never in a widget.
  static const Size designSize = Size(393, 852);

  /// Side padding of every screen on a phone.
  static const double screenPadding = AppSpace.s24;

  /// Screen padding as insets that turn around in Arabic.
  static const EdgeInsetsDirectional screenInsets =
      EdgeInsetsDirectional.symmetric(horizontal: screenPadding);

  /// On tablets and in landscape, content stops growing at this width
  /// and is centered. Phones stretch content to the screen.
  static const double maxContentWidth = 560;

  /// Text can grow up to 150% of its size. More than this breaks the
  /// fixed-height parts of the design (bottom nav, OTP cells).
  static const double maxTextScale = 1.5;

  /// Smallest tap area, in logical pixels (Android recommends 48).
  static const double minTapTarget = 48;
}
```

## Shadows (effect styles)

| Figma | Dart | Value | Used by |
|---|---|---|---|
| Shadow/Card | `AppShadows.card` | y 2, blur 8, `#0D1712` 5% | Switch thumb, selected segment |
| Shadow/Floating | `AppShadows.floating` | y 8, blur 24, `#0D1712` 12% | Bottom nav, floating elements |

`lib/core/design_system/tokens/app_shadows.dart`

```dart
import 'package:flutter/painting.dart';

/// Effect styles of Figma (`Shadow/*`).
///
/// Figma `#0D17120D` is RGBA. Flutter's `Color(0xAARRGGBB)` puts alpha
/// first, so it becomes `Color(0x0D0D1712)`.
abstract final class AppShadows {
  /// Shadow/Card: 0, 2, blur 8, 5% of #0D1712.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0D0D1712), offset: Offset(0, 2), blurRadius: 8),
  ];

  /// Shadow/Floating: 0, 8, blur 24, 12% of #0D1712. Bottom nav, sheets.
  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x1F0D1712), offset: Offset(0, 8), blurRadius: 24),
  ];
}
```

## Motion

The design asks for short, calm motion: 150 to 220 ms with `Curves.easeOutCubic`. The active tab grows into a pill, steps fill in, sheets slide up.

`AppMotion.of(context)` returns zero when the user turned animations off in the phone's accessibility settings. Use it for every animation duration.

`lib/core/design_system/tokens/app_motion.dart`

```dart
import 'package:flutter/widgets.dart';

/// Motion tokens: short and calm, as the design asks.
abstract final class AppMotion {
  /// 150 ms: press feedback, color changes.
  static const Duration fast = Duration(milliseconds: 150);

  /// 220 ms: tab pill, step bars, sheets.
  static const Duration normal = Duration(milliseconds: 220);

  /// Skeleton pulse, one way.
  static const Duration pulse = Duration(milliseconds: 900);

  static const Curve curve = Curves.easeOutCubic;

  /// Returns [Duration.zero] when the user turned animations off
  /// in the phone settings, otherwise [duration].
  static Duration of(BuildContext context, [Duration duration = normal]) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
```
