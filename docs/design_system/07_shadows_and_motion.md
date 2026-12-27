# 07. Shadows and motion

## Files
| File | Status |
|---|---|
| `lib/core/design_system/tokens/app_shadows.dart` | new |
| `lib/core/design_system/tokens/app_motion.dart` | new |

## Figma spec: effect styles

| Figma | Dart | Value | Used by |
|---|---|---|---|
| Shadow/Card | `AppShadows.card` | y 2, blur 8, `#0D1712` 5% | Switch thumb, selected segment (the Banner now uses a hairline border, doc 60) |
| Shadow/Floating | `AppShadows.floating` | y 8, blur 24, `#0D1712` 12% | Bottom nav, floating elements |

## Figma spec: motion

| Name | Value | Used by |
|---|---|---|
| `AppMotion.fast` | 150 ms | Chips, switch, segmented pill |
| `AppMotion.normal` | 220 ms | Bottom nav pill, step bars, sheets |
| `AppMotion.pulse` | 900 ms | Skeleton fade |
| `AppMotion.curve` | `Curves.easeOutCubic` | Everything |

Figma, Bottom nav: *The active tab grows into a pill (AnimatedContainer in Flutter).* Figma, Skeleton card: *Use a slow fade, no shimmer.*

## Why
- **Shadows are blur values, not pixels**, so they are not scaled. Two shadows only: a design with many elevations looks noisy.
- **Motion is short and calm.** 150 to 220 ms with an ease-out curve.
- **`AppMotion.of(context, duration)`** returns `Duration.zero` when the user turned animations off in the phone's accessibility settings. Every animation in the app uses it.

### `lib/core/design_system/tokens/app_shadows.dart`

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

### `lib/core/design_system/tokens/app_motion.dart`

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

## Usage

```dart
AnimatedContainer(
  duration: AppMotion.of(context, AppMotion.normal),
  curve: AppMotion.curve,
  decoration: BoxDecoration(
    color: context.colors.bgRaised,
    boxShadow: AppShadows.floating,
  ),
)
```
