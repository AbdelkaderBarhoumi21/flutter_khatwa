# 03. Design size and ScreenUtil

The Figma frames are **393 × 852** (iPhone 16). `flutter_screenutil` scales every number from that frame to the real screen: a 24 px padding on a 393 px wide design becomes about 26 px on a 430 px wide phone.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/tokens/app_layout.dart` | new |
| `lib/app/app.dart` | wrap `MaterialApp.router` in `ScreenUtilInit` (full file in [architecture/05](../architecture/05-app-startup-router-and-shell.md)) |

## Figma spec
| Figma | Value | Dart |
|---|---|---|
| `layout/screen-width` | 393 | `AppLayout.designSize.width` |
| `layout/screen-height` | 852 | `AppLayout.designSize.height` |
| Largest text size | not in Figma | `AppLayout.maxTextScale` = 1.5 |

## Why
- **One frame size, one place.** ScreenUtil and golden tests both read `AppLayout.designSize`.
- **`ScreenUtilInit` goes above `MaterialApp`.** Every `AppSizes` getter and text style reads the size ScreenUtil stores. The theme is built in the `builder`, after ScreenUtil is ready, so `AppTheme.light()` already uses scaled values.
- **`minTextAdapt: true`** makes `.sp` use the smaller of the width and height ratios, so text never grows faster than the layout.
- **`splitScreenMode: true`** keeps sizes sensible when the app runs in split screen on Android.
- **Text scale is clamped at 150%.** Users can make text bigger in the phone settings. More than 150% breaks fixed-height parts of the design (bottom nav, OTP cells).

### `lib/core/design_system/tokens/app_layout.dart`

```dart
import 'package:flutter/widgets.dart';

/// Screen-level values that are not scaled.
abstract final class AppLayout {
  /// The Figma frame: iPhone 16, 393 x 852. ScreenUtil scales every
  /// `AppSizes` value from this size to the real screen.
  static const Size designSize = Size(393, 852);

  /// Text can grow up to 150% with the phone's text size setting.
  /// More than this breaks the fixed-height parts of the design
  /// (bottom nav, OTP cells).
  static const double maxTextScale = 1.5;
}
```

## `app.dart`

```dart
return ScreenUtilInit(
  designSize: AppLayout.designSize,
  minTextAdapt: true,
  splitScreenMode: true,
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.light(),      // built after ScreenUtil is ready
    darkTheme: AppTheme.dark(),
    // ...
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppLayout.maxTextScale,
      child: child!,
    ),
  ),
);
```

## Tablets and landscape

Khatwa is a phone app; the Figma file has phone frames only. On a tablet ScreenUtil makes everything bigger, which is fine for a first release. If a tablet layout is designed later, add it as a separate layout in the screen (`MediaQuery.sizeOf(context).width >= 600`), not inside the shared widgets.
