# 90. Barrel file, gallery and golden tests

## Files
| File | Status |
|---|---|
| `lib/core/design_system/design_system.dart` | new, type it **last** |
| `lib/dev/design_system_gallery_screen.dart` | new, debug only |
| `test/design_system/step_bars_golden_test.dart` | new (example) |

## One import

Screens write `import 'package:khatwa/core/design_system/design_system.dart';` and get everything. Inside the design system, files import each other with relative paths.

### `lib/core/design_system/design_system.dart`

```dart
/// One import for the whole design system:
///
/// ```dart
/// import 'package:khatwa/core/design_system/design_system.dart';
/// ```
library;

export 'assets/app_assets.dart';
export 'icons/app_icon.dart';
export 'icons/app_icons.dart';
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
export 'tokens/app_shadows.dart';
export 'tokens/app_sizes.dart';
export 'tokens/app_typography.dart';
export 'widgets/brand/app_logo.dart';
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

## The gallery

A developer screen that shows every shared widget, so you can put the phone next to Figma and compare. It has a dark mode switch and a button to flip to right-to-left. The route exists only in debug builds (`if (kDebugMode)` in `app_router.dart`). Its texts are not translated on purpose: users never see it.

### `lib/dev/design_system_gallery_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/design_system.dart';
import '../features/settings/domain/entities/app_settings.dart';
import '../features/settings/presentation/notifiers/theme_mode_notifier.dart';

/// Developer-only screen that shows every shared widget, so you can
/// compare it with Figma in light, dark and Arabic.
///
/// The texts here are not translated on purpose: this screen is only
/// in debug builds (see `app_router.dart`) and never reaches users.
class DesignSystemGalleryScreen extends ConsumerStatefulWidget {
  const DesignSystemGalleryScreen({super.key});

  @override
  ConsumerState<DesignSystemGalleryScreen> createState() =>
      _DesignSystemGalleryScreenState();
}

class _DesignSystemGalleryScreenState
    extends ConsumerState<DesignSystemGalleryScreen> {
  bool _rtl = false;
  bool _switchOn = true;
  bool _chipAll = true;
  int _choice = 0;
  int _tab = 0;
  String _segment = 'video';
  final _composer = TextEditingController();

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Directionality(
      textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Design system',
          leading: TopBarAction(
            icon: AppIcons.back,
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          action: TopBarAction(
            icon: AppIcons.more,
            tooltip: 'Switch direction',
            onPressed: () => setState(() => _rtl = !_rtl),
          ),
        ),
        bottomNavigationBar: AppBottomNav(
          currentIndex: _tab,
          onSelected: (i) => setState(() => _tab = i),
          items: const [
            AppNavItem(icon: AppIcons.home, label: 'Home'),
            AppNavItem(icon: AppIcons.train, label: 'Train'),
            AppNavItem(icon: AppIcons.map, label: 'Map'),
            AppNavItem(icon: AppIcons.coaches, label: 'Coaches'),
            AppNavItem(icon: AppIcons.me, label: 'Me'),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(vertical: AppSizes.h24),
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSizes.h24,
                children: [
                  AppListRow(
                    icon: AppIcons.info,
                    title: 'Dark mode',
                    subtitle: _rtl ? 'Right to left' : 'Left to right',
                    trailing: TrailingSwitch(
                      value: isDark,
                      onChanged: (on) => ref
                          .read(themeModeProvider.notifier)
                          .select(
                            on ? ThemePreference.dark : ThemePreference.light,
                          ),
                    ),
                  ),
                  const _Title('Home header'),
                  const _HomeHeaderDemo(),
                  const _Title('Buttons'),
                  for (final variant in AppButtonVariant.values)
                    AppButton(
                      label: variant.name,
                      icon: AppIcons.forward,
                      variant: variant,
                      onPressed: () {},
                      expand: true,
                    ),
                  const AppButton(label: 'Disabled', onPressed: null),
                  AppButton(
                    label: 'Loading',
                    isLoading: true,
                    onPressed: () {},
                  ),
                  Wrap(
                    spacing: AppSizes.w8,
                    children: [
                      for (final v in AppIconButtonVariant.values)
                        AppIconButton(
                          icon: AppIcons.notifications,
                          tooltip: v.name,
                          variant: v,
                          onPressed: () {},
                        ),
                    ],
                  ),
                  const _Title('Chips'),
                  Wrap(
                    spacing: AppSizes.w8,
                    runSpacing: AppSizes.h8,
                    children: [
                      for (final tone in StatusTone.values)
                        StatusChip(
                          label: tone.name,
                          tone: tone,
                          icon: AppIcons.check,
                        ),
                    ],
                  ),
                  Wrap(
                    spacing: AppSizes.w8,
                    children: [
                      AppFilterChip(
                        label: 'All',
                        selected: _chipAll,
                        onSelected: (_) => setState(() => _chipAll = true),
                      ),
                      AppFilterChip(
                        label: 'Strength',
                        selected: !_chipAll,
                        onSelected: (_) => setState(() => _chipAll = false),
                      ),
                    ],
                  ),
                  const _Title('Inputs'),
                  AppSegmented<String>(
                    selected: _segment,
                    onChanged: (v) => setState(() => _segment = v),
                    options: const [
                      SegmentOption(value: 'video', label: 'Video'),
                      SegmentOption(value: 'home', label: 'At your place'),
                    ],
                  ),
                  const AppTextField(
                    label: 'Email',
                    hint: 'you@example.com',
                    icon: AppIcons.mail,
                    helper: 'We send your receipt here',
                    forceLtr: true,
                  ),
                  const AppTextField(
                    label: 'Email',
                    icon: AppIcons.mail,
                    errorText: 'Check the email',
                  ),
                  OtpInput(onCompleted: (_) {}, length: 4),
                  OtpInput(onCompleted: (_) {}, length: 4, hasError: true),
                  AppSwitch(
                    value: _switchOn,
                    onChanged: (v) => setState(() => _switchOn = v),
                  ),
                  for (var i = 0; i < 2; i++)
                    ChoiceCard(
                      icon: AppIcons.card,
                      title: i == 0 ? 'Card' : 'Wallet',
                      subtitle: 'Detail',
                      value: i == 0 ? '45 TND' : null,
                      selected: _choice == i,
                      onTap: () => setState(() => _choice = i),
                    ),
                  const _Title('Lists'),
                  const SectionHeader(title: 'Section'),
                  SectionHeader(
                    title: 'Section',
                    actionLabel: 'See all',
                    onAction: () {},
                  ),
                  AppListRow(
                    icon: AppIcons.train,
                    title: 'Row title',
                    subtitle: 'Supporting text',
                    trailing: const TrailingChevron(),
                    onTap: () {},
                  ),
                  const AppListRow(
                    icon: AppIcons.train,
                    title: 'Row title',
                    trailing: TrailingValueChevron('Value'),
                  ),
                  const AppListRow(
                    icon: AppIcons.warning,
                    title: 'Row title',
                    tone: ListRowTone.warn,
                    trailing: TrailingCheck(),
                  ),
                  const AppListRow(
                    icon: AppIcons.error,
                    title: 'Sign out',
                    tone: ListRowTone.error,
                  ),
                  const _Title('Progress'),
                  const Row(
                    children: [
                      Expanded(
                        child: MetricTile(value: '4.9', label: '128 reviews'),
                      ),
                      Expanded(
                        child: MetricTile(value: '8', label: 'Years'),
                      ),
                      Expanded(
                        child: MetricTile(value: '640', label: 'Sessions'),
                      ),
                    ],
                  ),
                  const StepBars(filled: 4, semanticLabel: '4 of 7 days'),
                  const ProgressLine(value: 0.6, semanticLabel: 'Set 3 of 5'),
                  const _Title('Banners'),
                  for (final tone in [
                    StatusTone.info,
                    StatusTone.warn,
                    StatusTone.error,
                    StatusTone.ok,
                  ])
                    AppBanner(title: 'Title', message: 'Message', tone: tone),
                  const _Title('People and cards'),
                  Row(
                    spacing: AppSizes.w12,
                    children: [
                      PersonAvatar(initial: 'Y', size: PersonPhotoSize.small),
                      PersonAvatar(initial: 'Y'),
                      PersonAvatar(
                        initial: 'Y',
                        size: PersonPhotoSize.large,
                        tone: AvatarTone.deep,
                      ),
                    ],
                  ),
                  CoachCard(
                    name: 'Nour Trabelsi',
                    subtitle: 'Strength, 8 years',
                    rating: '4.9',
                    statusLabel: 'Online',
                    isOnline: true,
                    price: '45 TND',
                    priceCaption: 'per session',
                    onTap: () {},
                  ),
                  const SkeletonCard(),
                  const SkeletonCard(kind: SkeletonKind.row),
                  const _Title('Assistant'),
                  const ChatBubble(
                    text: 'Is my squat deep enough?',
                    author: ChatAuthor.user,
                  ),
                  const ChatBubble(
                    text: 'Yes. Keep your knees over your toes.',
                    author: ChatAuthor.assistant,
                  ),
                  Composer(
                    controller: _composer,
                    hint: 'Ask about training or food',
                    sendLabel: 'Send',
                    micLabel: 'Speak',
                    onSend: (_) {},
                    onMic: () {},
                  ),
                  const _Title('Call'),
                  const _CallDemo(),
                  const _Title('States'),
                  const StateMessage(
                    icon: AppIcons.empty,
                    title: 'Nothing here yet',
                    message: 'What to do next',
                  ),
                  StateMessage(
                    icon: AppIcons.offline,
                    kind: StateMessageKind.warning,
                    title: 'You are offline',
                    message: 'Saved maps still work',
                  ),
                  SizedBox(height: AppSizes.h96),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.title20.copyWith(color: context.colors.textPrimary),
    );
  }
}

class _HomeHeaderDemo extends StatelessWidget {
  const _HomeHeaderDemo();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.all(AppSizes.r16),
      decoration: BoxDecoration(
        color: c.brandDeep,
        borderRadius: AppSizes.borderRadiusXl,
      ),
      child: Column(
        spacing: AppSizes.h24,
        children: [
          HomeAppBar(
            wordmark: 'khatwa',
            notificationsLabel: 'Notifications',
            profileLabel: 'Profile',
            initial: 'Y',
            hasUnread: true,
            onNotifications: () {},
            onProfile: () {},
          ),
          const StepBars(
            filled: 3,
            tone: StepBarsTone.onDeep,
            semanticLabel: '3 of 7 days',
          ),
          AppButton(
            label: 'Start workout',
            variant: AppButtonVariant.inverse,
            onPressed: () {},
            expand: true,
          ),
        ],
      ),
    );
  }
}

class _CallDemo extends StatelessWidget {
  const _CallDemo();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSizes.r24),
      decoration: BoxDecoration(
        color: context.colors.fixedNight,
        borderRadius: AppSizes.borderRadiusLg,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          CallButton(icon: AppIcons.mic, label: 'Mute', onPressed: () {}),
          CallButton(
            icon: AppIcons.videoOff,
            label: 'Camera',
            variant: CallButtonVariant.off,
            onPressed: () {},
          ),
          CallButton(
            icon: AppIcons.callEnd,
            label: 'End',
            variant: CallButtonVariant.end,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
```

## Golden tests

Golden tests take a picture of a widget and fail when it changes. Make one per shared widget, in four versions: **light, dark, Arabic, and text at 130%**.

Widgets read `AppSizes`, so the test must start ScreenUtil with the design size, like the app does.

```dart
// test/design_system/step_bars_golden_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwa/core/design_system/design_system.dart';

Widget _frame(
  Widget Function() child, {
  required ThemeData Function() theme,
  TextDirection dir = TextDirection.ltr,
}) {
  return ScreenUtilInit(
    designSize: AppLayout.designSize,
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: theme(),
      home: Directionality(
        textDirection: dir,
        child: Scaffold(
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
            child: Center(child: child()),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = AppLayout.designSize * 3;
    view.devicePixelRatio = 3;
  });

  StepBars bars() => const StepBars(filled: 4, semanticLabel: '4 of 7 days');

  testWidgets('StepBars light', (tester) async {
    await tester.pumpWidget(_frame(bars, theme: AppTheme.light));
    await expectLater(
      find.byType(StepBars),
      matchesGoldenFile('goldens/step_bars_light.png'),
    );
  });

  testWidgets('StepBars dark', (tester) async {
    await tester.pumpWidget(_frame(bars, theme: AppTheme.dark));
    await expectLater(
      find.byType(StepBars),
      matchesGoldenFile('goldens/step_bars_dark.png'),
    );
  });

  testWidgets('StepBars Arabic', (tester) async {
    await tester.pumpWidget(
      _frame(bars, theme: AppTheme.light, dir: TextDirection.rtl),
    );
    await expectLater(
      find.byType(StepBars),
      matchesGoldenFile('goldens/step_bars_rtl.png'),
    );
  });
}
```

The theme and the widget are passed as functions, so they are built inside `ScreenUtilInit`, after it is ready. Create the pictures once with `flutter test --update-goldens`, check them by eye against Figma, then commit them.
