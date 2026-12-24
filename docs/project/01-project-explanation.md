# 01. Project explanation

## The idea

Many people start training and stop, because nobody checks their form and nobody notices when they skip a week. Khatwa gives them one small step a day:

- the phone camera counts reps and points out mistakes,
- a real coach is one booking away, by video or at home,
- the week is drawn as **seven rising steps** (the `StepBars` widget, the signature of the design),
- it works in Arabic and English, and training works without internet.

## Who it is for

| Person | Situation | Needs most |
|---|---|---|
| Member | Trains at home and at a gym | To know if their form is right, and a reason to come back tomorrow |
| Coach | Gives sessions by video and at people's homes | Paid bookings and a video call that works |
| Visitor | Walks past a gym and wants to try it once | To pay for one day without an account |

We build the **member** app. Coaches are seeded in the database. A second phone signed in with the `coach` role answers calls.

## What the app does

| Area | The user can |
|---|---|
| Coaches | Find, filter, book and pay a coach |
| Plus | Subscribe monthly or yearly |
| Live sessions | Join a one-to-one video session or a live class |
| Training | Let the camera count reps and score form |
| Food | Scan a barcode or a nutrition label |
| Assistant | Ask about training and food |
| Map and runs | Find gyms, record runs, download maps |
| Gym | Check in with NFC or on arrival |
| Reliability | Work offline and sync later |

The full product description, rules and priorities are in [khatwa-docs](../khatwa-docs/README.md).

## The design

The Figma file has four pages:

| Page | Content |
|---|---|
| Design System | Variables, text styles, effect styles, 29 components with their variants, a specs table |
| Screens English | 120 screens, left to right |
| Screens Arabic | The same screens, right to left |
| Screens Dark | The same screens in dark mode |

The Design System page is the contract between design and code. The [design_system docs](../design_system/00_README.md) turn every part of it into Dart.

## Goals for the code

1. **Clean Architecture by feature.** Each feature has `domain`, `data` and `presentation`. The domain is pure Dart.
2. **Riverpod 3 for state and dependency injection.** No global singletons, no `setState` for shared state.
3. **SOLID and a few design patterns**, used only where they solve a real problem.
4. **One design system.** Screens are built from shared widgets and tokens. A widget never contains a color code, a font size or a raw number.
5. **Arabic is a first language.** Every widget works right to left.
6. **Light and dark from day one**, through `ThemeData` and theme extensions.
7. **Responsive.** Phones follow the design exactly. Bigger screens keep the content readable and centered.

## How you know a feature is done

- It works on a real phone, not only on a simulator.
- Its loading, empty and error states work.
- Its business rules have unit tests.
- It looks right in light, dark, Arabic, and with text at 130%.
- You can explain in two minutes why it is built that way.
