# 13. Coach card, chat and call

These widgets belong to one feature each today, but the design shows them on several screens (Home, Coaches, Booking; Assistant and Coach chat; Video session and Live class). That is why they live in the design system.

They take **ready-made texts**, never entities. The design system must not import a feature (rule 3 of [Clean Architecture](../architecture/01-clean-architecture.md)).

## `CoachCard` (Figma: Coach card)

`bg/raised`, hairline border, radius 20, padding 16. Photo 56, name Label 15, sport and years Caption 12, star 16 in `fixed/star`, online dot 8 (`brand/primary` online, `border/strong` offline), price Label 15 and "per session" Caption 12 on the end side.

`lib/core/design_system/widgets/cards/coach_card.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';
import '../display/person_photo.dart';

/// Figma `Coach card`: photo 56, name, sport and years, rating and
/// online state, and the price on the end side.
///
/// It takes ready-made texts, not a `Coach` entity: the design system
/// must not import a feature. The coaches feature formats the texts
/// (price, plural "8 years") and passes them in.
class CoachCard extends StatelessWidget {
  const CoachCard({
    required this.name,
    required this.subtitle,
    required this.rating,
    required this.statusLabel,
    required this.isOnline,
    required this.price,
    required this.priceCaption,
    required this.onTap,
    super.key,
    this.photo,
  });

  final String name;

  /// Such as "Strength, 8 years".
  final String subtitle;

  /// Such as "4.9".
  final String rating;

  /// "Online" or "Offline", localized.
  final String statusLabel;
  final bool isOnline;

  /// Such as "45 TND".
  final String price;

  /// Such as "per session".
  final String priceCaption;
  final VoidCallback onTap;
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final caption = AppTypography.caption12.copyWith(color: c.textSecondary);

    return Material(
      color: c.bgRaised,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: c.borderHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s16),
          child: Row(
            spacing: AppSpace.s12,
            children: [
              PersonPhoto(
                image: photo,
                initial: name,
                size: PersonPhotoSize.medium,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpace.s2,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label15.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    Text(subtitle, style: caption),
                    Row(
                      spacing: AppSpace.s4,
                      children: [
                        AppIcon(
                          AppIcons.star,
                          size: AppIconSize.s16,
                          color: c.fixedStar,
                          filled: true,
                        ),
                        Text(rating, style: caption),
                        Container(
                          width: AppSize.s8,
                          height: AppSize.s8,
                          decoration: BoxDecoration(
                            color: isOnline ? c.brandPrimary : c.borderStrong,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            statusLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption12.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: AppTypography.label15.copyWith(color: c.textPrimary),
                  ),
                  Text(
                    priceCaption,
                    style: AppTypography.caption12.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

In the coaches feature, a small widget turns a `Coach` into texts:

```dart
class CoachCardFor extends StatelessWidget {
  const CoachCardFor({required this.coach, super.key});
  final Coach coach;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CoachCard(
      name: coach.name,
      subtitle: l10n.coachSubtitle(coach.sport, coach.years),
      rating: coach.rating.toStringAsFixed(1),
      statusLabel: coach.isOnline ? l10n.online : l10n.offline,
      isOnline: coach.isOnline,
      price: formatMoney(context, coach.videoPrice),
      priceCaption: l10n.perSession,
      photo: coach.photoUrl == null ? null : NetworkImage(coach.photoUrl!),
      onTap: () => context.go('${AppRoutes.coaches}/${coach.id}'),
    );
  }
}
```

## `ChatBubble` (Figma: Chat bubble)

Radius 20, padding 16 × 12, Body 14.

| Author | Color | Side | Max width |
|---|---|---|---|
| `user` | `brand/primary`, text `brand/on-primary` | End | 260 |
| `assistant` | `bg/surface`, text `text/primary` | Start | 300 |

`lib/core/design_system/widgets/chat/chat_bubble.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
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
          maxWidth: isUser ? AppSize.s260 : AppSize.s300,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isUser ? c.brandPrimary : c.bgSurface,
            borderRadius: AppRadius.lgAll,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s16,
              vertical: AppSpace.s12,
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

## `Composer` (Figma: Composer)

Height 56, pill, `bg/raised` with a `border/strong` outline. Placeholder Body 14 in `text/muted`, mic 20, round send button 40 in `brand/primary`.

`lib/core/design_system/widgets/chat/composer.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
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
      constraints: const BoxConstraints(minHeight: AppHeight.composer),
      padding: const EdgeInsetsDirectional.only(
        start: AppSpace.s16,
        end: AppSpace.s8,
      ),
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: AppRadius.fullAll,
        border: Border.all(color: c.borderStrong),
      ),
      child: Row(
        spacing: AppSpace.s8,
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
              icon: const AppIcon(AppIcons.mic, size: AppIconSize.s20),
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
                  dimension: AppSize.s40,
                  child: Center(
                    child: AppIcon(
                      AppIcons.send,
                      size: AppIconSize.s24,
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

## `CallButton` (Figma: Call control)

Call screens are always dark, so it uses only `fixed/*` colors.

| Variant | Circle | Icon | Size |
|---|---|---|---|
| `normal` (mic or camera on) | `fixed/night-raised` | `fixed/white` | 56 |
| `off` (mic or camera off) | `fixed/white` | `fixed/night` | 56 |
| `end` | `fixed/call-end` | `fixed/white` | 64 |

Label under it: Caption 12, `fixed/white`, gap 8.

`lib/core/design_system/widgets/call/call_button.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';
import '../component_palette.dart';

/// Figma Call control `Style` property.
enum CallButtonVariant {
  /// Mic or camera is on. Dark circle, white icon.
  normal,

  /// Mic or camera is off. White circle, dark icon.
  off,

  /// Leave the call. Red, and bigger (64).
  end;

  ComponentPalette palette(AppColors c) {
    return switch (this) {
      normal => ComponentPalette(
        background: c.fixedNightRaised,
        foreground: c.fixedWhite,
      ),
      off => ComponentPalette(
        background: c.fixedWhite,
        foreground: c.fixedNight,
      ),
      end => ComponentPalette(
        background: c.fixedCallEnd,
        foreground: c.fixedWhite,
      ),
    };
  }

  double get diameter => this == end ? AppSize.s64 : AppSize.s56;
}

/// Figma `Call control`: a round button with a label under it.
/// Call screens are always dark, so it uses `fixed/*` colors only.
class CallButton extends StatelessWidget {
  const CallButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = CallButtonVariant.normal,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final CallButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final palette = variant.palette(c);

    return Semantics(
      button: true,
      toggled: variant == CallButtonVariant.end
          ? null
          : variant == CallButtonVariant.normal,
      label: label,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.s8,
        children: [
          Material(
            color: palette.background,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox.square(
                dimension: variant.diameter,
                child: Center(
                  child: AppIcon(
                    icon,
                    size: AppIconSize.s24,
                    color: palette.foreground,
                  ),
                ),
              ),
            ),
          ),
          Text(
            label,
            style: AppTypography.caption12.copyWith(color: c.fixedWhite),
          ),
        ],
      ),
    );
  }
}
```
