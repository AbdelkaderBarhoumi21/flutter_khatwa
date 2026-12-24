# 51. Progress line

Figma (Content): *For a known amount of progress, such as a download.* 8 variants.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/display/progress_line.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Height | 8 | `AppSizes.h8` |
| Radius | full | `AppSizes.borderRadiusFull` |
| Track | `border/hairline` | `c.borderHairline` |
| Fill | `brand/primary` | `c.brandPrimary` |

## Why
- **Known progress only.** For unknown waiting, use a skeleton (doc 62), not a line that never ends.
- **Fills from the start side**, so from the right in Arabic.
- **`semanticLabel` is required**, for example "Downloading map, 40%".

### `lib/core/design_system/widgets/display/progress_line.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_sizes.dart';

/// Figma `Progress line`: height 8, radius full, `brand/primary` on
/// `border/hairline`. Fills from the start side (right in Arabic).
class ProgressLine extends StatelessWidget {
  const ProgressLine({
    required this.value,
    required this.semanticLabel,
    super.key,
  });

  /// From 0 to 1. Values outside are clamped.
  final double value;

  /// Such as "Set 2 of 4".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final target = value.clamp(0.0, 1.0);

    return Semantics(
      label: semanticLabel,
      value: '${(target * 100).round()}%',
      excludeSemantics: true,
      child: Container(
        height: AppSizes.h8,
        decoration: BoxDecoration(
          color: c.borderHairline,
          borderRadius: AppSizes.borderRadiusFull,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: target),
          duration: AppMotion.of(context),
          curve: AppMotion.curve,
          builder: (context, animated, _) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: animated,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.brandPrimary,
                borderRadius: AppSizes.borderRadiusFull,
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
ProgressLine(
  value: download.progress,              // 0.0 to 1.0
  semanticLabel: l10n.downloadingMap(download.percent),
)
```
