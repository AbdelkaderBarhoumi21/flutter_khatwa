# 30. Text field

Figma (Inputs): *Same height and shape as Button: 45 high, radius full, side padding 20.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/inputs/app_text_field.dart` | new |
| `inputDecorationTheme` in `app_component_themes.dart` | already typed (doc 09) |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Height | 45 | `AppSizes.fieldHeight` |
| Radius | full | `AppSizes.borderRadiusFull` |
| Side padding | 20 | `AppSizes.w20` |
| Background | `bg/field` | `c.bgField` |
| Text | Body 16, `text/primary` | `AppTypography.body16` |
| Hint | Body 16, `text/muted` | theme `hintStyle` |
| Icon | 20, `text/muted` | `AppSizes.icon20` |
| Label above | Label 13, `text/secondary` (red on error) | `AppTypography.label13` |
| Gap label to field | 8 | `AppSizes.h8` |
| Helper and error below | Caption 12 | theme `helperStyle`, `errorStyle` |

| Figma state | How it happens |
|---|---|
| Empty | No text: the hint shows |
| Filled | Text typed |
| Focus | The user taps it: 2 px `brand/primary` outline (from the theme) |
| Error | `errorText` is set: 2 px `status/error` outline, red label and message |

## Why
- **The look lives in the theme.** `inputDecorationTheme` (doc 09) draws the field; this widget only adds the label above and the icon. Any plain `TextField` in the app also looks right.
- **`forceLtr`** keeps emails, phone numbers and codes left to right inside an Arabic screen.
- **Autofill hints and keyboard types** come in as parameters, so password managers and SMS autofill work.

### `lib/core/design_system/widgets/inputs/app_text_field.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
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
                padding: EdgeInsetsDirectional.only(
                  start: AppSizes.w20,
                  end: AppSizes.w8,
                ),
                child: AppIcon(icon!, size: AppSizes.icon20),
              ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSizes.h8,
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

## Usage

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
