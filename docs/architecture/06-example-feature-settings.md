# 06. Example feature: settings (theme and language)

A small feature that goes through **all three layers**. Copy its shape for every feature.

```mermaid
flowchart LR
  A[KhatwaApp] -- watch --> TC[ThemeModeController]
  A -- watch --> LC[LocaleController]
  TC --> R[SettingsRepository interface]
  LC --> R
  RI[SharedPrefsSettingsRepository] -. implements .-> R
  RI --> SP[(SharedPreferencesWithCache)]
```

| Layer | File | Job |
|---|---|---|
| domain | `app_settings.dart` | The choices, in pure Dart |
| domain | `settings_repository.dart` | What the feature needs, as an interface |
| data | `shared_prefs_settings_repository.dart` | Where the values are stored |
| data | `settings_repository_provider.dart` | Which implementation the app uses |
| presentation | `theme_mode_controller.dart` | Turns the choice into Flutter's `ThemeMode` |
| presentation | `locale_controller.dart` | Turns the choice into a `Locale` |

## Domain

The domain does not import Flutter, so it cannot use `ThemeMode` or `Locale`. It has its own enums.

### `lib/features/settings/domain/app_settings.dart`

```dart
/// The user's theme choice. Pure Dart: no Flutter `ThemeMode` here,
/// because the domain layer never imports Flutter.
enum ThemePreference { system, light, dark }

/// The user's language choice.
enum LanguagePreference { system, english, arabic }
```

### `lib/features/settings/domain/settings_repository.dart`

```dart
import 'app_settings.dart';

/// Reads and saves the user's app settings.
///
/// The domain owns this interface. The data layer decides where the
/// values live (dependency inversion).
abstract interface class SettingsRepository {
  ThemePreference readTheme();
  Future<void> saveTheme(ThemePreference value);

  LanguagePreference readLanguage();
  Future<void> saveLanguage(LanguagePreference value);
}
```

## Data

### `lib/features/settings/data/shared_prefs_settings_repository.dart`

```dart
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

/// [SettingsRepository] stored in shared preferences.
final class SharedPrefsSettingsRepository implements SettingsRepository {
  const SharedPrefsSettingsRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String themeKey = 'settings.theme';
  static const String languageKey = 'settings.language';

  /// The keys this repository uses. The cache only loads these.
  static const Set<String> keys = {themeKey, languageKey};

  @override
  ThemePreference readTheme() =>
      _byName(ThemePreference.values, _prefs.getString(themeKey)) ??
      ThemePreference.system;

  @override
  Future<void> saveTheme(ThemePreference value) =>
      _prefs.setString(themeKey, value.name);

  @override
  LanguagePreference readLanguage() =>
      _byName(LanguagePreference.values, _prefs.getString(languageKey)) ??
      LanguagePreference.system;

  @override
  Future<void> saveLanguage(LanguagePreference value) =>
      _prefs.setString(languageKey, value.name);

  /// Finds an enum value by its saved name. Unknown names (from an old
  /// app version) give null instead of crashing.
  static T? _byName<T extends Enum>(List<T> values, String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
```

### `lib/features/settings/data/settings_repository_provider.dart`

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/settings_repository.dart';
import 'shared_prefs_settings_repository.dart';

part 'settings_repository_provider.g.dart';

/// The one place that decides which [SettingsRepository] the app uses.
/// Tests override this provider with a fake.
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  return SharedPrefsSettingsRepository(ref.watch(sharedPreferencesProvider));
}
```

## Presentation

### `lib/features/settings/presentation/theme_mode_controller.dart`

```dart
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/settings_repository_provider.dart';
import '../domain/app_settings.dart';

part 'theme_mode_controller.g.dart';

/// The theme the app shows. `KhatwaApp` watches it.
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() {
    final saved = ref.watch(settingsRepositoryProvider).readTheme();
    return _toThemeMode(saved);
  }

  Future<void> select(ThemePreference preference) async {
    state = _toThemeMode(preference); // change the screen at once
    await ref.read(settingsRepositoryProvider).saveTheme(preference);
  }

  static ThemeMode _toThemeMode(ThemePreference preference) {
    return switch (preference) {
      ThemePreference.system => ThemeMode.system,
      ThemePreference.light => ThemeMode.light,
      ThemePreference.dark => ThemeMode.dark,
    };
  }
}
```

### `lib/features/settings/presentation/locale_controller.dart`

```dart
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/settings_repository_provider.dart';
import '../domain/app_settings.dart';

part 'locale_controller.g.dart';

/// The app language. Null means "follow the phone".
@Riverpod(keepAlive: true)
class LocaleController extends _$LocaleController {
  @override
  Locale? build() {
    final saved = ref.watch(settingsRepositoryProvider).readLanguage();
    return _toLocale(saved);
  }

  Future<void> select(LanguagePreference preference) async {
    state = _toLocale(preference);
    await ref.read(settingsRepositoryProvider).saveLanguage(preference);
  }

  static Locale? _toLocale(LanguagePreference preference) {
    return switch (preference) {
      LanguagePreference.system => null,
      LanguagePreference.english => const Locale('en'),
      LanguagePreference.arabic => const Locale('ar'),
    };
  }
}
```

## Use it from a settings screen

```dart
AppListRow(
  icon: AppIcons.info,
  title: context.l10n.themeDark,
  trailing: TrailingSwitch(
    value: ref.watch(themeModeControllerProvider) == ThemeMode.dark,
    onChanged: (on) => ref
        .read(themeModeControllerProvider.notifier)
        .select(on ? ThemePreference.dark : ThemePreference.light),
  ),
)
```

## Test it

```dart
class FakeSettingsRepository implements SettingsRepository {
  ThemePreference theme = ThemePreference.system;
  LanguagePreference language = LanguagePreference.system;

  @override
  ThemePreference readTheme() => theme;
  @override
  Future<void> saveTheme(ThemePreference value) async => theme = value;
  @override
  LanguagePreference readLanguage() => language;
  @override
  Future<void> saveLanguage(LanguagePreference value) async =>
      language = value;
}

void main() {
  test('selecting dark saves it and changes the mode', () async {
    final fake = FakeSettingsRepository();
    final container = ProviderContainer.test(
      overrides: [settingsRepositoryProvider.overrideWithValue(fake)],
    );

    await container
        .read(themeModeControllerProvider.notifier)
        .select(ThemePreference.dark);

    expect(container.read(themeModeControllerProvider), ThemeMode.dark);
    expect(fake.theme, ThemePreference.dark);
  });
}
```
