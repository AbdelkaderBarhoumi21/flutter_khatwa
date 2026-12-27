# 04. AppSizes: every number of Figma

`AppSizes` holds every space, radius, height, size and stroke of the Figma file. If a number is in Figma, it is in `AppSizes`; widgets never contain a raw `16`.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/tokens/app_sizes.dart` | new (type the whole file) |

## Rules (read once, apply everywhere)

| You are sizing... | Use | Example |
|---|---|---|
| a width, horizontal padding, a gap in a `Row` | `AppSizes.wN` | `EdgeInsets.symmetric(horizontal: AppSizes.w20)` |
| a height, vertical padding, a gap in a `Column` | `AppSizes.hN` | `SizedBox(height: AppSizes.h8)`, `Column(spacing: AppSizes.h12)` |
| a radius, an icon, anything **square or round** (avatar, dot, tile) | `AppSizes.rN` | `AppSizes.r40`, `AppSizes.icon20` |
| a pill or a circle | `AppSizes.radiusFull` / `borderRadiusFull` (999, not scaled) | `borderRadius: AppSizes.borderRadiusFull` |
| a font size | already inside `AppTypography`; you almost never need `spN` | `AppTypography.body14` |
| a border or line width | `AppSizes.strokeN` (not scaled) | `BorderSide(width: AppSizes.stroke1)` |
| a full-width component (345 in Figma) | `double.infinity` inside `AppSizes.screenPadding` | `AppButton(expand: true)` |
| a Figma name (`height/button`, `radius/lg`) | the semantic getter | `AppSizes.buttonHeight`, `AppSizes.borderRadiusLg` |

**Why `.r` for square things:** `.w` and `.h` scale differently on tall phones. `.r` uses the smaller of the two, so a 40 × 40 avatar stays round on every phone.

**Why strokes and `radiusFull` are not scaled:** a 1 px hairline should stay 1 px, and 999 only means "fully round".

## Why
- **Single source of truth.** One class holds every Figma number.
- **Static members, not a singleton.** `abstract final class`: no instance, no inheritance, nothing to inject.
- **Getters, not constants.** ScreenUtil is ready only inside `ScreenUtilInit`, so scaled values are computed when they are read. The raw `sN` constants stay `const` for tests and math.
- **Semantic names for Figma names.** `AppSizes.buttonHeight` says what it is for; if the designer changes buttons to 48, one line changes.

## Semantic getters

| Getter | Value | Figma |
|---|---|---|
| `screenPadding` | `w24` | `space/24`, side padding of every screen |
| `chipHeight` | `h28` | `height/chip` |
| `filterChipHeight` | `h36` | `height/filter-chip` |
| `iconTile` | `r40` | `height/icon-tile` |
| `iconButton` | `r44` | `height/icon-button` |
| `segmentedHeight` | `h44` | `height/segmented` |
| `buttonHeight` | `h45` | `height/button` |
| `fieldHeight` | `h45` | `height/field` (alias of `height/button`) |
| `appBarHeight` | `h48` | `height/app-bar` |
| `navItemHeight` | `h50` | `height/nav-item` |
| `composerHeight` | `h56` | `height/composer` |
| `otpCellWidth` × `otpCellHeight` | `w48` × `h56` | `height/otp-cell` |
| `navBarHeight` | `h66` | `height/nav-bar` |
| `minTapTarget` | `r48` | Android tap area |
| `radiusXs` ... `radiusXl` | `r6` ... `r32` | `radius/*` |
| `icon16` ... `icon64` | `r16` ... `r64` | `Icon/16` ... `Icon/64` |

The file is long but regular: the same list of numbers four times (`s`, `w`, `h`, `r`). Type the first block, then copy it and change the letter.

### `lib/core/design_system/tokens/app_sizes.dart`

```dart
import 'package:flutter/painting.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Every number of the Figma design system, scaled with ScreenUtil.
///
/// The Figma frame is 393 x 852 (see `AppLayout.designSize`). Each value
/// exists once as a raw `sN` constant and as scaled getters:
///
/// | Getter | ScreenUtil | Use it for |
/// |--------|------------|------------|
/// | `wN`   | `.w`  | widths, horizontal padding, gaps in a `Row` |
/// | `hN`   | `.h`  | heights, vertical padding, gaps in a `Column` |
/// | `rN`   | `.r`  | radii, icons, circles, anything that must stay square |
/// | `spN`  | `.sp` | font sizes (already inside `AppTypography`) |
///
/// Getters, not constants: ScreenUtil is ready only inside
/// `ScreenUtilInit`, so values are computed when they are read.
abstract final class AppSizes {
  // Raw design values (unscaled), from Figma `space/*`, `size/*`,
  // `height/*`, `radius/*` and the text styles.
  static const double s1 = 1;
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s13 = 13;
  static const double s14 = 14;
  static const double s15 = 15;
  static const double s16 = 16;
  static const double s17 = 17;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s28 = 28;
  static const double s32 = 32;
  static const double s34 = 34;
  static const double s36 = 36;
  static const double s40 = 40;
  static const double s44 = 44;
  static const double s45 = 45;
  static const double s48 = 48;
  static const double s50 = 50;
  static const double s54 = 54;
  static const double s56 = 56;
  static const double s64 = 64;
  static const double s66 = 66;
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

  /// Figma `radius/full`: pills and circles. Never scaled.
  static const double radiusFull = 999;

  // Strokes (`stroke/*`). Never scaled: a line stays 1 px thin.
  static const double stroke1 = 1;
  static const double stroke2 = 2;
  static const double stroke3 = 3;
  static const double stroke10 = 10;

  // Width-scaled.
  static double get w1 => s1.w;
  static double get w2 => s2.w;
  static double get w4 => s4.w;
  static double get w6 => s6.w;
  static double get w8 => s8.w;
  static double get w12 => s12.w;
  static double get w16 => s16.w;
  static double get w20 => s20.w;
  static double get w24 => s24.w;
  static double get w28 => s28.w;
  static double get w32 => s32.w;
  static double get w34 => s34.w;
  static double get w36 => s36.w;
  static double get w40 => s40.w;
  static double get w44 => s44.w;
  static double get w45 => s45.w;
  static double get w48 => s48.w;
  static double get w50 => s50.w;
  static double get w54 => s54.w;
  static double get w56 => s56.w;
  static double get w64 => s64.w;
  static double get w66 => s66.w;
  static double get w72 => s72.w;
  static double get w88 => s88.w;
  static double get w96 => s96.w;
  static double get w120 => s120.w;
  static double get w136 => s136.w;
  static double get w144 => s144.w;
  static double get w200 => s200.w;
  static double get w240 => s240.w;
  static double get w260 => s260.w;
  static double get w300 => s300.w;
  static double get w380 => s380.w;
  static double get w430 => s430.w;

  // Height-scaled.
  static double get h1 => s1.h;
  static double get h2 => s2.h;
  static double get h4 => s4.h;
  static double get h6 => s6.h;
  static double get h8 => s8.h;
  static double get h12 => s12.h;
  static double get h16 => s16.h;
  static double get h20 => s20.h;
  static double get h24 => s24.h;
  static double get h28 => s28.h;
  static double get h32 => s32.h;
  static double get h34 => s34.h;
  static double get h36 => s36.h;
  static double get h40 => s40.h;
  static double get h44 => s44.h;
  static double get h45 => s45.h;
  static double get h48 => s48.h;
  static double get h50 => s50.h;
  static double get h54 => s54.h;
  static double get h56 => s56.h;
  static double get h64 => s64.h;
  static double get h66 => s66.h;
  static double get h72 => s72.h;
  static double get h88 => s88.h;
  static double get h96 => s96.h;
  static double get h120 => s120.h;
  static double get h136 => s136.h;
  static double get h144 => s144.h;
  static double get h200 => s200.h;
  static double get h240 => s240.h;
  static double get h260 => s260.h;
  static double get h300 => s300.h;
  static double get h380 => s380.h;
  static double get h430 => s430.h;

  // Radius-scaled (the smaller of width and height).
  static double get r1 => s1.r;
  static double get r2 => s2.r;
  static double get r4 => s4.r;
  static double get r6 => s6.r;
  static double get r8 => s8.r;
  static double get r12 => s12.r;
  static double get r16 => s16.r;
  static double get r20 => s20.r;
  static double get r24 => s24.r;
  static double get r28 => s28.r;
  static double get r32 => s32.r;
  static double get r34 => s34.r;
  static double get r36 => s36.r;
  static double get r40 => s40.r;
  static double get r44 => s44.r;
  static double get r45 => s45.r;
  static double get r48 => s48.r;
  static double get r50 => s50.r;
  static double get r54 => s54.r;
  static double get r56 => s56.r;
  static double get r64 => s64.r;
  static double get r66 => s66.r;
  static double get r72 => s72.r;
  static double get r88 => s88.r;
  static double get r96 => s96.r;
  static double get r120 => s120.r;
  static double get r136 => s136.r;
  static double get r144 => s144.r;
  static double get r200 => s200.r;
  static double get r240 => s240.r;
  static double get r260 => s260.r;
  static double get r300 => s300.r;
  static double get r380 => s380.r;
  static double get r430 => s430.r;

  // Font sizes.
  static double get sp12 => s12.sp;
  static double get sp13 => s13.sp;
  static double get sp14 => s14.sp;
  static double get sp15 => s15.sp;
  static double get sp16 => s16.sp;
  static double get sp17 => s17.sp;
  static double get sp20 => s20.sp;
  static double get sp24 => s24.sp;
  static double get sp32 => s32.sp;
  static double get sp40 => s40.sp;

  // Semantic sizes: the Figma names. Prefer these in widgets.

  /// `space/24`: side padding of every screen.
  static double get screenPadding => w24;

  /// `height/chip`: status chips.
  static double get chipHeight => h28;

  /// `height/filter-chip`: filter chips.
  static double get filterChipHeight => h36;

  /// `height/icon-tile`: icon tile in list rows and choice cards.
  static double get iconTile => r40;

  /// `height/icon-button`: icon buttons (square).
  static double get iconButton => r44;

  /// `height/segmented`: segmented control.
  static double get segmentedHeight => h44;

  /// `height/button`: every button.
  static double get buttonHeight => h45;

  /// `height/field`: text fields. An alias of `height/button` in Figma.
  static double get fieldHeight => h45;

  /// `height/app-bar`: top bar.
  static double get appBarHeight => h48;

  /// `height/nav-item`: active pill of the bottom nav.
  static double get navItemHeight => h50;

  /// `height/composer`: chat input.
  static double get composerHeight => h56;

  /// `height/otp-cell`: code cells, 48 x 56.
  static double get otpCellWidth => w48;
  static double get otpCellHeight => h56;

  /// `height/nav-bar`: bottom navigation.
  static double get navBarHeight => h66;

  /// The smallest tap area Android recommends.
  static double get minTapTarget => r48;

  // Radii (`radius/*`).
  static double get radiusXs => r6;
  static double get radiusSm => r12;
  static double get radiusMd => r16;
  static double get radiusLg => r20;
  static double get radiusSheet => r28;
  static double get radiusXl => r32;

  // Icons (text styles `Icon/16` to `Icon/64`).
  static double get icon16 => r16;
  static double get icon20 => r20;
  static double get icon24 => r24;
  static double get icon40 => r40;
  static double get icon64 => r64;

  // Ready-made border radii.
  static BorderRadius get borderRadiusXs => BorderRadius.circular(radiusXs);
  static BorderRadius get borderRadiusSm => BorderRadius.circular(radiusSm);
  static BorderRadius get borderRadiusMd => BorderRadius.circular(radiusMd);
  static BorderRadius get borderRadiusLg => BorderRadius.circular(radiusLg);
  static BorderRadius get borderRadiusXl => BorderRadius.circular(radiusXl);
  static const BorderRadius borderRadiusFull = BorderRadius.all(
    Radius.circular(radiusFull),
  );

  /// Bottom sheets: only the top corners are round.
  static BorderRadius get sheetTop =>
      BorderRadius.vertical(top: Radius.circular(radiusSheet));
}
```

## Usage

```dart
Padding(
  padding: EdgeInsets.symmetric(
    horizontal: AppSizes.screenPadding,
    vertical: AppSizes.h16,
  ),
  child: Column(
    spacing: AppSizes.h12,
    children: [
      Container(
        width: AppSizes.r56,
        height: AppSizes.r56,
        decoration: BoxDecoration(
          color: context.colors.bgSurface,
          borderRadius: AppSizes.borderRadiusSm,
        ),
      ),
      const AppButton(label: '...', onPressed: null, expand: true),
    ],
  ),
);
```

`const` goes away wherever a getter is used: `EdgeInsets.all(AppSizes.w16)` cannot be `const`. That is the price of scaling, and it is small.
