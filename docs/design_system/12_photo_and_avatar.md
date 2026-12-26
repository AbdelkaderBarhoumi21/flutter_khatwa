# 12. Photo and Avatar

Figma (Brand):
- **Photo**: *Coach and member photos. Use Avatar with an initial only when there is no photo.* Properties: Person (Nour, Yassine, Selma, ...) and Size **40, 48, 56, 88**. The people are drawn illustrations (`illustration/*` colors); in the app they are real photos, so the Person property becomes the `image`.
- **Avatar**: *Shows the first letter when there is no photo.* 12 variants.

## Files
| File | Status |
|---|---|
| `lib/core/design_system/widgets/display/person_photo.dart` | new |

## Figma spec

| Size | Dart | Diameter | Letter style | Used in |
|---|---|---|---|---|
| 40 | `PersonPhotoSize.small` | `r40` | Label 15 | Chat, lists |
| 48 | `PersonPhotoSize.header` | `r48` | Label 15 (not in Figma, see doc 99) | Home app bar |
| 56 | `PersonPhotoSize.medium` | `r56` | Title 20 | Coach card, lists |
| 88 | `PersonPhotoSize.large` | `r88` | Display 32 | Profile, coach page |

| Avatar tone | Circle | Letter |
|---|---|---|
| `AvatarTone.tint` | `brand/tint` | `brand/on-tint` |
| `AvatarTone.deep` | `brand/deep` | `fixed/white` |

The Avatar set in Figma still has only 40, 56 and 88. Size 48 exists for Photo only (the Home app bar). When the Home app bar has no photo, the fallback avatar uses 48 with the Label 15 letter.

## Why
- **`.r` for circles.** The diameter uses `.r` so a photo stays round on every phone.
- **Photo falls back to Avatar.** No image, or an image that fails to load, shows the letter. A screen never shows a broken image.
- **The letter does not scale with the phone's text size** (`TextScaler.noScaling`): it must fit its circle.
- **Takes an `ImageProvider`**, so the design system does not depend on a network or cache package.

### `lib/core/design_system/widgets/display/person_photo.dart`

```dart
import 'package:flutter/material.dart';

import '../../theme/theme_context.dart';
import '../../tokens/app_sizes.dart';
import '../../tokens/app_typography.dart';

/// Photo and avatar sizes of Figma: 40, 48, 56 and 88.
enum PersonPhotoSize {
  /// Chat, lists.
  small,

  /// Home app bar (Photo only in Figma).
  header,

  /// Coach card, lists.
  medium,

  /// Profile and coach header.
  large;

  /// Scaled with `.r`: the circle stays round.
  double get dimension => switch (this) {
    small => AppSizes.r40,
    header => AppSizes.r48,
    medium => AppSizes.r56,
    large => AppSizes.r88,
  };

  /// Text style of the letter when there is no photo.
  TextStyle get initialStyle => switch (this) {
    small || header => AppTypography.label15,
    medium => AppTypography.title20,
    large => AppTypography.display32,
  };
}

/// Figma `Avatar` tone.
enum AvatarTone {
  /// `brand/tint` circle, `brand/on-tint` letter.
  tint,

  /// `brand/deep` circle, white letter.
  deep,
}

/// Figma `Avatar`: a circle with the first letter of the name.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    required this.initial,
    super.key,
    this.size = PersonPhotoSize.medium,
    this.tone = AvatarTone.tint,
  });

  final String initial;
  final PersonPhotoSize size;
  final AvatarTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground) = switch (tone) {
      AvatarTone.tint => (c.brandTint, c.brandOnTint),
      AvatarTone.deep => (c.brandDeep, c.fixedWhite),
    };

    return Container(
      width: size.dimension,
      height: size.dimension,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        initial.characters.take(1).toString().toUpperCase(),
        style: size.initialStyle.copyWith(color: foreground),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}

/// Figma `Photo`: a round photo. Falls back to [PersonAvatar] when
/// there is no image or it fails to load.
class PersonPhoto extends StatelessWidget {
  const PersonPhoto({
    required this.image,
    required this.initial,
    super.key,
    this.size = PersonPhotoSize.medium,
  });

  final ImageProvider? image;
  final String initial;
  final PersonPhotoSize size;

  @override
  Widget build(BuildContext context) {
    final fallback = PersonAvatar(initial: initial, size: size);
    final provider = image;
    if (provider == null) return fallback;

    return ClipOval(
      child: Image(
        image: provider,
        width: size.dimension,
        height: size.dimension,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
```

## Usage

```dart
PersonPhoto(
  image: coach.photoUrl == null ? null : NetworkImage(coach.photoUrl!),
  initial: coach.name,
  size: PersonPhotoSize.medium,
)

PersonAvatar(initial: user.name, tone: AvatarTone.deep)
```

When lists get long, pass `CachedNetworkImageProvider(url)` from [cached_network_image](https://pub.dev/packages/cached_network_image).
