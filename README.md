# Khatwa (خطوة)

**One step a day.** A Flutter training app in Arabic and English: book a coach, train with a camera that counts your reps, track runs, and check in at the gym.

## Features

| Area | What the user can do |
|---|---|
| Coaches | Find, filter, book and pay a coach, by video or at home |
| Plus | Subscribe monthly or yearly |
| Live sessions | One-to-one video sessions and live classes |
| Training | The camera counts reps and scores form, on the phone |
| Food | Scan a barcode or a nutrition label |
| Assistant | Ask about training and food |
| Map and runs | Find gyms, record runs, download maps for offline use |
| Gym | Check in with NFC or on arrival |
| Progress | The week drawn as seven rising steps |

Works offline for training, in light and dark mode, left to right and right to left.

## Technologies

| Need | Technology |
|---|---|
| App | Flutter, Dart |
| State and dependency injection | Riverpod 3 with code generation |
| Navigation | go_router |
| Main backend | Supabase: PostgreSQL, Auth, Storage, Edge Functions |
| Phone services | Firebase: Cloud Messaging, Remote Config, Analytics, Performance, AI Logic (Gemini) |
| Video calls | LiveKit |
| Subscriptions | RevenueCat |
| Local storage | shared_preferences, Drift |
| Responsive sizes | flutter_screenutil (design size 393 × 852) |
| Icons and font | Material Symbols Rounded, Readex Pro |
| Languages | flutter_localizations, ARB files (English, Arabic) |

Why Supabase plus Firebase: [docs/project/03-backend-supabase-and-firebase.md](docs/project/03-backend-supabase-and-firebase.md).

## Architecture

Clean Architecture split by feature, with Riverpod connecting the layers:

```text
lib/
  app/            startup, router, tab shell
  core/
    design_system/ tokens, AppSizes (flutter_screenutil), ThemeData, shared widgets
    error/         sealed Failure and the error screen
    l10n/          Arabic and English texts
  features/<name>/
    domain/        entities, rules, repository interfaces (pure Dart)
    data/          Supabase and local implementations
    presentation/  screens, widgets, Riverpod controllers
```

The domain never imports Flutter or the backend, so the backend can change without touching screens or rules. More in [docs/architecture](docs/architecture/01-clean-architecture.md).

## Design

The design lives in [Figma](https://www.figma.com/design/FwDwtmAkzZ7RmWXTcUtfK4/Khatwa): a design system page and 120 screens each in English, Arabic and dark. Every Figma token and component has one place in code, documented in [docs/design_system](docs/design_system/README.md).

## Getting started

Requirements: Flutter 3.47 or later, a Supabase project, a Firebase project.

```sh
git clone https://github.com/AbdelkaderBarhoumi21/flutter_khatwa.git
cd flutter_khatwa
flutter pub get

# Firebase: writes lib/firebase_options.dart
dart pub global activate flutterfire_cli
flutterfire configure

# Supabase: copy and fill in your URL and anon key
cp env/example.json env/dev.json

# Generate Riverpod and localization code
dart run build_runner build -d
flutter gen-l10n

flutter run --dart-define-from-file=env/dev.json
```

## Documentation

Everything is in [docs/](docs/README.md):

| Folder | Content |
|---|---|
| [docs/project](docs/project/) | Project explanation, technologies, backend choice |
| [docs/architecture](docs/architecture/) | Clean Architecture, Riverpod, SOLID and patterns, errors, startup and router |
| [docs/design_system](docs/design_system/) | Colors, typography, AppSizes with flutter_screenutil, ThemeData, one doc per Figma component (29) |
| [docs/khatwa-docs](docs/khatwa-docs/README.md) | Product: scope, user flows, business rules, data model, priorities, release |

## Status

In development. The foundations (design system, architecture, startup) come first, then the features in the order of [docs/khatwa-docs/02-mvp-scope.md](docs/khatwa-docs/02-mvp-scope.md).
