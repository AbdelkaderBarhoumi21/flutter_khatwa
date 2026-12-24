# 54. Status chip

Figma (Content): *Short state label. Always has text, never color alone.* 10 variants.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/display/status_chip.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Height | 28 (minimum) | `AppSizes.chipHeight` |
| Side padding | 8 | `AppSizes.w8` |
| Radius | full | `AppSizes.borderRadiusFull` |
| Icon (optional) | 16 | `AppSizes.icon16` |
| Gap | 4 | `AppSizes.w4` |
| Text | Label 13 | `AppTypography.label13` |

| `StatusTone` | Background | Text and icon |
|---|---|---|
| `ok` | `status/ok-tint` | `status/ok` |
| `warn` | `status/warn-tint` | `status/warn` |
| `error` | `status/error-tint` | `status/error` |
| `info` | `status/info-tint` | `status/info` |
| `neutral` | `bg/surface` | `text/secondary` |

The 10 Figma variants are the 5 tones, with and without an icon.

## Why
- **`label` is required.** Color alone fails for color-blind users and screen readers.
- **`StatusTone` is shared** with `AppBanner` (doc 60), so status colors are defined once.

### `lib/core/design_system/widgets/display/status_chip.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';
import '../component_palette.dart';

/// Figma Status chip `State` property. Also used by [AppBanner] and
/// list row tones, so status colors live in one place.
enum StatusTone {
  ok,
  warn,
  error,
  info,
  neutral;

  /// Background and foreground of this tone.
  ComponentPalette palette(AppColors c) {
    return switch (this) {
      ok => ComponentPalette(
        background: c.statusOkTint,
        foreground: c.statusOk,
      ),
      warn => ComponentPalette(
        background: c.statusWarnTint,
        foreground: c.statusWarn,
      ),
      error => ComponentPalette(
        background: c.statusErrorTint,
        foreground: c.statusError,
      ),
      info => ComponentPalette(
        background: c.statusInfoTint,
        foreground: c.statusInfo,
      ),
      neutral => ComponentPalette(
        background: c.bgSurface,
        foreground: c.textSecondary,
      ),
    };
  }
}

/// Figma `Status chip`: height 28, radius full, icon 16, Label 13.
/// Shows a state such as "Online", "Paid" or "On track". Not tappable.
class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.label,
    super.key,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = tone.palette(context.colors);

    return Container(
      constraints: BoxConstraints(minHeight: AppSizes.chipHeight),
      padding: EdgeInsets.symmetric(horizontal: AppSizes.w8),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: AppSizes.borderRadiusFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.w4,
        children: [
          if (icon != null)
            AppIcon(icon!, size: AppSizes.icon16, color: palette.foreground),
          Text(
            label,
            style: AppTypography.label13.copyWith(color: palette.foreground),
          ),
        ],
      ),
    );
  }
}
```

## Usage

```dart
StatusChip(label: l10n.paid, tone: StatusTone.ok, icon: AppIcons.check)
StatusChip(label: l10n.pending, tone: StatusTone.warn)
```
