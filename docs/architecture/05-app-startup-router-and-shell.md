# 05. App startup, router and shell

How the app starts, which services it opens, and how the five tabs work.

```mermaid
sequenceDiagram
  participant M as main()
  participant B as bootstrap()
  participant F as Firebase
  participant S as Supabase
  participant P as SharedPreferences
  participant A as KhatwaApp
  M->>B: call
  B->>B: check env values
  B->>F: initializeApp
  B->>S: initialize(url, anonKey)
  B->>P: SharedPreferencesWithCache.create
  B->>A: runApp(ProviderScope(overrides, retry))
  A->>A: watch theme, locale, router
```

## Build-time values

### `lib/app/env.dart`

```dart
/// Values given at build time with `--dart-define-from-file`.
///
/// ```sh
/// flutter run --dart-define-from-file=env/dev.json
/// ```
///
/// Only public keys go here. The Supabase anon key is public: Row Level
/// Security protects the data. The service role key never goes in the app.
abstract final class AppEnv {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Stops the app early, with a clear message, if a value is missing.
  static void ensureValid() {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Missing SUPABASE_URL or SUPABASE_ANON_KEY. '
        'Run with --dart-define-from-file=env/dev.json',
      );
    }
  }
}
```

## Services the data layer needs

### `lib/core/network/supabase_client_provider.dart`

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'supabase_client_provider.g.dart';

/// The Supabase client, for data sources only.
///
/// Screens, notifiers and repositories never read it: they talk to repository
/// interfaces. Moving to your own API later changes the data layer only.
@Riverpod(keepAlive: true)
SupabaseClient supabaseClient(Ref ref) => Supabase.instance.client;
```

### `lib/core/storage/shared_preferences_provider.dart`

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_provider.g.dart';

/// The app's small key-value store.
///
/// It needs `await` to open, and providers should not start async work
/// just to exist. So `bootstrap()` opens it before `runApp` and
/// overrides this provider with the ready instance.
@Riverpod(keepAlive: true)
SharedPreferencesWithCache sharedPreferences(Ref ref) {
  throw UnimplementedError('Overridden in bootstrap()');
}
```

## Bootstrap and `main`

`lib/firebase_options.dart` is written by `flutterfire configure` (see [project/03](../project/03-backend-supabase-and-firebase.md)). The import below fails until you run it.

### `lib/app/bootstrap.dart`

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/riverpod/retry_policy.dart';
import '../core/storage/shared_preferences_provider.dart';
import '../features/settings/data/datasources/settings_local_data_source.dart';
import '../firebase_options.dart';
import 'app.dart';
import 'env.dart';

/// Everything that must be ready before the first frame, in order.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppEnv.ensureValid();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Supabase.initialize(
    url: AppEnv.supabaseUrl,
    anonKey: AppEnv.supabaseAnonKey,
  );

  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: SharedPrefsSettingsLocalDataSource.keys,
    ),
  );

  runApp(
    ProviderScope(
      retry: khatwaRetry,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const KhatwaApp(),
    ),
  );
}
```

### `lib/main.dart`

```dart
import 'app/bootstrap.dart';

void main() => bootstrap();
```

## The app widget

### `lib/app/app.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/design_system/design_system.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../features/settings/presentation/notifiers/locale_notifier.dart';
import '../features/settings/presentation/notifiers/theme_mode_notifier.dart';
import 'router/app_router.dart';

/// The root widget: theme, language and router. Nothing else.
class KhatwaApp extends ConsumerWidget {
  const KhatwaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);

    // ScreenUtil must wrap MaterialApp: every AppSizes getter and text
    // style reads the screen size it stores. The theme is built inside
    // the builder, after ScreenUtil is ready.
    return ScreenUtilInit(
      designSize: AppLayout.designSize,
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, _) => MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
        // Big text stays readable without breaking fixed-height parts.
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: AppLayout.maxTextScale,
          child: child!,
        ),
      ),
    );
  }
}
```

`ScreenUtilInit` wraps `MaterialApp.router`, because every `AppSizes` value and text style reads the screen size it stores. The theme is built inside its `builder`, after ScreenUtil is ready ([design_system/03](../design_system/03_design_size_and_screenutil.md)).

`MediaQuery.withClampedTextScaling` lets text grow up to 150%. Users with big text can still read, and fixed-height parts (bottom nav, OTP cells) do not break.

## Routes

### `lib/app/router/app_routes.dart`

```dart
/// Every route path of the app, in one place.
///
/// Never type a path string in a screen: `context.go(AppRoutes.coaches)`.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String train = '/train';
  static const String map = '/map';
  static const String coaches = '/coaches';
  static const String me = '/me';

  /// Developer screen with every shared widget. Debug builds only.
  static const String designSystem = '/design-system';
}
```

### `lib/app/router/app_router.dart`

```dart
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dev/design_system_gallery_screen.dart';
import '../shell/coming_soon_screen.dart';
import '../shell/main_shell.dart';
import 'app_routes.dart';

part 'app_router.g.dart';

/// The app's router. Kept alive: there is one for the app's whole life.
///
/// The five tabs are a [StatefulShellRoute]: each tab keeps its own
/// history, so going back to Coaches shows the coach you left.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: kDebugMode,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          _tab(AppRoutes.home, ShellTab.home),
          _tab(AppRoutes.train, ShellTab.train),
          _tab(AppRoutes.map, ShellTab.map),
          _tab(AppRoutes.coaches, ShellTab.coaches),
          _tab(AppRoutes.me, ShellTab.me),
        ],
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.designSystem,
          builder: (context, state) => const DesignSystemGalleryScreen(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}

/// One tab. Replace [ComingSoonScreen] with the feature's screen
/// when you build it.
StatefulShellBranch _tab(String path, ShellTab tab) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: path,
        builder: (context, state) => ComingSoonScreen(tab: tab),
      ),
    ],
  );
}
```

## The shell: five tabs and the floating bottom nav

### `lib/app/shell/main_shell.dart`

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/design_system.dart';
import '../../core/l10n/l10n_context.dart';

/// The five tabs, in the order of the bottom nav.
enum ShellTab { home, train, map, coaches, me }

/// The screen frame with the floating bottom nav.
class MainShell extends StatelessWidget {
  const MainShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      extendBody: true, // content scrolls under the floating nav
      body: shell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: shell.currentIndex,
        onSelected: (index) => shell.goBranch(
          index,
          // Tapping the current tab again goes back to its first screen.
          initialLocation: index == shell.currentIndex,
        ),
        items: [
          AppNavItem(icon: AppIcons.home, label: l10n.navHome),
          AppNavItem(icon: AppIcons.train, label: l10n.navTrain),
          AppNavItem(icon: AppIcons.map, label: l10n.navMap),
          AppNavItem(icon: AppIcons.coaches, label: l10n.navCoaches),
          AppNavItem(icon: AppIcons.me, label: l10n.navMe),
        ],
      ),
    );
  }
}
```

### `lib/app/shell/coming_soon_screen.dart`

```dart
import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/l10n/l10n_context.dart';
import 'main_shell.dart';

/// Placeholder for a tab that is not built yet.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({required this.tab, super.key});

  final ShellTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (tab) {
      ShellTab.home => l10n.navHome,
      ShellTab.train => l10n.navTrain,
      ShellTab.map => l10n.navMap,
      ShellTab.coaches => l10n.navCoaches,
      ShellTab.me => l10n.navMe,
    };

    return Scaffold(
      appBar: AppTopBar(title: title),
      body: Center(
        child: StateMessage(
          icon: AppIcons.empty,
          title: l10n.comingSoonTitle,
          message: l10n.comingSoonMessage,
        ),
      ),
    );
  }
}
```

When you build a feature, replace `ComingSoonScreen` for its tab in `_tab(...)`, and add its sub-routes under the tab's `GoRoute`:

```dart
StatefulShellBranch(
  routes: [
    GoRoute(
      path: AppRoutes.coaches,
      builder: (context, state) => const CoachesScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              CoachScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
),
```

## Run it

```sh
dart run build_runner build -d
flutter run --dart-define-from-file=env/dev.json
```

To open the design system gallery in a debug build, add a button somewhere temporary or call `context.push(AppRoutes.designSystem)`.
