# 62. Skeleton card

Figma (Feedback): *Shown while content loads. Same size as the real card so nothing jumps. Use a slow fade, no shimmer.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/feedback/skeleton_card.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Blocks | `border/hairline`, radius 6 | `c.borderHairline`, `AppSizes.borderRadiusXs` |
| Motion | slow fade, 900 ms, no shimmer | `AppMotion.pulse` |
| `SkeletonKind.coach` | the Coach card: photo 56, three lines, price block; card padding 16, radius 20 | same sizes as doc 56 |
| `SkeletonKind.row` | the List row: icon 24, two lines | same sizes as doc 50 |

## Why
- **Same size as the real card**, so nothing jumps when data arrives.
- **Fade, not shimmer.** Calmer, and cheaper to draw.
- **Stays still** when the phone asks for less motion (`AppMotion.of`).
- **Hidden from screen readers** (`excludeSemantics`). Put one "Loading" label on the list in the screen instead of reading grey blocks.

### `lib/core/design_system/widgets/feedback/skeleton_card.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_sizes.dart';

/// Figma Skeleton card `Kind`.
enum SkeletonKind {
  /// Same size as `CoachCard`.
  coach,

  /// Same size as `AppListRow`.
  row,
}

/// Figma `Skeleton card`: shown while content loads. Same size as the
/// real card, so nothing jumps when the data arrives.
///
/// It pulses gently, and stays still when animations are off.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key, this.kind = SkeletonKind.coach});

  final SkeletonKind kind;

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.pulse,
    lowerBound: 0.5,
    upperBound: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final content = switch (widget.kind) {
      SkeletonKind.coach => const _CoachShape(),
      SkeletonKind.row => const _RowShape(),
    };

    return Semantics(
      excludeSemantics: true,
      child: FadeTransition(
        opacity: _pulse,
        child: widget.kind == SkeletonKind.coach
            ? Container(
                padding: EdgeInsets.all(AppSizes.r16),
                decoration: BoxDecoration(
                  color: c.bgRaised,
                  borderRadius: AppSizes.borderRadiusLg,
                  border: Border.all(color: c.borderHairline),
                ),
                child: content,
              )
            : content,
      ),
    );
  }
}

/// A grey block. [width] null means "fill the space".
class _Block extends StatelessWidget {
  const _Block({required this.height, this.width, this.radius});

  final double height;
  final double? width;

  /// Defaults to `radius/xs` (6).
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.borderHairline,
        borderRadius: radius ?? AppSizes.borderRadiusXs,
      ),
    );
  }
}

class _CoachShape extends StatelessWidget {
  const _CoachShape();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSizes.w12,
      children: [
        _Block(
          width: AppSizes.r56,
          height: AppSizes.r56,
          radius: AppSizes.borderRadiusFull,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSizes.h8,
            children: [
              _Block(width: AppSizes.w144, height: AppSizes.h16),
              _Block(width: AppSizes.w96, height: AppSizes.h12),
              _Block(width: AppSizes.w72, height: AppSizes.h12),
            ],
          ),
        ),
        _Block(width: AppSizes.w48, height: AppSizes.h24),
      ],
    );
  }
}

class _RowShape extends StatelessWidget {
  const _RowShape();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSizes.h12),
      child: Row(
        spacing: AppSizes.w12,
        children: [
          _Block(width: AppSizes.r24, height: AppSizes.r24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSizes.h8,
              children: [
                _Block(width: AppSizes.w144, height: AppSizes.h16),
                _Block(width: AppSizes.w96, height: AppSizes.h12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

## Usage

```dart
switch (ref.watch(coachListProvider)) {
  AsyncValue(:final value?) when value.isEmpty => StateMessage(...),
  AsyncValue(:final value?) => CoachList(coaches: value),
  AsyncValue(error: final error?) => FailureView(failure: failureOf(error), onRetry: ...),
  _ => Column(
    spacing: AppSizes.h12,
    children: List.generate(4, (_) => const SkeletonCard()),
  ),
}
```
