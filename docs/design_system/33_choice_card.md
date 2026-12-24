# 33. Choice card

Figma (Inputs): *Payment methods, plans, languages and goals.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/inputs/choice_card.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Card | `bg/raised`, radius 20, padding 16 | `AppSizes.borderRadiusLg`, `AppSizes.r16` |
| Icon tile | 40, radius 12, icon 20 | `AppSizes.iconTile`, `AppSizes.borderRadiusSm`, `AppSizes.icon20` |
| Gap | 12 | `AppSizes.w12` |
| Title | Label 15 | `AppTypography.label15` |
| Detail | Caption 12, `text/secondary` | `AppTypography.caption12` |
| Value (price) | Label 15 | `AppTypography.label15` |
| Radio | 24 | `AppSizes.icon24` |

| | Not selected | Selected |
|---|---|---|
| Outline | 1 px `border/hairline` | 2 px `brand/primary` |
| Icon tile | `bg/surface`, `text/secondary` | `brand/tint`, `brand/on-tint` |
| Radio | empty, `border/strong` | filled, `brand/primary` |

## Why
- **The whole card is one tap area** with radio semantics (`inMutuallyExclusiveGroup`), so screen readers say "1 of 3, selected".
- **Stateless.** The screen keeps which card is selected.

### `lib/core/design_system/widgets/inputs/choice_card.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// Figma `Choice card`: payment methods, plans, languages and goals.
///
/// `bg/raised`, radius 20, padding 16. An icon tile (40, radius 12),
/// title and detail, an optional value, and a radio at the end.
/// Selected: green outline, tint tile, filled radio.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    required this.title,
    required this.selected,
    required this.onTap,
    super.key,
    this.icon,
    this.subtitle,
    this.value,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? subtitle;

  /// Shown before the radio, such as a price "150 TND".
  final String? value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: c.bgRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppSizes.borderRadiusLg,
          side: BorderSide(
            color: selected ? c.brandPrimary : c.borderHairline,
            width: selected ? AppSizes.stroke2 : AppSizes.stroke1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(AppSizes.r16),
            child: Row(
              spacing: AppSizes.w12,
              children: [
                if (icon != null)
                  AnimatedContainer(
                    duration: AppMotion.of(context, AppMotion.fast),
                    width: AppSizes.iconTile,
                    height: AppSizes.iconTile,
                    decoration: BoxDecoration(
                      color: selected ? c.brandTint : c.bgSurface,
                      borderRadius: AppSizes.borderRadiusSm,
                    ),
                    child: Center(
                      child: AppIcon(
                        icon!,
                        size: AppSizes.icon20,
                        color: selected ? c.brandOnTint : c.textSecondary,
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTypography.label15.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AppTypography.caption12.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (value != null)
                  Text(
                    value!,
                    style: AppTypography.label15.copyWith(color: c.textPrimary),
                  ),
                AppIcon(
                  selected ? AppIcons.radioOn : AppIcons.radioOff,
                  size: AppSizes.icon24,
                  color: selected ? c.brandPrimary : c.borderStrong,
                ),
              ],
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
Column(
  spacing: AppSizes.h12,
  children: [
    for (final plan in plans)
      ChoiceCard(
        icon: AppIcons.star,
        title: plan.name,
        subtitle: plan.detail,
        value: plan.price,
        selected: plan.id == selectedId,
        onTap: () => controller.select(plan.id),
      ),
  ],
)
```
