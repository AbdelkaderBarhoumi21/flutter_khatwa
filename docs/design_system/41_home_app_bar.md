# 41. Home app bar

Figma (Navigation): *Deep sits in the green Home header, which stays pinned while the page scrolls. Light is for white backgrounds.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/navigation/home_app_bar.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Logo | `KhatwaLogo` header size | doc 11 |
| Bell | circle 40, icon 24 | `AppSizes.r40`, `AppSizes.icon24` |
| Unread dot | 8, 8 from top and end | `AppSizes.r8`, `AppSizes.h8`, `AppSizes.w8` |
| Photo | 40 | `PersonPhotoSize.small` |
| Gap | 12 | `AppSizes.w12` |

| Style | Logo tone | Bell circle | Bell icon | Dot |
|---|---|---|---|---|
| `HomeAppBarStyle.deep` | `onDeep` | `brand/deep-raised` | `brand/on-deep` | `fixed/pose` |
| `HomeAppBarStyle.light` | `onLight` | `bg/surface` | `text/primary` | `brand/primary` |

## Why
- **The unread dot is drawn, not a number.** Home stays calm; the count is on the notifications screen.
- **Labels for the bell and the photo** come in as parameters, for screen readers.

### `lib/core/design_system/widgets/navigation/home_app_bar.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../brand/khatwa_logo.dart';
import '../display/person_photo.dart';

/// Figma Home app bar `Style` property.
enum HomeAppBarStyle {
  /// On the green `brand/deep` header of Home.
  deep,

  /// On a white page.
  light,
}

/// Figma `Home app bar`: logo, notifications with an unread dot,
/// and the profile photo.
class HomeAppBar extends StatelessWidget {
  const HomeAppBar({
    required this.wordmark,
    required this.notificationsLabel,
    required this.profileLabel,
    required this.onNotifications,
    required this.onProfile,
    super.key,
    this.style = HomeAppBarStyle.deep,
    this.hasUnread = false,
    this.photo,
    this.initial = '',
  });

  final String wordmark;
  final String notificationsLabel;
  final String profileLabel;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;
  final HomeAppBarStyle style;
  final bool hasUnread;
  final ImageProvider? photo;

  /// First letter of the name, shown when there is no photo.
  final String initial;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDeep = style == HomeAppBarStyle.deep;

    return Row(
      spacing: AppSizes.w12,
      children: [
        KhatwaLogo(
          wordmark: wordmark,
          size: KhatwaLogoSize.header,
          tone: isDeep ? KhatwaLogoTone.onDeep : KhatwaLogoTone.onLight,
        ),
        const Spacer(),
        _BellButton(
          label: notificationsLabel,
          onPressed: onNotifications,
          hasUnread: hasUnread,
          background: isDeep ? c.brandDeepRaised : c.bgSurface,
          foreground: isDeep ? c.brandOnDeep : c.textPrimary,
          dotColor: isDeep ? c.fixedPose : c.brandPrimary,
        ),
        Semantics(
          button: true,
          label: profileLabel,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onProfile,
            child: PersonPhoto(
              image: photo,
              initial: initial,
              size: PersonPhotoSize.small,
            ),
          ),
        ),
      ],
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({
    required this.label,
    required this.onPressed,
    required this.hasUnread,
    required this.background,
    required this.foreground,
    required this.dotColor,
  });

  final String label;
  final VoidCallback onPressed;
  final bool hasUnread;
  final Color background;
  final Color foreground;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppSizes.r40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(
                  AppIcons.notifications,
                  size: AppSizes.icon24,
                  color: foreground,
                ),
                if (hasUnread)
                  PositionedDirectional(
                    top: AppSizes.h8,
                    end: AppSizes.w8,
                    child: Container(
                      width: AppSizes.r8,
                      height: AppSizes.r8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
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

## Usage: the Home header

The header is a `brand/deep` box with 32 bottom corners, pinned while the page scrolls. `HomeAppBar` and `StepBars` sit on it.

```dart
SliverPersistentHeader(
  pinned: true,
  delegate: HomeHeaderDelegate(              // in the home feature
    child: Container(
      padding: EdgeInsets.fromLTRB(
        AppSizes.screenPadding, AppSizes.h8,
        AppSizes.screenPadding, AppSizes.h24,
      ),
      decoration: BoxDecoration(
        color: context.colors.brandDeep,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppSizes.radiusXl),
        ),
      ),
      child: Column(
        spacing: AppSizes.h24,
        children: [
          HomeAppBar(
            wordmark: l10n.appName,
            notificationsLabel: l10n.notifications,
            profileLabel: l10n.profile,
            hasUnread: unread > 0,
            initial: user.name,
            onNotifications: () => context.push(AppRoutes.notifications),
            onProfile: () => context.go(AppRoutes.me),
          ),
          StepBars(
            filled: week.activeDays,
            semanticLabel: l10n.stepsOfSeven(week.activeDays),
            tone: StepBarsTone.onDeep,
          ),
        ],
      ),
    ),
  ),
)
```

Set white status bar icons on Home (doc 44).
