# 56. Coach card

Figma (Content): *Photo, focus, rating and price. The whole card is one tap area.* 4 variants (online, offline × LTR, RTL).

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/cards/coach_card.dart` | new |

## Figma spec

| Part | Value | Dart |
|---|---|---|
| Card | `bg/raised`, 1 px `border/hairline`, radius 20, padding 16 | `AppSizes.borderRadiusLg`, `AppSizes.r16` |
| Photo | 56 | `PersonPhotoSize.medium` |
| Gap | 12 | `AppSizes.w12` |
| Name | Label 15 | `AppTypography.label15` |
| Focus (sport, years) | Caption 12, `text/secondary` | `AppTypography.caption12` |
| Star | 16, `fixed/star`, filled | `AppSizes.icon16` |
| Online dot | 8; online `brand/primary`, offline `border/strong` | `AppSizes.r8` |
| Status text | Caption 12, `text/muted` | |
| Price | Label 15, end side | `AppTypography.label15` |
| Price caption | Caption 12, `text/muted` ("per session") | |

## Why
- **One tap area** (`InkWell` on the whole card), as the Figma note says: no small buttons inside.
- **Takes ready-made texts, never a `Coach` entity.** The design system must not import a feature (architecture/01). The coaches feature has a small adapter widget.
- **Online is text plus a dot**, never the dot alone.

### `lib/core/design_system/widgets/cards/coach_card.dart`

```dart
import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../icons/app_icons.dart';
import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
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
        borderRadius: AppSizes.borderRadiusLg,
        side: BorderSide(color: c.borderHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(AppSizes.r16),
          child: Row(
            spacing: AppSizes.w12,
            children: [
              PersonPhoto(
                image: photo,
                initial: name,
                size: PersonPhotoSize.medium,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSizes.h2,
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
                      spacing: AppSizes.w4,
                      children: [
                        AppIcon(
                          AppIcons.star,
                          size: AppSizes.icon16,
                          color: c.fixedStar,
                          filled: true,
                        ),
                        Text(rating, style: caption),
                        Container(
                          width: AppSizes.r8,
                          height: AppSizes.r8,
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

## Usage: an adapter in the coaches feature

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
