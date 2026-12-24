# 22. Filter chip

Figma (Actions): *36 high. In Flutter keep a 48 px tap area around it.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/inputs/app_filter_chip.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Height | 36 | `AppSizes.filterChipHeight` |
| Tap area | 48 | `AppSizes.minTapTarget` |
| Side padding | 16 | `AppSizes.w16` |
| Radius | full | `AppSizes.borderRadiusFull` |
| Text | Label 13 | `AppTypography.label13` |

| Selected | Background | Text |
|---|---|---|
| yes | `brand/primary` | `brand/on-primary` |
| no | `bg/surface` | `text/secondary` |

## Why
- **The drawing is 36, the tap area is 48**, as Android asks.
- **Color change is animated** with `AppMotion.fast`.
- **Semantics `selected`** so screen readers say "selected".

### `lib/core/design_system/widgets/inputs/app_filter_chip.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// Figma `Filter chip`: height 36, padding 16, radius full, Label 13.
/// Selected: `brand/primary`. Not selected: `bg/surface`.
///
/// The drawing is 36 high but the tap area is 48, as Android asks.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final background = selected ? c.brandPrimary : c.bgSurface;
    final foreground = selected ? c.brandOnPrimary : c.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(!selected),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppSizes.minTapTarget),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              constraints: BoxConstraints(minHeight: AppSizes.filterChipHeight),
              padding: EdgeInsets.symmetric(horizontal: AppSizes.w16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: background,
                borderRadius: AppSizes.borderRadiusFull,
              ),
              child: Text(
                label,
                style: AppTypography.label13.copyWith(color: foreground),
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
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
  child: Row(
    spacing: AppSizes.w8,
    children: [
      for (final sport in Sport.values)
        AppFilterChip(
          label: sport.label(l10n),
          selected: filter == sport,
          onSelected: (_) => controller.setSport(sport),
        ),
    ],
  ),
)
```
