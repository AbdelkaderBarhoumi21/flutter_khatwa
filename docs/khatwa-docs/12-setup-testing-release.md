# 12. Setup, testing and release

## Packages

Install with `flutter pub add`, which picks the newest version that fits together. Do not copy version numbers from old articles, and commit `pubspec.lock`.

### For the MVP

```bash
# Foundations (typed in docs/project and docs/design_system)
flutter pub add flutter_riverpod riverpod_annotation go_router \
  shared_preferences intl 'flutter_localizations:{"sdk":"flutter"}' \
  flutter_screenutil material_symbols_icons flutter_svg \
  supabase_flutter firebase_core

# MVP features
flutter pub add freezed_annotation json_annotation \
  drift drift_flutter flutter_secure_storage uuid \
  flutter_stripe livekit_client permission_handler wakelock_plus \
  firebase_messaging

flutter pub add dev:build_runner dev:riverpod_generator dev:riverpod_lint dev:freezed \
  dev:json_serializable dev:drift_dev dev:mocktail dev:flutter_lints
```

### Later

| Release | Add |
|---|---|
| 0.2 | `purchases_flutter` |
| 0.3 | `camera`, `google_mlkit_pose_detection`, `google_mlkit_text_recognition`, `mobile_scanner`, `tflite_flutter`, `firebase_ai`, `firebase_app_check`, `openfoodfacts` |
| 0.4 | `workmanager`, `flutter_local_notifications`, `share_plus`, `connectivity_plus` |
| 0.5 | `geolocator`, `flutter_map`, `native_geofence`, `flutter_foreground_task`, `nfc_manager`, `nfc_manager_ndef`, `local_auth` |
| 0.6 | `firebase_remote_config`, `firebase_analytics`, `firebase_performance`, `sentry_flutter`, `dev:pigeon` |

No `dio`: `supabase_flutter` brings its own HTTP client, auth refresh and retries. Edge Functions are called with `supabase.functions.invoke`.

| Package | Why |
|---|---|
| `supabase_flutter` | Backend as a service: database, auth, storage, Edge Functions |
| `firebase_core`, `firebase_messaging` | Firebase setup and push |
| `flutter_screenutil` | Scales every Figma number from the 393 × 852 frame |
| `material_symbols_icons` | The icon font of Figma |
| `flutter_svg` | The logo mark |
| `shared_preferences` | Theme and language settings |
| `go_router` | Routes, deep links, tab shell |
| `flutter_riverpod`, `riverpod_annotation` | State and dependency injection |

Versions I saw while writing: [flutter_riverpod 3.5.0](https://pub.dev/packages/flutter_riverpod), [supabase_flutter 2.18.6](https://pub.dev/packages/supabase_flutter), [firebase_core 5.3.0](https://pub.dev/packages/firebase_core), [flutter_screenutil 5.9.3](https://pub.dev/packages/flutter_screenutil), [go_router 18.2.1](https://pub.dev/packages/go_router), [livekit_client 2.16.0](https://pub.dev/packages/livekit_client), [workmanager 0.10.10](https://pub.dev/packages/workmanager), [nfc_manager 4.2.1](https://pub.dev/packages/nfc_manager), [native_geofence 1.3.1](https://pub.dev/packages/native_geofence).

Before you add any package, check four things: last release, open issues, both platforms, and "discontinued".

Follow the installation page of `riverpod_lint` for the analyzer setup, because it changed between major versions.

## Commands you will use every day

```bash
dart run build_runner watch           # generate code while you work
flutter gen-l10n                      # texts
dart format . && flutter analyze      # before every commit
flutter test                          # unit and widget tests
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

## Environments

Three flavors: `dev`, `staging`, `prod`, with different app IDs, so all three can be on one phone.

`env/dev.json` is in `.gitignore`. Commit `env/example.json` with empty values.

| Value | In the app? |
|---|---|
| Supabase URL and anon key | Yes. Row Level Security protects the data |
| Stripe **publishable** key | Yes |
| RevenueCat public SDK key | Yes |
| LiveKit URL | Yes |
| Stripe secret key, webhook secrets | **Never** |
| LiveKit API secret | **Never** |
| Supabase service role key | **Never** |

`--dart-define` does not hide a value. Anyone can read it from the app file.

## Accounts you need

| Account | Needed for | When |
|---|---|---|
| Supabase, Firebase, Stripe test, LiveKit | MVP | Now |
| Apple Developer (paid) | Push, NFC, Apple Pay, Universal Links, App Clip, in-app purchase | Before 0.2 |
| Google Play Console (paid once) | In-app purchase, App Links | Before 0.2 |
| RevenueCat | Plus | 0.2 |
| A domain | Links | 0.4 |

If you cannot open a Stripe account from Tunisia even for testing, use `FakePaymentGateway` and learn the flow with it. The rest of the app stays the same.

## Permissions

| Feature | iOS `Info.plist` | Android |
|---|---|---|
| Camera | `NSCameraUsageDescription` | `CAMERA` |
| Calls | `NSMicrophoneUsageDescription`, background audio | `RECORD_AUDIO`, `BLUETOOTH_CONNECT`, foreground service types |
| Runs | `NSLocationWhenInUseUsageDescription`, background location | `ACCESS_FINE_LOCATION`, `FOREGROUND_SERVICE_LOCATION` |
| Arrival alerts | `NSLocationAlwaysAndWhenInUseUsageDescription` | `ACCESS_BACKGROUND_LOCATION` |
| Notifications | Asked in code | `POST_NOTIFICATIONS` |
| NFC | `NFCReaderUsageDescription` and entitlement | `NFC` |
| Face ID | `NSFaceIDUsageDescription` | `USE_BIOMETRIC` |

Write the texts in both languages, and say **why**: "Khatwa uses the camera to count your reps. The video stays on your phone."

For each permission, handle three answers: yes, no, and "never ask again". The last one can only be changed in the phone's settings, so *Camera off* and *Microphone off* have an "Open settings" button.

## Tests

| Kind | How many | Test what |
|---|---|---|
| **Unit** | Most | Every rule in doc 04, `RepCounter`, `RunRecorder`, `Money`, parsers, `SyncEngine` |
| **Notifier** | Many | States in the right order, second tap ignored, failure mapped |
| **Repository** | Many | Models mapped to entities, raw errors mapped to `Failure`, remote or local chosen right (fake data sources) |
| **Widget** | Some | Loading, empty, error and data for each screen |
| **Golden** | Shared widgets | Light, dark, Arabic, big text |
| **Integration** | 3 | Book and pay, offline workout then sync, open a link signed out |
| **By hand** | Per release | Calls, camera, NFC, background |

```dart
test('PAY-6: a sheet that says success is not a confirmation', () async {
  final container = ProviderContainer.test(
    overrides: [
      paymentGatewayProvider.overrideWithValue(FakePaymentGateway.submits()),
      bookingRepositoryProvider.overrideWithValue(FakeBookings.neverConfirms()),
    ],
  );

  final outcome = await container.read(payForBookingProvider)('booking-1');

  expect(outcome, isA<PayStillChecking>());
});
```

`ProviderContainer.test()` is new in Riverpod 3 and cleans up by itself. Give fakes a short timeout, so the test does not wait 30 seconds.

Prefer **fakes** (small working classes) to mocks for repositories. They are easier to read, and you can use them to run the app without a server.

## Git and CI

- Short branches: `feat/booking-hold`, `fix/otp-paste`.
- Commit messages: `feat(booking): hold a slot for 10 minutes`.
- Each pull request: what changed, a screenshot in both languages, and which rule IDs it covers.

On every push, CI runs: format check, analyze, tests, then a debug build for Android. A build for iOS needs a Mac runner, so run it only on the main branch.

## Release checklist

**Product**
- [ ] Every screen in Arabic, English, light, dark and at 130% text size
- [ ] Every loading, empty and error screen seen on a real phone
- [ ] No button that does nothing

**Safety**
- [ ] No secret key in the app
- [ ] Row Level Security tested with two accounts: one cannot read the other's data
- [ ] Logs contain no token, phone number or card data
- [ ] *Developer lab* is not in the release build

**Stores**
- [ ] Account deletion works inside the app. Apple requires it when an app has sign-up
- [ ] "Sign in with Apple" is offered next to Google sign-in
- [ ] Restore purchase works
- [ ] Privacy forms match what the app really collects
- [ ] The reviewer has a test account and a coach who answers
- [ ] Background location declared on Google Play, if used
- [ ] Crash symbols uploaded

## When something does not work

| Problem | Look at |
|---|---|
| Provider runs again and again | A family argument without `==`, or automatic retry |
| "Ref used after dispose" | Add `if (!ref.mounted) return;` after `await` |
| Payment works but the booking stays held | The webhook. Check its log and signature |
| Universal Link opens the browser | The two website files, and the release fingerprint |
| Call has no sound on iPhone | Silent switch, audio session, microphone permission |
| Skeleton drawn beside the body | Image rotation and the mirrored front camera |
| Run stops when the screen locks | Foreground service on Android, background mode on iOS |
| Arabic text looks broken | Letter spacing, or a mixed number without a left-to-right wrapper |
