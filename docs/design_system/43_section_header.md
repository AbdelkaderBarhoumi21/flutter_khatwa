# 43. Section header

Figma (Navigation): *Title with an optional link to see all.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/display/section_header.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Title | Title 17, `text/primary` | `AppTypography.title17` |
| Link | Label 13, `brand/primary` | `AppTypography.label13` |

## Why
- **The title is a semantics header**, so screen-reader users can jump between sections.
- **The link is optional.** Give `actionLabel` and `onAction` together, or neither.

### `lib/core/design_system/widgets/display/section_header.dart`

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

## Usage

```dart
SectionHeader(
  title: l10n.topCoaches,
  actionLabel: l10n.seeAll,
  onAction: () => context.go(AppRoutes.coaches),
)
```
