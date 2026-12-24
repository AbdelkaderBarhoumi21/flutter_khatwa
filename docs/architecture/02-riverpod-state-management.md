# 02. State management with Riverpod 3

Riverpod does two jobs in Khatwa:

1. **Dependency injection**: it gives each class what it needs (a repository, a client).
2. **State**: it holds what the screen shows, and rebuilds the screen when it changes.

We use **code generation** (`@riverpod`). You write a function or a class; `build_runner` writes the provider.

## Start the code generator

Keep this running in a terminal while you code:

```sh
dart run build_runner watch -d
```

Every file with `@riverpod` has a `part 'file_name.g.dart';` line. The generator writes that file. Never edit it.

## Which provider for what

| Need | Write | Generated name |
|---|---|---|
| Give a service or repository to others | `@Riverpod(keepAlive: true)` function | `settingsRepositoryProvider` |
| Read data once | `@riverpod Future<T> name(Ref ref)` | `coachListProvider` |
| Follow data that changes | `@riverpod Stream<T> name(Ref ref)` | `bookingStatusProvider` |
| A screen or app state with actions | `@riverpod class Name extends _$Name` | `themeModeControllerProvider` |
| Text being typed, a toggle inside one widget | `StatefulWidget` state | none. Not everything is a provider |

`keepAlive: true` means "never dispose". Use it for services and app-wide state (theme, language, router). Screen data uses the default, so it is disposed when nobody watches it.

## Dependency injection, step by step

The interface lives in **domain**. The provider in **data** decides which class is used.

```dart
// domain: the contract
abstract interface class SettingsRepository {
  ThemePreference readTheme();
  Future<void> saveTheme(ThemePreference value);
}

// data: the choice
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  return SharedPrefsSettingsRepository(ref.watch(sharedPreferencesProvider));
}
```

The controller asks for `settingsRepositoryProvider` and only sees the interface. In tests:

```dart
final container = ProviderContainer.test(
  overrides: [
    settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
  ],
);
```

## Values that need `await` before the app starts

`SharedPreferencesWithCache.create()` is async. Providers should not do async work just to exist, so:

1. The provider throws if nobody overrides it (`core/storage/shared_preferences_provider.dart`).
2. `bootstrap()` opens the store, then starts the app with `overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]`.

Now every provider can read the store **synchronously**. That is why the theme is right on the first frame, with no flash.

## A controller with actions

The theme controller (full code in [06-example-feature-settings.md](06-example-feature-settings.md)):

```dart
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() =>
      _toThemeMode(ref.watch(settingsRepositoryProvider).readTheme());

  Future<void> select(ThemePreference preference) async {
    state = _toThemeMode(preference);
    await ref.read(settingsRepositoryProvider).saveTheme(preference);
  }
}
```

For an action that can fail (send a rating, book a slot), the state is an `AsyncValue`:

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

## Showing data on a screen

```dart
class CoachesView extends ConsumerWidget {
  const CoachesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coaches = ref.watch(coachListProvider);

    return switch (coaches) {
      AsyncValue(value: final list?) => list.isEmpty
          ? StateMessage(
              icon: AppIcons.empty,
              title: context.l10n.noCoachesTitle,
              message: context.l10n.noCoachesMessage,
            )
          : CoachList(coaches: list),
      AsyncValue(error: final error?) => FailureView(
          failure: failureOf(error),
          onRetry: () => ref.invalidate(coachListProvider),
        ),
      _ => Column(
          spacing: AppSizes.h12,
          children: List.generate(4, (_) => const SkeletonCard()),
        ),
    };
  }
}
```

The order matters: checking `value` first keeps old data on screen while a refresh runs or fails.

## Three habits

| Where | Use | Why |
|---|---|---|
| In `build` | `ref.watch(provider)` | Rebuilds when it changes |
| In callbacks (`onPressed`) | `ref.read(provider.notifier).action()` | Reads once, no rebuild |
| To react once (navigate, snack bar) | `ref.listen(provider, (prev, next) {...})` | Side effects, not UI |

Rebuild less with `select`: `ref.watch(bookingProvider.select((b) => b.total))`.

## What Riverpod 3 changed, and how we use it

| Change | In Khatwa |
|---|---|
| One `Ref` type | Write `Ref ref` everywhere |
| Failed providers retry automatically (up to 10 times) | We allow 3 retries, network failures only: `core/riverpod/retry_policy.dart` |
| `ref.mounted` | Check it after every `await` in a controller |
| Providers pause when their widget is hidden | Keep live calls and runs in `keepAlive` providers |
| `AsyncValue` is sealed | Use `switch`; the compiler finds missing cases |
| `StateProvider`, `StateNotifierProvider`, `ChangeNotifierProvider` are legacy | Do not use them |

Never start a payment inside a provider's `build`: automatic retry would repeat it. Start it from a method.

## The retry policy

### `lib/core/riverpod/retry_policy.dart`

```dart
import '../error/failure.dart';

/// Riverpod 3 retries a failed provider up to 10 times by default.
/// Khatwa retries only network failures, 3 times: 400, 800, 1600 ms.
///
/// Retry applies to a provider's `build`. Never start a payment in
/// `build`: start it from a method, where nothing repeats it.
Duration? khatwaRetry(int retryCount, Object error) {
  if (error is! NetworkFailure || retryCount >= 3) return null;
  return Duration(milliseconds: 400 * (1 << retryCount));
}
```

## Coming from BLoC

| BLoC | Riverpod |
|---|---|
| `Cubit<State>` | `Notifier` class |
| `BlocProvider`, `RepositoryProvider`, `get_it` | The provider itself |
| `BlocBuilder` | `ref.watch` |
| `BlocListener` | `ref.listen` |
| `buildWhen` | `ref.watch(provider.select(...))` |
| `context.read<X>().doIt()` | `ref.read(xProvider.notifier).doIt()` |
