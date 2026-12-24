# 44. Status bar and Home indicator

Figma (Navigation): *Dark on light screens, white on dark ones.*

## Files
None. Both are drawn by the phone. The theme only chooses the icon color: `AppComponentThemes.systemOverlay` (doc 09).

## Figma spec

| Figma | Value | In Flutter |
|---|---|---|
| Status bar | 54 high | `MediaQuery.paddingOf(context).top`, handled by `Scaffold` and `SafeArea` |
| Home indicator | 34 high | `MediaQuery.paddingOf(context).bottom`, handled by `SafeArea` |
| Dark style | dark icons | light screens (default from the theme) |
| Light style | white icons | Home header, camera, call, splash |

## Why
- **Never draw them.** Their height changes from phone to phone; `SafeArea` reads the real value.
- **The theme sets the default** through `AppBarTheme.systemOverlayStyle`. Screens with a dark top set their own.

## Usage

```dart
AnnotatedRegion<SystemUiOverlayStyle>(
  value: AppComponentThemes.systemOverlay(Brightness.dark),  // white icons
  child: Scaffold(...),
)
```
