# Design system: read me first

> Source of truth: Figma **Khatwa**, pages **Foundations**, **Components** and **Documentation**, read node by node in December 2026.
> The Components page has **29 component sets** in six groups: Brand (3), Actions (6), Inputs (4), Navigation (6), Content (7), Feedback (3). Each one has a doc here.

Type the code **by hand, one doc at a time, in the order below**. Each doc covers one component and has the same parts:

1. **Files**: what you create or change.
2. **Figma spec**: every value, with the Dart name that holds it.
3. **Why**: the reason behind the design and the code.
4. **Code**: the complete file. Type every line.
5. **Usage**: how a screen uses it.

---

## How a Figma value reaches a pixel

```text
Figma variables and styles
   │
   ▼
AppColors / AppMapColors ..... every color, light + dark (ThemeExtension)     doc 05
AppTypography ................ the ten text styles, font sizes in .sp          doc 06
AppSizes ..................... every number, scaled with ScreenUtil            docs 03-04
AppShadows / AppMotion ....... two shadows, short calm motion                  doc 07
AppIcons / AppIcon ........... Material Symbols Rounded, flips in Arabic       doc 08
   │
   ▼
AppTheme._build() ............ ONE ThemeData for light and dark               doc 09
   │
   ▼
Widgets ...................... AppButton, AppListRow, CoachCard...           docs 10-62
                               read context.colors, AppTypography, AppSizes
                               and never contain a raw color, size or word
```

**Rule of thumb:** if you type a color, a number or an English word inside a widget, it belongs in a token, a theme or a constructor parameter.

---

## Reading order

### Foundations
| # | Doc | Creates |
|---|---|---|
| 01 | [01_figma_token_map.md](01_figma_token_map.md) | nothing: every Figma token and its Dart name |
| 02 | [02_setup_packages_fonts_assets.md](02_setup_packages_fonts_assets.md) | `pubspec.yaml`, font, logo SVG |
| 03 | [03_design_size_and_screenutil.md](03_design_size_and_screenutil.md) | `app_layout.dart`, `ScreenUtilInit` in `app.dart` |
| 04 | [04_app_sizes.md](04_app_sizes.md) | `app_sizes.dart` |
| 05 | [05_colors.md](05_colors.md) | `app_colors.dart`, `app_map_colors.dart`, `app_illustration_colors.dart` |
| 06 | [06_typography.md](06_typography.md) | `app_typography.dart` |
| 07 | [07_shadows_and_motion.md](07_shadows_and_motion.md) | `app_shadows.dart`, `app_motion.dart` |
| 08 | [08_icons.md](08_icons.md) | `app_icons.dart`, `app_icon.dart` |
| 09 | [09_theme_data.md](09_theme_data.md) | `theme_context.dart`, `app_color_scheme.dart`, `app_text_theme.dart`, `app_component_themes.dart`, `app_theme.dart` |
| 10 | [10_component_palette.md](10_component_palette.md) | `component_palette.dart` |

### Brand (Figma group: 3 components)
| # | Doc | Figma | Widget |
|---|---|---|---|
| 11 | [11_logo.md](11_logo.md) | Logo | `KhatwaLogo` |
| 12 | [12_photo_and_avatar.md](12_photo_and_avatar.md) | Photo, Avatar | `PersonPhoto`, `PersonAvatar` |

### Actions (Figma group: 6 components)
| # | Doc | Figma | Widget |
|---|---|---|---|
| 20 | [20_button.md](20_button.md) | Button | `AppButton` |
| 21 | [21_icon_button.md](21_icon_button.md) | Icon button | `AppIconButton` |
| 22 | [22_filter_chip.md](22_filter_chip.md) | Filter chip | `AppFilterChip` |
| 23 | [23_segmented_control.md](23_segmented_control.md) | Segmented control | `AppSegmented<T>` |
| 24 | [24_switch.md](24_switch.md) | Switch | `AppSwitch` |
| 25 | [25_call_control.md](25_call_control.md) | Call control | `CallButton` |

### Inputs (Figma group: 4 components)
| # | Doc | Figma | Widget |
|---|---|---|---|
| 30 | [30_text_field.md](30_text_field.md) | Text field | `AppTextField` |
| 31 | [31_otp_input.md](31_otp_input.md) | OTP cell | `OtpInput` |
| 32 | [32_composer.md](32_composer.md) | Composer | `Composer` |
| 33 | [33_choice_card.md](33_choice_card.md) | Choice card | `ChoiceCard` |

### Navigation (Figma group: 6 components)
| # | Doc | Figma | Widget |
|---|---|---|---|
| 40 | [40_app_bar.md](40_app_bar.md) | App bar | `AppTopBar` |
| 41 | [41_home_app_bar.md](41_home_app_bar.md) | Home app bar | `HomeAppBar` |
| 42 | [42_bottom_nav.md](42_bottom_nav.md) | Bottom nav | `AppBottomNav` |
| 43 | [43_section_header.md](43_section_header.md) | Section header | `SectionHeader` |
| 44 | [44_status_bar_and_home_indicator.md](44_status_bar_and_home_indicator.md) | Status bar, Home indicator | drawn by the phone |

### Content (Figma group: 7 components)
| # | Doc | Figma | Widget |
|---|---|---|---|
| 50 | [50_list_row.md](50_list_row.md) | List row | `AppListRow` |
| 51 | [51_progress_line.md](51_progress_line.md) | Progress line | `ProgressLine` |
| 52 | [52_step_bars.md](52_step_bars.md) | Step bars | `StepBars` |
| 53 | [53_metric.md](53_metric.md) | Metric | `MetricTile` |
| 54 | [54_status_chip.md](54_status_chip.md) | Status chip | `StatusChip` |
| 55 | [55_chat_bubble.md](55_chat_bubble.md) | Chat bubble | `ChatBubble` |
| 56 | [56_coach_card.md](56_coach_card.md) | Coach card | `CoachCard` |

### Feedback (Figma group: 3 components)
| # | Doc | Figma | Widget |
|---|---|---|---|
| 60 | [60_banner.md](60_banner.md) | Banner | `AppBanner` |
| 61 | [61_state_message.md](61_state_message.md) | State message | `StateMessage` |
| 62 | [62_skeleton_card.md](62_skeleton_card.md) | Skeleton card | `SkeletonCard` |

### Finish
| # | Doc | Creates |
|---|---|---|
| 90 | [90_barrel_and_gallery.md](90_barrel_and_gallery.md) | `design_system.dart`, the gallery screen, golden tests |
| 99 | [99_checklist_and_figma_gaps.md](99_checklist_and_figma_gaps.md) | nothing: final checks and the places where Figma disagrees with itself |

---

## Folder

```text
lib/core/design_system/
├── design_system.dart          one import for everything (doc 90)
├── tokens/                     docs 03-07
├── icons/                      doc 08
├── theme/                      doc 09
└── widgets/
    ├── component_palette.dart  doc 10
    ├── brand/                  doc 11
    ├── buttons/                docs 20-21
    ├── call/                   doc 25
    ├── inputs/                 docs 22-24, 30-31, 33
    ├── chat/                   docs 32, 55
    ├── navigation/             docs 40-42
    ├── display/                docs 12, 43, 50-54
    ├── cards/                  doc 56
    └── feedback/               docs 60-62
```

The folders follow what a widget **is** in code. The doc numbers follow the Figma groups, so you can keep Figma open next to the doc.

---

## Rules for every widget

1. Colors come from `context.colors`, never `Color(0x...)`.
2. Text styles come from `AppTypography`, never a raw `fontSize`.
3. Numbers come from `AppSizes`: `.w` across, `.h` up and down, `.r` for round and square things (doc 04).
4. Texts come in as parameters. The design system never contains words, so it works in every language.
5. Use `EdgeInsetsDirectional` and `AlignmentDirectional`. Every Figma component has `Dir = LTR, RTL`; in Flutter that is not a parameter, it is free.
6. Use minimum heights, not fixed heights, so large text is not cut.
7. Anything tappable has a semantics label and a 48 px tap area.
8. Motion uses `AppMotion.of(context)`, which turns off when the phone asks for less motion.
9. A widget never imports a feature. It takes ready-made texts and callbacks.
