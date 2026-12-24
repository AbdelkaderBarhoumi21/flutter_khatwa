# 07. Responsive layout

The Figma frames are **393 × 852** (iPhone 16). Real phones go from about 320 to 440 wide, and the app may also open on tablets, foldables, or in landscape.

## The approach

1. **On phones, follow the design exactly and stretch.** Side padding is 24. Content fills the rest. Never write the design width (393, 345) in a widget.
2. **Do not scale sizes with the screen width.** Packages that multiply every size by `screenWidth / 393` make text tiny on small phones and huge on tablets, and they fight the user's text size setting. Flutter's logical pixels already look the same size on every phone.
3. **On bigger screens, keep content readable.** Center it and stop it at 560 wide, or show more columns.
4. **Respect the user's text size**, up to 150% (`AppLayout.maxTextScale`). Use minimum heights so nothing is cut.
5. **Use safe areas** for notches and the home indicator: `SafeArea`, or `MediaQuery.paddingOf(context)`.

## Window sizes

Khatwa uses Material 3's window size classes.

| Class | Width | Typical device | Screen padding |
|---|---|---|---|
| `compact` | below 600 | Phone in portrait | 24 |
| `medium` | 600 to 839 | Small tablet, foldable, phone in landscape | 32 |
| `expanded` | 840 and more | Tablet in landscape, desktop | 40 |

`lib/core/design_system/responsive/window_size.dart`

```dart
/// Material 3 window size classes, by available width.
///
/// | Class    | Width        | Typical device                 |
/// |----------|--------------|--------------------------------|
/// | compact  | below 600    | Phone in portrait (the design) |
/// | medium   | 600 to 839   | Small tablet, foldable, phone in landscape |
/// | expanded | 840 and more | Tablet in landscape, desktop   |
enum WindowSize {
  compact,
  medium,
  expanded;

  static const double mediumMinWidth = 600;
  static const double expandedMinWidth = 840;

  static WindowSize fromWidth(double width) {
    if (width >= expandedMinWidth) return WindowSize.expanded;
    if (width >= mediumMinWidth) return WindowSize.medium;
    return WindowSize.compact;
  }
}
```

## `context.windowSize` and friends

`MediaQuery.sizeOf(context)` rebuilds the widget only when the size changes. `MediaQuery.of(context)` would rebuild on every change (keyboard, text size), so do not use it for this.

`lib/core/design_system/responsive/responsive_context.dart`

```dart
import 'package:flutter/widgets.dart';

import '../tokens/app_spacing.dart';
import 'window_size.dart';

/// Responsive helpers on [BuildContext].
///
/// They read only the screen size ([MediaQuery.sizeOf]), so a widget
/// rebuilds when the size changes, not when the keyboard opens.
extension ResponsiveContext on BuildContext {
  WindowSize get windowSize =>
      WindowSize.fromWidth(MediaQuery.sizeOf(this).width);

  bool get isCompact => windowSize == WindowSize.compact;
  bool get isMedium => windowSize == WindowSize.medium;
  bool get isExpanded => windowSize == WindowSize.expanded;

  /// Side padding of a screen: 24 on phones, more on bigger screens.
  double get screenPadding => switch (windowSize) {
    WindowSize.compact => AppSpace.s24,
    WindowSize.medium => AppSpace.s32,
    WindowSize.expanded => AppSpace.s40,
  };

  /// Picks a value by window size. Missing values fall back to the
  /// next smaller size.
  ///
  /// ```dart
  /// final columns = context.responsive(compact: 1, medium: 2, expanded: 3);
  /// ```
  T responsive<T>({required T compact, T? medium, T? expanded}) {
    return switch (windowSize) {
      WindowSize.compact => compact,
      WindowSize.medium => medium ?? compact,
      WindowSize.expanded => expanded ?? medium ?? compact,
    };
  }
}
```

## `ResponsiveCenter`: the page body

Wrap the content of every screen in it. On a phone it only adds the side padding. On a tablet it centers the content.

`lib/core/design_system/responsive/responsive_center.dart`

```dart
import 'package:flutter/widgets.dart';

import '../tokens/app_layout.dart';
import 'responsive_context.dart';

/// Puts screen content in the middle and stops it growing too wide.
///
/// On a phone it only adds the 24 side padding. On a tablet the phone
/// design stays readable: it is centered and at most
/// [AppLayout.maxContentWidth] wide.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    required this.child,
    super.key,
    this.maxWidth = AppLayout.maxContentWidth,
    this.withPadding = true,
  });

  final Widget child;
  final double maxWidth;

  /// Set to false for content that touches the screen edges,
  /// such as a horizontal list that scrolls under the padding.
  final bool withPadding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: withPadding
              ? EdgeInsetsDirectional.symmetric(
                  horizontal: context.screenPadding,
                )
              : EdgeInsetsDirectional.zero,
          child: child,
        ),
      ),
    );
  }
}
```

```dart
Scaffold(
  appBar: AppTopBar(title: l10n.coachesTitle),
  body: ListView(
    children: [
      ResponsiveCenter(child: CoachFilters()),
      // a horizontal list that scrolls under the padding:
      ResponsiveCenter(withPadding: false, child: DayPicker()),
    ],
  ),
)
```

## `ResponsiveLayout`: a different layout for a part of a screen

It measures the space the **parent** gives, not the whole screen. Good for a list that becomes a grid.

`lib/core/design_system/responsive/responsive_layout.dart`

```dart
import 'package:flutter/widgets.dart';

import 'window_size.dart';

/// Builds a different layout for each window size, using the space the
/// parent gives (not the whole screen). Good for a part of a screen,
/// such as a list that becomes a grid.
///
/// ```dart
/// ResponsiveLayout(
///   compact: (_) => const CoachList(),
///   medium: (_) => const CoachGrid(columns: 2),
/// )
/// ```
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    required this.compact,
    super.key,
    this.medium,
    this.expanded,
  });

  final WidgetBuilder compact;
  final WidgetBuilder? medium;
  final WidgetBuilder? expanded;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = WindowSize.fromWidth(constraints.maxWidth);
        final builder = switch (size) {
          WindowSize.compact => compact,
          WindowSize.medium => medium ?? compact,
          WindowSize.expanded => expanded ?? medium ?? compact,
        };
        return builder(context);
      },
    );
  }
}
```

```dart
ResponsiveLayout(
  compact: (_) => CoachList(coaches: coaches),
  medium: (_) => CoachGrid(coaches: coaches, columns: 2),
  expanded: (_) => CoachGrid(coaches: coaches, columns: 3),
)
```

## Checklist for every screen

- [ ] Looks right on a 320-wide phone (iPhone SE first generation) and a 440-wide phone.
- [ ] Nothing is cut with text at 130% and 150%.
- [ ] Scrolls when the keyboard is open.
- [ ] Content stays centered and readable on a tablet.
- [ ] Nothing is hidden under the notch, the home indicator or the floating bottom nav (`Scaffold.extendBody` is on: add bottom padding of `AppHeight.navBar + AppSpace.s24` to scrolling lists).
