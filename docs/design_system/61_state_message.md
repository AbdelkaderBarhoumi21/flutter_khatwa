# 61. State message

Figma (Feedback): *One layout for every empty and error screen. Say what happened, then what to do next. Buttons go in the screen footer.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/feedback/state_message.dart` | new |
| `lib/core/error/failure_view.dart` | uses it, with the button in the footer ([architecture/04](../architecture/04-errors-and-localization.md)) |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Icon box | 88 | `AppSizes.r88` |
| Icon | 40 | `AppSizes.icon40` |
| Tile radius (warning, error) | 32 | `AppSizes.borderRadiusXl` |
| Gap icon to title | 24 | `AppSizes.h24` |
| Title | Title 24, centered | `AppTypography.title24` |
| Gap title to message | 8 | `AppSizes.h8` |
| Message | Body 14, `text/secondary`, centered | `AppTypography.body14` |
| Side padding | 24 | `AppSizes.screenPadding` |

| Kind | Tile | Icon |
|---|---|---|
| `StateMessageKind.empty` | none | `text/muted` |
| `StateMessageKind.warning` | `status/warn-tint` | `status/warn` |
| `StateMessageKind.error` | `status/error-tint` | `status/error` |

## Figma: State coverage

The Documentation page has a **State coverage** table: every feature has a loading, an empty and an error state. In Riverpod those are the loading, data (empty list) and error cases of `AsyncValue`.

| Feature | Loading | Empty | Error |
|---|---|---|---|
| Home | Home loading | No sessions | Offline, Update needed |
| Sign in and unlock | Button turns grey while sending | not needed | Wrong code, Face ID failed |
| Coaches | Coaches loading, Coach profile loading | No coaches found | Coaches did not load |
| Booking and payment | Payment processing, Payment pending | No saved card, No invoices | Payment failed, Time taken, Time ran out |
| Khatwa Plus | Plans loading | Nothing to restore | Plans did not load, Plus payment problem |
| Sessions and calls | List loading, Call connecting | No sessions, No messages | Call dropped, Microphone off |
| Workouts | List loading | No workouts yet | Camera off |
| Food scan | Reading label | No food today | Product not found, Label not readable |
| Assistant | Assistant thinking | Suggested in the input field | Assistant failed |
| Map and runs | Map loading, Downloading map | No offline maps | Location off, GPS lost, Download failed |
| NFC | Gym check-in waits for the tag | not needed | Tag not read, NFC not available, No gym pass |
| Links | List loading | not needed | Link expired |
| Sync and reminders | Syncing | No reminders | Sync failed |
| Notifications | List loading | No notifications | Offline |
| Me | Me loading | not needed | Offline |

Loading uses `SkeletonCard` (doc 62), `ProgressLine` (doc 51) or a button's `isLoading`. Empty uses `StateMessage(kind: empty)`. Error uses `FailureView`.

## Why
- **No buttons inside.** Buttons go in the screen footer, so the main action is always in the same place, under the thumb.
- **Empty is calm.** No colored tile: an empty list is not a problem.
- **Errors are live regions**, so screen readers announce them.

### `lib/core/design_system/widgets/feedback/state_message.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// Figma State message `Kind`.
enum StateMessageKind {
  /// Nothing to show yet. Grey icon, no tile.
  empty,

  /// Something needs attention (offline, permission). Amber tile.
  warning,

  /// Something failed. Red tile.
  error,
}

/// Figma `State message`: one layout for every empty and error screen.
///
/// Say what happened (Title 24), then what to do next (Body 14).
/// It has no buttons: buttons go in the screen footer, so they sit
/// in the same place on every screen. `FailureView` shows how.
class StateMessage extends StatelessWidget {
  const StateMessage({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
    this.kind = StateMessageKind.empty,
  });

  final IconData icon;
  final String title;
  final String message;
  final StateMessageKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    // Empty states stay calm: the icon has no tile behind it.
    final (Color? tile, Color iconColor) = switch (kind) {
      StateMessageKind.empty => (null, c.textMuted),
      StateMessageKind.warning => (c.statusWarnTint, c.statusWarn),
      StateMessageKind.error => (c.statusErrorTint, c.statusError),
    };

    return Semantics(
      container: true,
      liveRegion: kind == StateMessageKind.error,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.r88,
              height: AppSizes.r88,
              alignment: Alignment.center,
              decoration: tile == null
                  ? null
                  : BoxDecoration(
                      color: tile,
                      borderRadius: AppSizes.borderRadiusXl,
                    ),
              child: AppIcon(icon, size: AppSizes.icon40, color: iconColor),
            ),
            SizedBox(height: AppSizes.h24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.title24.copyWith(color: c.textPrimary),
            ),
            SizedBox(height: AppSizes.h8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body14.copyWith(color: c.textSecondary),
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
Scaffold(
  body: Center(
    child: StateMessage(
      icon: AppIcons.empty,
      title: l10n.noSessionsTitle,
      message: l10n.noSessionsMessage,
    ),
  ),
  bottomNavigationBar: SafeArea(
    minimum: EdgeInsets.fromLTRB(
      AppSizes.screenPadding, 0, AppSizes.screenPadding, AppSizes.h16,
    ),
    child: AppButton(
      label: l10n.findCoach,
      onPressed: () => context.go(AppRoutes.coaches),
      expand: true,
    ),
  ),
)
```
