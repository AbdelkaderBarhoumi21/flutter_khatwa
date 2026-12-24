# 10. ComponentPalette: colors of one variant

Buttons, icon buttons, chips, banners and call controls all have variants with a background and a foreground. Each variant enum returns a `ComponentPalette`.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/component_palette.dart` | new |

## Why
- **Strategy pattern with enhanced enums.** `AppButtonVariant.primary.palette(c)` returns its colors. No widget has `if (style == ...)`, and a new variant is one new enum value (open/closed).
- **One small value class** instead of three loose colors passed around.

### `lib/core/design_system/widgets/component_palette.dart`

```dart
import 'package:flutter/widgets.dart';

/// The colors of one variant of a component: background, foreground
/// (text and icon) and an optional border.
///
/// Variant enums (`AppButtonVariant`, `StatusTone`, `CallButtonVariant`)
/// return one of these from `palette(colors)`. Each variant owns its
/// colors (strategy pattern), so widgets never `if` on a variant.
@immutable
class ComponentPalette {
  const ComponentPalette({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;
}
```

## Usage

```dart
enum StatusTone {
  ok, warn;

  ComponentPalette palette(AppColors c) => switch (this) {
    ok => ComponentPalette(background: c.statusOkTint, foreground: c.statusOk),
    warn => ComponentPalette(background: c.statusWarnTint, foreground: c.statusWarn),
  };
}

final palette = tone.palette(context.colors);
```
