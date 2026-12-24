# Khatwa design system in Flutter

Everything on the Figma page **Design System** has exactly one place in code. When the design says `brand/primary`, you type `context.colors.brandPrimary`. When it says `Title 17`, you type `AppTypography.title17`.

All values below were read from the Figma file's variables, text styles, effect styles and component specs table (December 2026).

## What Figma has, and where it goes

| Figma | Count | Dart | Doc |
|---|---|---|---|
| Color variables `light/*`, `dark/*` | 36 × 2 | `AppColors` theme extension | [02-colors.md](02-colors.md) |
| Map variables `map/*` | 7 × 2 | `AppMapColors` theme extension | [02-colors.md](02-colors.md) |
| Illustration variables `illustration/*` | 24 | `AppIllustrationColors` | [02-colors.md](02-colors.md) |
| Text styles (Readex Pro) | 10 | `AppTypography` + Material `TextTheme` | [03-typography.md](03-typography.md) |
| `space/*`, `radius/*`, `height/*`, `size/*`, `stroke/*`, `layout/*` | 70 | `AppSpace`, `AppRadius`, `AppHeight`, `AppSize`, `AppStroke`, `AppLayout` | [04-spacing-radius-sizes-shadows-motion.md](04-spacing-radius-sizes-shadows-motion.md) |
| Effect styles `Shadow/*` | 2 | `AppShadows` | [04-spacing-radius-sizes-shadows-motion.md](04-spacing-radius-sizes-shadows-motion.md) |
| Icon text styles `Icon/16` to `Icon/64` | 5 | `AppIconSize`, `AppIcons`, `AppIcon` | [05-icons.md](05-icons.md) |
| All of the above | | `AppTheme.light()`, `AppTheme.dark()` | [06-theme-data.md](06-theme-data.md) |
| Screen sizes | | `WindowSize`, `ResponsiveCenter`, `ResponsiveLayout` | [07-responsive.md](07-responsive.md) |
| Components | 29 | 27 widgets (Status bar and Home indicator are drawn by the phone) | [08](08-buttons.md) to [13](13-cards-chat-call.md) |

## Components: Figma to Flutter

| Figma component | Variants in Figma | Flutter widget | Doc |
|---|---|---|---|
| Button | Style × 8, Dir | `AppButton(variant:)` | [08](08-buttons.md) |
| Icon button | Style × 4, Dir | `AppIconButton(variant:)` | [08](08-buttons.md) |
| Logo | Tone, size, layout | `KhatwaLogo` | [09](09-navigation-and-brand.md) |
| App bar | Trailing: None, Action | `AppTopBar` | [09](09-navigation-and-brand.md) |
| Home app bar | Style: Deep, Light; unread | `HomeAppBar` | [09](09-navigation-and-brand.md) |
| Bottom nav | Selected tab × 5, Dir | `AppBottomNav` | [09](09-navigation-and-brand.md) |
| Switch | On, Off | `AppSwitch` | [10](10-inputs.md) |
| Text field | Filled, Focus, Error, Empty | `AppTextField` | [10](10-inputs.md) |
| OTP cell | Empty, Filled, Focus, Error | `OtpInput` | [10](10-inputs.md) |
| Segmented control | 1, 2, 3, 1 of 2, 2 of 2 | `AppSegmented<T>` | [10](10-inputs.md) |
| Filter chip | Selected yes, no | `AppFilterChip` | [10](10-inputs.md) |
| Choice card | Selected yes, no | `ChoiceCard` | [10](10-inputs.md) |
| Avatar, Photo | 40, 56, 88; tint, deep | `PersonAvatar`, `PersonPhoto` | [11](11-display.md) |
| Status chip | Ok, Warn, Error, Info, Neutral | `StatusChip(tone:)` | [11](11-display.md) |
| List row | Trailing × 7, Tone × 3 | `AppListRow(trailing:, tone:)` | [11](11-display.md) |
| Section header | With, without action | `SectionHeader` | [11](11-display.md) |
| Metric | Start, center | `MetricTile` | [11](11-display.md) |
| Step bars | Filled 0 to 7; normal, on deep | `StepBars` | [11](11-display.md) |
| Progress line | Values | `ProgressLine` | [11](11-display.md) |
| Banner | Info, Warn, Error, Ok | `AppBanner(tone:)` | [12](12-feedback.md) |
| State message | Empty, Warning, Error | `StateMessage(kind:)` | [12](12-feedback.md) |
| Skeleton card | Coach, Row | `SkeletonCard(kind:)` | [12](12-feedback.md) |
| Coach card | Online, Offline | `CoachCard` | [13](13-cards-chat-call.md) |
| Chat bubble | User, Assistant | `ChatBubble(author:)` | [13](13-cards-chat-call.md) |
| Composer | Ready | `Composer` | [13](13-cards-chat-call.md) |
| Call control | Default, Off, End | `CallButton(variant:)` | [13](13-cards-chat-call.md) |
| Status bar, Home indicator | | Drawn by the phone. Use `SystemUiOverlayStyle` | [06](06-theme-data.md) |

Every Figma component also has `Dir = LTR, RTL`. In Flutter that is not a parameter: all widgets use directional padding and alignment, so they turn around by themselves in Arabic.

## Rules for every widget

1. Colors come from `context.colors`, never `Color(0x...)`.
2. Text styles come from `AppTypography`, never a raw `fontSize`.
3. Numbers come from tokens: `AppSpace`, `AppRadius`, `AppHeight`, `AppSize`.
4. Texts come in as parameters. The design system never contains words, so it works in every language.
5. Use `EdgeInsetsDirectional` and `AlignmentDirectional`.
6. Use minimum heights, not fixed heights, so large text is not cut.
7. Anything tappable has a semantics label.
8. Motion uses `AppMotion.of(context)`, which turns off when the phone asks for less motion.

## One import

`lib/core/design_system/design_system.dart`

```dart
/// One import for the whole design system:
///
/// ```dart
/// import 'package:khatwa/core/design_system/design_system.dart';
/// ```
library;

export 'icons/app_icon.dart';
export 'icons/app_icons.dart';
export 'responsive/responsive_center.dart';
export 'responsive/responsive_context.dart';
export 'responsive/responsive_layout.dart';
export 'responsive/window_size.dart';
export 'theme/app_color_scheme.dart';
export 'theme/app_component_themes.dart';
export 'theme/app_text_theme.dart';
export 'theme/app_theme.dart';
export 'theme/theme_context.dart';
export 'tokens/app_colors.dart';
export 'tokens/app_illustration_colors.dart';
export 'tokens/app_layout.dart';
export 'tokens/app_map_colors.dart';
export 'tokens/app_motion.dart';
export 'tokens/app_radius.dart';
export 'tokens/app_shadows.dart';
export 'tokens/app_sizes.dart';
export 'tokens/app_spacing.dart';
export 'tokens/app_typography.dart';
export 'widgets/brand/khatwa_logo.dart';
export 'widgets/buttons/app_button.dart';
export 'widgets/buttons/app_icon_button.dart';
export 'widgets/call/call_button.dart';
export 'widgets/cards/coach_card.dart';
export 'widgets/chat/chat_bubble.dart';
export 'widgets/chat/composer.dart';
export 'widgets/component_palette.dart';
export 'widgets/display/app_list_row.dart';
export 'widgets/display/metric_tile.dart';
export 'widgets/display/person_photo.dart';
export 'widgets/display/progress_line.dart';
export 'widgets/display/section_header.dart';
export 'widgets/display/status_chip.dart';
export 'widgets/display/step_bars.dart';
export 'widgets/feedback/app_banner.dart';
export 'widgets/feedback/skeleton_card.dart';
export 'widgets/feedback/state_message.dart';
export 'widgets/inputs/app_filter_chip.dart';
export 'widgets/inputs/app_segmented.dart';
export 'widgets/inputs/app_switch.dart';
export 'widgets/inputs/app_text_field.dart';
export 'widgets/inputs/choice_card.dart';
export 'widgets/inputs/otp_input.dart';
export 'widgets/navigation/app_bottom_nav.dart';
export 'widgets/navigation/app_top_bar.dart';
export 'widgets/navigation/home_app_bar.dart';
```

Screens write `import 'package:khatwa/core/design_system/design_system.dart';` and get everything. Inside the design system, files import each other with relative paths.

Type this file **last**, after all files it exports exist.
