# 07. Design system in Flutter

> **The full code is in [docs/design_system](../design_system/00_README.md)**: every token, the light and dark `ThemeData`, `AppSizes` with flutter_screenutil, and one doc per Figma component (29), ready to type. This page is the short overview.

Everything on the Figma page **Design System** has one matching place in code. When a designer says `brand/primary`, you type `colors.brandPrimary`.

## Colors

Figma names start with `light/` or `dark/` because the free plan has one mode. In Flutter they become two objects of the same class.

| Token | Light | Dark | Use |
|---|---|---|---|
| `bg/page` | `#FFFFFF` | `#0F1211` | Screen background |
| `bg/surface` | `#F4F6F4` | `#191D1B` | Lists, icon buttons |
| `bg/raised` | `#FFFFFF` | `#1F2422` | Cards, sheets, bottom bar |
| `bg/field` | `#F4F6F4` | `#232926` | Text fields |
| `bg/selected` | `#FFFFFF` | `#38423D` | Selected segment |
| `brand/primary` | `#0B7A43` | `#4ACB86` | Main button, selection, progress |
| `brand/on-primary` | `#FFFFFF` | `#06240F` | Text on primary |
| `brand/tint` | `#E3F3E9` | `#17372A` | Secondary button |
| `brand/on-tint` | `#0A5C34` | `#A6E9C4` | Text on tint |
| `brand/deep` | `#0D3B25` | `#143D29` | Home header, Plus card, pass |
| `brand/deep-raised` | `#1F5039` | `#24583E` | Bell circle on the header |
| `brand/on-deep` | `#FFFFFF` | `#F1F5F2` | Text on deep |
| `brand/deep-muted` | `#A9CDB8` | `#A9CDB8` | Quiet text on deep |
| `text/primary` | `#141917` | `#F1F5F2` | Titles, body |
| `text/secondary` | `#4C5551` | `#B7C0BB` | Subtitles, list icons |
| `text/muted` | `#69736E` | `#8E9993` | Hints |
| `border/hairline` | `#E4E8E5` | `#2C3330` | Card outline, divider |
| `border/strong` | `#C9D1CC` | `#434C47` | Switch off, input outline |
| `status/ok`, `-tint` | `#0B7A43`, `#E3F3E9` | `#4ACB86`, `#17372A` | Done |
| `status/warn`, `-tint` | `#8F5200`, `#FDF0D9` | `#F5B95C`, `#3A2B12` | Attention |
| `status/error`, `-tint` | `#BF2A2A`, `#FCE9E8` | `#FF8E86`, `#3E1E1D` | Error |
| `status/info`, `-tint` | `#1F5FBF`, `#E7EFFC` | `#8DB8FF`, `#1B2B47` | Information |
| `wallet/bg`, `on-bg` | `#101513`, `#FFFFFF` | `#FFFFFF`, `#101513` | Wallet buttons |
| `fixed/*` | same | same, except `star` and `scrim` | Camera and call screens |
| `map/*`, `illustration/*` | see Figma | see Figma | Drawings only |

Use a theme extension. Material's `ColorScheme` does not have enough roles.

```dart
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bgPage,
    required this.brandPrimary,
    required this.brandOnPrimary,
    // ... one field per token
  });

  final Color bgPage;
  final Color brandPrimary;
  final Color brandOnPrimary;

  static const light = AppColors(
    bgPage: Color(0xFFFFFFFF),
    brandPrimary: Color(0xFF0B7A43),
    brandOnPrimary: Color(0xFFFFFFFF),
  );
  static const dark = AppColors(
    bgPage: Color(0xFF0F1211),
    brandPrimary: Color(0xFF4ACB86),
    brandOnPrimary: Color(0xFF06240F),
  );

  @override
  AppColors copyWith({Color? bgPage, Color? brandPrimary, Color? brandOnPrimary}) => AppColors(
        bgPage: bgPage ?? this.bgPage,
        brandPrimary: brandPrimary ?? this.brandPrimary,
        brandOnPrimary: brandOnPrimary ?? this.brandOnPrimary,
      );

  @override
  AppColors lerp(AppColors? other, double t) => other == null
      ? this
      : AppColors(
          bgPage: Color.lerp(bgPage, other.bgPage, t)!,
          brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
          brandOnPrimary: Color.lerp(brandOnPrimary, other.brandOnPrimary, t)!,
        );
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
```

Also fill Material's `ColorScheme` (primary, surface, error), so built-in widgets such as the date picker look right.

## Type

One family for both languages: **Readex Pro**. Put the font files in the app, so the first screen never flashes another font.

| Style | Size / line | Weight | Use |
|---|---|---|---|
| Number 40 | 40 / 48 | 600 | Distance, timer |
| Display 32 | 32 / 44 | 600 | Logo, big counts |
| Title 24 | 24 / 34 | 600 | Screen heading |
| Title 20 | 20 / 28 | 600 | Card heading |
| Title 17 | 17 / 26 | 600 | App bar, section |
| Body 16 | 16 / 26 | 400 | Text fields |
| Body 14 | 14 / 22 | 400 | Normal text |
| Label 15 | 15 / 22 | 500 | Buttons, list titles |
| Label 13 | 13 / 20 | 500 | Chips, tabs |
| Caption 12 | 12 / 18 | 400 | Subtitles |

In Flutter, `height` is line ÷ size: `TextStyle(fontSize: 24, height: 34 / 24, fontWeight: FontWeight.w600)`. Keep `letterSpacing: 0`, because spacing breaks joined Arabic letters. For timers and prices use `FontFeature.tabularFigures()` if the font supports it, so digits do not jump.

Icons: Material Symbols Rounded, in 16, 20, 24, 40 and 64.

## Numbers: AppSizes with flutter_screenutil

The Figma frame is 393 × 852. `ScreenUtilInit(designSize: Size(393, 852))` wraps the app, and every number lives in `AppSizes` as scaled getters:

| You size... | Use |
|---|---|
| widths, horizontal padding, gaps in a `Row` | `AppSizes.w16` (`16.w`) |
| heights, vertical padding, gaps in a `Column` | `AppSizes.h16` (`16.h`) |
| radii, icons, circles, anything square | `AppSizes.r16` (`16.r`) |
| font sizes | inside `AppTypography` (`14.sp`) |
| lines and `radius/full` | `AppSizes.stroke1`, `AppSizes.radiusFull` (not scaled) |

```dart
abstract final class AppSizes {
  static const double s16 = 16;
  static double get w16 => s16.w;
  static double get h16 => s16.h;
  static double get r16 => s16.r;

  static double get screenPadding => w24;      // space/24
  static double get buttonHeight => h45;       // height/button
  static double get fieldHeight => h45;        // height/field = height/button
  static double get radiusLg => r20;           // radius/lg
  static const double radiusFull = 999;        // radius/full
}
```

Full file and rules: [design_system/04](../design_system/04_app_sizes.md).

Screen side padding is 24. The design is 393 wide, but do not write 345 for content. Let it stretch.

**Tap areas.** Filter chips are 36 high and icon buttons 44. Android recommends 48, so make the tap area bigger than the drawing.

**Text size.** Use minimum heights, not fixed ones, for rows, cards and buttons. Otherwise large text is cut.

## Shared widgets

Build these first. Together they make most screens.

| Figma component | Flutter widget | Options |
|---|---|---|
| Logo | `KhatwaLogo` | tone (brand, inverse), layout (row, row large, stacked, mark) |
| Button | `AppButton` | style (primary, secondary, ghost, outline, danger, inverse, wallet), icon, `isLoading` |
| Icon button | `AppIconButton` | style, icon, label for screen readers |
| Bottom nav | `AppBottomNav` | current index |
| App bar | `AppTopBar` | title, back or close, one action |
| Home app bar | `HomeAppBar` | style (deep, light), unread; bell and photo 48, logo row large |
| Status chip | `StatusChip` | state, icon, label |
| Filter chip | `AppFilterChip` | selected |
| Segmented control | `AppSegmented` | 2 or 3 options |
| Switch | `AppSwitch` | on |
| List row | `AppListRow` | icon, title, subtitle, trailing |
| Section header | `SectionHeader` | title, action |
| Choice card | `ChoiceCard` | selected, value |
| Text field | `AppTextField` | label, helper, error |
| OTP cell | `OtpInput` | error |
| Banner | `AppBanner` | info, warn, error, ok. Neutral card with a hairline border, only the round icon is colored |
| State message | `StateMessage` | empty, warning, error. No buttons: they go in the screen footer |
| Skeleton card | `SkeletonCard` | coach, row |
| Step bars | `StepBars` | filled 0 to 7, on deep |
| Progress line | `ProgressLine` | value 0 to 1 |
| Metric | `MetricTile` | value, label |
| Photo, Avatar | `PersonPhoto` | size 40, 48, 56, 88, falls back to the initial |
| Coach card | `CoachCard` | coach |
| Chat bubble, Composer | `ChatBubble`, `Composer` | from user or assistant |
| Call control | `CallButton` | default, off, end |

*Status bar* and *Home indicator* in Figma are drawn by the phone. Do not build them. Use `SystemUiOverlayStyle` for light or dark icons.

### Step bars, the signature of the app

```dart
class StepBars extends StatelessWidget {
  const StepBars({required this.filled, super.key}) : assert(filled >= 0 && filled <= 7);
  final int filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: context.l10n.stepsOfSeven(filled),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 1; i <= 7; i++) ...[
            if (i > 1) SizedBox(width: AppSizes.w8),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                height: AppSizes.h8 + i * AppSizes.h4,
                decoration: BoxDecoration(
                  color: i <= filled ? c.brandPrimary : c.borderHairline,
                  borderRadius: AppSizes.borderRadiusXs,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
```

A `Row` turns around by itself in Arabic, so the steps rise from right to left with no extra code.

### Home header

A `Stack`: a `brand/deep` box 200 high with 32 bottom corners at the back, and the page content over it. The workout card starts inside the green area. The logo, bell and photo stay pinned while the page scrolls.

## Arabic

1. Use `EdgeInsetsDirectional`, `AlignmentDirectional` and `PositionedDirectional`. Never `left` and `right`.
2. Icons that show direction (back, chevron) turn around. Play, clock, check and logos do not.
3. Phone numbers, card numbers, codes and links stay left to right. Wrap them in `Directionality(textDirection: TextDirection.ltr)`.
4. Use Western digits (0 to 9), as in the design. `NumberFormat` for `ar` can give Arabic digits, so set it once and test it.
5. The PIN keypad does not turn around.
6. Write plurals with ICU messages. Arabic has six forms:

```json
"sessionsUpcoming": "{count, plural, zero{لا حصص قادمة} one{حصة واحدة قادمة} two{حصتان قادمتان} few{{count} حصص قادمة} many{{count} حصة قادمة} other{{count} حصة قادمة}}"
```

## Motion

Short and calm: 150 to 220 ms, `Curves.easeOutCubic`. The active tab grows into a pill, steps fill in, and sheets slide up. Respect the phone's animation settings with `AppMotion.of(context)`.

## Check your work

Make golden tests for the shared widgets in four versions: light, dark, Arabic, and text at 130%. That finds most design bugs before you open a screen.
