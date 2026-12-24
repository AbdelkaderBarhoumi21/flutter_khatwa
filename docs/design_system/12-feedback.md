# 12. Feedback: banners, states and loading

Figma has a **State coverage** frame: every feature has a loading, an empty and an error state. These three widgets draw them all.

| State | Widget |
|---|---|
| Loading | `SkeletonCard` |
| Empty | `StateMessage(kind: StateMessageKind.empty)` |
| Error | `FailureView`, which uses `StateMessage` ([architecture/04](../architecture/04-errors-and-localization.md)) |
| A note at the top of a screen | `AppBanner` |

## `AppBanner` (Figma: Banner)

A tinted box: icon 20, title Label 15, message Caption 12, radius 16, padding 16 × 12. An error banner is a live region, so screen readers announce it.

`lib/core/design_system/widgets/feedback/app_banner.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';
import '../display/status_chip.dart';

/// Figma `Banner`: a tinted box with an icon, a title and a message.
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
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s16,
          vertical: AppSpace.s12,
        ),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: AppRadius.mdAll,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.s12,
          children: [
            AppIcon(
              icon ?? _defaultIcon,
              size: AppIconSize.s20,
              color: palette.foreground,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpace.s2,
                children: [
                  Text(
                    title,
                    style: AppTypography.label15.copyWith(color: c.textPrimary),
                  ),
                  Text(
                    message,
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

## `StateMessage` (Figma: State message)

An icon tile (88, radius 32), Title 24, Body 14 and up to two buttons, centered.

| Kind | Tile | Icon |
|---|---|---|
| `empty` | `bg/surface` | `text/secondary` |
| `warning` | `status/warn-tint` | `status/warn` |
| `error` | `status/error-tint` | `status/error` |

`lib/core/design_system/widgets/feedback/state_message.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

/// Figma State message `Kind`.
enum StateMessageKind {
  /// Nothing to show yet. Grey tile.
  empty,

  /// Something needs attention (offline, permission). Amber tile.
  warning,

  /// Something failed. Red tile.
  error,
}

/// Figma `State message`: the empty, warning and error screens.
///
/// An icon tile (88, radius 32), a Title 24, a Body 14 message and up
/// to two buttons. Every list screen uses it for its empty state, and
/// `FailureView` uses it for errors.
class StateMessage extends StatelessWidget {
  const StateMessage({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
    this.kind = StateMessageKind.empty,
    this.actions = const [],
  });

  final IconData icon;
  final String title;
  final String message;
  final StateMessageKind kind;

  /// Usually one [AppButton], at most two.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (tile, iconColor) = switch (kind) {
      StateMessageKind.empty => (c.bgSurface, c.textSecondary),
      StateMessageKind.warning => (c.statusWarnTint, c.statusWarn),
      StateMessageKind.error => (c.statusErrorTint, c.statusError),
    };

    return Semantics(
      container: true,
      liveRegion: kind == StateMessageKind.error,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSize.s88,
            height: AppSize.s88,
            decoration: BoxDecoration(
              color: tile,
              borderRadius: AppRadius.xlAll,
            ),
            child: Center(
              child: AppIcon(icon, size: AppIconSize.s40, color: iconColor),
            ),
          ),
          const SizedBox(height: AppSpace.s24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.title24.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: AppSpace.s8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.body14.copyWith(color: c.textSecondary),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpace.s12,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}
```

## `SkeletonCard` (Figma: Skeleton card)

Figma: *Shown while content loads. Same size as the real card so nothing jumps.* Grey blocks (`border/hairline`) that pulse gently, and stay still when animations are off.

`lib/core/design_system/widgets/feedback/skeleton_card.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';

/// Figma Skeleton card `Kind`.
enum SkeletonKind {
  /// Same size as `CoachCard`.
  coach,

  /// Same size as `AppListRow`.
  row,
}

/// Figma `Skeleton card`: shown while content loads. Same size as the
/// real card, so nothing jumps when the data arrives.
///
/// It pulses gently, and stays still when animations are off.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key, this.kind = SkeletonKind.coach});

  final SkeletonKind kind;

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.pulse,
    lowerBound: 0.5,
    upperBound: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final content = switch (widget.kind) {
      SkeletonKind.coach => const _CoachShape(),
      SkeletonKind.row => const _RowShape(),
    };

    return Semantics(
      excludeSemantics: true,
      child: FadeTransition(
        opacity: _pulse,
        child: widget.kind == SkeletonKind.coach
            ? Container(
                padding: const EdgeInsets.all(AppSpace.s16),
                decoration: BoxDecoration(
                  color: c.bgRaised,
                  borderRadius: AppRadius.lgAll,
                  border: Border.all(color: c.borderHairline),
                ),
                child: content,
              )
            : content,
      ),
    );
  }
}

/// A grey block. [width] null means "fill the space".
class _Block extends StatelessWidget {
  const _Block({
    required this.height,
    this.width,
    this.radius = AppRadius.xsAll,
  });

  final double height;
  final double? width;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.borderHairline,
        borderRadius: radius,
      ),
    );
  }
}

class _CoachShape extends StatelessWidget {
  const _CoachShape();

  @override
  Widget build(BuildContext context) {
    return const Row(
      spacing: AppSpace.s12,
      children: [
        _Block(
          width: AppSize.s56,
          height: AppSize.s56,
          radius: AppRadius.fullAll,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.s8,
            children: [
              _Block(width: AppSize.s144, height: AppSize.s16),
              _Block(width: AppSize.s96, height: AppSize.s12),
              _Block(width: AppSize.s72, height: AppSize.s12),
            ],
          ),
        ),
        _Block(width: AppSize.s48, height: AppSize.s24),
      ],
    );
  }
}

class _RowShape extends StatelessWidget {
  const _RowShape();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpace.s12),
      child: Row(
        spacing: AppSpace.s12,
        children: [
          _Block(width: AppSize.s24, height: AppSize.s24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.s8,
              children: [
                _Block(width: AppSize.s144, height: AppSize.s16),
                _Block(width: AppSize.s96, height: AppSize.s12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

Show as many skeletons as fit the screen, usually 3 to 5:

```dart
_ => Column(
  spacing: AppSpace.s12,
  children: List.generate(4, (_) => const SkeletonCard()),
),
```
