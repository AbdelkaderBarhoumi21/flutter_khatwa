# 20. Button

Figma (Actions): *Height 45, radius full, padding 20, gap 8.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/buttons/app_button.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Height | 45 | `AppSizes.buttonHeight` |
| Radius | full | `StadiumBorder()` |
| Side padding | 20 | `AppSizes.w20` |
| Gap icon to text | 8 | `AppSizes.w8` |
| Icon | 20 | `AppSizes.icon20` |
| Text | Label 15 | `AppTypography.label15` |
| Loading spinner | 20, stroke 2 | `AppSizes.icon20`, `AppSizes.stroke2` |

| Figma `Style` | `AppButtonVariant` | Background | Text and icon |
|---|---|---|---|
| Primary | `primary` | `brand/primary` | `brand/on-primary` |
| Secondary | `secondary` | `brand/tint` | `brand/on-tint` |
| Ghost | `ghost` | none | `brand/primary` |
| Outline | `outline` | none, `border/strong` outline | `text/primary` |
| Danger | `danger` | `status/error-tint` | `status/error` |
| Inverse | `inverse` | `fixed/white` | `brand/deep` |
| Wallet | `wallet` | `wallet/bg` | `wallet/on-bg` |
| Disabled | `onPressed: null` | `bg/surface` | `text/muted` |

## Why
- **Built on `FilledButton`.** Press ripple, focus, keyboard and screen-reader support come for free.
- **Variants are a strategy** (`ComponentPalette`, doc 10).
- **`expand: true`** makes it full width (`double.infinity`), the Figma 345 px inside the screen padding.
- **`isLoading`** keeps the size and shows a spinner, so the layout does not jump and the button cannot be tapped twice.
- **One primary button per screen.** The second action is `secondary` or `ghost`.

### `lib/core/design_system/widgets/buttons/app_button.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';
import '../component_palette.dart';

/// Figma Button `Style` property. Each style knows its own colors
/// (strategy pattern): adding a style never touches [AppButton].
enum AppButtonVariant {
  /// Main action of a screen. One per screen.
  primary,

  /// Second action, next to a primary one.
  secondary,

  /// Text-only action, such as "Skip".
  ghost,

  /// Neutral action with an outline.
  outline,

  /// Cancel a booking, delete, sign out.
  danger,

  /// White button on `brand/deep` (Home header, Plus card).
  inverse,

  /// Apple Pay or Google Pay.
  wallet;

  ComponentPalette palette(AppColors c) {
    return switch (this) {
      primary => ComponentPalette(
        background: c.brandPrimary,
        foreground: c.brandOnPrimary,
      ),
      secondary => ComponentPalette(
        background: c.brandTint,
        foreground: c.brandOnTint,
      ),
      ghost => ComponentPalette(
        background: Colors.transparent,
        foreground: c.brandPrimary,
      ),
      outline => ComponentPalette(
        background: Colors.transparent,
        foreground: c.textPrimary,
        border: c.borderStrong,
      ),
      danger => ComponentPalette(
        background: c.statusErrorTint,
        foreground: c.statusError,
      ),
      inverse => ComponentPalette(
        background: c.fixedWhite,
        foreground: c.brandDeep,
      ),
      wallet => ComponentPalette(
        background: c.walletBg,
        foreground: c.walletOnBg,
      ),
    };
  }

  /// Disabled look, the same for every style.
  static ComponentPalette disabled(AppColors c) {
    return ComponentPalette(background: c.bgSurface, foreground: c.textMuted);
  }
}

/// Figma `Button`: height 45, radius full, padding 20, gap 8,
/// icon 20, text Label 15.
///
/// Pass `onPressed: null` to disable it. While [isLoading] is true the
/// button keeps its colors, shows a spinner and ignores taps.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Shown before the label (after it in the reading direction).
  final IconData? icon;
  final bool isLoading;

  /// Fill the width of the parent. Use it for the main screen action.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null;
    final palette = enabled || isLoading
        ? variant.palette(c)
        : AppButtonVariant.disabled(c);

    final button = FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: palette.background,
        foregroundColor: palette.foreground,
        disabledBackgroundColor: palette.background,
        disabledForegroundColor: palette.foreground,
        minimumSize: Size(AppSizes.buttonHeight, AppSizes.buttonHeight),
        padding: EdgeInsets.symmetric(horizontal: AppSizes.w20),
        shape: const StadiumBorder(),
        side: palette.border == null
            ? null
            : BorderSide(color: palette.border!),
        textStyle: AppTypography.label15,
        elevation: 0,
      ),
      child: _ButtonContent(
        label: label,
        icon: icon,
        isLoading: isLoading,
        color: palette.foreground,
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.color,
  });

  final String label;
  final IconData? icon;
  final bool isLoading;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSizes.w8,
      children: [
        if (isLoading)
          SizedBox.square(
            dimension: AppSizes.icon20,
            child: CircularProgressIndicator(
              strokeWidth: AppSizes.stroke2,
              color: color,
            ),
          )
        else if (icon != null)
          AppIcon(icon!, size: AppSizes.icon20, color: color),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
```

## Usage

```dart
AppButton(
  label: l10n.bookSession,
  icon: AppIcons.calendar,
  onPressed: controller.book,
  isLoading: state.isLoading,
  expand: true,
)
```
