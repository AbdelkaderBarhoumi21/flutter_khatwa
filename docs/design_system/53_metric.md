# 53. Metric

Figma (Content): *One number with a label below it.* 4 variants.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/display/metric_tile.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Value | Title 20, `text/primary` | `AppTypography.title20` |
| Label | Caption 12, `text/secondary` | `AppTypography.caption12` |
| Alignment | Start, Center | `centered` |

## Why
- **The number is formatted by the screen** (`intl`), so Arabic digits and separators are right.
- **Read as one sentence** by screen readers ("4.9, reviews").

### `lib/core/design_system/widgets/display/metric_tile.dart`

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

## Usage

```dart
Row(
  children: [
    Expanded(child: MetricTile(value: '4.9', label: l10n.reviews(128), centered: true)),
    Expanded(child: MetricTile(value: '8', label: l10n.years, centered: true)),
    Expanded(child: MetricTile(value: '640', label: l10n.sessions, centered: true)),
  ],
)
```
