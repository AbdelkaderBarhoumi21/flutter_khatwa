# 24. Switch

Figma (Actions): *For settings that apply at once, with no Save button.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/inputs/app_switch.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Track | 48 × 28, radius full, padding 4 | `AppSizes.r48 × AppSizes.r28`, `AppSizes.r4` |
| Thumb | 20, `fixed/white`, Shadow/Card | `AppSizes.r20`, `AppShadows.card` |
| On | `brand/primary` | `c.brandPrimary` |
| Off | `border/strong` | `c.borderStrong` |
| Disabled | `onChanged: null` | 50% opacity |

## Why
- **Drawn by hand.** Material's `Switch` is 52 × 32 with a different thumb.
- **`.r` for track and thumb**, so the pill keeps its shape.
- **Stateless.** The parent owns `value`; the thumb slides with `AnimatedAlign` and `AppMotion.fast`, from the start side (right in Arabic).
- **Applies at once.** No Save button on a settings screen with switches.

### `lib/core/design_system/widgets/inputs/app_switch.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_shadows.dart';
import '../../tokens/app_sizes.dart';

/// Figma `Switch`: track 48 x 28, white thumb 20, padding 4.
/// On: `brand/primary`. Off: `border/strong`.
///
/// Material's [Switch] is 52 x 32, so this one is drawn by hand.
class AppSwitch extends StatelessWidget {
  const AppSwitch({required this.value, required this.onChanged, super.key});

  final bool value;

  /// Null disables the switch.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onChanged != null;
    final duration = AppMotion.of(context, AppMotion.fast);

    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.curve,
            width: AppSizes.r48,
            height: AppSizes.r28,
            padding: EdgeInsets.all(AppSizes.r4),
            decoration: BoxDecoration(
              color: value ? c.brandPrimary : c.borderStrong,
              borderRadius: AppSizes.borderRadiusFull,
            ),
            child: AnimatedAlign(
              duration: duration,
              curve: AppMotion.curve,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                width: AppSizes.r20,
                height: AppSizes.r20,
                decoration: BoxDecoration(
                  color: c.fixedWhite,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.card,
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

In a list row it is used through `TrailingSwitch` (doc 50):

```dart
AppListRow(
  icon: AppIcons.notifications,
  title: l10n.reminders,
  trailing: TrailingSwitch(value: on, onChanged: controller.setReminders),
)
```
