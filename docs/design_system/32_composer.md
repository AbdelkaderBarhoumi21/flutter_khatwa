# 32. Composer

Figma (Inputs): *Message field with voice and send, for coach chat and the assistant.*

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/chat/composer.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Height | 56 (minimum) | `AppSizes.composerHeight` |
| Shape | pill, `bg/raised`, 1 px `border/strong` | `AppSizes.borderRadiusFull` |
| Padding | start 16, end 8 | `AppSizes.w16`, `AppSizes.w8` |
| Text and hint | Body 14, hint `text/muted` | `AppTypography.body14` |
| Mic | 20, `text/secondary` | `AppSizes.icon20` |
| Send | circle 40 `brand/primary`, icon 24 `brand/on-primary` | `AppSizes.r40`, `AppSizes.icon24` |

## Why
- **Minimum height**, so a long message grows the field instead of scrolling inside one line.
- **Labels for mic and send** come in as parameters; both icons need names for screen readers.

### `lib/core/design_system/widgets/chat/composer.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// Figma `Composer`: the assistant's message box. Height 56, pill,
/// `bg/raised` with a `border/strong` outline, a mic button and a
/// round green send button (40).
class Composer extends StatelessWidget {
  const Composer({
    required this.controller,
    required this.hint,
    required this.sendLabel,
    required this.micLabel,
    required this.onSend,
    super.key,
    this.onMic,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String hint;
  final String sendLabel;
  final String micLabel;

  /// Called with the trimmed text. Not called for empty text.
  final ValueChanged<String> onSend;
  final VoidCallback? onMic;
  final bool enabled;

  void _send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      constraints: BoxConstraints(minHeight: AppSizes.composerHeight),
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.w16,
        end: AppSizes.w8,
      ),
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: AppSizes.borderRadiusFull,
        border: Border.all(color: c.borderStrong),
      ),
      child: Row(
        spacing: AppSizes.w8,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              style: AppTypography.body14.copyWith(color: c.textPrimary),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTypography.body14.copyWith(color: c.textMuted),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
          ),
          if (onMic != null)
            IconButton(
              onPressed: enabled ? onMic : null,
              tooltip: micLabel,
              color: c.textSecondary,
              icon: AppIcon(AppIcons.mic, size: AppSizes.icon20),
            ),
          Semantics(
            button: true,
            label: sendLabel,
            excludeSemantics: true,
            child: Material(
              color: c.brandPrimary,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: enabled ? _send : null,
                child: SizedBox.square(
                  dimension: AppSizes.r40,
                  child: Center(
                    child: AppIcon(
                      AppIcons.send,
                      size: AppSizes.icon24,
                      color: c.brandOnPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

## Usage

```dart
Composer(
  controller: _text,
  hint: l10n.askAnything,
  sendLabel: l10n.send,
  micLabel: l10n.voice,
  onSend: controller.send,
  onMic: controller.startVoice,
)
```
