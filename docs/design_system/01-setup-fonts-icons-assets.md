# 01. Setup: fonts, icons and the logo

## Font: Readex Pro

All ten text styles of Figma use **Readex Pro**, for English and Arabic. Bundle it in the app, so the first screen never shows another font.

1. Open [Readex Pro on Google Fonts](https://fonts.google.com/specimen/Readex+Pro) and click **Get font**, then **Download all**.
2. In the zip, open the `static/` folder and copy these three files to `assets/fonts/`:
   - `ReadexPro-Regular.ttf` (weight 400: Body, Caption)
   - `ReadexPro-Medium.ttf` (weight 500: Label)
   - `ReadexPro-SemiBold.ttf` (weight 600: Title, Display, Number)
3. Check the `fonts:` section of `pubspec.yaml` (in [project/02](../project/02-tech-stack.md)). The family name must be exactly `ReadexPro`, the same as `AppTypography.fontFamily`.

Readex Pro is under the SIL Open Font License, so it can ship inside the app.

## Icons: Material Symbols Rounded

Figma uses the font **Material Symbols Rounded** in sizes 16, 20, 24, 40 and 64. The package `material_symbols_icons` contains it. Names end in `_rounded`:

```dart
import 'package:material_symbols_icons/symbols.dart';

Symbols.arrow_back_rounded
```

You will never write `Symbols.` in a screen. `AppIcons` gives every icon a name by meaning ([05-icons.md](05-icons.md)).

For smaller apps, release builds keep only the icons you use (`--tree-shake-icons` is on by default).

## Logo mark

The step mark of the logo is a drawing, so it is an SVG file, not code.

1. In Figma, open the **Design System** page and select the mark inside the **Logo** component (only the steps, not the word).
2. In the right panel, under **Export**, choose **SVG** and export.
3. Save it as `assets/brand/khatwa_mark.svg`.

`KhatwaLogo` colors it with `ColorFilter`, so one file serves light, dark and the green header. The word "khatwa" / "خطوة" next to it is real text, in Readex Pro, from `context.l10n.appName`.

## App icon and splash (later)

When you prepare a release, export the app icon from Figma (1024 × 1024, `brand/deep` background) and generate all sizes with [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons). Use [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) with `brand/deep` (`#0D3B25`) as background, so the native splash matches the first Flutter frame.
