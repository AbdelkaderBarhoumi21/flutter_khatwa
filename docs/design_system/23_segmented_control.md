# 23. Segmented control

Figma (Actions): *Two or three choices on one line. Use it to switch views, not to submit.* 10 variants.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/inputs/app_segmented.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Height | 44 | `AppSizes.segmentedHeight` |
| Track | `bg/surface`, radius full, padding 4 | `c.bgSurface`, `AppSizes.r4` |
| Selected pill | `bg/selected`, radius full, Shadow/Card | `c.bgSelected`, `AppShadows.card` |
| Text | Label 13; selected `text/primary`, other `text/secondary` | `AppTypography.label13` |
| Options | 2 or 3 | `options` list |

## Why
- **Generic `<T>`.** Options carry their own value (an enum), so no index math in screens.
- **The pill slides** (`AnimatedAlign` with `AppMotion.normal`), and in Arabic it slides from the right.
- **Not a submit.** Changing a segment changes the view at once.

### `lib/core/design_system/widgets/inputs/app_segmented.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_shadows.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// One option of [AppSegmented].
@immutable
class SegmentOption<T> {
  const SegmentOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Figma `Segmented control`: 2 or 3 options in a `bg/surface` pill
/// (height 44, padding 4). The selected one is a `bg/selected` pill
/// that slides to its place.
///
/// Generic: `AppSegmented<SessionKind>` for Video / At your place.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  }) : assert(options.length >= 2 && options.length <= 3);

  final List<SegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final count = options.length;
    final index = options.indexWhere((o) => o.value == selected);
    // -1 is the start side, 1 the end side.
    final x = count == 1 ? 0.0 : -1 + 2 * index / (count - 1);

    return Container(
      height: AppSizes.segmentedHeight,
      padding: EdgeInsets.all(AppSizes.r4),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: AppSizes.borderRadiusFull,
      ),
      child: Stack(
        children: [
          if (index >= 0)
            AnimatedAlign(
              duration: AppMotion.of(context),
              curve: AppMotion.curve,
              alignment: AlignmentDirectional(x, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / count,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.bgSelected,
                    borderRadius: AppSizes.borderRadiusFull,
                    boxShadow: AppShadows.card,
                  ),
                ),
              ),
            ),
          Row(
            children: [
              for (final option in options)
                Expanded(
                  child: _Segment(
                    label: option.label,
                    selected: option.value == selected,
                    onTap: () => onChanged(option.value),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.of(context, AppMotion.fast),
            style: AppTypography.label13.copyWith(
              color: selected ? c.textPrimary : c.textSecondary,
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}
```

## Usage

```dart
AppSegmented<SessionKind>(
  selected: kind,
  onChanged: controller.setKind,
  options: [
    SegmentOption(value: SessionKind.video, label: l10n.video),
    SegmentOption(value: SessionKind.home, label: l10n.atYourPlace),
  ],
)
```
