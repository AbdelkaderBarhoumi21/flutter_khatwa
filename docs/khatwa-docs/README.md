# Khatwa (خطوة) project docs

Khatwa is a training app: book a coach, train with a camera that counts your reps, track runs, and check in at the gym. It is also your learning project. Every item in your Flutter roadmap has a real job inside the app.

Design: [Khatwa in Figma](https://www.figma.com/design/FwDwtmAkzZ7RmWXTcUtfK4/Khatwa) (120 screens each in English, Arabic and dark).

## Read in this order

| # | Doc | Answers |
|---|---|---|
| 01 | [Product overview](01-product-overview.md) | What is the app, who is it for, how does it make money? |
| 02 | [MVP scope](02-mvp-scope.md) | What do I build first, and when is it done? |
| 03 | [User flows](03-user-flows.md) | How does the user move through the app? Which route is which screen? |
| 04 | [Business logic](04-business-logic.md) | What are the exact rules, states and calculations? |
| 05 | [Architecture](05-architecture.md) | How is the code organised? Riverpod, SOLID, patterns, errors |
| 06 | [Data model and API](06-data-model-and-api.md) | What tables, endpoints and offline storage do I need? |
| 07 | [Design system in Flutter](07-design-system-flutter.md) | How do Figma tokens and components become Dart? |
| 08 | [Priority 1: payments and calls](08-priority-1-payments-and-calls.md) | Stripe, wallets, RevenueCat, LiveKit |
| 09 | [Priority 2: AI, maps, NFC, security](09-priority-2-ai-maps-nfc.md) | ML Kit, TFLite, Gemini, runs, geofence, NFC, biometrics |
| 10 | [Priority 3: links, background work, monitoring](10-priority-3-links-sync-monitoring.md) | Deep links, sync, reminders, flags, traces |
| 11 | [Priority 4: shared Kotlin and App Clip](11-priority-4-kmp-app-clip.md) | KMP module, day pass without install |
| 12 | [Setup, testing and release](12-setup-testing-release.md) | Packages, keys, permissions, tests, checklist |

In a hurry? Read 01, 02 and 05, then start doc 08.

**Code to type by hand** (design system, architecture, startup) is in the folders next to this one: [project](../project/), [architecture](../architecture/), [design_system](../design_system/). Start at [docs/README.md](../README.md).

## How the docs refer to each other

- **Rule IDs** such as `BOOK-3` or `PAY-2` come from doc 04. Put the ID in your test names, so a failing test tells you which rule broke.
- **Screen names** in *italics*, such as *Book a session*, are the frame names in Figma.
- **Token names** such as `brand/primary` are the variable names in Figma.
- **Proposed** marks a rule I chose because the design does not decide it. Change it freely, but change it in doc 04 first.

## What changed from the May 2026 roadmap

I checked these in December 2026.

| Roadmap said | Use instead | Why |
|---|---|---|
| `geofence_service` | `native_geofence` | [Discontinued](https://pub.dev/packages/geofence_service). [native_geofence](https://pub.dev/packages/native_geofence) also works when the app is closed |
| `background_locator_2` | `geolocator` + `flutter_foreground_task` | [Last release was March 2023](https://pub.dev/packages/background_locator_2) |
| `google_generative_ai` | `firebase_ai` | [Deprecated by Google](https://pub.dev/documentation/google_generative_ai) in favour of [Firebase AI Logic](https://firebase.google.com/docs/ai-logic/migrate-from-google-ai-client-sdks) |
| Android Instant Apps | Android App Link to the app or website | [Google closed Instant Apps in December 2025](https://developer.android.com/topic/instant-apps) |
| Stripe for everything | Stripe in test mode, behind an interface | [Stripe's country list](https://stripe.com/global) does not include Tunisia. See doc 08 |
| Own API server, `dio` | Supabase (backend as a service) + five Edge Functions, `supabase_flutter` client | Relational data, Row Level Security, little server code. See doc 06 |
| Fixed pixel sizes | `flutter_screenutil` with `AppSizes` | Every Figma number scales from the 393 × 852 frame. See doc 07 |
| Payments for live classes | In-app purchase for live classes | [Apple requires it](https://developer.apple.com/news/?id=xqk627qu) for one-to-many live services |

## Glossary

| Word | Meaning in Khatwa |
|---|---|
| Session | One booked meeting with one coach, by video or at home |
| Live class | One coach, many members, by video. Included in Plus |
| Plus | The paid subscription, monthly or yearly |
| Workout | A list of exercises the member does alone |
| Set / rep | One round of an exercise / one repetition |
| Clean rep | A rep that passed every form check |
| Active day | A day with at least one finished workout, run or session |
| Entitlement | RevenueCat's word for "this user has Plus" |
| Outbox | Local table of changes waiting to be sent to the server |
| Slot | A bookable start time in a coach's calendar |
