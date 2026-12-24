# Khatwa docs

Khatwa (خطوة, "a step") is a training app in Arabic and English: book a coach, train with a camera that counts your reps, track runs, and check in at the gym. This folder explains the project and holds **all the code of the foundations**, ready for you to type by hand.

Design: [Khatwa in Figma](https://www.figma.com/design/FwDwtmAkzZ7RmWXTcUtfK4/Khatwa). Every token and component below was read from the **Foundations**, **Components** and **Documentation** pages of that file.

## Folders

| Folder | What is inside |
|---|---|
| [project/](project/) | What the app is, the technologies, and the backend choice |
| [architecture/](architecture/) | Clean Architecture, Riverpod, SOLID, design patterns, errors, startup, router |
| [design_system/](design_system/) | Every color, text style, size (flutter_screenutil), the `ThemeData` and all shared widgets, one doc per Figma component |
| [khatwa-docs/](khatwa-docs/) | The product docs: scope, user flows, business rules, data model, priorities, release |

## Type the code in this order

Each step compiles on its own, so you can run the app after each one.

| Step | Doc | You get |
|---|---|---|
| 1 | [project/02-tech-stack.md](project/02-tech-stack.md) | `pubspec.yaml`, lints, folders |
| 2 | [design_system/00_README.md](design_system/00_README.md) to [04_app_sizes.md](design_system/04_app_sizes.md) | Packages, font, logo, ScreenUtil design size, `AppSizes` |
| 3 | [design_system/05_colors.md](design_system/05_colors.md) to [08_icons.md](design_system/08_icons.md) | Colors, text styles, shadows, motion, icons |
| 4 | [design_system/09_theme_data.md](design_system/09_theme_data.md) | Light and dark `ThemeData` |
| 5 | [design_system/10_component_palette.md](design_system/10_component_palette.md) | Colors of a variant (strategy pattern) |
| 6 | [design_system/11_logo.md](design_system/11_logo.md) to [62_skeleton_card.md](design_system/62_skeleton_card.md) | All 29 Figma components, one doc each |
| 7 | [architecture/04-errors-and-localization.md](architecture/04-errors-and-localization.md) | `Failure`, `FailureView`, Arabic and English |
| 8 | [architecture/06-example-feature-settings.md](architecture/06-example-feature-settings.md) | A full feature through all three layers |
| 9 | [architecture/05-app-startup-router-and-shell.md](architecture/05-app-startup-router-and-shell.md) | `main.dart`, Firebase, Supabase, router, bottom nav |
| 10 | [design_system/90_barrel_and_gallery.md](design_system/90_barrel_and_gallery.md) and [99_checklist_and_figma_gaps.md](design_system/99_checklist_and_figma_gaps.md) | One import, a screen showing every widget, final checks |

Read [architecture/01-clean-architecture.md](architecture/01-clean-architecture.md) before step 1 if you have not read it yet. It explains why the folders look the way they do.

## How to read the code blocks

- The heading above each block is the file path, from the project root. Create the file there.
- Each block is the **whole file**. Type all of it.
- Files ending in `.g.dart` are made by `build_runner`. Never type them. Run `dart run build_runner watch -d` while you work.
- Files in `lib/core/l10n/generated/` are made by `flutter gen-l10n`. Never type them either.
