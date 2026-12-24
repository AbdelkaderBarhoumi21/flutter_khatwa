# 25. Call control

Figma (Actions): *Round buttons for the video call. Red only ends the call.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/call/call_button.dart` | new |

## Figma spec

| Variant | Circle | Icon | Size |
|---|---|---|---|
| `normal` (mic or camera on) | `fixed/night-raised` | `fixed/white` | 56 (`r56`) |
| `off` (mic or camera off) | `fixed/white` | `fixed/night` | 56 (`r56`) |
| `end` | `fixed/call-end` | `fixed/white` | 64 (`r64`) |

| Part | Value | Dart |
|---|---|---|
| Icon | 24 | `AppSizes.icon24` |
| Label under it | Caption 12, `fixed/white` | `AppTypography.caption12` |
| Gap | 8 | `AppSizes.h8` |

## Why
- **Only `fixed/*` colors.** Call screens are dark in both themes.
- **Red only ends the call.** Muting is white, not red, so the user never confuses "mute" with "hang up".
- **The label is under the circle**, not only a tooltip: on a call there is no time to guess.

### `lib/core/design_system/widgets/call/call_button.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';
import '../component_palette.dart';

/// Figma Call control `Style` property.
enum CallButtonVariant {
  /// Mic or camera is on. Dark circle, white icon.
  normal,

  /// Mic or camera is off. White circle, dark icon.
  off,

  /// Leave the call. Red, and bigger (64).
  end;

  ComponentPalette palette(AppColors c) {
    return switch (this) {
      normal => ComponentPalette(
        background: c.fixedNightRaised,
        foreground: c.fixedWhite,
      ),
      off => ComponentPalette(
        background: c.fixedWhite,
        foreground: c.fixedNight,
      ),
      end => ComponentPalette(
        background: c.fixedCallEnd,
        foreground: c.fixedWhite,
      ),
    };
  }

  double get diameter => this == end ? AppSizes.r64 : AppSizes.r56;
}

/// Figma `Call control`: a round button with a label under it.
/// Call screens are always dark, so it uses `fixed/*` colors only.
class CallButton extends StatelessWidget {
  const CallButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = CallButtonVariant.normal,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final CallButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final palette = variant.palette(c);

    return Semantics(
      button: true,
      toggled: variant == CallButtonVariant.end
          ? null
          : variant == CallButtonVariant.normal,
      label: label,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.h8,
        children: [
          Material(
            color: palette.background,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox.square(
                dimension: variant.diameter,
                child: Center(
                  child: AppIcon(
                    icon,
                    size: AppSizes.icon24,
                    color: palette.foreground,
                  ),
                ),
              ),
            ),
          ),
          Text(
            label,
            style: AppTypography.caption12.copyWith(color: c.fixedWhite),
          ),
        ],
      ),
    );
  }
}
```

## Usage

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  children: [
    CallButton(
      icon: micOn ? AppIcons.mic : AppIcons.micOff,
      label: micOn ? l10n.mute : l10n.unmute,
      variant: micOn ? CallButtonVariant.normal : CallButtonVariant.off,
      onPressed: controller.toggleMic,
    ),
    CallButton(
      icon: AppIcons.callEnd,
      label: l10n.leave,
      variant: CallButtonVariant.end,
      onPressed: controller.leave,
    ),
  ],
)
```
