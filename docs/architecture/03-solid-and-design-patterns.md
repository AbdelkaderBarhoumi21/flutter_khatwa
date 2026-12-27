# 03. SOLID and design patterns

Each principle and pattern below points to **real code in these docs**, so you can see it, not only read about it.

## SOLID

| Principle | Meaning | Where you see it |
|---|---|---|
| **S**ingle responsibility | One reason to change | `AppColors` holds colors, `AppTypography` text, `AppTheme` only assembles them. `AppTextField` draws a field; the look lives in `inputDecorationTheme` |
| **O**pen/closed | Add without editing old code | A new button style is a new value of `AppButtonVariant` with its own palette. `AppButton.build` does not change. A new token is added once to `AppColors` and both themes get it through `AppTheme._build` |
| **L**iskov substitution | A replacement keeps the promise | Any `SettingsRepository` (shared preferences, a fake in tests) returns the same defaults for unknown values |
| **I**nterface segregation | Small, focused interfaces | Map colors are a separate `AppMapColors` extension, so screens without maps never see them. `SettingsRepository` has only what settings need |
| **D**ependency inversion | Depend on interfaces, not classes | `ThemeModeNotifier` depends on `SettingsRepository`, never on `SharedPreferencesWithCache`. `SettingsRepositoryImpl` depends on `SettingsLocalDataSource`, never on the package. Widgets get texts and callbacks, never a repository |

## Design patterns

| Pattern | Where | Problem it solves |
|---|---|---|
| **Repository** | `SettingsRepository`, later every feature | Screens do not care where data comes from |
| **Data source** | `SettingsLocalDataSource`, later `CoachRemoteDataSource` and others | One class per technology; the repository mixes remote and local and stays easy to test |
| **Strategy** | `AppButtonVariant.palette()`, `StatusTone.palette()`, `CallButtonVariant.palette()` | Each variant owns its colors. No `if (style == ...)` in widgets |
| **Factory** | `AppTheme.light()`, `AppTheme.dark()`, `AppColorScheme.from()`, `Failure.from()` | One place decides how an object is built |
| **Builder** | `AppTheme._build(colors, mapColors, brightness)` | A big `ThemeData` assembled from small parts (`AppComponentThemes`) |
| **Adapter** | `AppColorScheme`, `AppTextTheme` | Our tokens adapted to Material's `ColorScheme` and `TextTheme` |
| **Sealed state** | `Failure`, `ListRowTrailing`, `AsyncValue` | Impossible states cannot be written; `switch` must handle every case |
| **Observer** | Riverpod (`ref.watch`) | The screen follows the data |
| **Facade** | `bootstrap()`, `design_system.dart` | One call or one import hides many parts |
| **Dependency injection** | Riverpod providers, `overrideWithValue` | Swap real for fake in tests |
| **Composition over inheritance** | Every widget | Widgets are built from smaller widgets, never extended |

Do not add a pattern because it is on this list. Add it when you feel the problem in the third column.

## Sealed classes in practice

`ListRowTrailing` (see [50_list_row.md](../design_system/50_list_row.md)) shows why sealed classes beat flags:

```dart
// With flags you could write a switch with no callback, or two trailings:
AppListRow(showSwitch: true, showChevron: true, switchValue: null);

// With a sealed class each kind carries exactly its data:
AppListRow(trailing: TrailingSwitch(value: on, onChanged: toggle));
```

And the widget must handle every kind, or it does not compile:

```dart
return switch (trailing) {
  TrailingChevron() => chevron,
  TrailingValueChevron(:final value) => ...,
  TrailingValue(:final value) => ...,
  TrailingSwitch(:final value, :final onChanged) => ...,
  TrailingCheck() => ...,
  TrailingNone() => const SizedBox.shrink(),
};
```

## Enhanced enums as strategies

```dart
enum AppButtonVariant {
  primary, secondary, ghost, outline, danger, inverse, wallet;

  ComponentPalette palette(AppColors c) => switch (this) {
        primary => ComponentPalette(background: c.brandPrimary, foreground: c.brandOnPrimary),
        // one line per style
      };
}
```

The widget only does `variant.palette(context.colors)`. Adding a style touches the enum, never the widget's layout code.
