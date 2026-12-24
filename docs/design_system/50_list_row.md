# 50. List row

Figma (Content): *Main list pattern. Plain 24 px icon, title, subtitle and one trailing element. Icons stay neutral, only warnings and errors get color.* 42 variants.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/display/app_list_row.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Min height | 56 | `AppSizes.h56` |
| Vertical padding | 12 | `AppSizes.h12` |
| Icon | 24, no tile | `AppSizes.icon24` |
| Gap | 12 | `AppSizes.w12` |
| Title | Label 15 | `AppTypography.label15` |
| Subtitle | Caption 12, `text/secondary` | `AppTypography.caption12` |
| Trailing value | Label 13, `text/secondary` | `AppTypography.label13` |
| Chevron | 20, `text/muted` | `AppSizes.icon20` |

| Figma `Trailing` | Dart |
|---|---|
| Chevron | `TrailingChevron()` |
| Value + chevron | `TrailingValueChevron('Arabic')` |
| Value | `TrailingValue('1.2.0')` |
| Switch on / off | `TrailingSwitch(value: on, onChanged: toggle)` |
| Check | `TrailingCheck()` |
| None | `TrailingNone()` |

| Figma `Tone` | Icon | Title |
|---|---|---|
| `ListRowTone.normal` | `text/secondary` | `text/primary` |
| `ListRowTone.warn` | `status/warn` | `text/primary` |
| `ListRowTone.error` | `status/error` | `status/error` ("Sign out", "Delete account") |

## Why
- **Trailing is a sealed class.** Each kind carries exactly its data (a switch needs a value and a callback, a chevron needs nothing). The `switch` in `_Trailing` is checked by the compiler: add a kind and it tells you where to draw it.
- **Icons stay neutral.** Color is kept for warnings and errors, so it means something.
- **Minimum height**, so two-line titles at 130% text grow the row.

### `lib/core/design_system/widgets/display/app_list_row.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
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
        constraints: BoxConstraints(minHeight: AppSizes.h56),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSizes.h12),
          child: Row(
            spacing: AppSizes.w12,
            children: [
              if (icon != null)
                AppIcon(icon!, size: AppSizes.icon24, color: iconColor),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSizes.h2,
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
      size: AppSizes.icon20,
      color: c.textMuted,
    );

    return switch (trailing) {
      TrailingChevron() => chevron,
      TrailingValueChevron(:final value) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.w4,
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
        size: AppSizes.icon20,
        color: c.brandPrimary,
        filled: true,
      ),
      TrailingNone() => const SizedBox.shrink(),
    };
  }
}
```

## Usage

```dart
AppListRow(
  icon: AppIcons.notifications,
  title: l10n.language,
  subtitle: l10n.languageHint,
  trailing: TrailingValueChevron(l10n.arabic),
  onTap: () => context.push(AppRoutes.language),
)

AppListRow(
  icon: AppIcons.error,
  title: l10n.signOut,
  tone: ListRowTone.error,
  trailing: const TrailingNone(),
  onTap: controller.signOut,
)
```
