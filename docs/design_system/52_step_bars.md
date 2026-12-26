# 52. Step bars

Figma (Content): *Khatwa signature. Every progress value is drawn as rising steps.* 32 variants.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/display/step_bars.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Steps | 7, one per day of the week | `StepBars.stepCount` |
| Heights | 12, 16, 20, 24, 28, 32, 36 | `heightOf(i)` = `h8 + i × h4` |
| Frame | height 44: the tallest step (36) plus 8 free on top; steps sit on the bottom | `AppSizes.h44` |
| Gap | 8 | `AppSizes.w8` |
| Radius | 6 | `AppSizes.borderRadiusXs` |
| Filled | 0 to 7 | `filled` |

| Tone | Done | Not done | Where |
|---|---|---|---|
| `StepBarsTone.normal` | `brand/primary` | `border/hairline` | Cards, Progress, Workout done |
| `StepBarsTone.onDeep` | `fixed/pose` | `fixed/step-empty` | Home header |

## Why
- **The brand shape.** The logo is a staircase; progress is drawn the same way.
- **Steps stretch** (`Expanded`) to the width they get; heights use `.h`.
- **Steps rise from the start side**, so from the right in Arabic.
- **One label for the whole thing** ("4 of 7 days"), not seven bars for the screen reader.

### `lib/core/design_system/widgets/display/step_bars.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_sizes.dart';

/// Where the step bars are drawn.
enum StepBarsTone {
  /// On a white card: `brand/primary` and `border/hairline`.
  normal,

  /// On the `brand/deep` header: `fixed/pose` and `fixed/step-empty`.
  onDeep,
}

/// Figma `Step bars`, the signature of Khatwa: seven rising steps,
/// one per day of the week. Bar heights go from 12 to 36.
///
/// A [Row] turns around by itself in Arabic, so the steps rise from
/// right to left with no extra code.
class StepBars extends StatelessWidget {
  const StepBars({
    required this.filled,
    required this.semanticLabel,
    super.key,
    this.tone = StepBarsTone.normal,
  }) : assert(filled >= 0 && filled <= stepCount);

  static const int stepCount = 7;

  /// How many steps are done, 0 to 7.
  final int filled;

  /// What a screen reader says, such as "3 of 7 days".
  final String semanticLabel;
  final StepBarsTone tone;

  /// Height of step [index] (1 to 7): 12, 16, 20 ... 36.
  static double heightOf(int index) => AppSizes.h8 + index * AppSizes.h4;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (fill, empty) = switch (tone) {
      StepBarsTone.normal => (c.brandPrimary, c.borderHairline),
      StepBarsTone.onDeep => (c.fixedPose, c.fixedStepEmpty),
    };

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        height: AppSizes.h44, // Figma frame: 36 + 8 headroom
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: AppSizes.w8,
          children: [
            for (var i = 1; i <= stepCount; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: AppMotion.of(context),
                  curve: AppMotion.curve,
                  height: heightOf(i),
                  decoration: BoxDecoration(
                    color: i <= filled ? fill : empty,
                    borderRadius: AppSizes.borderRadiusXs,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
```

## Usage

```dart
StepBars(
  filled: week.activeDays,
  semanticLabel: context.l10n.stepsOfSeven(week.activeDays),
  tone: StepBarsTone.onDeep,
)
```
