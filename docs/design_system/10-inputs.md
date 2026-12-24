# 10. Inputs

## `AppSwitch` (Figma: Switch)

Track 48 × 28, white thumb 20, padding 4. On: `brand/primary`. Off: `border/strong`. Material's `Switch` is 52 × 32, so this one is drawn by hand.

`lib/core/design_system/widgets/inputs/app_switch.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_shadows.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';

/// Figma `Switch`: track 48 x 28, white thumb 20, padding 4.
/// On: `brand/primary`. Off: `border/strong`.
///
/// Material's [Switch] is 52 x 32, so this one is drawn by hand.
class AppSwitch extends StatelessWidget {
  const AppSwitch({required this.value, required this.onChanged, super.key});

  final bool value;

  /// Null disables the switch.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onChanged != null;
    final duration = AppMotion.of(context, AppMotion.fast);

    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.curve,
            width: AppSize.s48,
            height: AppSize.s28,
            padding: const EdgeInsets.all(AppSpace.s4),
            decoration: BoxDecoration(
              color: value ? c.brandPrimary : c.borderStrong,
              borderRadius: AppRadius.fullAll,
            ),
            child: AnimatedAlign(
              duration: duration,
              curve: AppMotion.curve,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                width: AppSize.s20,
                height: AppSize.s20,
                decoration: BoxDecoration(
                  color: c.fixedWhite,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.card,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

## `AppTextField` (Figma: Text field)

Figma: *Same height and shape as Button: 45 high, radius full, side padding 20.* A label above (Label 13), the field (`bg/field`, Body 16, icon 20 in `text/muted`), helper below (Caption 12).

| Figma state | How it happens |
|---|---|
| Empty | No text: the hint shows in `text/muted` |
| Filled | Text typed |
| Focus | The user taps it: 2 px `brand/primary` outline (from the theme) |
| Error | `errorText` is set: 2 px `status/error` outline, red label and message |

The look lives in `inputDecorationTheme` ([06](06-theme-data.md)). This widget adds the label above and the icon.

`lib/core/design_system/widgets/inputs/app_text_field.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

/// Figma `Text field`: a label above, a pill field (height 45,
/// `bg/field`, padding 20, icon 20, Body 16) and helper text below.
///
/// States come from Flutter: focused shows a green outline (theme),
/// [errorText] shows a red outline and replaces the helper.
/// The look itself lives in `inputDecorationTheme` (see `AppTheme`).
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.helper,
    this.errorText,
    this.icon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.obscureText = false,
    this.enabled = true,
    this.forceLtr = false,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? helper;

  /// Shown in red under the field. Null means no error.
  final String? errorText;
  final IconData? icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final bool enabled;

  /// Phone numbers, emails, card numbers and codes stay left to right
  /// even in Arabic.
  final bool forceLtr;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasError = errorText != null;

    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: AppTypography.body16.copyWith(color: c.textPrimary),
      textDirection: forceLtr ? TextDirection.ltr : null,
      decoration: InputDecoration(
        hintText: hint,
        helperText: hasError ? null : helper,
        errorText: errorText,
        prefixIcon: icon == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpace.s20,
                  end: AppSpace.s8,
                ),
                child: AppIcon(icon!, size: AppIconSize.s20),
              ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.s8,
      children: [
        Text(
          label,
          style: AppTypography.label13.copyWith(
            color: hasError ? c.statusError : c.textSecondary,
          ),
        ),
        field,
      ],
    );
  }
}
```

```dart
AppTextField(
  label: l10n.emailLabel,
  hint: l10n.emailHint,
  icon: AppIcons.mail,
  keyboardType: TextInputType.emailAddress,
  autofillHints: const [AutofillHints.email],
  forceLtr: true,
  errorText: state.emailError,
  onChanged: controller.setEmail,
)
```

## `OtpInput` (Figma: OTP cell)

Cells 48 × 56, radius 16, Title 20. Focused cell: `bg/raised` with a green outline. Error: red outline on every cell.

One hidden `TextField` holds the code, so paste, SMS autofill and the keyboard work. The cells only draw it.

`lib/core/design_system/widgets/inputs/otp_input.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

/// Figma `OTP cell` row: one cell per digit, 48 x 56, radius 16,
/// Title 20. States: empty, filled, focus (green outline), error (red).
///
/// One hidden [TextField] holds the code, so paste, autofill from SMS
/// and the keyboard work like in any text field. The cells only draw it.
class OtpInput extends StatefulWidget {
  const OtpInput({
    required this.onCompleted,
    super.key,
    this.length = 6,
    this.hasError = false,
    this.semanticLabel,
    this.onChanged,
  });

  final int length;
  final bool hasError;
  final String? semanticLabel;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTextChanged)
      ..dispose();
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  void _onTextChanged() {
    setState(() {});
    final code = _controller.text;
    widget.onChanged?.call(code);
    if (code.length == widget.length) widget.onCompleted(code);
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;

    // Codes are read left to right in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          // The real input: invisible, behind the cells, takes the taps.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: widget.length,
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: Semantics(
              label: widget.semanticLabel,
              value: code,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpace.s8,
                children: [
                  for (var i = 0; i < widget.length; i++)
                    _OtpCell(
                      digit: i < code.length ? code[i] : '',
                      isFocused:
                          _focusNode.hasFocus &&
                          i == code.length.clamp(0, widget.length - 1),
                      hasError: widget.hasError,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpCell extends StatelessWidget {
  const _OtpCell({
    required this.digit,
    required this.isFocused,
    required this.hasError,
  });

  final String digit;
  final bool isFocused;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final borderColor = hasError
        ? c.statusError
        : isFocused
        ? c.brandPrimary
        : Colors.transparent;

    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.fast),
      width: AppSize.s48,
      height: AppHeight.otpCell,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isFocused ? c.bgRaised : c.bgField,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: borderColor, width: AppStroke.s2),
      ),
      child: Text(
        digit,
        style: AppTypography.title20.copyWith(color: c.textPrimary),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}
```

## `AppSegmented<T>` (Figma: Segmented control)

2 or 3 options in a `bg/surface` pill (height 44, padding 4). The selected option is a `bg/selected` pill that slides.

`lib/core/design_system/widgets/inputs/app_segmented.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_shadows.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

/// One option of [AppSegmented].
@immutable
class SegmentOption<T> {
  const SegmentOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Figma `Segmented control`: 2 or 3 options in a `bg/surface` pill
/// (height 44, padding 4). The selected one is a `bg/selected` pill
/// that slides to its place.
///
/// Generic: `AppSegmented<SessionKind>` for Video / At your place.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  }) : assert(options.length >= 2 && options.length <= 3);

  final List<SegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final count = options.length;
    final index = options.indexWhere((o) => o.value == selected);
    // -1 is the start side, 1 the end side.
    final x = count == 1 ? 0.0 : -1 + 2 * index / (count - 1);

    return Container(
      height: AppHeight.segmented,
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: AppRadius.fullAll,
      ),
      child: Stack(
        children: [
          if (index >= 0)
            AnimatedAlign(
              duration: AppMotion.of(context),
              curve: AppMotion.curve,
              alignment: AlignmentDirectional(x, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / count,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.bgSelected,
                    borderRadius: AppRadius.fullAll,
                    boxShadow: AppShadows.card,
                  ),
                ),
              ),
            ),
          Row(
            children: [
              for (final option in options)
                Expanded(
                  child: _Segment(
                    label: option.label,
                    selected: option.value == selected,
                    onTap: () => onChanged(option.value),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.of(context, AppMotion.fast),
            style: AppTypography.label13.copyWith(
              color: selected ? c.textPrimary : c.textSecondary,
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}
```

```dart
AppSegmented<SessionKind>(
  selected: kind,
  onChanged: controller.setKind,
  options: [
    SegmentOption(value: SessionKind.video, label: l10n.video),
    SegmentOption(value: SessionKind.home, label: l10n.atYourPlace),
  ],
)
```

## `AppFilterChip` (Figma: Filter chip)

Height 36, padding 16, Label 13. Selected: `brand/primary` / `brand/on-primary`. Not selected: `bg/surface` / `text/secondary`. The tap area is 48 high, as Android asks, while the drawing stays 36.

`lib/core/design_system/widgets/inputs/app_filter_chip.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

/// Figma `Filter chip`: height 36, padding 16, radius full, Label 13.
/// Selected: `brand/primary`. Not selected: `bg/surface`.
///
/// The drawing is 36 high but the tap area is 48, as Android asks.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final background = selected ? c.brandPrimary : c.bgSurface;
    final foreground = selected ? c.brandOnPrimary : c.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(!selected),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.s48),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              constraints: const BoxConstraints(
                minHeight: AppHeight.filterChip,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: background,
                borderRadius: AppRadius.fullAll,
              ),
              child: Text(
                label,
                style: AppTypography.label13.copyWith(color: foreground),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

## `ChoiceCard` (Figma: Choice card)

Figma: *Payment methods, plans, languages and goals.* `bg/raised`, radius 20, padding 16, icon tile 40 (radius 12), title Label 15, detail Caption 12, optional value, radio 24.

| | Not selected | Selected |
|---|---|---|
| Outline | 1 px `border/hairline` | 2 px `brand/primary` |
| Icon tile | `bg/surface`, `text/secondary` | `brand/tint`, `brand/on-tint` |
| Radio | empty, `border/strong` | filled, `brand/primary` |

`lib/core/design_system/widgets/inputs/choice_card.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

/// Figma `Choice card`: payment methods, plans, languages and goals.
///
/// `bg/raised`, radius 20, padding 16. An icon tile (40, radius 12),
/// title and detail, an optional value, and a radio at the end.
/// Selected: green outline, tint tile, filled radio.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    required this.title,
    required this.selected,
    required this.onTap,
    super.key,
    this.icon,
    this.subtitle,
    this.value,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? subtitle;

  /// Shown before the radio, such as a price "150 TND".
  final String? value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: c.bgRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(
            color: selected ? c.brandPrimary : c.borderHairline,
            width: selected ? AppStroke.s2 : AppStroke.s1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.s16),
            child: Row(
              spacing: AppSpace.s12,
              children: [
                if (icon != null)
                  AnimatedContainer(
                    duration: AppMotion.of(context, AppMotion.fast),
                    width: AppHeight.iconTile,
                    height: AppHeight.iconTile,
                    decoration: BoxDecoration(
                      color: selected ? c.brandTint : c.bgSurface,
                      borderRadius: AppRadius.smAll,
                    ),
                    child: Center(
                      child: AppIcon(
                        icon!,
                        size: AppIconSize.s20,
                        color: selected ? c.brandOnTint : c.textSecondary,
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTypography.label15.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AppTypography.caption12.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (value != null)
                  Text(
                    value!,
                    style: AppTypography.label15.copyWith(color: c.textPrimary),
                  ),
                AppIcon(
                  selected ? AppIcons.radioOn : AppIcons.radioOff,
                  size: AppIconSize.s24,
                  color: selected ? c.brandPrimary : c.borderStrong,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```
