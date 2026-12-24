# 14. Gallery screen and checklist

## The gallery

A developer screen that shows every shared widget, so you can put the phone next to Figma and compare. It has a dark mode switch and a button to flip to right-to-left. The route exists only in debug builds (`if (kDebugMode)` in `app_router.dart`).

Its texts are not translated on purpose: users never see it.

`lib/dev/design_system_gallery_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/design_system.dart';
import '../features/settings/domain/app_settings.dart';
import '../features/settings/presentation/theme_mode_controller.dart';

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
    final themeMode = ref.watch(themeModeControllerProvider);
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
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s24),
          children: [
            ResponsiveCenter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.s24,
                children: [
                  AppListRow(
                    icon: AppIcons.info,
                    title: 'Dark mode',
                    subtitle: _rtl ? 'Right to left' : 'Left to right',
                    trailing: TrailingSwitch(
                      value: isDark,
                      onChanged: (on) => ref
                          .read(themeModeControllerProvider.notifier)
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
                    spacing: AppSpace.s8,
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
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s8,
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
                    spacing: AppSpace.s8,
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
                  const Row(
                    spacing: AppSpace.s12,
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
                    actions: [AppButton(label: 'Try again', onPressed: () {})],
                  ),
                  const SizedBox(height: AppSpace.s96),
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
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: BoxDecoration(
        color: c.brandDeep,
        borderRadius: AppRadius.xlAll,
      ),
      child: Column(
        spacing: AppSpace.s24,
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
      padding: const EdgeInsets.all(AppSpace.s24),
      decoration: BoxDecoration(
        color: context.colors.fixedNight,
        borderRadius: AppRadius.lgAll,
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

Golden tests take a picture of a widget and fail when it changes. Make one per shared widget, in four versions: **light, dark, Arabic, and text at 130%**. That finds most design bugs before you open a screen.

```dart
// test/design_system/step_bars_golden_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwa/core/design_system/design_system.dart';

Widget _frame(Widget child, {required ThemeData theme, TextDirection dir = TextDirection.ltr, double textScale = 1}) {
  return MaterialApp(
    theme: theme,
    home: MediaQuery(
      data: MediaQueryData(size: AppLayout.designSize, textScaler: TextScaler.linear(textScale)),
      child: Directionality(
        textDirection: dir,
        child: Scaffold(body: Padding(padding: AppLayout.screenInsets, child: Center(child: child))),
      ),
    ),
  );
}

void main() {
  const bars = StepBars(filled: 4, semanticLabel: '4 of 7 days');

  testWidgets('StepBars light', (tester) async {
    await tester.pumpWidget(_frame(bars, theme: AppTheme.light()));
    await expectLater(find.byType(StepBars), matchesGoldenFile('goldens/step_bars_light.png'));
  });

  testWidgets('StepBars dark', (tester) async {
    await tester.pumpWidget(_frame(bars, theme: AppTheme.dark()));
    await expectLater(find.byType(StepBars), matchesGoldenFile('goldens/step_bars_dark.png'));
  });

  testWidgets('StepBars Arabic', (tester) async {
    await tester.pumpWidget(_frame(bars, theme: AppTheme.light(), dir: TextDirection.rtl));
    await expectLater(find.byType(StepBars), matchesGoldenFile('goldens/step_bars_rtl.png'));
  });
}
```

Create the pictures once with `flutter test --update-goldens`, check them by eye against Figma, then commit them. Tests load the fonts only if you add `flutter_test_config.dart` that loads Readex Pro; otherwise text appears as boxes, which is fine for layout checks.

## Checklist before you call the design system done

- [ ] Every color of the Figma table is in `AppColors.light` and `AppColors.dark`, and in `copyWith` and `lerp`.
- [ ] The ten text styles match Figma (size, line height, weight).
- [ ] Readex Pro shows on the first frame (no fallback font flash).
- [ ] The logo SVG is in `assets/brand/` and colors correctly on white and on green.
- [ ] Light and dark switch from the gallery, and the colors animate.
- [ ] Every widget looks right in Arabic: icons that point flip, steps rise from the right, the progress line fills from the right.
- [ ] Every widget looks right with text at 130%.
- [ ] Every tappable widget is read correctly by VoiceOver and TalkBack.
- [ ] No widget contains `Color(0x`, a raw `fontSize`, or a text in English.
- [ ] `flutter analyze` shows no issues.
