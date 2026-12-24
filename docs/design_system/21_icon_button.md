# 21. Icon button

Figma (Actions): *44 x 44, the smallest comfortable touch target on iOS. In Flutter keep a 48 px tap area on Android.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/buttons/app_icon_button.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Size | 44 × 44 | `AppSizes.iconButton` |
| Radius | 12 | `AppSizes.borderRadiusSm` |
| Icon | 20 | `AppSizes.icon20` |

| Figma `Style` | `AppIconButtonVariant` | Background | Icon |
|---|---|---|---|
| Surface | `surface` | `bg/surface` | `text/primary` |
| Tint | `tint` | `brand/tint` | `brand/on-tint` |
| Primary | `primary` | `brand/primary` | `brand/on-primary` |
| Night | `night` | `fixed/night-raised` | `fixed/white` |

## Why
- **`tooltip` is required.** An icon alone needs a name for screen readers; a long press shows it.
- **Square, so `.r`.** It stays square on every phone.

### `lib/core/design_system/widgets/buttons/app_icon_button.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_colors.dart';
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
          borderRadius: AppSizes.borderRadiusSm,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: AppSizes.iconButton,
              child: Center(
                child: AppIcon(
                  icon,
                  size: AppSizes.icon20,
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

## Usage

```dart
AppIconButton(
  icon: AppIcons.share,
  tooltip: l10n.share,
  onPressed: shareCoach,
  variant: AppIconButtonVariant.tint,
)
```
