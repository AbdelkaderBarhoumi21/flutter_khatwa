# 04. Errors and localization

## Errors: one sealed `Failure` family

Repositories translate every technical error (HTTP, Postgres, plugin) into a `Failure`. Screens only know `Failure`, and show it with `FailureView`.

```mermaid
flowchart LR
  E[PostgrestException, SocketException, ...] --> DS[Data source]
  DS -- rethrows raw --> R[Repository implementation]
  R -- throws --> F[Failure]
  F --> N[Notifier AsyncValue.error]
  N --> V[FailureView]
```

### `lib/core/error/failure.dart`

```dart
/// Every error a screen can show, as one sealed family.
///
/// Repositories catch technical errors (HTTP, SQL, plugin) and throw one
/// of these. Screens only know [Failure]. Because the class is sealed, a
/// `switch` over it must handle every kind: a new failure without an
/// error screen does not compile.
///
/// All subclasses must live in this file (a sealed class's library).
/// Pure Dart: the domain layer may import it.
sealed class Failure implements Exception {
  const Failure();

  /// Keeps a [Failure] as it is and wraps anything else.
  static Failure from(Object error) =>
      error is Failure ? error : UnknownFailure(error);
}

/// No internet, or the server did not answer in time.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// The server answered with an error. [code] is for logs, not users.
final class ServerFailure extends Failure {
  const ServerFailure(this.code);
  final String code;
}

/// The sign-in expired and could not be refreshed.
final class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure();
}

/// The user refused a permission (camera, location, notifications).
final class PermissionFailure extends Failure {
  const PermissionFailure(this.permission);

  /// Such as `camera`. Used to pick the right text.
  final String permission;
}

/// The thing asked for does not exist (deleted coach, old link).
final class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// Anything we did not expect. Report [cause] to crash reporting.
final class UnknownFailure extends Failure {
  const UnknownFailure(this.cause);
  final Object cause;
}
```

When a feature needs its own failure (for example `SlotTakenFailure` for booking), add it **to this file**: subclasses of a sealed class must be in the same library. The compiler then shows every `switch` that must handle it.

### Mapping a backend error in a repository

```dart
Future<List<Coach>> search(CoachFilter filter) async {
  try {
    final rows = await _client.from('coaches').select().eq('active', true);
    return rows.map(CoachDto.fromJson).map((dto) => dto.toEntity()).toList();
  } on SocketException {
    throw const NetworkFailure();
  } on PostgrestException catch (e) {
    throw ServerFailure(e.code ?? 'postgrest');
  }
}
```

### The error screen

### `lib/core/error/failure_view.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;

import '../design_system/design_system.dart';
import '../l10n/l10n_context.dart';
import 'failure.dart';

/// Turns any error that reached the UI into a [Failure].
///
/// A provider that watches a failed provider receives the error wrapped
/// in a [ProviderException]. This unwraps it first.
Failure failureOf(Object error) {
  if (error is ProviderException) return failureOf(error.exception);
  return Failure.from(error);
}

/// The error screen for a [Failure]: a [StateMessage] in the middle and
/// the action button in the footer, as the Figma `State message` says.
///
/// ```dart
/// AsyncValue(error: final error?) => FailureView(
///   failure: failureOf(error),
///   onRetry: () => ref.invalidate(coachListProvider),
/// ),
/// ```
class FailureView extends StatelessWidget {
  const FailureView({
    required this.failure,
    required this.onRetry,
    super.key,
    this.onSignIn,
    this.onOpenSettings,
  });

  final Failure failure;
  final VoidCallback onRetry;
  final VoidCallback? onSignIn;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final retry = AppButton(
      label: l10n.retry,
      onPressed: onRetry,
      expand: true,
    );

    final (StateMessage message, Widget? action) = switch (failure) {
      NetworkFailure() => (
        StateMessage(
          icon: AppIcons.offline,
          kind: StateMessageKind.warning,
          title: l10n.errorNetworkTitle,
          message: l10n.errorNetworkMessage,
        ),
        retry,
      ),
      ServerFailure() => (
        StateMessage(
          icon: AppIcons.error,
          kind: StateMessageKind.error,
          title: l10n.errorServerTitle,
          message: l10n.errorServerMessage,
        ),
        retry,
      ),
      SessionExpiredFailure() => (
        StateMessage(
          icon: AppIcons.me,
          kind: StateMessageKind.warning,
          title: l10n.errorSessionTitle,
          message: l10n.errorSessionMessage,
        ),
        onSignIn == null
            ? null
            : AppButton(
                label: l10n.signInAgain,
                onPressed: onSignIn,
                expand: true,
              ),
      ),
      PermissionFailure() => (
        StateMessage(
          icon: AppIcons.warning,
          kind: StateMessageKind.warning,
          title: l10n.errorPermissionTitle,
          message: l10n.errorPermissionMessage,
        ),
        onOpenSettings == null
            ? null
            : AppButton(
                label: l10n.openSettings,
                onPressed: onOpenSettings,
                expand: true,
              ),
      ),
      NotFoundFailure() => (
        StateMessage(
          icon: AppIcons.empty,
          title: l10n.errorNotFoundTitle,
          message: l10n.errorNotFoundMessage,
        ),
        null,
      ),
      UnknownFailure() => (
        StateMessage(
          icon: AppIcons.error,
          kind: StateMessageKind.error,
          title: l10n.errorUnknownTitle,
          message: l10n.errorUnknownMessage,
        ),
        retry,
      ),
    };

    return Column(
      children: [
        Expanded(
          child: Center(child: SingleChildScrollView(child: message)),
        ),
        // Footer: the button sits at the bottom, like on every screen.
        if (action != null)
          SafeArea(
            top: false,
            minimum: EdgeInsets.only(bottom: AppSizes.h16),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
              child: action,
            ),
          ),
      ],
    );
  }
}
```

The Figma *State message* has no buttons: "Buttons go in the screen footer." So `FailureView` puts the message in the middle and the action (retry, sign in, open settings) at the bottom, inside the screen padding. Give it the whole body of the screen, so the footer sits at the bottom.

**Cancelled is not failed.** If the user closes the payment sheet, go back quietly. Do not show `FailureView`.

## Localization: Arabic and English

Texts live in ARB files. Flutter generates a class from them.

### `l10n.yaml`

```yaml
arb-dir: lib/core/l10n/arb
template-arb-file: app_en.arb
output-dir: lib/core/l10n/generated
output-localization-file: app_localizations.dart
output-class: AppLocalizations
nullable-getter: false
```

### `lib/core/l10n/arb/app_en.arb`

```json
{
  "@@locale": "en",
  "appName": "khatwa",
  "@appName": { "description": "Brand word next to the logo mark. Lower case on purpose." },

  "retry": "Try again",
  "signInAgain": "Sign in again",
  "openSettings": "Open settings",
  "back": "Back",
  "close": "Close",
  "notifications": "Notifications",
  "profile": "Your profile",

  "navHome": "Home",
  "navTrain": "Train",
  "navMap": "Map",
  "navCoaches": "Coaches",
  "navMe": "Me",

  "comingSoonTitle": "Coming soon",
  "comingSoonMessage": "This part of Khatwa is being built.",

  "stepsOfSeven": "{count} of 7 days",
  "@stepsOfSeven": {
    "description": "Screen reader label of the step bars.",
    "placeholders": { "count": { "type": "int" } }
  },

  "themeSystem": "Same as phone",
  "themeLight": "Light",
  "themeDark": "Dark",
  "languageSystem": "Same as phone",
  "languageEnglish": "English",
  "languageArabic": "العربية",

  "errorNetworkTitle": "You are offline",
  "errorNetworkMessage": "Check your connection. Saved workouts and maps still work.",
  "errorServerTitle": "Something went wrong",
  "errorServerMessage": "Our server had a problem. Try again in a moment.",
  "errorSessionTitle": "Please sign in again",
  "errorSessionMessage": "For your safety, you were signed out.",
  "errorPermissionTitle": "Permission needed",
  "errorPermissionMessage": "Allow access in your phone settings to use this.",
  "errorNotFoundTitle": "Not found",
  "errorNotFoundMessage": "This may have been removed.",
  "errorUnknownTitle": "Something went wrong",
  "errorUnknownMessage": "Try again. If it happens again, tell us."
}
```

### `lib/core/l10n/arb/app_ar.arb`

```json
{
  "@@locale": "ar",
  "appName": "خطوة",

  "retry": "حاول مرة أخرى",
  "signInAgain": "سجّل الدخول من جديد",
  "openSettings": "افتح الإعدادات",
  "back": "رجوع",
  "close": "إغلاق",
  "notifications": "الإشعارات",
  "profile": "ملفك الشخصي",

  "navHome": "الرئيسية",
  "navTrain": "التمرين",
  "navMap": "الخريطة",
  "navCoaches": "المدربون",
  "navMe": "حسابي",

  "comingSoonTitle": "قريبًا",
  "comingSoonMessage": "نعمل على بناء هذا الجزء من خطوة.",

  "stepsOfSeven": "{count} من 7 أيام",

  "themeSystem": "مثل الهاتف",
  "themeLight": "فاتح",
  "themeDark": "داكن",
  "languageSystem": "مثل الهاتف",
  "languageEnglish": "English",
  "languageArabic": "العربية",

  "errorNetworkTitle": "أنت غير متصل",
  "errorNetworkMessage": "تحقق من الاتصال. التمارين والخرائط المحفوظة تعمل.",
  "errorServerTitle": "حدث خطأ",
  "errorServerMessage": "واجه الخادم مشكلة. حاول بعد قليل.",
  "errorSessionTitle": "سجّل الدخول من جديد",
  "errorSessionMessage": "لحمايتك، تم تسجيل خروجك.",
  "errorPermissionTitle": "نحتاج إلى إذن",
  "errorPermissionMessage": "اسمح بالوصول من إعدادات الهاتف لاستخدام هذه الميزة.",
  "errorNotFoundTitle": "غير موجود",
  "errorNotFoundMessage": "ربما تم حذفه.",
  "errorUnknownTitle": "حدث خطأ",
  "errorUnknownMessage": "حاول مرة أخرى. إذا تكرر الأمر، أخبرنا."
}
```

Run `flutter gen-l10n` (or just `flutter run`). It writes `lib/core/l10n/generated/app_localizations.dart` and one file per language. Do not type those.

A short way to read texts:

### `lib/core/l10n/l10n_context.dart`

```dart
import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

/// `context.l10n.retry` instead of `AppLocalizations.of(context).retry`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
```

### Rules for Arabic

1. Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`. Never `left` and `right`.
2. Icons that point to a side (back, forward, chevron) turn around. `AppIcon` does it for you (see [08_icons.md](../design_system/08_icons.md)). Play, clock, check and logos do not turn.
3. Phone numbers, card numbers, codes, emails and links stay left to right: `AppTextField(forceLtr: true)`, and `OtpInput` does it by itself.
4. Use Western digits (0 to 9), as in the design.
5. Write plurals with ICU messages. Arabic has six forms:

```json
"sessionsUpcoming": "{count, plural, zero{لا حصص قادمة} one{حصة واحدة قادمة} two{حصتان قادمتان} few{{count} حصص قادمة} many{{count} حصة قادمة} other{{count} حصة قادمة}}"
```

6. Never join translated pieces with `+`. Word order changes between languages. Use placeholders: `"{name} booked {time}"`.
