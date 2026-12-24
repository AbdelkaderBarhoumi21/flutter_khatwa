# 40. App bar

Figma (Navigation): *Title in the centre, back on the start side, one action at most.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/navigation/app_top_bar.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Height | 48 | `AppSizes.appBarHeight` |
| Side padding | 24 | `AppSizes.screenPadding` |
| Leading | icon button 44, back or close | `TopBarAction` → `AppIconButton` |
| Title | Title 17, centered | `AppTypography.title17` |
| Trailing | none or one action | `action` |
| Gap | 12 | `AppSizes.w12` |

## Why
- **One action at most**, so the title has room in Arabic and English.
- **An empty side keeps a 44 space**, so the title stays centered.
- **`TopBarAction` is a small value class** (icon, tooltip, callback): screens cannot put any widget there, so every app bar looks the same.
- **Implements `PreferredSizeWidget`**, so it goes straight into `Scaffold.appBar`.
- **The back icon flips** in Arabic and sits on the right.

### `lib/core/design_system/widgets/navigation/app_top_bar.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';
import '../buttons/app_icon_button.dart';

/// One action button of [AppTopBar].
@immutable
class TopBarAction {
  const TopBarAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
}

/// Figma `App bar`: height 48, a leading icon button (back or close),
/// a centered Title 17, and zero or one trailing action.
///
/// Use it as `Scaffold.appBar`.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({required this.title, super.key, this.leading, this.action});

  final String title;

  /// Usually back or close. Null shows nothing.
  final TopBarAction? leading;

  /// The one trailing action (Figma `Trailing = Action`).
  final TopBarAction? action;

  @override
  Size get preferredSize => Size.fromHeight(AppSizes.appBarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Widget slot(TopBarAction? a) {
      if (a == null) {
        // Keeps the title centered when one side is empty.
        return SizedBox.square(dimension: AppSizes.iconButton);
      }
      return AppIconButton(
        icon: a.icon,
        tooltip: a.tooltip,
        onPressed: a.onPressed,
      );
    }

    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: AppSizes.appBarHeight,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
          child: Row(
            spacing: AppSizes.w12,
            children: [
              slot(leading),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title17.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
              slot(action),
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
  appBar: AppTopBar(
    title: l10n.coachTitle,
    leading: TopBarAction(
      icon: AppIcons.back,
      tooltip: l10n.back,
      onPressed: () => context.pop(),
    ),
    action: TopBarAction(
      icon: AppIcons.share,
      tooltip: l10n.share,
      onPressed: shareCoach,
    ),
  ),
)
```
