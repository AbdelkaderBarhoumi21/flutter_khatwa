# 06. Example feature: settings (theme and language)

A small feature that goes through **all three layers**. Copy its shape for every feature.

```mermaid
flowchart LR
  A[KhatwaApp] -- watch --> TN[ThemeModeNotifier]
  A -- watch --> LN[LocaleNotifier]
  TN --> R[SettingsRepository interface]
  LN --> R
  RI[SettingsRepositoryImpl] -. implements .-> R
  RI --> DS[SettingsLocalDataSource]
  DS --> SP[(SharedPreferencesWithCache)]
```

```
lib/features/settings/
  data/
    datasources/
      settings_local_data_source.dart
    repositories/
      settings_repository_impl.dart
    providers.dart
  domain/
    entities/
      app_settings.dart
    repositories/
      settings_repository.dart
  presentation/
    notifiers/
      theme_mode_notifier.dart
      locale_notifier.dart
```

| Layer | File | Job |
|---|---|---|
| domain | `entities/app_settings.dart` | The choices, in pure Dart |
| domain | `repositories/settings_repository.dart` | What the feature needs, as an interface |
| data | `datasources/settings_local_data_source.dart` | Reads and writes raw strings in shared preferences |
| data | `repositories/settings_repository_impl.dart` | Turns strings into enums and back |
| data | `providers.dart` | Which implementations the app uses |
| presentation | `notifiers/theme_mode_notifier.dart` | Turns the choice into Flutter's `ThemeMode` |
| presentation | `notifiers/locale_notifier.dart` | Turns the choice into a `Locale` |

There is no `models/` folder (nothing to parse) and no `usecases/` folder (no rule that joins repositories). Do not create empty folders.

## Domain

The domain does not import Flutter, so it cannot use `ThemeMode` or `Locale`. It has its own enums.

### `lib/features/settings/domain/entities/app_settings.dart`

```dart
/// The user's theme choice. Pure Dart: no Flutter `ThemeMode` here,
/// because the domain layer never imports Flutter.
enum ThemePreference { system, light, dark }

/// The user's language choice.
enum LanguagePreference { system, english, arabic }
```

### `lib/features/settings/domain/repositories/settings_repository.dart`

```dart
import '../entities/app_settings.dart';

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

### `lib/features/settings/data/datasources/settings_local_data_source.dart`

```dart
import 'package:shared_preferences/shared_preferences.dart';

/// Raw access to the saved settings. It knows shared preferences and
/// nothing about Khatwa's enums: that is the repository's job.
abstract interface class SettingsLocalDataSource {
  String? readThemeName();
  Future<void> saveThemeName(String name);

  String? readLanguageName();
  Future<void> saveLanguageName(String name);
}

/// [SettingsLocalDataSource] stored in shared preferences.
final class SharedPrefsSettingsLocalDataSource
    implements SettingsLocalDataSource {
  const SharedPrefsSettingsLocalDataSource(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String themeKey = 'settings.theme';
  static const String languageKey = 'settings.language';

  /// The keys this data source uses. The cache only loads these.
  static const Set<String> keys = {themeKey, languageKey};

  @override
  String? readThemeName() => _prefs.getString(themeKey);

  @override
  Future<void> saveThemeName(String name) => _prefs.setString(themeKey, name);

  @override
  String? readLanguageName() => _prefs.getString(languageKey);

  @override
  Future<void> saveLanguageName(String name) =>
      _prefs.setString(languageKey, name);
}
```

### `lib/features/settings/data/repositories/settings_repository_impl.dart`

```dart
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

/// [SettingsRepository] on top of a [SettingsLocalDataSource].
/// Turns saved names into enums, with safe defaults.
final class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._local);

  final SettingsLocalDataSource _local;

  @override
  ThemePreference readTheme() =>
      _byName(ThemePreference.values, _local.readThemeName()) ??
      ThemePreference.system;

  @override
  Future<void> saveTheme(ThemePreference value) =>
      _local.saveThemeName(value.name);

  @override
  LanguagePreference readLanguage() =>
      _byName(LanguagePreference.values, _local.readLanguageName()) ??
      LanguagePreference.system;

  @override
  Future<void> saveLanguage(LanguagePreference value) =>
      _local.saveLanguageName(value.name);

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

### `lib/features/settings/data/providers.dart`

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/repositories/settings_repository.dart';
import 'datasources/settings_local_data_source.dart';
import 'repositories/settings_repository_impl.dart';

part 'providers.g.dart';

/// Where the raw values are stored.
@Riverpod(keepAlive: true)
SettingsLocalDataSource settingsLocalDataSource(Ref ref) {
  return SharedPrefsSettingsLocalDataSource(
    ref.watch(sharedPreferencesProvider),
  );
}

/// The one place that decides which [SettingsRepository] the app uses.
/// Tests override this provider (or the data source) with a fake.
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  return SettingsRepositoryImpl(ref.watch(settingsLocalDataSourceProvider));
}
```

## Presentation

riverpod_generator removes a trailing `Notifier` from provider names, so `ThemeModeNotifier` gives `themeModeProvider`.

### `lib/features/settings/presentation/notifiers/theme_mode_notifier.dart`

```dart
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers.dart';
import '../../domain/entities/app_settings.dart';

part 'theme_mode_notifier.g.dart';

/// The theme the app shows. `KhatwaApp` watches `themeModeProvider`.
@Riverpod(keepAlive: true)
class ThemeModeNotifier extends _$ThemeModeNotifier {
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

### `lib/features/settings/presentation/notifiers/locale_notifier.dart`

```dart
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers.dart';
import '../../domain/entities/app_settings.dart';

part 'locale_notifier.g.dart';

/// The app language. Null means "follow the phone".
/// `KhatwaApp` watches `localeProvider`.
@Riverpod(keepAlive: true)
class LocaleNotifier extends _$LocaleNotifier {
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
    value: ref.watch(themeModeProvider) == ThemeMode.dark,
    onChanged: (on) => ref
        .read(themeModeProvider.notifier)
        .select(on ? ThemePreference.dark : ThemePreference.light),
  ),
)
```

## Test it

Two levels, each with its own fake:

| Test | Fakes | Checks |
|---|---|---|
| Repository | `SettingsLocalDataSource` | Names become enums; unknown names give defaults |
| Notifier | `SettingsRepository` | The state changes and the choice is saved |

```dart
class FakeSettingsLocalDataSource implements SettingsLocalDataSource {
  String? theme;
  String? language;

  @override
  String? readThemeName() => theme;
  @override
  Future<void> saveThemeName(String name) async => theme = name;
  @override
  String? readLanguageName() => language;
  @override
  Future<void> saveLanguageName(String name) async => language = name;
}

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
  test('an unknown saved theme falls back to system', () {
    final local = FakeSettingsLocalDataSource()..theme = 'sepia';
    final repository = SettingsRepositoryImpl(local);

    expect(repository.readTheme(), ThemePreference.system);
  });

  test('selecting dark saves it and changes the mode', () async {
    final fake = FakeSettingsRepository();
    final container = ProviderContainer.test(
      overrides: [settingsRepositoryProvider.overrideWithValue(fake)],
    );

    await container
        .read(themeModeProvider.notifier)
        .select(ThemePreference.dark);

    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(fake.theme, ThemePreference.dark);
  });
}
```
