# 55. Chat bubble

Figma (Content): *Mine is filled, theirs is neutral.* 4 variants (2 authors × LTR, RTL).

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/chat/chat_bubble.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Radius | 20 | `AppSizes.borderRadiusLg` |
| Padding | 16 × 12 | `AppSizes.w16`, `AppSizes.h12` |
| Text | Body 14 | `AppTypography.body14` |

| `ChatAuthor` | Color | Text | Side | Max width |
|---|---|---|---|---|
| `user` (mine) | `brand/primary` | `brand/on-primary` | End | 260 (`w260`) |
| `assistant` / coach (theirs) | `bg/surface` | `text/primary` | Start | 300 (`w300`) |

## Why
- **Sides are directional.** "End" is the right in English and the left in Arabic, as chat apps do.
- **Text is selectable**, so a user can copy a workout plan from the assistant.

### `lib/core/design_system/widgets/chat/chat_bubble.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// Who wrote a chat message.
enum ChatAuthor { user, assistant }

/// Figma `Chat bubble`: radius 20, padding 16 x 12, Body 14.
/// The user's bubble is green on the end side (max 260 wide).
/// The assistant's is `bg/surface` on the start side (max 300 wide).
class ChatBubble extends StatelessWidget {
  const ChatBubble({required this.text, required this.author, super.key});

  final String text;
  final ChatAuthor author;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isUser = author == ChatAuthor.user;

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isUser ? AppSizes.w260 : AppSizes.w300,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isUser ? c.brandPrimary : c.bgSurface,
            borderRadius: AppSizes.borderRadiusLg,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSizes.w16,
              vertical: AppSizes.h12,
            ),
            child: SelectableText(
              text,
              style: AppTypography.body14.copyWith(
                color: isUser ? c.brandOnPrimary : c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

## Usage

```dart
ListView.separated(
  reverse: true,
  padding: EdgeInsets.all(AppSizes.w16),
  itemCount: messages.length,
  separatorBuilder: (_, _) => SizedBox(height: AppSizes.h8),
  itemBuilder: (context, i) => ChatBubble(
    text: messages[i].text,
    author: messages[i].isMine ? ChatAuthor.user : ChatAuthor.assistant,
  ),
)
```
