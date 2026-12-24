# 05. Architecture

The code samples in these docs show the shape of a solution. They have not been compiled, so expect to fix an import or a changed method name.

## The big picture

Khatwa uses **Clean Architecture, split by feature, with Riverpod 3**.

```mermaid
flowchart LR
  subgraph Presentation
    W[Screen and widgets] --> C[Controller: Riverpod Notifier]
  end
  subgraph Domain
    U[Use case] --> R[Repository interface]
    E[Entities and rules]
  end
  subgraph Data
    RI[Repository implementation] --> A[API service]
    RI --> D[(Local database)]
  end
  C --> U
  C --> R
  RI -. implements .-> R
```

| Layer | Contains | Knows about | Never contains |
|---|---|---|---|
| **Presentation** | Screens, widgets, controllers | Domain | HTTP, SQL, price calculations |
| **Domain** | Entities, rules, repository interfaces, use cases | Nothing else. Pure Dart | `import 'package:flutter/...'` |
| **Data** | DTOs, API services, database, repository implementations | Domain | Widgets, `BuildContext` |

This matches Flutter's own [architecture guide](https://docs.flutter.dev/app-architecture/guide): views, view models, repositories and services, with an optional domain layer. Khatwa needs the domain layer because it has real rules (doc 04).

**The one rule to remember:** arrows point to the domain. The domain never imports the other two.

## Folders

```
lib/
  main.dart
  app/                     app widget, router, bootstrap
  core/
    design_system/         tokens, theme, shared widgets (doc 07)
    error/                 Failure types, error mapping
    network/               Supabase client provider (supabase_flutter)
    storage/               shared_preferences now; Drift database and secure storage later
    sync/                  outbox and sync engine
    money/                 Money value object
    l10n/                  Arabic and English texts
  features/
    auth/  home/  coaches/  booking/  payments/  subscription/
    calls/  training/  food/  assistant/  map/  runs/  checkin/
    sharing/  reminders/  profile/  lab/
      <each feature>/
        domain/            entities, repository interface, use cases
        data/              dto, api, dao, repository implementation
        presentation/      screens, widgets, controllers
```

Three limits keep features independent:

1. A feature may import another feature's `domain`, never its `data` or `presentation`.
2. Two features share a widget? Move it to `core/design_system`.
3. Do not create an empty layer. A feature with no rules, such as About, needs only `presentation`.

## Riverpod 3 in Khatwa

Version checked: [flutter_riverpod 3.4.3](https://pub.dev/packages/flutter_riverpod), September 2026. Use code generation (`@riverpod`).

### What is new in version 3, and how we use it

From [What's new in Riverpod 3](https://riverpod.dev/docs/whats_new):

| Change | In Khatwa |
|---|---|
| One `Ref` type | Write `Ref ref` everywhere |
| Failed providers **retry automatically** | We limit it (below). The default is up to 10 tries |
| `ref.mounted` | Check it after every `await` in a controller |
| Providers pause when their widget is hidden | Keep live calls and runs in `keepAlive` providers |
| `AsyncValue` is sealed | Use `switch`, and the compiler finds missing cases |
| `StateProvider`, `StateNotifierProvider`, `ChangeNotifierProvider` are legacy | Do not use them |
| Mutations and offline persistence are experimental | Learn them, but do not build payments on them |

### Which provider for what

| Need | Use |
|---|---|
| Give a repository or service to others | `@Riverpod(keepAlive: true)` function |
| Read data once | `@riverpod` function returning `Future` |
| Follow data that changes | `@riverpod` function returning `Stream` |
| A screen with actions | `@riverpod class ... extends _$...` |
| Text being typed, open or closed | `StatefulWidget` state. Not everything is a provider |

### Dependency injection

The interface lives in `domain`. The provider in `data` decides which class is used.

```dart
// features/coaches/domain/coach_repository.dart
abstract interface class CoachRepository {
  Future<List<Coach>> search(CoachFilter filter);
  Future<Coach> byId(String id);
}

// features/coaches/data/coach_repository_provider.dart
@Riverpod(keepAlive: true)
CoachRepository coachRepository(Ref ref) => CoachRepositoryImpl(
      api: ref.watch(coachApiProvider),
      dao: ref.watch(coachDaoProvider),
    );
```

In tests and in early development, override this one provider with a fake.

### Reading data for a screen

```dart
@riverpod
Future<List<Coach>> coachList(Ref ref, CoachFilter filter) =>
    ref.watch(coachRepositoryProvider).search(filter);
```

```dart
class CoachesView extends ConsumerWidget {
  const CoachesView({required this.filter, super.key});
  final CoachFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coaches = ref.watch(coachListProvider(filter));

    return switch (coaches) {
      AsyncValue(value: final list?) =>
        list.isEmpty ? const NoCoachesFound() : CoachList(list),
      AsyncValue(error: final error?) => FailureView(
          failure: Failure.from(error),
          onRetry: () => ref.invalidate(coachListProvider(filter)),
        ),
      _ => const CoachListSkeleton(),
    };
  }
}
```

The order matters. Checking `value` first keeps old data on screen while a refresh runs or fails, which is the behaviour described in doc 03. `CoachFilter` needs `==`, so make it a Freezed class. Otherwise every rebuild creates a new provider.

### A controller with actions

```dart
@riverpod
class RatingController extends _$RatingController {
  @override
  FutureOr<void> build() {}

  Future<void> send(Rating rating) async {
    if (state.isLoading) return;             // ignore a second tap
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(sessionRepositoryProvider).rate(rating),
    );
    if (!ref.mounted) return;                // the user left the screen
    state = result;
  }
}
```

### Limit automatic retry

```dart
Duration? khatwaRetry(int retryCount, Object error) {
  if (error is! NetworkFailure || retryCount >= 3) return null;
  return Duration(milliseconds: 400 * (1 << retryCount));
}

runApp(ProviderScope(retry: khatwaRetry, child: const KhatwaApp()));
```

Automatic retry applies to a provider's `build`. So never start a payment inside `build`. Start it from a method, where nothing repeats it.

## Errors

Repositories translate every technical error into a `Failure`. Screens only know `Failure`.

```dart
sealed class Failure implements Exception {
  const Failure();

  static Failure from(Object error) =>
      error is Failure ? error : UnknownFailure(error);
}

final class NetworkFailure extends Failure { const NetworkFailure(); }
final class ServerFailure extends Failure { const ServerFailure(this.code); final String code; }
final class SessionExpiredFailure extends Failure { const SessionExpiredFailure(); }
final class PermissionFailure extends Failure { const PermissionFailure(this.permission); final AppPermission permission; }
final class SlotTakenFailure extends Failure { const SlotTakenFailure(this.nearest); final Slot? nearest; }
final class PaymentDeclinedFailure extends Failure { const PaymentDeclinedFailure(); }
final class UnknownFailure extends Failure { const UnknownFailure(this.cause); final Object cause; }
```

`FailureView` uses a `switch` on the failure to pick the icon, text and buttons of the matching error screen in Figma. Because `Failure` is sealed, a new failure without a screen does not compile. All failures must be in the same library, so keep them in one file or use `part`.

If a provider watches another provider that failed, the error arrives wrapped in `ProviderException`. Unwrap it in `Failure.from`.

**Cancelled is not failed.** If the user closes the payment sheet, go back to *Checkout* quietly.

## SOLID, with examples from this app

| Principle | Meaning | In Khatwa |
|---|---|---|
| **S**ingle responsibility | One reason to change | `RepCounter` counts. `FormChecker` judges. `CameraService` gives frames |
| **O**pen/closed | Add without editing old code | A new exercise is a new `ExerciseRules` class, not a new `if` |
| **L**iskov substitution | A replacement keeps the promise | `FakePaymentGateway` returns the same results and failures as `StripePaymentGateway` |
| **I**nterface segregation | Small interfaces | `LocationTracker` and `GeofenceService` are separate |
| **D**ependency inversion | Depend on interfaces | Booking knows `PaymentGateway`, never `Stripe` |

## Design patterns, where they are useful

| Pattern | Where | Problem it solves |
|---|---|---|
| **Repository** | Every feature | Screens do not care if data is from the network or the phone |
| **Strategy** | `PaymentGateway`, `ExerciseRules` | Swap Stripe for another provider, or squat for lunge |
| **Adapter** | Around ML Kit, LiveKit, RevenueCat | A package can change without touching the domain |
| **State** | Booking, call, rep counter | Impossible states cannot exist |
| **Facade** | `WorkoutSession` | One simple object over camera, pose, counter and timer |
| **Observer** | Riverpod, Drift streams | The screen follows the data |
| **Command** | Outbox items | An action can be stored and repeated later |
| **Factory** | `Failure.from`, DTO to entity | One place decides what to create |

Do not add a pattern because it is on this list. Add it when you feel the problem in the third column.

### State pattern with sealed classes

```dart
sealed class CallState { const CallState(); }
final class CallConnecting extends CallState { const CallConnecting(); }
final class CallLive extends CallState {
  const CallLive({required this.micOn, required this.cameraOn, required this.quality});
  final bool micOn;
  final bool cameraOn;
  final CallQuality quality;
}
final class CallReconnecting extends CallState { const CallReconnecting(); }
final class CallDropped extends CallState { const CallDropped(this.timeLeft); final Duration timeLeft; }
final class CallEnded extends CallState { const CallEnded(); }
```

With separate booleans (`isLoading`, `isConnected`, `hasError`) you could be connected and failed at once. Here you cannot.

## Use cases: only when they earn their place

Write a use case when an action **joins several repositories** or **holds a real rule**.

```dart
final class FinishWorkout {
  const FinishWorkout(this._workouts, this._outbox, this._clock);
  final WorkoutRepository _workouts;
  final Outbox _outbox;
  final Clock _clock;

  Future<WorkoutSummary> call(ActiveWorkout workout) async {
    final summary = WorkoutSummary.from(workout, finishedAt: _clock.now());
    await _workouts.saveWithOutbox(summary, _outbox);   // SYNC-3: one transaction
    return summary;
  }
}
```

If a use case only calls `repository.getCoach(id)`, delete it and call the repository.

## Value objects

```dart
final class Money {
  const Money.millimes(this.amount) : assert(amount >= 0);
  final int amount;                                     // PAY-1

  Money operator +(Money other) => Money.millimes(amount + other.amount);

  @override
  bool operator ==(Object other) => other is Money && other.amount == amount;
  @override
  int get hashCode => amount.hashCode;
}
```

Formatting ("46.500 TND", "46.500 د.ت") belongs in presentation, because it depends on the language.

## Clean code rules for this project

1. A name says what it is: `holdExpiresAt`, not `date2`.
2. A function does one thing. If you need "and" to describe it, split it.
3. A widget's `build` longer than about 60 lines should be split into widgets, not into `_buildX()` methods.
4. No plain numbers in widgets. Use `AppSizes` (flutter_screenutil): `AppSizes.w16`, not `16`.
5. No text in widgets. Use the localisation files, even for one word.
6. Comments explain **why**, not what.
7. No `print`. Use one logger that hides tokens and phone numbers.
8. `BuildContext` never goes into a controller or repository. The screen listens and navigates.
9. Time comes from an injected `Clock`, so tests can control it.
10. Delete unused code. Git remembers it.

## Coming from BLoC

| BLoC | Riverpod |
|---|---|
| `Cubit<State>` | `Notifier` class |
| `BlocProvider` | The provider itself. No widget needed |
| `RepositoryProvider`, `get_it` | `@Riverpod(keepAlive: true)` function |
| `BlocBuilder` | `ref.watch` |
| `BlocListener` | `ref.listen` |
| `buildWhen` | `ref.watch(provider.select((s) => s.price))` |
| `context.read<X>().doIt()` | `ref.read(xProvider.notifier).doIt()` |
| Loading, loaded, error states | `AsyncValue` |

Three habits to change: watch in `build`, read in callbacks, and let providers dispose themselves.
