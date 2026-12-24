# 01. Figma token map (reference)

Nothing to type here. Keep this page open while you read Figma: it gives the Dart name of every variable and style.

## Variable collections

| Figma collection | Count | Dart | Doc |
|---|---|---|---|
| Color `light/*`, `dark/*` | 36 × 2 | `AppColors.light`, `AppColors.dark` | 05 |
| Map `map/*` | 7 × 2 | `AppMapColors` | 05 |
| Illustration `illustration/*` | 24 | `AppIllustrationColors` | 05 |
| `space/*` | 11 | `AppSizes.wN`, `AppSizes.hN` | 04 |
| `radius/*` | 7 | `AppSizes.radiusXs` ... `radiusFull`, `borderRadiusXs` ... | 04 |
| `height/*` | 14 | `AppSizes.buttonHeight`, `fieldHeight`, ... | 04 |
| `size/*` | 27 | `AppSizes.rN` | 04 |
| `stroke/*` | 4 | `AppSizes.stroke1` ... `stroke10` | 04 |
| `layout/*` | 4 | `AppLayout.designSize` | 03 |

## Styles

| Figma style | Count | Dart | Doc |
|---|---|---|---|
| Text styles (Readex Pro) | 10 | `AppTypography.number40` ... `caption12` | 06 |
| Text styles `Icon/16` ... `Icon/64` | 5 | `AppSizes.icon16` ... `icon64` | 08 |
| Effect styles `Shadow/*` | 2 | `AppShadows.card`, `AppShadows.floating` | 07 |

## `space/*`

| Figma | Value | Across (Row, horizontal padding) | Up and down (Column, vertical padding) |
|---|---|---|---|
| `space/2` | 2 | `AppSizes.w2` | `AppSizes.h2` |
| `space/4` | 4 | `AppSizes.w4` | `AppSizes.h4` |
| `space/8` | 8 | `AppSizes.w8` | `AppSizes.h8` |
| `space/12` | 12 | `AppSizes.w12` | `AppSizes.h12` |
| `space/16` | 16 | `AppSizes.w16` | `AppSizes.h16` |
| `space/20` | 20 | `AppSizes.w20` | `AppSizes.h20` |
| `space/24` | 24 | `AppSizes.screenPadding` (= `w24`) | `AppSizes.h24` |
| `space/32` | 32 | `AppSizes.w32` | `AppSizes.h32` |
| `space/40` | 40 | `AppSizes.w40` | `AppSizes.h40` |
| `space/64` | 64 | `AppSizes.w64` | `AppSizes.h64` |
| `space/96` | 96 | `AppSizes.w96` | `AppSizes.h96` |

## `radius/*`

| Figma | Value | Dart | Used by |
|---|---|---|---|
| `radius/xs` | 6 | `radiusXs`, `borderRadiusXs` | Step bars, skeleton lines |
| `radius/sm` | 12 | `radiusSm`, `borderRadiusSm` | Icon buttons, icon tiles |
| `radius/md` | 16 | `radiusMd`, `borderRadiusMd` | OTP cells |
| `radius/lg` | 20 | `radiusLg`, `borderRadiusLg` | Cards, banners, chat bubbles |
| `radius/sheet` | 28 | `radiusSheet`, `sheetTop` | Bottom sheets |
| `radius/xl` | 32 | `radiusXl`, `borderRadiusXl` | Bottom nav, state message tile, Home header |
| `radius/full` | 999 | `radiusFull`, `borderRadiusFull` (not scaled) | Buttons, fields, chips, circles |

## `height/*`

| Figma | Value | Dart |
|---|---|---|
| `height/chip` | 28 | `AppSizes.chipHeight` |
| `height/home-indicator` | 34 | drawn by the phone |
| `height/filter-chip` | 36 | `AppSizes.filterChipHeight` |
| `height/icon-tile` | 40 | `AppSizes.iconTile` |
| `height/icon-button` | 44 | `AppSizes.iconButton` |
| `height/segmented` | 44 | `AppSizes.segmentedHeight` |
| `height/button` | 45 | `AppSizes.buttonHeight` |
| `height/field` | 52 in the variable, 45 in the spec (doc 99) | `AppSizes.fieldHeight` = 45 |
| `height/app-bar` | 48 | `AppSizes.appBarHeight` |
| `height/nav-item` | 50 | `AppSizes.navItemHeight` |
| `height/status-bar` | 54 | drawn by the phone |
| `height/composer` | 56 | `AppSizes.composerHeight` |
| `height/otp-cell` | 56 | `AppSizes.otpCellHeight` |
| `height/nav-bar` | 66 | `AppSizes.navBarHeight` |

## `size/*`

1, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 56, 64, 72, 88, 96, 120, 136, 144, 200, 240, 260, 300, 380, 430. Each one is `AppSizes.sN` (raw), `wN`, `hN` and `rN`.

## `stroke/*`

| Figma | Value | Dart | Used by |
|---|---|---|---|
| `stroke/1` | 1 | `AppSizes.stroke1` | Hairlines, card outlines |
| `stroke/2` | 2 | `AppSizes.stroke2` | Focus outline, selected card |
| `stroke/3` | 3 | `AppSizes.stroke3` | Thick lines in drawings |
| `stroke/10` | 10 | `AppSizes.stroke10` | Route on the map |

## `layout/*`

| Figma | Value | Dart |
|---|---|---|
| `layout/screen-width` | 393 | `AppLayout.designSize.width` |
| `layout/screen-height` | 852 | `AppLayout.designSize.height` |
| `layout/content-width` | 345 | not a constant: 393 − 2 × 24. Content stretches |
| `layout/card-content-width` | 305 | not a constant: 345 − 2 × 20. Content stretches |

Never write 345 or 305 in a widget. Use padding and `double.infinity`.

## Colors

The full color table, with light and dark values, is in [05_colors.md](05_colors.md). The Dart name is always the Figma name in camel case: `brand/on-primary` is `brandOnPrimary`, `status/warn-tint` is `statusWarnTint`.
