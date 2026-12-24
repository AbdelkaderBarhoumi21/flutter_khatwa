# 09. Navigation and brand

## `KhatwaLogo` (Figma: Logo)

The step mark (SVG, see [01](01-setup-fonts-icons-assets.md)) and the word "khatwa" or "خطوة".

| Tone | Mark | Word | Where |
|---|---|---|---|
| `onLight` | `brand/primary` | `text/primary` | White screens |
| `onDeep` | `fixed/white` | `fixed/white` | Green header |

| Size | Mark | Word style | Where |
|---|---|---|---|
| `header` | 24 | Title 24 | Home app bar |
| `small` | 32 | Title 20 | Sign-in, sheets |
| `large` | 88 | Display 32 | Splash, welcome (`stacked: true`) |

`lib/core/design_system/widgets/brand/khatwa_logo.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

/// Where the logo sits. Decides its colors.
enum KhatwaLogoTone {
  /// On white or `bg/page`: green mark, dark text.
  onLight,

  /// On `brand/deep`: white mark and text.
  onDeep,
}

/// Size of the logo. Mark size and text style come from Figma.
enum KhatwaLogoSize {
  /// Home app bar: mark 24, Title 24.
  header(markSize: AppSize.s24, textStyle: AppTypography.title24),

  /// Sign-in and sheets: mark 32, Title 20.
  small(markSize: AppSize.s32, textStyle: AppTypography.title20),

  /// Splash and welcome: mark 88, Display 32.
  large(markSize: AppSize.s88, textStyle: AppTypography.display32);

  const KhatwaLogoSize({required this.markSize, required this.textStyle});

  final double markSize;
  final TextStyle textStyle;
}

/// Figma `Logo`: the step mark plus the word "khatwa" or "خطوة".
///
/// Export the mark from Figma as SVG to `assets/brand/khatwa_mark.svg`.
/// The word is text, so it follows the language: pass the localized
/// app name as [wordmark].
class KhatwaLogo extends StatelessWidget {
  const KhatwaLogo({
    required this.wordmark,
    super.key,
    this.tone = KhatwaLogoTone.onLight,
    this.size = KhatwaLogoSize.small,
    this.stacked = false,
  });

  static const String markAsset = 'assets/brand/khatwa_mark.svg';

  final String wordmark;
  final KhatwaLogoTone tone;
  final KhatwaLogoSize size;

  /// Mark above the word (splash) instead of beside it.
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (markColor, textColor) = switch (tone) {
      KhatwaLogoTone.onLight => (c.brandPrimary, c.textPrimary),
      KhatwaLogoTone.onDeep => (c.fixedWhite, c.fixedWhite),
    };

    final mark = SvgPicture.asset(
      markAsset,
      width: size.markSize,
      height: size.markSize,
      colorFilter: ColorFilter.mode(markColor, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
    final word = Text(
      wordmark,
      style: size.textStyle.copyWith(color: textColor),
    );

    return Semantics(
      label: wordmark,
      excludeSemantics: true,
      child: Flex(
        direction: stacked ? Axis.vertical : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        spacing: stacked ? AppSpace.s16 : AppSpace.s8,
        children: [mark, word],
      ),
    );
  }
}
```

## `AppTopBar` (Figma: App bar)

Height 48. A leading icon button (back or close), a centered Title 17, zero or one trailing action. An empty side keeps a 44 space, so the title stays centered.

`lib/core/design_system/widgets/navigation/app_top_bar.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_layout.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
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
  Size get preferredSize => const Size.fromHeight(AppHeight.appBar);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Widget slot(TopBarAction? a) {
      if (a == null) {
        // Keeps the title centered when one side is empty.
        return const SizedBox.square(dimension: AppHeight.iconButton);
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
        height: AppHeight.appBar,
        child: Padding(
          padding: AppLayout.screenInsets,
          child: Row(
            spacing: AppSpace.s12,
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

## `HomeAppBar` (Figma: Home app bar)

Logo, bell with an unread dot, and the profile photo.

| Style | Bell circle | Bell icon | Dot |
|---|---|---|---|
| `deep` | `brand/deep-raised` | `brand/on-deep` | `fixed/pose` |
| `light` | `bg/surface` | `text/primary` | `brand/primary` |

`lib/core/design_system/widgets/navigation/home_app_bar.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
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
      spacing: AppSpace.s12,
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
            dimension: AppSize.s40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(
                  AppIcons.notifications,
                  size: AppIconSize.s24,
                  color: foreground,
                ),
                if (hasUnread)
                  PositionedDirectional(
                    top: AppSpace.s8,
                    end: AppSpace.s8,
                    child: Container(
                      width: AppSize.s8,
                      height: AppSize.s8,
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

The Home header itself is a `Stack`: a `brand/deep` box 200 high with 32 bottom corners at the back (`BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl))`), the `HomeAppBar` and `StepBars(tone: StepBarsTone.onDeep)` on it, and the page content over the lower part.

## `AppBottomNav` (Figma: Bottom nav)

A floating pill: height 66, radius 32, padding 8, `bg/raised`, hairline border, floating shadow. The current tab grows into a green pill (height 50) with its label; the others show only the icon (24, `text/muted`).

`lib/core/design_system/widgets/navigation/app_bottom_nav.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_shadows.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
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
      minimum: const EdgeInsets.only(bottom: AppSpace.s8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s24),
        child: Container(
          height: AppHeight.navBar,
          padding: const EdgeInsets.all(AppSpace.s8),
          decoration: BoxDecoration(
            color: c.bgRaised,
            borderRadius: AppRadius.xlAll,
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
          height: AppHeight.navItem,
          constraints: const BoxConstraints(minWidth: AppSize.s48),
          padding: EdgeInsets.symmetric(
            horizontal: selected ? AppSpace.s16 : AppSpace.s12,
          ),
          decoration: BoxDecoration(
            color: selected ? c.brandPrimary : Colors.transparent,
            borderRadius: AppRadius.fullAll,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpace.s8,
            children: [
              AppIcon(item.icon, size: AppIconSize.s24, color: color),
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

It is used by `MainShell` with go_router's `StatefulShellRoute` ([architecture/05](../architecture/05-app-startup-router-and-shell.md)).
