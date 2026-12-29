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

