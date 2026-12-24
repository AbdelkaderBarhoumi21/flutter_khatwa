# 11. Priority 4: shared Kotlin module and App Clip

**What you learn:** joining Flutter with native code, in two different ways.
**Screens:** *Shared module* and Figma section 10.

These two are for learning. The app works without them, so do them last.

---

## Part A. Shared Kotlin module (KMP)

### The question it answers

You have a Flutter app and a native Android app. Can both use the same data code? With Kotlin Multiplatform, yes: write it once in Kotlin, and both call it.

```mermaid
flowchart TD
  subgraph KMP[Kotlin shared module]
    R[WorkoutRepository] --> K[Ktor client]
    R --> S[(SQLDelight)]
  end
  F[Flutter app] -->|Pigeon| R
  N[Native Android app, Compose] --> R
```

**Be honest about the cost.** For Khatwa alone, Drift and Dio are simpler. KMP makes sense when a team already has native apps. Being able to explain this is worth more in an interview than the code.

### A correction to the roadmap

The roadmap says Flutter uses KMP through FFI. The usual way is a **platform channel**, and [Pigeon](https://pub.dev/packages/pigeon) writes the safe code for it. FFI is for C-style libraries. On Android the shared module is a normal library, and on iOS it is an XCFramework that Swift calls.

### Scope: keep it small

Only **reading workouts**. Payments, calls and login stay in Dart.

### Steps

1. Create a KMP project with an Android and an iOS target.
2. Put `WorkoutDto`, a Ktor client and a SQLDelight cache in `commonMain`.
3. Write common tests for it.
4. Describe the bridge in Pigeon:

```dart
@HostApi()
abstract class SharedWorkoutsApi {
  @async
  List<SharedWorkout> workouts();
}

class SharedWorkout {
  SharedWorkout(this.id, this.title, this.finishedAtMillis, this.formScore);
  String id;
  String title;
  int finishedAtMillis;
  double? formScore;
}
```

5. Implement it in Kotlin (Android) and Swift (iOS). Both only forward the call to the shared repository.
6. In Dart, wrap it:

```dart
final class KmpWorkoutRepository implements WorkoutReader {
  KmpWorkoutRepository(this._api);
  final SharedWorkoutsApi _api;

  @override
  Future<List<WorkoutSummary>> all() async =>
      (await _api.workouts()).map((w) => w.toEntity()).toList();
}
```

7. Let a switch choose the class. The screen never knows:

```dart
@Riverpod(keepAlive: true)
WorkoutReader workoutReader(Ref ref) => switch (ref.watch(dataSourceProvider)) {
      DataSource.dart => ref.watch(driftWorkoutRepositoryProvider),
      DataSource.kotlin => KmpWorkoutRepository(ref.watch(sharedWorkoutsApiProvider)),
    };
```

This is the proof that your architecture works. The *Shared module* screen has that switch and compares both results.

8. Build a one-screen Compose app that shows the same list.

### Watch out

| Problem | Answer |
|---|---|
| Two databases for the same data | Only one side writes. Here the Kotlin side has its own cache of server data |
| Errors | Do not let Kotlin exceptions cross the bridge as text. Send a code and map it to `Failure` |
| Login token | Dart gives it to the module. The module does not store it |
| Dates | Send milliseconds in UTC |

### Done when

- [ ] Both sources give the same workouts, and a test compares them.
- [ ] The Compose app and the Flutter app show the same list.
- [ ] Changing the source needs no change in the screen.

---

## Part B. Day pass with an App Clip

### The idea

Karim points his iPhone at the QR on the gym door. A small card opens. He pays 12 TND with Apple Pay and walks in. Nothing to install.

### Android

Android Instant Apps [closed in December 2025](https://developer.android.com/topic/instant-apps). The same QR link opens the app if it is installed, or a web page with the same day pass if it is not. Google also recommends normal links instead.

### Flutter or Swift for the clip?

Flutter [supports App Clips](https://docs.flutter.dev/platform-integration/ios/ios-app-clip) as an advanced, manual setup. The clip must stay under 15 MB uncompressed, with iOS 16 or newer.

| | Flutter clip | SwiftUI clip |
|---|---|---|
| Reuse your widgets | Yes | No |
| Size | Hard, because the engine is inside | Easy |
| Start time | Slower | Fast |
| You learn | Build settings | Real native iOS |

**Proposed: SwiftUI.** The clip has only three small screens, and speed is its whole purpose. If you want to try Flutter, make a separate entry point with no Firebase, no camera and no maps, and measure the size on day one.

### Flow

1. The QR holds `https://khatwa.app/g/lac-fitness`.
2. iOS shows *App Clip card* (title, picture and button come from App Store Connect).
3. The clip loads the gym by its ID and shows *Day pass checkout*.
4. Apple Pay sends the payment to **your server**. The server creates the pass.
5. *Day pass ready* shows a QR that the desk can check.

### Rules for the pass

- The QR contains a signed, random code. It does not contain the name or email.
- The server marks it as used at the first scan (GYM-6).
- Email is only for the receipt.

### Move the visit into the full app

The clip and the app can share an **App Group**. The clip saves the pass ID there. After installation and sign-in, the app finds it and links the visit to the account. That is the promise on *Day pass ready*.

### Test

- In Xcode, set the variable `_XCAppClipURL` to your link and run the clip target.
- On a phone, use Settings, Developer, Local Experiences.
- The real card needs the app in App Store Connect and an associated domain with `appclips:khatwa.app`.

### Done when

- [ ] Scanning the QR on an iPhone without Khatwa opens the clip.
- [ ] From scan to pass takes under 30 seconds.
- [ ] The clip is under the size limit in Xcode's size report.
- [ ] The same QR on Android opens the app or the website.
- [ ] After installing the full app, the visit is in the history.
