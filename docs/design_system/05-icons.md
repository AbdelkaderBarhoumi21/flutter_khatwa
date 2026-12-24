# 05. Icons

Figma uses **Material Symbols Rounded** as a font, with five sizes: `Icon/16`, `Icon/20`, `Icon/24`, `Icon/40`, `Icon/64` (`AppIconSize` in [04](04-spacing-radius-sizes-shadows-motion.md)).

| Size | Used by |
|---|---|
| 16 | Status chip, rating star |
| 20 | Buttons, icon buttons, text fields, banners, chevrons |
| 24 | Bottom nav, list rows, call controls, bell |
| 40 | State message |
| 64 | Large empty illustrations |

## `AppIcons`: names by meaning

A screen writes `AppIcons.back`, not `Symbols.arrow_back_rounded`. If the designer changes the back arrow, one line changes.

`lib/core/design_system/icons/app_icons.dart`

```dart
import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Every icon the app uses, named by meaning, not by shape.
///
/// The design uses Material Symbols Rounded. If an icon changes in Figma,
/// you change one line here and the whole app follows.
abstract final class AppIcons {
  // Navigation
  static const IconData back = Symbols.arrow_back_rounded;
  static const IconData forward = Symbols.arrow_forward_rounded;
  static const IconData chevronEnd = Symbols.chevron_right_rounded;
  static const IconData close = Symbols.close_rounded;
  static const IconData more = Symbols.more_horiz_rounded;

  // Bottom navigation
  static const IconData home = Symbols.home_rounded;
  static const IconData train = Symbols.fitness_center_rounded;
  static const IconData map = Symbols.map_rounded;
  static const IconData coaches = Symbols.group_rounded;
  static const IconData me = Symbols.person_rounded;

  // Status
  static const IconData check = Symbols.check_circle_rounded;
  static const IconData info = Symbols.info_rounded;
  static const IconData warning = Symbols.warning_rounded;
  static const IconData error = Symbols.error_rounded;
  static const IconData offline = Symbols.cloud_off_rounded;
  static const IconData empty = Symbols.inbox_rounded;

  // Forms and choices
  static const IconData mail = Symbols.mail_rounded;
  static const IconData card = Symbols.credit_card_rounded;
  static const IconData radioOn = Symbols.radio_button_checked_rounded;
  static const IconData radioOff = Symbols.radio_button_unchecked_rounded;
  static const IconData search = Symbols.search_rounded;
  static const IconData note = Symbols.edit_note_rounded;

  // Actions
  static const IconData notifications = Symbols.notifications_rounded;
  static const IconData share = Symbols.share_rounded;
  static const IconData calendar = Symbols.calendar_month_rounded;
  static const IconData send = Symbols.arrow_upward_rounded;
  static const IconData star = Symbols.star_rounded;

  // Sessions and calls
  static const IconData video = Symbols.videocam_rounded;
  static const IconData videoOff = Symbols.videocam_off_rounded;
  static const IconData mic = Symbols.mic_rounded;
  static const IconData micOff = Symbols.mic_off_rounded;
  static const IconData callEnd = Symbols.call_end_rounded;
  static const IconData place = Symbols.location_on_rounded;
  static const IconData liveClass = Symbols.groups_rounded;

  /// Icons that point to a side. They turn around in Arabic.
  /// Play, clock, check and logos are not in this set.
  static final Set<IconData> directional = {back, forward, chevronEnd};
}
```

Need an icon that is not here? Search it on [Material Symbols](https://fonts.google.com/icons?icon.style=Rounded), add a line with a name by meaning, and add it to `directional` if it points to a side.

## `AppIcon`: the only way to draw an icon

It sets the Material Symbols axes the design uses (outlined, weight 400, optical size = icon size) and turns directional icons around in Arabic.

`lib/core/design_system/icons/app_icon.dart`

```dart
import 'package:flutter/material.dart';

import '../tokens/app_sizes.dart';
import 'app_icons.dart';

/// The only way the app draws an icon.
///
/// It sets the Material Symbols axes the design uses, and turns
/// directional icons around in right-to-left languages.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = AppIconSize.s24,
    this.color,
    this.filled = false,
    this.semanticLabel,
  });

  final IconData icon;
  final double size;

  /// Defaults to the surrounding [IconTheme] color.
  final Color? color;

  /// Material Symbols can be outlined (0) or filled (1).
  final bool filled;

  /// Give a label when the icon is alone and means something.
  /// Leave it empty when text next to it says the same.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget glyph = Icon(
      icon,
      size: size,
      color: color,
      fill: filled ? 1 : 0,
      weight: 400,
      grade: 0,
      opticalSize: size,
      semanticLabel: semanticLabel,
    );

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    if (isRtl && AppIcons.directional.contains(icon)) {
      return Transform.flip(flipX: true, child: glyph);
    }
    return glyph;
  }
}
```

```dart
AppIcon(AppIcons.back, size: AppIconSize.s20);            // flips in Arabic
AppIcon(AppIcons.star, size: AppIconSize.s16, filled: true, color: c.fixedStar);
AppIcon(AppIcons.offline, semanticLabel: l10n.offline);   // alone, so it needs a label
```
