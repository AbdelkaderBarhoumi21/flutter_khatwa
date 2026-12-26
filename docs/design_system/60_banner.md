# 60. Banner

Figma (Feedback): *Neutral card. Only the round icon carries the status color, so a banner informs without shouting. Always one short title and one line of text.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/feedback/app_banner.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Card | `bg/raised`, radius 20, 1 px `border/hairline` inside, no shadow | `c.bgRaised`, `AppSizes.borderRadiusLg`, `Border.all(color: c.borderHairline, width: AppSizes.stroke1)` |
| Padding | 16 × 12 | `AppSizes.w16`, `AppSizes.h12` |
| Icon circle | 40, status tint | `AppSizes.iconTile`, `tone.palette(c).background` |
| Icon | 20, status color | `AppSizes.icon20`, `tone.palette(c).foreground` |
| Gap | 12 | `AppSizes.w12` |
| Title | Label 15, one line | `AppTypography.label15`, `maxLines: 1` |
| Message | Caption 12, `text/secondary`, one line | `AppTypography.caption12`, `maxLines: 1` |

| Tone | Default icon |
|---|---|
| `StatusTone.info` | `AppIcons.info` |
| `StatusTone.warn` | `AppIcons.warning` |
| `StatusTone.error` | `AppIcons.error` |
| `StatusTone.ok` | `AppIcons.check` |

## Why
- **Neutral card, colored icon.** A full red box makes every note look like an alarm. Only the small circle carries the color.
- **A hairline, not a shadow.** A banner sits inside the page, between other content; a shadow would make it look like it floats above it. The border keeps it flat and quiet.
- **One title, one line.** Long text goes to a screen, not a banner; `maxLines: 1` enforces it.
- **Error banners are live regions**, so screen readers announce them when they appear.
- **Reuses `StatusTone`** from the Status chip (doc 54).

### `lib/core/design_system/widgets/feedback/app_banner.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';
import '../display/status_chip.dart';

/// Figma `Banner`: a neutral card. Only the round icon carries the
/// status color, so a banner informs without shouting.
///
/// Always one short title and one line of text.
/// States: info, warn, error, ok. Example: "You are offline".
class AppBanner extends StatelessWidget {
  const AppBanner({
    required this.title,
    required this.message,
    super.key,
    this.tone = StatusTone.info,
    this.icon,
  });

  final String title;
  final String message;

  /// Only [StatusTone.info], `warn`, `error` and `ok` are in the design.
  final StatusTone tone;

  /// Defaults to the icon of the tone.
  final IconData? icon;

  IconData get _defaultIcon => switch (tone) {
    StatusTone.ok => AppIcons.check,
    StatusTone.warn => AppIcons.warning,
    StatusTone.error => AppIcons.error,
    StatusTone.info || StatusTone.neutral => AppIcons.info,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final palette = tone.palette(c);

    return Semantics(
      container: true,
      liveRegion: tone == StatusTone.error,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.w16,
          vertical: AppSizes.h12,
        ),
        decoration: BoxDecoration(
          color: c.bgRaised,
          borderRadius: AppSizes.borderRadiusLg,
          border: Border.all(
            color: c.borderHairline,
            width: AppSizes.stroke1,
          ),
        ),
        child: Row(
          spacing: AppSizes.w12,
          children: [
            // The only colored part: a tinted circle with the icon.
            Container(
              width: AppSizes.iconTile,
              height: AppSizes.iconTile,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.background,
                shape: BoxShape.circle,
              ),
              child: AppIcon(
                icon ?? _defaultIcon,
                size: AppSizes.icon20,
                color: palette.foreground,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSizes.h2,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label15.copyWith(color: c.textPrimary),
                  ),
                  Text(
                    message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption12.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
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
if (isOffline)
  AppBanner(
    title: l10n.offlineTitle,
    message: l10n.offlineMessage,
    tone: StatusTone.warn,
    icon: AppIcons.offline,
  ),
```
