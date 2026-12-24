# 11. Display

## `PersonAvatar` and `PersonPhoto` (Figma: Avatar, Photo)

Sizes 40, 56 and 88. Without a photo (or if it fails to load), the first letter of the name shows in a circle.

| Size | Letter style | Used in |
|---|---|---|
| `small` 40 | Label 15 | App bars, chat |
| `medium` 56 | Title 20 | Coach card, lists |
| `large` 88 | Display 32 | Profile, coach page |

| Avatar tone | Circle | Letter |
|---|---|---|
| `tint` | `brand/tint` | `brand/on-tint` |
| `deep` | `brand/deep` | `fixed/white` |

`lib/core/design_system/widgets/display/person_photo.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// Photo and avatar sizes of Figma: 40, 56 and 88.
enum PersonPhotoSize {
  /// App bars, chat.
  small(AppSize.s40, AppTypography.label15),

  /// Coach card, lists.
  medium(AppSize.s56, AppTypography.title20),

  /// Profile and coach header.
  large(AppSize.s88, AppTypography.display32);

  const PersonPhotoSize(this.dimension, this.initialStyle);

  final double dimension;

  /// Text style of the letter when there is no photo.
  final TextStyle initialStyle;
}

/// Figma `Avatar` tone.
enum AvatarTone {
  /// `brand/tint` circle, `brand/on-tint` letter.
  tint,

  /// `brand/deep` circle, white letter.
  deep,
}

/// Figma `Avatar`: a circle with the first letter of the name.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    required this.initial,
    super.key,
    this.size = PersonPhotoSize.medium,
    this.tone = AvatarTone.tint,
  });

  final String initial;
  final PersonPhotoSize size;
  final AvatarTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground) = switch (tone) {
      AvatarTone.tint => (c.brandTint, c.brandOnTint),
      AvatarTone.deep => (c.brandDeep, c.fixedWhite),
    };

    return Container(
      width: size.dimension,
      height: size.dimension,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        initial.characters.take(1).toString().toUpperCase(),
        style: size.initialStyle.copyWith(color: foreground),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}

/// Figma `Photo`: a round photo. Falls back to [PersonAvatar] when
/// there is no image or it fails to load.
class PersonPhoto extends StatelessWidget {
  const PersonPhoto({
    required this.image,
    required this.initial,
    super.key,
    this.size = PersonPhotoSize.medium,
  });

  final ImageProvider? image;
  final String initial;
  final PersonPhotoSize size;

  @override
  Widget build(BuildContext context) {
    final fallback = PersonAvatar(initial: initial, size: size);
    final provider = image;
    if (provider == null) return fallback;

    return ClipOval(
      child: Image(
        image: provider,
        width: size.dimension,
        height: size.dimension,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
```

For photos from the network, pass `NetworkImage(url)`, or `CachedNetworkImageProvider(url)` from [cached_network_image](https://pub.dev/packages/cached_network_image) when lists get long.

## `StatusChip` (Figma: Status chip)

Height 28, padding 8, icon 16, Label 13. `StatusTone` is also used by `AppBanner`, so status colors are defined once.

| Tone | Background | Text and icon |
|---|---|---|
| `ok` | `status/ok-tint` | `status/ok` |
| `warn` | `status/warn-tint` | `status/warn` |
| `error` | `status/error-tint` | `status/error` |
| `info` | `status/info-tint` | `status/info` |
| `neutral` | `bg/surface` | `text/secondary` |

`lib/core/design_system/widgets/display/status_chip.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';
import '../component_palette.dart';

/// Figma Status chip `State` property. Also used by [AppBanner] and
/// list row tones, so status colors live in one place.
enum StatusTone {
  ok,
  warn,
  error,
  info,
  neutral;

  /// Background and foreground of this tone.
  ComponentPalette palette(AppColors c) {
    return switch (this) {
      ok => ComponentPalette(
        background: c.statusOkTint,
        foreground: c.statusOk,
      ),
      warn => ComponentPalette(
        background: c.statusWarnTint,
        foreground: c.statusWarn,
      ),
      error => ComponentPalette(
        background: c.statusErrorTint,
        foreground: c.statusError,
      ),
      info => ComponentPalette(
        background: c.statusInfoTint,
        foreground: c.statusInfo,
      ),
      neutral => ComponentPalette(
        background: c.bgSurface,
        foreground: c.textSecondary,
      ),
    };
  }
}

/// Figma `Status chip`: height 28, radius full, icon 16, Label 13.
/// Shows a state such as "Online", "Paid" or "On track". Not tappable.
class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.label,
    super.key,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = tone.palette(context.colors);

    return Container(
      constraints: const BoxConstraints(minHeight: AppHeight.chip),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s8),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: AppRadius.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.s4,
        children: [
          if (icon != null)
            AppIcon(icon!, size: AppIconSize.s16, color: palette.foreground),
          Text(
            label,
            style: AppTypography.label13.copyWith(color: palette.foreground),
          ),
        ],
      ),
    );
  }
}
```

## `AppListRow` (Figma: List row)

Figma: *Main list pattern. Plain 24 px icon, title, subtitle and one trailing element.* Title Label 15, subtitle Caption 12, gap 12.

Figma `Trailing` has 7 values. In Dart it is a **sealed class**, so each kind carries exactly its data:

| Figma `Trailing` | Dart |
|---|---|
| Chevron | `TrailingChevron()` |
| Value + chevron | `TrailingValueChevron('Arabic')` |
| Value | `TrailingValue('1.2.0')` |
| Switch on / off | `TrailingSwitch(value: on, onChanged: toggle)` |
| Check | `TrailingCheck()` |
| None | `TrailingNone()` |

Figma `Tone`: `normal` (icon `text/secondary`), `warn` (icon `status/warn`), `error` (icon and title `status/error`, for "Sign out", "Delete account").

`lib/core/design_system/widgets/display/app_list_row.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';
import '../inputs/app_switch.dart';

/// Figma List row `Trailing` property, as a sealed class.
///
/// Each trailing kind carries exactly the data it needs, so a row with
/// a switch but no `onChanged` cannot be written.
sealed class ListRowTrailing {
  const ListRowTrailing();
}

/// A chevron: the row opens another screen.
final class TrailingChevron extends ListRowTrailing {
  const TrailingChevron();
}

/// A value and a chevron, such as "Arabic >".
final class TrailingValueChevron extends ListRowTrailing {
  const TrailingValueChevron(this.value);
  final String value;
}

/// A value only, such as "1.2.0".
final class TrailingValue extends ListRowTrailing {
  const TrailingValue(this.value);
  final String value;
}

/// A switch.
final class TrailingSwitch extends ListRowTrailing {
  const TrailingSwitch({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;
}

/// A green check: this option is chosen.
final class TrailingCheck extends ListRowTrailing {
  const TrailingCheck();
}

/// Nothing at the end.
final class TrailingNone extends ListRowTrailing {
  const TrailingNone();
}

/// Figma List row `Tone`. Colors the leading icon.
enum ListRowTone { normal, warn, error }

/// Figma `List row`: a plain 24 px icon, title, subtitle and one
/// trailing element. Used in Settings, Profile, payment lists.
class AppListRow extends StatelessWidget {
  const AppListRow({
    required this.title,
    super.key,
    this.icon,
    this.subtitle,
    this.trailing = const TrailingNone(),
    this.tone = ListRowTone.normal,
    this.onTap,
  });

  final String title;
  final IconData? icon;
  final String? subtitle;
  final ListRowTrailing trailing;
  final ListRowTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final iconColor = switch (tone) {
      ListRowTone.normal => c.textSecondary,
      ListRowTone.warn => c.statusWarn,
      ListRowTone.error => c.statusError,
    };
    final titleColor = tone == ListRowTone.error
        ? c.statusError
        : c.textPrimary;

    // A row with a switch toggles it when tapped anywhere.
    final trailingValue = trailing;
    final VoidCallback? tap = switch (trailingValue) {
      TrailingSwitch(:final value, :final onChanged) when onChanged != null =>
        () => onChanged(!value),
      _ => onTap,
    };

    return InkWell(
      onTap: tap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.s56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s12),
          child: Row(
            spacing: AppSpace.s12,
            children: [
              if (icon != null)
                AppIcon(icon!, size: AppIconSize.s24, color: iconColor),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpace.s2,
                  children: [
                    Text(
                      title,
                      style: AppTypography.label15.copyWith(color: titleColor),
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
              _Trailing(trailing: trailing),
            ],
          ),
        ),
      ),
    );
  }
}

class _Trailing extends StatelessWidget {
  const _Trailing({required this.trailing});

  final ListRowTrailing trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final valueStyle = AppTypography.label13.copyWith(color: c.textSecondary);
    final chevron = AppIcon(
      AppIcons.chevronEnd,
      size: AppIconSize.s20,
      color: c.textMuted,
    );

    return switch (trailing) {
      TrailingChevron() => chevron,
      TrailingValueChevron(:final value) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.s4,
        children: [
          Text(value, style: valueStyle),
          chevron,
        ],
      ),
      TrailingValue(:final value) => Text(value, style: valueStyle),
      TrailingSwitch(:final value, :final onChanged) => AppSwitch(
        value: value,
        onChanged: onChanged,
      ),
      TrailingCheck() => AppIcon(
        AppIcons.check,
        size: AppIconSize.s20,
        color: c.brandPrimary,
        filled: true,
      ),
      TrailingNone() => const SizedBox.shrink(),
    };
  }
}
```

## `SectionHeader` (Figma: Section header)

Title 17 and an optional "See all" in Label 13, `brand/primary`.

`lib/core/design_system/widgets/display/section_header.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_typography.dart';

/// Figma `Section header`: Title 17 and an optional "See all" action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    super.key,
    this.actionLabel,
    this.onAction,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'Give both actionLabel and onAction, or neither.',
       );

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: AppTypography.title17.copyWith(color: c.textPrimary),
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: c.brandPrimary,
              textStyle: AppTypography.label13,
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
```

## `MetricTile` (Figma: Metric)

A value in Title 20 over a label in Caption 12. Example on the coach page: "4.9 / 128 reviews", "8 / Years", "640 / Sessions".

`lib/core/design_system/widgets/display/metric_tile.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_typography.dart';

/// Figma `Metric`: a value in Title 20 over a label in Caption 12.
/// Example: "4.9" over "128 reviews".
class MetricTile extends StatelessWidget {
  const MetricTile({
    required this.value,
    required this.label,
    super.key,
    this.centered = false,
  });

  final String value;
  final String label;

  /// Center the texts (summary screens) instead of aligning to start.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      label: '$value, $label',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: centered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTypography.title20.copyWith(color: c.textPrimary),
          ),
          Text(
            label,
            style: AppTypography.caption12.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
```

## `StepBars` (Figma: Step bars)

The signature of Khatwa: seven rising steps, one per day of the week. Heights 12, 16, 20, 24, 28, 32, 36; gap 8; radius 6.

| Tone | Done | Not done | Where |
|---|---|---|---|
| `normal` | `brand/primary` | `border/hairline` | Cards, Progress, Workout done |
| `onDeep` | `fixed/pose` | `fixed/step-empty` | Home header |

`lib/core/design_system/widgets/display/step_bars.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';

/// Where the step bars are drawn.
enum StepBarsTone {
  /// On a white card: `brand/primary` and `border/hairline`.
  normal,

  /// On the `brand/deep` header: `fixed/pose` and `fixed/step-empty`.
  onDeep,
}

/// Figma `Step bars`, the signature of Khatwa: seven rising steps,
/// one per day of the week. Bar heights go from 12 to 36.
///
/// A [Row] turns around by itself in Arabic, so the steps rise from
/// right to left with no extra code.
class StepBars extends StatelessWidget {
  const StepBars({
    required this.filled,
    required this.semanticLabel,
    super.key,
    this.tone = StepBarsTone.normal,
  }) : assert(filled >= 0 && filled <= stepCount);

  static const int stepCount = 7;

  /// How many steps are done, 0 to 7.
  final int filled;

  /// What a screen reader says, such as "3 of 7 days".
  final String semanticLabel;
  final StepBarsTone tone;

  /// Height of step [index] (1 to 7): 12, 16, 20 ... 36.
  static double heightOf(int index) => AppSize.s8 + index * AppSpace.s4;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (fill, empty) = switch (tone) {
      StepBarsTone.normal => (c.brandPrimary, c.borderHairline),
      StepBarsTone.onDeep => (c.fixedPose, c.fixedStepEmpty),
    };

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        height: heightOf(stepCount),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: AppSpace.s8,
          children: [
            for (var i = 1; i <= stepCount; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: AppMotion.of(context),
                  curve: AppMotion.curve,
                  height: heightOf(i),
                  decoration: BoxDecoration(
                    color: i <= filled ? fill : empty,
                    borderRadius: AppRadius.xsAll,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
```

```dart
StepBars(
  filled: week.activeDays,
  semanticLabel: context.l10n.stepsOfSeven(week.activeDays),
  tone: StepBarsTone.onDeep,
)
```

## `ProgressLine` (Figma: Progress line)

Height 8, radius full, `brand/primary` on `border/hairline`. It fills from the start side, so from the right in Arabic.

`lib/core/design_system/widgets/display/progress_line.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';

/// Figma `Progress line`: height 8, radius full, `brand/primary` on
/// `border/hairline`. Fills from the start side (right in Arabic).
class ProgressLine extends StatelessWidget {
  const ProgressLine({
    required this.value,
    required this.semanticLabel,
    super.key,
  });

  /// From 0 to 1. Values outside are clamped.
  final double value;

  /// Such as "Set 2 of 4".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final target = value.clamp(0.0, 1.0);

    return Semantics(
      label: semanticLabel,
      value: '${(target * 100).round()}%',
      excludeSemantics: true,
      child: Container(
        height: AppSize.s8,
        decoration: BoxDecoration(
          color: c.borderHairline,
          borderRadius: AppRadius.fullAll,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: target),
          duration: AppMotion.of(context),
          curve: AppMotion.curve,
          builder: (context, animated, _) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: animated,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.brandPrimary,
                borderRadius: AppRadius.fullAll,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```
