# 08. Buttons

## `ComponentPalette`: colors of one variant

Buttons, chips, banners and call controls all have variants with a background and a foreground. Each variant enum returns a `ComponentPalette` (strategy pattern), so no widget has `if (style == ...)`.

`lib/core/design_system/widgets/component_palette.dart`

```dart
import 'package:flutter/widgets.dart';

/// The colors of one variant of a component: background, foreground
/// (text and icon) and an optional border.
///
/// Variant enums (`AppButtonVariant`, `StatusTone`, `CallButtonVariant`)
/// return one of these from `palette(colors)`. Each variant owns its
/// colors (strategy pattern), so widgets never `if` on a variant.
@immutable
class ComponentPalette {
  const ComponentPalette({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;
}
```

## `AppButton` (Figma: Button)

Figma: *Height 45, radius full, padding 20, gap 8.* Icon 20, text Label 15.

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

It is built on Material's `FilledButton`, so press ripple, focus, keyboard and screen reader support come for free.

`lib/core/design_system/widgets/buttons/app_button.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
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
        minimumSize: const Size(AppHeight.button, AppHeight.button),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s20),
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
      spacing: AppSpace.s8,
      children: [
        if (isLoading)
          SizedBox.square(
            dimension: AppIconSize.s20,
            child: CircularProgressIndicator(
              strokeWidth: AppStroke.s2,
              color: color,
            ),
          )
        else if (icon != null)
          AppIcon(icon!, size: AppIconSize.s20, color: color),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
```

```dart
AppButton(
  label: l10n.bookSession,
  icon: AppIcons.calendar,
  onPressed: controller.book,
  isLoading: state.isLoading,
  expand: true,
)
```

**One primary button per screen.** The second action is `secondary` or `ghost`.

## `AppIconButton` (Figma: Icon button)

Figma: 44 × 44, radius 12, icon 20.

| Figma `Style` | `AppIconButtonVariant` | Background | Icon |
|---|---|---|---|
| Surface | `surface` | `bg/surface` | `text/primary` |
| Tint | `tint` | `brand/tint` | `brand/on-tint` |
| Primary | `primary` | `brand/primary` | `brand/on-primary` |
| Night | `night` | `fixed/night-raised` | `fixed/white` |

`lib/core/design_system/widgets/buttons/app_icon_button.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../component_palette.dart';

/// Figma Icon button `Style` property.
enum AppIconButtonVariant {
  /// `bg/surface`: back, close, share on white screens.
  surface,

  /// `brand/tint`: quiet green action.
  tint,

  /// `brand/primary`: strong green action.
  primary,

  /// `fixed/night-raised`: on camera and call screens.
  night;

  ComponentPalette palette(AppColors c) {
    return switch (this) {
      surface => ComponentPalette(
        background: c.bgSurface,
        foreground: c.textPrimary,
      ),
      tint => ComponentPalette(
        background: c.brandTint,
        foreground: c.brandOnTint,
      ),
      primary => ComponentPalette(
        background: c.brandPrimary,
        foreground: c.brandOnPrimary,
      ),
      night => ComponentPalette(
        background: c.fixedNightRaised,
        foreground: c.fixedWhite,
      ),
    };
  }
}

/// Figma `Icon button`: 44 x 44, radius 12, icon 20.
///
/// [tooltip] is required: an icon alone needs a name for screen readers.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
    this.variant = AppIconButtonVariant.surface,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final palette = variant.palette(context.colors);

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        excludeSemantics: true,
        child: Material(
          color: palette.background,
          borderRadius: AppRadius.smAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: AppHeight.iconButton,
              child: Center(
                child: AppIcon(
                  icon,
                  size: AppIconSize.s20,
                  color: palette.foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

`tooltip` is required: an icon alone needs a name for screen readers, and long-press shows it.
