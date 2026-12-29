# 02. Setup: packages, font and logo

## Files
| File | Status |
|---|---|
| `pubspec.yaml` | add packages, font, assets |
| `assets/fonts/ReadexPro-Regular.ttf`, `-Medium.ttf`, `-SemiBold.ttf` | new |
| `assets/brand/khatwa_mark.svg` | new, exported from Figma |
| `assets/illustrations/**`, `assets/placeholders/**` | new, 26 SVGs exported from Figma (below) |
| `lib/core/design_system/assets/app_assets.dart` | new (end of this doc) |

## Packages for the design system

```sh
flutter pub add flutter_screenutil material_symbols_icons flutter_svg
```

| Package                  | Version (Dec 2026) | Why                                                                                    |
| ------------------------ | ------------------ | -------------------------------------------------------------------------------------- |
| `flutter_screenutil`     | 5.9.3              | Scales every Figma number from the 393 × 852 frame to the real screen (`.w .h .r .sp`) |
| `material_symbols_icons` | 4.2960.0           | Material Symbols Rounded, the icon font of Figma                                       |
| `flutter_svg`            | 2.6.0              | The logo mark is an SVG                                                                |

All other packages of the app are in [project/02](../project/02-tech-stack.md).

## Font: Readex Pro

All ten text styles use **Readex Pro**, for English and Arabic. Bundle it, so the first frame never shows another font.

1. Open [Readex Pro on Google Fonts](https://fonts.google.com/specimen/Readex+Pro), click **Get font**, then **Download all**.
2. From the zip's `static/` folder, copy to `assets/fonts/`:
   - `ReadexPro-Regular.ttf` (400: Body, Caption)
   - `ReadexPro-Medium.ttf` (500: Label)
   - `ReadexPro-SemiBold.ttf` (600: Title, Display, Number)
3. Declare it in `pubspec.yaml`. The family must be exactly `ReadexPro`, the same as `AppTypography.fontFamily`.

```yaml
flutter:
  uses-material-design: true
  generate: true

  assets:
    - assets/brand/

  fonts:
    - family: ReadexPro
      fonts:
        - asset: assets/fonts/ReadexPro-Regular.ttf
          weight: 400
        - asset: assets/fonts/ReadexPro-Medium.ttf
          weight: 500
        - asset: assets/fonts/ReadexPro-SemiBold.ttf
          weight: 600
```

Readex Pro is under the SIL Open Font License, so it can ship inside the app.

## Icons: Material Symbols Rounded

Figma uses the font **Material Symbols Rounded**. Names in the package end in `_rounded`:

```dart
import 'package:material_symbols_icons/symbols.dart';

Symbols.arrow_back_rounded
```

Screens never write `Symbols.`: `AppIcons` gives every icon a name by meaning (doc 08). Release builds keep only the icons you use (`--tree-shake-icons` is on by default).

## Logo mark

Figma: *Three steps and a dot: a staircase that also reads as the Arabic letter kha. No background, one flat color.*

1. On the **Components** page, open **Logo** and select the mark only (the steps and the dot, not the word).
2. In the right panel, under **Export**, choose **SVG** and export.
3. Save it as `assets/brand/khatwa_mark.svg`.

`AppLogo` colors it with `ColorFilter`, so one file serves white screens and the green header (doc 11).

## Illustrations and placeholders

The screens use 26 drawn pictures, each in a Figma layer named **Art frame**. They were exported as SVG and sorted by what they become in the app:

```text
assets/
  illustrations/            ship in the app as they are
    onboarding/             onboarding_1_camera, onboarding_2_coach, onboarding_3_runs
    subscription/           khatwa_plus
    training/               exercise_detail
    sharing/                opened_from_link
  placeholders/             stand-ins for content the app gets at runtime
    people/                 coach photos, call and live-class faces -> real photos and camera
    maps/                   gym, arrival, run and offline-map previews -> a map widget
    qr/                     day pass, gym poster, invite -> a QR code generated in the app
```

- Show them with `SvgPicture.asset(path)`; they are pure vectors (no bitmaps) and scale to any size.
- Their colors are the `illustration/*` and `map/*` tokens. Illustration colors do not change with the theme (doc 05), so one file serves light and dark.
- Use placeholders only in mocks, the gallery and early screens, until the real data source exists. Never ship a placeholder where real data belongs.
- To export again: Figma, **Screens English**, search layers for `Art frame`, select all results, add an SVG export, **Export 26 layers**. Each SVG holds its node id (`clip0_<node id>`), which tells you which screen it came from.

## App icon and splash (later)

For a release, export the app icon from Figma (1024 × 1024, `brand/deep` background) and generate all sizes with [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons). Use [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) with `brand/deep` (`#0D3B25`), so the native splash matches the first Flutter frame.

## `AppAssets`: every path in one place

Widgets never write an asset path. They use a name from this class, so a moved file is a one-line change. When you add an image, add its line here too.

### `lib/core/design_system/assets/app_assets.dart`

```dart
/// Every image the app ships, named by meaning.
///
/// A widget writes `AppAssets.brandMark`, never the path. If a file moves
/// or is renamed, change one line here.
///
/// The folders must also be listed in `pubspec.yaml`. Fonts are not here:
/// they are loaded by family name, not by path.
abstract final class AppAssets {
  static const String _brand = 'assets/brand';
  static const String _illustrations = 'assets/illustrations';
  static const String _maps = 'assets/placeholders/maps';
  static const String _people = 'assets/placeholders/people';
  static const String _qr = 'assets/placeholders/qr';

  // Brand
  static const String brandMark = '$_brand/khatwa_mark.svg';

  // Illustrations
  static const String onboardingCamera =
      '$_illustrations/onboarding/onboarding_1_camera.svg';
  static const String onboardingCoach =
      '$_illustrations/onboarding/onboarding_2_coach.svg';
  static const String onboardingRuns =
      '$_illustrations/onboarding/onboarding_3_runs.svg';
  static const String openedFromLink =
      '$_illustrations/sharing/opened_from_link.svg';
  static const String khatwaPlus =
      '$_illustrations/subscription/khatwa_plus.svg';
  static const String exerciseDetail =
      '$_illustrations/training/exercise_detail.svg';

  // Placeholders: maps
  static const String mapArrivalAlerts = '$_maps/arrival_alerts.svg';
  static const String mapChooseArea = '$_maps/choose_map_area.svg';
  static const String mapDayPassCheckout = '$_maps/day_pass_checkout.svg';
  static const String mapGymDetail = '$_maps/gym_detail.svg';
  static const String mapOffline = '$_maps/offline_maps.svg';
  static const String mapRunSummary = '$_maps/run_summary.svg';

  // Placeholders: people
  static const String callConnecting = '$_people/call_connecting.svg';
  static const String checkCamera = '$_people/check_camera.svg';
  static const String coachProfile = '$_people/coach_profile.svg';
  static const String incomingCall = '$_people/incoming_call.svg';
  static const String liveClassCoach = '$_people/live_class_coach.svg';
  static const String liveClassMember1 = '$_people/live_class_member_1.svg';
  static const String liveClassMember2 = '$_people/live_class_member_2.svg';
  static const String liveClassMember3 = '$_people/live_class_member_3.svg';
  static const String sessionEnded = '$_people/session_ended.svg';
  static const String videoSessionSelf = '$_people/video_session_self.svg';

  // Placeholders: QR codes
  static const String qrDayPass = '$_qr/day_pass_ready.svg';
  static const String qrGymDoorPoster = '$_qr/gym_door_poster.svg';
  static const String qrInviteFriend = '$_qr/invite_a_friend.svg';
  static const String qrScanGym = '$_qr/scan_gym_qr.svg';
}
```
