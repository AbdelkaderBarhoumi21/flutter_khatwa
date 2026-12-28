import 'package:flutter/widgets.dart';

/// Motion tokens: short and calm, as the design asks.
abstract final class AppMotion {
  /// 150 ms: press feedback, color changes.
  static const Duration fast = Duration(milliseconds: 150);

  /// 220 ms: tab pill, step bars, sheets.
  static const Duration normal = Duration(milliseconds: 220);

  /// Skeleton pulse, one way.
  static const Duration pulse = Duration(milliseconds: 900);

  static const Curve curve = Curves.easeOutCubic;

  /// Whether the user turned animations off in the phone settings.
  static bool isOff(BuildContext context) =>
      // Android "Remove animations" and similar.
      MediaQuery.disableAnimationsOf(context) ||
      // iPhone "Reduce Motion" is a separate flag.
      View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

  /// Returns [Duration.zero] when animations are off, otherwise [duration].
  static Duration of(BuildContext context, [Duration duration = normal]) =>
      isOff(context) ? Duration.zero : duration;
}
