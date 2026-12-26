# 99. Checklist and Figma gaps

## Where Figma disagrees with itself

| Topic | Figma says | Code does | Ask the designer |
|---|---|---|---|
| Avatar 48 | Photo has a size 48 (Home app bar). Avatar has only 40, 56, 88, so the letter style for 48 is not drawn | Label 15 (`PersonPhotoSize.header`) | Add Avatar 48, or confirm Label 15 |
| Status bar, Home indicator | Components with fixed heights (54, 34) | Not drawn. `SafeArea` reads the real phone values | Nothing; mark them "reference only" |
| `layout/content-width`, `layout/card-content-width` | 345, 305 | Not constants. Content stretches inside the padding | Nothing |
| `Dir = LTR, RTL` on every component | A variant property | Not a parameter. Directional padding and alignment do it | Nothing |

## Changed after the Figma update (December 2026)

| Component | Before | Now |
|---|---|---|
| Banner | tinted box, icon without circle | neutral `bg/raised` card, only the round icon is tinted, one line of text (doc 60) |
| State message | had up to two buttons | no buttons; buttons go in the screen footer (doc 61, `FailureView`) |
| State message, empty | grey tile | icon without a tile |
| Logo | horizontal, stacked | adds **mark only** (now `KhatwaLogoLayout.mark`, doc 11) |
| Responsive | `WindowSize`, `ResponsiveCenter` | `flutter_screenutil` with `AppSizes` (docs 03-04) |

## Changed after the Figma update (26 December 2026)

| Component | Before | Now |
|---|---|---|
| `height/field` | variable 52, spec 45 (a gap) | alias of `height/button`, 45. Gap closed (docs 01, 04) |
| Logo | Tone Light/Deep; Layout Horizontal/Stacked/Mark only; Size Header/Small/Large | Tone **Brand/Inverse**; Layout **Row** (mark 32, Title 20, gap 8), **Row large** (mark 40, Title 24, gap 12), **Stacked** (mark 88, Display 32, gap 16), **Mark** (64). `KhatwaLogoSize` removed (doc 11) |
| Photo | sizes 40, 56, 88 | adds **48** (`PersonPhotoSize.header`); people are drawn illustrations in Figma (doc 12) |
| Home app bar | logo header size, bell 40, dot 8 from the corner, photo 40 | logo **Row large**, bell **48**, dot **12** from top and end, photo **48**; bar 345 × 48 (doc 41) |
| Banner | `bg/raised` card with Shadow/Card | `bg/raised` card with a **1 px `border/hairline`**, no shadow (doc 60) |
| Step bars | box as high as the tallest step (36) | frame **44**: 8 free above the tallest step (doc 52) |
| Unchanged | | all 86 color variables, 24 illustration colors, 10 text styles, space/radius/stroke/size/layout values, and every other component (Button, Icon button, Filter chip, Segmented control, Switch, Call control, Text field, OTP cell, Composer, Choice card, App bar, Bottom nav, Section header, Status bar, Home indicator, List row, Coach card, Chat bubble, Status chip, Metric, Progress line, State message, Skeleton card) |

## Coverage

All **29** Figma component sets have a doc:

| Group | Components | Docs |
|---|---|---|
| Brand | Logo, Photo, Avatar | 11, 12 |
| Actions | Button, Icon button, Filter chip, Segmented control, Switch, Call control | 20-25 |
| Inputs | Text field, OTP cell, Composer, Choice card | 30-33 |
| Navigation | App bar, Home app bar, Bottom nav, Section header, Status bar, Home indicator | 40-44 |
| Content | List row, Progress line, Step bars, Metric, Status chip, Chat bubble, Coach card | 50-56 |
| Feedback | Banner, State message, Skeleton card | 60-62 |

## Checklist before you call the design system done

- [ ] `ScreenUtilInit` wraps `MaterialApp.router`, and the theme is built inside its `builder`.
- [ ] No widget contains a raw number: everything is `AppSizes` (`.w` across, `.h` up and down, `.r` round and square).
- [ ] Every color of the Figma table is in `AppColors.light` and `AppColors.dark`, and in `copyWith` and `lerp`.
- [ ] The ten text styles match Figma (size, line height, weight).
- [ ] Readex Pro shows on the first frame (no fallback font flash).
- [ ] The logo SVG is in `assets/brand/` and colors correctly on white and on green.
- [ ] Light and dark switch from the gallery, and the colors animate.
- [ ] Every widget looks right in Arabic: back arrows flip, steps rise from the right, the progress line fills from the right.
- [ ] Every widget looks right with text at 130%.
- [ ] The screen looks the same on a small phone (iPhone SE, 375 wide) and a large one (430 wide).
- [ ] Every tappable widget is read correctly by VoiceOver and TalkBack, with a 48 px tap area.
- [ ] No widget contains `Color(0x`, a raw `fontSize`, or a text in English.
- [ ] `flutter analyze` shows no issues.
