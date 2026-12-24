# 42. Bottom nav

Figma (Navigation): *Floating bar, 66 high, radius 32. The active tab grows into a pill (AnimatedContainer in Flutter).*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/navigation/app_bottom_nav.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Bar | height 66, radius 32, padding 8 | `AppSizes.navBarHeight`, `AppSizes.borderRadiusXl`, `AppSizes.r8` |
| Bar color | `bg/raised`, 1 px `border/hairline`, Shadow/Floating | `c.bgRaised`, `AppShadows.floating` |
| Side margin | 24 | `AppSizes.screenPadding` |
| Bottom margin | 8 above the home indicator | `SafeArea(minimum: ...h8)` |
| Active tab | pill 50 high, `brand/primary`, padding 16, icon 24 + Label 13 | `AppSizes.navItemHeight`, `AppSizes.w16` |
| Other tabs | icon 24 only, `text/muted`, padding 12 | `AppSizes.w12` |
| Tabs | Home, Train, Map, Coaches, Me | `AppNavItem` |

## Why
- **The active pill animates** with `AnimatedContainer` and `AppMotion.normal`, as the Figma note says.
- **Labels show only on the active tab**, but every tab has a semantics label, so screen readers read all five.
- **It knows nothing about routes.** It gets `currentIndex` and calls `onSelected`; `MainShell` connects it to go_router (architecture/05).

### `lib/core/design_system/widgets/navigation/app_bottom_nav.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_shadows.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// One tab of [AppBottomNav].
@immutable
class AppNavItem {
  const AppNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Figma `Bottom nav`: a floating pill, height 66, radius 32,
/// `bg/raised` with a hairline border and the floating shadow.
///
/// The current tab grows into a green pill (height 50) with its label.
/// The others show only the icon.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.items,
    required this.currentIndex,
    required this.onSelected,
    super.key,
  }) : assert(items.length >= 2 && items.length <= 5);

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: AppSizes.h8),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
        child: Container(
          height: AppSizes.navBarHeight,
          padding: EdgeInsets.all(AppSizes.r8),
          decoration: BoxDecoration(
            color: c.bgRaised,
            borderRadius: AppSizes.borderRadiusXl,
            border: Border.all(color: c.borderHairline),
            boxShadow: AppShadows.floating,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < items.length; i++)
                _NavButton(
                  item: items[i],
                  selected: i == currentIndex,
                  onTap: () => onSelected(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.brandOnPrimary : c.textMuted;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.of(context),
          curve: AppMotion.curve,
          height: AppSizes.navItemHeight,
          constraints: BoxConstraints(minWidth: AppSizes.w48),
          padding: EdgeInsets.symmetric(
            horizontal: selected ? AppSizes.w16 : AppSizes.w12,
          ),
          decoration: BoxDecoration(
            color: selected ? c.brandPrimary : Colors.transparent,
            borderRadius: AppSizes.borderRadiusFull,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSizes.w8,
            children: [
              AppIcon(item.icon, size: AppSizes.icon24, color: color),
              if (selected)
                Text(
                  item.label,
                  maxLines: 1,
                  style: AppTypography.label13.copyWith(color: color),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## Usage

```dart
Scaffold(
  extendBody: true,               // content scrolls under the floating bar
  body: navigationShell,
  bottomNavigationBar: AppBottomNav(
    currentIndex: navigationShell.currentIndex,
    onSelected: navigationShell.goBranch,
    items: [
      AppNavItem(icon: AppIcons.home, label: l10n.navHome),
      AppNavItem(icon: AppIcons.train, label: l10n.navTrain),
      AppNavItem(icon: AppIcons.map, label: l10n.navMap),
      AppNavItem(icon: AppIcons.coaches, label: l10n.navCoaches),
      AppNavItem(icon: AppIcons.me, label: l10n.navMe),
    ],
  ),
)
```
