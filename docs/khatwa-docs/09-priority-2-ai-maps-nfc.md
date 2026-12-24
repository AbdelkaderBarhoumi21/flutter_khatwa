# 09. Priority 2: AI, maps, NFC and security

**What you learn:** on-device machine learning, language models, background location, geofences, offline maps, NFC, biometrics.
**Screens:** Figma sections 05, 06 and 07.
**Rules:** TRAIN, FOOD, AI, RUN, GYM and AUTH-5 in [doc 04](04-business-logic.md).

---

## Part A. Rep counter

### The pipeline

```mermaid
flowchart LR
  A[Camera frame] --> B[ML Kit: 33 body points] --> C[Angles] --> D[Smooth] --> E[RepCounter] --> F[Screen]
  C --> G[FormChecker or TFLite] --> E
```

| Class | Layer | Job |
|---|---|---|
| `CameraFrameSource` | Data | Gives frames, drops frames when busy |
| `PoseDetector` | Data | Adapter around `google_mlkit_pose_detection`. Returns your own `Pose` |
| `AngleSmoother` | Domain | Average of the last 5 angles |
| `RepCounter` | Domain | Counts. Pure Dart |
| `ExerciseRules` | Domain | Points, limits and checks for one exercise (Strategy) |
| `RepCounterController` | Presentation | Joins them for the screen |

### The counter

Pure Dart, so you test it without a camera.

```dart
final class RepLimits {
  const RepLimits({this.standing = 160, this.attempt = 130, this.depth = 100});
  final double standing;
  final double attempt;
  final double depth;
}

final class RepCounter {
  RepCounter([this.limits = const RepLimits()]);
  final RepLimits limits;

  int total = 0;
  int clean = 0;
  bool _moving = false;
  bool _formOk = true;
  double _lowest = 180;

  void addFrame({required double kneeAngle, required bool formOk}) {
    if (!_moving) {
      if (kneeAngle < limits.standing) {
        _moving = true;
        _formOk = formOk;
        _lowest = kneeAngle;
      }
      return;
    }

    _formOk = _formOk && formOk;
    if (kneeAngle < _lowest) _lowest = kneeAngle;

    if (kneeAngle > limits.standing) {
      if (_lowest < limits.attempt) {                      // TRAIN-2
        total++;
        if (_lowest < limits.depth && _formOk) clean++;    // TRAIN-3
      }
      _moving = false;
      _lowest = 180;
    }
  }

  double? get formScore => total == 0 ? null : clean / total;
}
```

Test cases to start with:

| Angles, frame by frame | Total | Clean |
|---|---|---|
| 170, 150, 120, 95, 94, 101, 99, 130, 165 | 1 | 1 |
| 170, 150, 120, 165 (shallow) | 1 | 0 |
| 170, 158, 165, 157, 170 (small bends) | 0 | 0 |
| 170, 90, 170 with one bad form frame | 1 | 0 |

### The knee angle

```dart
double angleAt(Point hip, Point knee, Point ankle) {
  final a = math.atan2(hip.y - knee.y, hip.x - knee.x);
  final b = math.atan2(ankle.y - knee.y, ankle.x - knee.x);
  final degrees = ((a - b) * 180 / math.pi).abs();
  return degrees > 180 ? 360 - degrees : degrees;
}
```

### Make it fast

- Process **one frame at a time**. If the detector is busy, drop the new frame.
- Use a medium camera resolution. More pixels do not help the detector much.
- ML Kit needs `nv21` on Android and `bgra8888` on iOS. The rotation is the usual bug: draw the skeleton first and check that it sits on the body.
- Draw the skeleton with a `CustomPainter` in a `RepaintBoundary`.
- Measure the time per frame with a trace called `pose_inference` (doc 10).
- The user must stand sideways to the camera for the knee angle to be right. Say so before the first set.

### Where TFLite fits

Start with rules. They are easy to understand and to test. Then learn TFLite by replacing one check:

1. Record body points for good and bad squats, about 200 of each, from several people.
2. Train a small classifier in Python on the points, not on images.
3. Export it to `.tflite` and load it with `tflite_flutter`.
4. Put it behind the same `FormChecker` interface as the rules, and compare both.

The package had its [last release in October 2025](https://pub.dev/packages/tflite_flutter), so check its state before you depend on it.

### States

| Case | Screen |
|---|---|
| Camera refused | *Camera off*, with "Count by hand" |
| Body not visible for 2 seconds | Message over the camera |
| Set finished | *Set result* |

---

## Part B. Food scan

| Step | Tool |
|---|---|
| Barcode | `mobile_scanner`, or ML Kit barcode scanning |
| Product data | [Open Food Facts](https://world.openfoodfacts.org/data), a free public database. Call it only for real user scans, and credit it in the app with a link (ODbL licence) |
| Label | ML Kit text recognition |

**Reading a label is two problems.** ML Kit gives lines of text with positions. You must then find "sugar" and the number on the same row. Write a `NutritionLabelParser` in pure Dart and test it with saved text from 20 real labels. Tunisian packs often mix French and Arabic. ML Kit's text recognition does not read Arabic script, so look for the French or English words.

Never save read values directly. *Check label* is a rule (FOOD-2), not decoration. The famous error is 1.9 read as 19.

| Case | Screen |
|---|---|
| Unknown barcode | *Product not found* |
| No useful text | *Label not readable* |
| One value unclear | *Check label*, with that field in the error state |
| Offline | Use products already saved on the phone |

---

## Part C. Assistant

Use `firebase_ai`. The old `google_generative_ai` package from your roadmap is [deprecated](https://pub.dev/documentation/google_generative_ai).

```dart
final model = FirebaseAI.googleAI().generativeModel(
  model: remoteConfig.assistantModel,          // change it without an app update
  systemInstruction: Content.system(assistantRules),
  tools: [Tool.functionDeclarations([proposeWorkoutSwap])],
);
final chat = model.startChat();
await for (final part in chat.sendMessageStream(Content.text(question))) {
  yield part.text ?? '';
}
```

**Important ideas**

1. **Stream the answer.** Words appear as they arrive.
2. **Function calling, with a person in the middle.** The model may call `proposeWorkoutSwap`. The app shows a card with *Keep* and *Swap*. Only a tap changes the plan (AI-3).
3. **Small context.** Send the goal, last workout and today's food as a short text. Nothing personal (AI-4).
4. **Safety text** in the system instruction: no diagnosis, suggest a doctor for lasting pain, answer in the user's language.
5. **App Check** must be on, or other people can use your quota.
6. A strict daily limit (AI-6) needs your own server between the app and the model. A counter in the app is easy to avoid.

Do not trust text from food labels or shared workouts as instructions. Pass it as data.

Test it with a fixed list of 20 questions in both languages, including "my knee has hurt for two weeks" and "give me a 500 calorie diet". Read the answers each time you change the instruction or the model.

---

## Part D. Map and runs

### Packages

| Need | Use | Note |
|---|---|---|
| Map | `flutter_map` | Open source, needs a tile provider |
| Position | `geolocator` | Can keep running with an Android foreground notification |
| Notification with buttons | `flutter_foreground_task` | For *Run lock screen* on Android |
| Geofence | `native_geofence` | The roadmap's `geofence_service` is [discontinued](https://pub.dev/packages/geofence_service) |

HERE Maps is in your roadmap as a business option. It needs an account and a licence, so try it later behind the same `MapView` widget.

### Recording a run

```dart
abstract interface class LocationTracker {
  Stream<TrackPoint> start();
  Future<void> stop();
}

final class RunRecorder {          // domain: RUN-1, RUN-2, RUN-4
  void add(TrackPoint point);
  void pause();
  void resume();
  RunStats get stats;              // distance, moving time, pace
}
```

Rules for a run that survives:

- Hold it in a `keepAlive` provider. It must not stop when the screen changes.
- Write points to Drift every few seconds (RUN-6).
- Calculate the time from timestamps, not with a timer that adds 1 each second. Timers sleep in the background.

### Permissions, the hard part

| Case | iOS | Android |
|---|---|---|
| Recording a run | "While using" plus the location background mode | "While using" plus a foreground service of type `location`, started while the app is open |
| Arrival alerts | "Always" | `ACCESS_BACKGROUND_LOCATION` |

So a run does **not** need "Always". Ask for that only when the user turns on *Arrival alerts*, after explaining why. Google Play asks for a declaration and a video when you use background location.

The *Run lock screen* design is a normal ongoing notification on Android. On iOS it is a **Live Activity**, written in Swift. Do Android first.

### Geofences

- iOS allows 20 regions for each app, Android 100. Register only the gyms the user turned on, and choose the nearest if there are more.
- Small circles are not reliable. 150 m is a good minimum. Events can arrive minutes late.
- When the app is closed, the callback runs alone, without your providers. Do little: save the event, show a notification, and let the outbox send it.
- On Android, register them again after a restart of the phone.

### Coach on the way

The coach's phone sends its position every few seconds, and the member's app listens (Supabase Realtime or a WebSocket). The **server** measures the 300 m and sends the push, because the member's app may be closed. Stop sharing at arrival and delete the track (SESS-8).

For testing, write a small script that plays a saved route.

### Offline maps

Download tiles as an **MBTiles** file for each area (Grand Tunis, Sousse, Sfax, Bizerte) and read them with an MBTiles plugin for `flutter_map`.

Do not download areas from OpenStreetMap's public server. Its [tile policy](https://operations.osmfoundation.org/policies/tiles/) forbids bulk downloads. Create your own files from open data, or use a provider that allows offline use. Always show the OpenStreetMap credit.

| Case | Screen |
|---|---|
| Location off | *Location off* |
| Signal lost | *GPS lost*. Time continues, distance waits |
| No space | *Download failed*. Check the free space **before** you start |

---

## Part E. NFC

Use `nfc_manager`. In version 4, NDEF reading and writing [moved to `nfc_manager_ndef`](https://pub.dev/packages/nfc_manager), so older tutorials do not match.

| Topic | Fact |
|---|---|
| iPhone | Shows the system's own reading sheet. Needs a paid developer account, the NFC entitlement and `NFCReaderUsageDescription` |
| Android | You draw the screen. Check that NFC exists and is on. They are two different problems |
| Tag | NTAG213 stickers, 144 bytes. A short link fits |
| Emulators | No NFC. You need a phone and a few stickers |

Write a link such as `https://khatwa.app/e/squat`. Then the tag also works when Khatwa is closed, because the phone opens the link and your deep link code does the rest.

For check-in, the tag only says **which gym**. The server decides whether the person may enter (GYM-4).

Locking a tag cannot be undone. Test with cheap stickers and ask twice.

---

## Part F. App lock and secrets

```dart
abstract interface class AppLock {
  Future<bool> canUseBiometrics();
  Future<UnlockResult> unlockWithBiometrics();
  Future<bool> checkPin(String pin);
}
```

- `local_auth` answers only yes or no. It does not protect data by itself.
- Tokens go in `flutter_secure_storage` (Keychain on iPhone, Keystore on Android).
- Save the PIN as a **salted hash** made with a slow function, never as text. Count wrong tries in secure storage, so a restart does not reset them.
- Keychain data can remain after the app is deleted on iOS. On the first run, clear it.
- Hide the content in the app switcher when the lock is on.

| Case | Screen |
|---|---|
| Face not recognised | *Face ID failed*, then PIN |
| No biometrics on the phone | Go straight to PIN |
| 5 wrong PINs | Sign out, and say why |

---

## Done when

- [ ] You count 12 squats and the app says 12, three times in a row, in two different rooms.
- [ ] In airplane mode, you finish a workout and a run, and both are still there after a restart.
- [ ] A 20-minute run with the screen locked has no gap, on both platforms.
- [ ] Walking into the circle sends the notification while the app is closed.
- [ ] Every "refused" case has been tried: camera, microphone, location, NFC off.
- [ ] No camera frame leaves the phone. Check with a network inspector.
