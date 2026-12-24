# 10. Priority 3: links, background work and monitoring

**What you learn:** the parts that turn a demo into a production app.
**Screens:** Figma sections 08 and 09.
**Rules:** LINK and SYNC in [doc 04](04-business-logic.md).

---

## Part A. Links that open the app

| Kind | Looks like | Use |
|---|---|---|
| Custom scheme | `khatwa://w/lower-body` | Local tests only. Any app can claim it |
| Universal Link (iOS) | `https://khatwa.app/w/lower-body` | Production |
| App Link (Android) | the same link | Production |

One normal web link works everywhere: in the app, in the browser, on an NFC tag and in a QR code.

### The three parts

**1. Two files on your website**, served over HTTPS without a redirect.

`https://khatwa.app/.well-known/apple-app-site-association`

```json
{
  "applinks": {
    "details": [
      {
        "appIDs": ["TEAMID.app.khatwa"],
        "components": [{ "/": "/w/*" }, { "/": "/i/*" }, { "/": "/c/*" }, { "/": "/e/*" }, { "/": "/g/*" }]
      }
    ]
  }
}
```

`https://khatwa.app/.well-known/assetlinks.json`

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "app.khatwa",
      "sha256_cert_fingerprints": ["YOUR_RELEASE_KEY", "YOUR_DEBUG_KEY"]
    }
  }
]
```

With Play App Signing, use the fingerprint from the Play Console, not the one from your computer. This is the most common mistake.

**2. The app declares the domain.** Associated Domains in Xcode, and an intent filter with `android:autoVerify="true"` on Android.

**3. go_router opens the route.** It receives the link by itself. Add the `app_links` package only if you need the raw link before routing. If you do, turn off Flutter's own handling, or the link is handled twice.

### Keep the link through sign-in (LINK-4)

```dart
String? guard(AuthStatus auth, Uri target) {
  final isPublic = publicPaths.any(target.path.startsWith);
  if (auth == AuthStatus.signedOut && !isPublic) {
    return Uri(path: '/sign-in', queryParameters: {'next': target.toString()}).toString();
  }
  return null;
}
```

After sign-in, open `next`, but only if it starts with a single `/`. Otherwise someone can send your user to another website.

Links come from strangers. Check every ID, and never run an action from a link. A link may **show** a workout. Only a tap may save it.

### Test

```bash
adb shell am start -a android.intent.action.VIEW -d "https://khatwa.app/w/lower-body" app.khatwa
xcrun simctl openurl booted "https://khatwa.app/w/lower-body"
```

Try each link with the app closed, in the background and open. They are three different code paths.

---

## Part B. Background work

### Choose the right tool

| Need | Tool | Truth |
|---|---|---|
| Send the outbox now | Your own code when internet returns | The most reliable. Do this first |
| Send the outbox later | `workmanager` | Android: every 15 minutes at best. iOS: when the system wants |
| A long job the user sees (run, call) | Foreground service, iOS background mode | Only while it is really happening |
| A reminder at 18:00 | Scheduled local notification | No background code needed |
| News from the server | Push | |

The *Sync* screen says "About every hour, set by the system". That text is honest: no app controls it.

Your roadmap also lists `background_fetch`. You do not need both. [`workmanager`](https://pub.dev/packages/workmanager) uses Apple's background tasks on iOS and WorkManager on Android.

### The sync engine

```mermaid
flowchart TD
  A[Finish a workout] --> B[(Drift: workout + outbox, one transaction)]
  B --> C{Online?}
  C -- No --> D[Wait]
  D -->|Internet returns, app opens, or background job| E
  C -- Yes --> E[Take the oldest item]
  E --> F[Send with its ID]
  F -- OK --> G[Delete the item] --> E
  F -- Network error --> H[Wait longer: SYNC-5]
  F -- Refused by the server --> I[Mark it and show the user]
```

```dart
final class SyncEngine {
  SyncEngine(this._outbox, this._senders, this._clock);
  final Outbox _outbox;
  final Map<String, OutboxSender> _senders;   // one per type
  final Clock _clock;
  Future<void>? _running;

  Future<void> run() => _running ??= _drain().whenComplete(() => _running = null);

  Future<void> _drain() async {
    while (true) {
      final item = await _outbox.nextReady(_clock.now());
      if (item == null) return;
      try {
        await _senders[item.type]!.send(item);
        await _outbox.delete(item.id);
      } on NetworkFailure {
        await _outbox.postpone(item, _clock.now());
        return;
      } on ServerFailure catch (f) {
        await _outbox.markBlocked(item, f.code);
      }
    }
  }
}
```

- `_running` stops two syncs at once. The background job runs in another isolate, so also use a lock row in the database.
- "Connected" does not mean "has internet". Try to send, and learn from the result.
- A new type of data means a new `OutboxSender`. The engine does not change (open/closed principle).

### Reminders

Use `flutter_local_notifications` with time zones. "Every Monday at 18:00" must stay 18:00 after a trip. Android needs a special permission for exact times. Normal timing is fine here, so do not ask. iOS keeps at most 64 planned notifications.

Ask for the notification permission when the user creates the first reminder.

### Push

Send a push for: session soon, coach waiting, coach 300 m away, payment confirmed late, friend joined. A push carries an ID and a link. The app loads the content itself, so private text is not in the notification.

---

## Part C. Monitoring

### What each tool answers

| Question | Tool |
|---|---|
| Did it crash? | Sentry or Crashlytics |
| Is it slow? | Firebase Performance |
| Where do people stop? | Analytics, then BigQuery |
| Which version is better? | Remote Config with A/B Testing |

Use **one** crash tool. The *Developer lab* design names both, so you can compare them. Then keep one, because two of them can disturb each other.

### Crashes

```dart
FlutterError.onError = reporter.recordFlutterError;
PlatformDispatcher.instance.onError = (error, stack) {
  reporter.record(error, stack, fatal: true);
  return true;
};
```

Add a Riverpod `ProviderObserver`, so failed providers are reported with their name. Do not report normal failures such as no internet or a declined card, or the real bugs disappear in the list. Upload the debug symbols for every release. Otherwise the stack trace cannot be read.

### Traces

```dart
Future<T> traced<T>(String name, Future<T> Function() body) async {
  final trace = FirebasePerformance.instance.newTrace(name);
  await trace.start();
  try {
    return await body();
  } finally {
    await trace.stop();
  }
}
```

Three to start with: `app_start`, `checkout_open`, `pose_inference`. For poses, do not create a trace for every frame. Create one for each set and add the average time as a metric.

### Feature flags

| Flag | Default | Use |
|---|---|---|
| `assistant_enabled` | false | Turn the assistant off if it misbehaves |
| `live_class_enabled` | false | Give it to some users first |
| `nfc_write_enabled` | false | Staff only |
| `assistant_model` | a safe model name | Change the model without a release |
| `paywall_order` | `yearly_first` | A/B test |

- The app must work with the defaults when there is no internet.
- Read a flag through your own `FeatureFlags` interface, not Firebase in widgets.
- A flag is not security. The server must still check.
- Delete a flag when its decision is made.

### The A/B test

Write the plan **before** you start: "Showing monthly first will increase trial starts. We measure trial starts, for 14 days." Then do not stop early because one side looks better on day 3. The numbers in the design (4.8% and 3.1%) are examples.

### The funnel

| Step | Event | In the design |
|---|---|---|
| 1 | `coach_opened` | 1 240 |
| 2 | `slot_chosen` | 806 |
| 3 | `checkout_opened` | 560 |
| 4 | `payment_succeeded` (sent by the server) | 384 |

384 of 1 240 is 31%. The biggest loss is at step 2: 434 people, 35%.

Names use `snake_case` and past tense. Never put a name, phone number, note or health detail in an event. Respect the switch "Share usage data" on *Privacy*: when it is off, collect nothing.

---

## Done when

- [ ] Every public link opens the right screen with the app closed, in the background and open.
- [ ] A link survives sign-in.
- [ ] 5 workouts made offline arrive once each, in order, after you go online.
- [ ] You kill the app during sync and nothing is lost or doubled.
- [ ] The test crash appears with a readable stack trace.
- [ ] A flag changes the app without a new build.
- [ ] With "Share usage data" off, no event is sent.
