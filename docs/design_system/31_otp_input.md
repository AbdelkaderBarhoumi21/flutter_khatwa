# 31. OTP input

Figma (Inputs), OTP cell: *One digit per cell.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/inputs/otp_input.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Cell | 48 × 56 | `AppSizes.otpCellWidth` × `AppSizes.otpCellHeight` |
| Radius | 16 | `AppSizes.borderRadiusMd` |
| Gap | 8 | `AppSizes.w8` |
| Digit | Title 20 | `AppTypography.title20` |
| Outline | 2 | `AppSizes.stroke2` |

| Figma state | Background | Outline |
|---|---|---|
| Empty | `bg/field` | none |
| Filled | `bg/field` | none |
| Focus | `bg/raised` | `brand/primary` |
| Error | `bg/field` | `status/error` on every cell |

## Why
- **One hidden `TextField` holds the code.** Paste, SMS autofill (`AutofillHints.oneTimeCode`) and the keyboard work. The cells only draw it.
- **Always left to right.** Digits are read left to right in Arabic too.
- **`onCompleted`** fires when the last digit is typed, so the screen can verify without a button.

### `lib/core/design_system/widgets/inputs/otp_input.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_sizes.dart';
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
                spacing: AppSizes.w8,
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
      width: AppSizes.w48,
      height: AppSizes.otpCellHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isFocused ? c.bgRaised : c.bgField,
        borderRadius: AppSizes.borderRadiusMd,
        border: Border.all(color: borderColor, width: AppSizes.stroke2),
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

## Usage

```dart
OtpInput(
  hasError: state.hasError,
  semanticLabel: l10n.codeLabel,
  onCompleted: controller.verify,
)
```
