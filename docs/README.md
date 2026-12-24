# Khatwa docs

Khatwa (خطوة, "a step") is a training app in Arabic and English: book a coach, train with a camera that counts your reps, track runs, and check in at the gym. This folder explains the project and holds **all the code of the foundations**, ready for you to type by hand.

Design: [Khatwa in Figma](https://www.figma.com/design/FwDwtmAkzZ7RmWXTcUtfK4/Khatwa). Every token and component below was read from the **Design System** page of that file.

## Folders

| Folder | What is inside |
|---|---|
| [project/](project/) | What the app is, the technologies, and the backend choice |
| [architecture/](architecture/) | Clean Architecture, Riverpod, SOLID, design patterns, errors, startup, router |
| [design_system/](design_system/) | Every color, text style, size, the `ThemeData`, responsive helpers and all shared widgets |
| [khatwa-docs/](khatwa-docs/) | The product docs: scope, user flows, business rules, data model, priorities, release |

## Type the code in this order

Each step compiles on its own, so you can run the app after each one.

| Step | Doc | You get |
|---|---|---|
| 1 | [project/02-tech-stack.md](project/02-tech-stack.md) | `pubspec.yaml`, lints, folders |
| 2 | [design_system/01-setup-fonts-icons-assets.md](design_system/01-setup-fonts-icons-assets.md) | Fonts, logo, icons package |
| 3 | [design_system/02-colors.md](design_system/02-colors.md) to [05-icons.md](design_system/05-icons.md) | All tokens |
| 4 | [design_system/06-theme-data.md](design_system/06-theme-data.md) | Light and dark `ThemeData` |
| 5 | [design_system/07-responsive.md](design_system/07-responsive.md) | Window sizes, centered content |
| 6 | [design_system/08-buttons.md](design_system/08-buttons.md) to [13-cards-chat-call.md](design_system/13-cards-chat-call.md) | All 27 shared widgets |
| 7 | [architecture/04-errors-and-localization.md](architecture/04-errors-and-localization.md) | `Failure`, `FailureView`, Arabic and English |
| 8 | [architecture/06-example-feature-settings.md](architecture/06-example-feature-settings.md) | A full feature through all three layers |
| 9 | [architecture/05-app-startup-router-and-shell.md](architecture/05-app-startup-router-and-shell.md) | `main.dart`, Firebase, Supabase, router, bottom nav |
| 10 | [design_system/14-gallery-and-checklist.md](design_system/14-gallery-and-checklist.md) | A screen showing every widget, to compare with Figma |

Read [architecture/01-clean-architecture.md](architecture/01-clean-architecture.md) before step 1 if you have not read it yet. It explains why the folders look the way they do.

## How to read the code blocks

- The line above each block is the file path, from the project root. Create the file there.
- Each block is the **whole file**. Type all of it.
- Files ending in `.g.dart` are made by `build_runner`. Never type them. Run `dart run build_runner watch -d` while you work.
- Files in `lib/core/l10n/generated/` are made by `flutter gen-l10n`. Never type them either.
