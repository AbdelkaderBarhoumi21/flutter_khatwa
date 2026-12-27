# 02. Technologies and project setup

## Technologies

| Need | Technology | Why |
|---|---|---|
| UI | Flutter 3.47, Dart 3.13 | One code base for iOS and Android |
| State and dependency injection | Riverpod 3 with code generation | Compile-safe, testable, no `BuildContext` needed in logic |
| Navigation | go_router | URLs, deep links, a tab shell that keeps each tab's history |
| Main backend | Supabase (PostgreSQL, Auth, Storage, Edge Functions) | Relational data: coaches, slots, bookings, payments |
| Phone services | Firebase (Messaging, Remote Config, Analytics, Performance, AI Logic) | Push, flags, metrics, Gemini |
| Local storage | shared_preferences (settings), Drift (offline data, later) | Fast settings, real SQL offline |
| Icons | material_symbols_icons | Material Symbols Rounded, as in Figma |
| Logo | flutter_svg | The mark is an SVG exported from Figma |
| Responsive sizes | flutter_screenutil | Scales every Figma number from the 393 × 852 frame (`.w .h .r .sp`) |
| Languages | flutter_localizations, intl, ARB files | Arabic and English, plurals |
| Video calls | LiveKit (later, Priority 1) | WebRTC |
| Subscriptions | RevenueCat (later, Priority 1) | App Store and Google Play |

The backend choice is explained in [03-backend-supabase-and-firebase.md](03-backend-supabase-and-firebase.md).

## Packages

Run these in the project folder. `flutter pub add` picks the newest compatible version and writes it to `pubspec.yaml`.

```sh
flutter pub add flutter_riverpod riverpod_annotation go_router \
  shared_preferences material_symbols_icons flutter_svg intl \
  flutter_screenutil \
  firebase_core supabase_flutter \
  'flutter_localizations:{"sdk":"flutter"}'

flutter pub add dev:build_runner dev:riverpod_generator dev:riverpod_lint
```

Versions when these docs were written (December 2026): flutter_riverpod 3.5.0, riverpod_annotation 4.0.8, riverpod_generator 4.0.10, go_router 18.2.1, shared_preferences 2.5.6, material_symbols_icons 4.2960.0, flutter_svg 2.6.0, flutter_screenutil 5.9.3, intl 0.20.3, firebase_core 5.3.0, supabase_flutter 2.18.6.

Add the other packages of [khatwa-docs/12](../khatwa-docs/12-setup-testing-release.md) only when you start the feature that needs them.

## `pubspec.yaml`: the `flutter:` section

After `flutter pub add`, replace the `flutter:` section at the bottom of `pubspec.yaml` with this. Add the `fonts:` block only once the `.ttf` files are in `assets/fonts/`: a declared font file that is missing breaks the build. It turns on localization code generation, and declares the font and the logo.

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

Also change the description at the top:

```yaml
description: "Khatwa: train with a coach, count your reps, one step a day."
```

## `analysis_options.yaml`

Strict analysis catches mistakes while you type. Replace the file with:

```yaml
include: package:flutter_lints/flutter.yaml

# riverpod_lint runs as an analysis_server_plugin. Keep this version equal
# to the riverpod_lint version in pubspec.yaml.
plugins:
  riverpod_lint: ^3.2.0

analyzer:
  exclude:
    - build/**
    - android/**
    - ios/**
    - "**/*.g.dart"
    - lib/core/l10n/generated/**
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true

linter:
  rules:
    - always_declare_return_types
    - avoid_print
    - prefer_const_constructors
    - prefer_const_declarations
    - prefer_final_locals
    - prefer_single_quotes
    - require_trailing_commas
    - sort_child_properties_last
    - unawaited_futures
    - use_super_parameters
```

riverpod_lint 3 is an `analysis_server_plugin`: it goes in a top-level `plugins:` map with its version, not under `analyzer:`. See the install section of [riverpod_lint on pub.dev](https://pub.dev/packages/riverpod_lint).

## Folders

Create these folders. Empty feature folders appear when you start each feature.

```
khatwa/
  assets/
    brand/                 khatwa_mark.svg
    fonts/                 Readex Pro .ttf files
  env/
    dev.json               Supabase URL and anon key (not in git)
  l10n.yaml
  lib/
    main.dart
    firebase_options.dart  made by `flutterfire configure`
    app/
      app.dart
      bootstrap.dart
      env.dart
      router/
      shell/
    core/
      design_system/
        design_system.dart one import for everything below
        tokens/
        icons/
        theme/
        widgets/
      error/
      l10n/
        arb/               app_en.arb, app_ar.arb (you write)
        generated/         made by flutter gen-l10n
      network/
      riverpod/
      storage/
      firebase/
    features/
      settings/
        data/
          datasources/
          repositories/
          providers.dart
        domain/
          entities/
          repositories/
        presentation/
          notifiers/
    dev/                   developer screens, debug builds only
  test/
```

## Commands you will use every day

| Command | When |
|---|---|
| `dart run build_runner watch -d` | Keep it running. It writes the `.g.dart` files of Riverpod |
| `flutter gen-l10n` | After you change an `.arb` file (also runs on `flutter run`) |
| `flutter run --dart-define-from-file=env/dev.json` | Start the app |
| `flutter analyze` | Before every commit |
| `flutter test` | Before every commit |

## `.gitignore`

Add these lines, so keys never reach GitHub:

```
env/*.json
!env/example.json
```

And create `env/example.json`, which is committed, so others know what to fill in:

```json
{
  "SUPABASE_URL": "https://YOUR-PROJECT.supabase.co",
  "SUPABASE_ANON_KEY": "your-anon-key"
}
```

Copy it to `env/dev.json` and put your real values there.
