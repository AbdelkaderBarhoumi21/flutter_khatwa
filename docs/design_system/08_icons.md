# 08. Icons

## Files
| File | Status |
|---|---|
| `lib/core/design_system/icons/app_icons.dart` | new |
| `lib/core/design_system/icons/app_icon.dart` | new |

## Figma spec

Figma uses **Material Symbols Rounded** as a font, with five text styles: `Icon/16`, `Icon/20`, `Icon/24`, `Icon/40`, `Icon/64`.

| Figma style | Dart | Used by |
|---|---|---|
| Icon/16 | `AppSizes.icon16` | Status chip, rating star |
| Icon/20 | `AppSizes.icon20` | Buttons, icon buttons, text fields, banners, chevrons |
| Icon/24 | `AppSizes.icon24` (default) | Bottom nav, list rows, call controls, bell |
| Icon/40 | `AppSizes.icon40` | State message |
| Icon/64 | `AppSizes.icon64` | Large empty illustrations |

Axes in Figma: outlined (fill 0), weight 400, grade 0, optical size = icon size.

## Why
- **Names by meaning.** A screen writes `AppIcons.back`, not `Symbols.arrow_back_rounded`. If the designer changes the back arrow, one line changes.
- **One widget draws every icon.** `AppIcon` sets the axes the design uses, scales the size with `.r`, and turns directional icons around in Arabic (back, forward, chevrons, send).
- **Size is optional.** `size` defaults to `AppSizes.icon24`. It is read in `build`, because a getter cannot be a default value.

### `lib/core/design_system/icons/app_icons.dart`

```dart
import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Every icon the app uses, named by meaning, not by shape.
///
/// The design uses Material Symbols Rounded. This list holds every icon
/// found in the Figma screens (December 2026), plus `more`, `empty` and
/// `videoOff` used by shared widgets. If an icon changes in Figma, change
/// one line here and the whole app follows.
abstract final class AppIcons {
  // Navigation
  static const IconData back = Symbols.arrow_back_rounded;
  static const IconData forward = Symbols.arrow_forward_rounded;
  static const IconData chevronEnd = Symbols.chevron_right_rounded;
  static const IconData close = Symbols.close_rounded;
  static const IconData more = Symbols.more_horiz_rounded;
  static const IconData openExternal = Symbols.open_in_new_rounded;

  // Bottom navigation
  static const IconData home = Symbols.home_rounded;
  static const IconData train = Symbols.fitness_center_rounded;
  static const IconData map = Symbols.map_rounded;
  static const IconData coaches = Symbols.group_rounded;
  static const IconData me = Symbols.person_rounded;

  // Status and feedback
  static const IconData check = Symbols.check_circle_rounded;
  static const IconData checkMark = Symbols.check_rounded;
  static const IconData doneAll = Symbols.done_all_rounded;
  static const IconData info = Symbols.info_rounded;
  static const IconData help = Symbols.help_rounded;
  static const IconData warning = Symbols.warning_rounded;
  static const IconData error = Symbols.error_rounded;
  static const IconData blocked = Symbols.block_rounded;
  static const IconData offline = Symbols.cloud_off_rounded;
  static const IconData empty = Symbols.inbox_rounded;
  static const IconData searchEmpty = Symbols.search_off_rounded;
  static const IconData waiting = Symbols.hourglass_top_rounded;
  static const IconData expired = Symbols.timer_off_rounded;
  static const IconData refresh = Symbols.refresh_rounded;
  static const IconData update = Symbols.update_rounded;
  static const IconData appUpdate = Symbols.system_update_rounded;
  static const IconData dot = Symbols.circle_rounded;
  static const IconData liveDot = Symbols.fiber_manual_record_rounded;

  // Forms and input
  static const IconData search = Symbols.search_rounded;
  static const IconData filters = Symbols.tune_rounded;
  static const IconData filter = Symbols.filter_alt_rounded;
  static const IconData add = Symbols.add_rounded;
  static const IconData remove = Symbols.remove_rounded;
  static const IconData edit = Symbols.edit_rounded;
  static const IconData editSquare = Symbols.edit_square_rounded;
  static const IconData note = Symbols.edit_note_rounded;
  static const IconData delete = Symbols.delete_rounded;
  static const IconData backspace = Symbols.backspace_rounded;
  static const IconData keyboard = Symbols.keyboard_rounded;
  static const IconData copy = Symbols.content_copy_rounded;
  static const IconData radioOn = Symbols.radio_button_checked_rounded;
  static const IconData radioOff = Symbols.radio_button_unchecked_rounded;
  static const IconData mail = Symbols.mail_rounded;
  static const IconData phone = Symbols.call_rounded;
  static const IconData sms = Symbols.sms_rounded;
  static const IconData language = Symbols.language_rounded;
  static const IconData translate = Symbols.translate_rounded;
  static const IconData country = Symbols.public_rounded;
  static const IconData gender = Symbols.female_rounded;
  static const IconData weight = Symbols.monitor_weight_rounded;
  static const IconData scale = Symbols.scale_rounded;

  // Account and security
  static const IconData faceId = Symbols.face_rounded;
  static const IconData pin = Symbols.pin_rounded;
  static const IconData key = Symbols.key_rounded;
  static const IconData lock = Symbols.lock_rounded;
  static const IconData unlock = Symbols.lock_open_rounded;
  static const IconData login = Symbols.login_rounded;
  static const IconData logout = Symbols.logout_rounded;
  static const IconData shield = Symbols.shield_rounded;
  static const IconData privacy = Symbols.policy_rounded;
  static const IconData document = Symbols.description_rounded;
  static const IconData noAccount = Symbols.no_accounts_rounded;
  static const IconData personAdd = Symbols.person_add_rounded;
  static const IconData groupAdd = Symbols.group_add_rounded;
  static const IconData phoneDevice = Symbols.phone_iphone_rounded;
  static const IconData smartphone = Symbols.smartphone_rounded;
  static const IconData tablet = Symbols.tablet_android_rounded;
  static const IconData android = Symbols.android_rounded;

  // Payments and plans
  static const IconData card = Symbols.credit_card_rounded;
  static const IconData cardOff = Symbols.credit_card_off_rounded;
  static const IconData wallet = Symbols.account_balance_wallet_rounded;
  static const IconData payments = Symbols.payments_rounded;
  static const IconData receipt = Symbols.receipt_long_rounded;
  static const IconData ticket = Symbols.confirmation_number_rounded;
  static const IconData price = Symbols.sell_rounded;
  static const IconData gift = Symbols.redeem_rounded;
  static const IconData premium = Symbols.workspace_premium_rounded;

  // Calendar and time
  static const IconData calendar = Symbols.calendar_month_rounded;
  static const IconData today = Symbols.calendar_today_rounded;
  static const IconData calendarAdd = Symbols.calendar_add_on_rounded;
  static const IconData event = Symbols.event_rounded;
  static const IconData eventBusy = Symbols.event_busy_rounded;
  static const IconData schedule = Symbols.schedule_rounded;
  static const IconData alarm = Symbols.alarm_rounded;
  static const IconData timer = Symbols.timer_rounded;
  static const IconData history = Symbols.history_rounded;
  static const IconData restore = Symbols.restore_rounded;
  static const IconData bedtime = Symbols.bedtime_rounded;
  static const IconData sunny = Symbols.wb_sunny_rounded;
  static const IconData weekend = Symbols.weekend_rounded;

  // Actions
  static const IconData notifications = Symbols.notifications_rounded;
  static const IconData share = Symbols.ios_share_rounded;
  static const IconData shareLocation = Symbols.share_location_rounded;
  static const IconData download = Symbols.download_rounded;
  static const IconData link = Symbols.link_rounded;
  static const IconData linkOff = Symbols.link_off_rounded;
  static const IconData send = Symbols.arrow_upward_rounded;
  static const IconData sendMessage = Symbols.send_rounded;
  static const IconData star = Symbols.star_rounded;
  static const IconData bookmark = Symbols.bookmark_rounded;
  static const IconData swap = Symbols.swap_horiz_rounded;
  static const IconData compare = Symbols.compare_arrows_rounded;
  static const IconData settings = Symbols.settings_rounded;
  static const IconData announcement = Symbols.campaign_rounded;
  static const IconData image = Symbols.image_rounded;

  // Sync and storage
  static const IconData sync = Symbols.sync_rounded;
  static const IconData syncAlt = Symbols.sync_alt_rounded;
  static const IconData cloudSync = Symbols.cloud_sync_rounded;
  static const IconData syncProblem = Symbols.sync_problem_rounded;
  static const IconData cloud = Symbols.cloud_rounded;
  static const IconData cloudDone = Symbols.cloud_done_rounded;
  static const IconData storageFull = Symbols.sd_card_alert_rounded;
  static const IconData database = Symbols.database_rounded;

  // Camera and scanning
  static const IconData camera = Symbols.photo_camera_rounded;
  static const IconData cameraSwitch = Symbols.cameraswitch_rounded;
  static const IconData cameraOff = Symbols.no_photography_rounded;
  static const IconData flash = Symbols.flash_on_rounded;
  static const IconData focus = Symbols.center_focus_strong_rounded;
  static const IconData frame = Symbols.crop_free_rounded;
  static const IconData blur = Symbols.blur_on_rounded;
  static const IconData scanQr = Symbols.qr_code_scanner_rounded;
  static const IconData scanBarcode = Symbols.barcode_scanner_rounded;
  static const IconData scanDocument = Symbols.document_scanner_rounded;

  // Sessions and calls
  static const IconData video = Symbols.videocam_rounded;
  static const IconData videoOff = Symbols.videocam_off_rounded;
  static const IconData mic = Symbols.mic_rounded;
  static const IconData micOff = Symbols.mic_off_rounded;
  static const IconData callEnd = Symbols.call_end_rounded;
  static const IconData chat = Symbols.chat_rounded;
  static const IconData liveClass = Symbols.groups_rounded;
  static const IconData live = Symbols.sensors_rounded;
  static const IconData connection = Symbols.network_check_rounded;
  static const IconData connectionLost = Symbols.signal_disconnected_rounded;
  static const IconData wifi = Symbols.wifi_rounded;
  static const IconData signal = Symbols.signal_cellular_alt_rounded;

  // Training
  static const IconData posture = Symbols.accessibility_new_rounded;
  static const IconData run = Symbols.directions_run_rounded;
  static const IconData walk = Symbols.directions_walk_rounded;
  static const IconData rest = Symbols.airline_seat_flat_rounded;
  static const IconData mobility = Symbols.self_improvement_rounded;
  static const IconData play = Symbols.play_arrow_rounded;
  static const IconData pause = Symbols.pause_rounded;
  static const IconData stop = Symbols.stop_rounded;
  static const IconData skipNext = Symbols.skip_next_rounded;
  static const IconData replay = Symbols.replay_rounded;
  static const IconData tip = Symbols.lightbulb_rounded;
  static const IconData onDevice = Symbols.memory_rounded;
  static const IconData calories = Symbols.local_fire_department_rounded;
  static const IconData speed = Symbols.speed_rounded;
  static const IconData trendDown = Symbols.trending_down_rounded;
  static const IconData chart = Symbols.bar_chart_rounded;
  static const IconData analytics = Symbols.analytics_rounded;
  static const IconData progress = Symbols.monitoring_rounded;

  // Food and assistant
  static const IconData food = Symbols.restaurant_rounded;
  static const IconData grocery = Symbols.grocery_rounded;
  static const IconData protein = Symbols.egg_rounded;
  static const IconData meal = Symbols.set_meal_rounded;
  static const IconData water = Symbols.water_drop_rounded;
  static const IconData assistant = Symbols.smart_toy_rounded;

  // Map, runs and check-in
  static const IconData place = Symbols.location_on_rounded;
  static const IconData locationOff = Symbols.location_off_rounded;
  static const IconData myLocation = Symbols.my_location_rounded;
  static const IconData gpsOff = Symbols.gps_off_rounded;
  static const IconData directions = Symbols.directions_rounded;
  static const IconData route = Symbols.route_rounded;
  static const IconData layers = Symbols.layers_rounded;
  static const IconData park = Symbols.park_rounded;
  static const IconData homePlace = Symbols.home_pin_rounded;
  static const IconData door = Symbols.door_front_rounded;
  static const IconData ride = Symbols.two_wheeler_rounded;
  static const IconData nfc = Symbols.nfc_rounded;
  static const IconData contactless = Symbols.contactless_rounded;
  static const IconData contactlessOff = Symbols.contactless_off_rounded;

  // Developer lab
  static const IconData lab = Symbols.science_rounded;
  static const IconData experiment = Symbols.experiment_rounded;
  static const IconData bug = Symbols.bug_report_rounded;
  static const IconData code = Symbols.code_rounded;
  static const IconData hub = Symbols.hub_rounded;
  static const IconData flag = Symbols.flag_rounded;
  static const IconData theme = Symbols.contrast_rounded;

  /// Icons that point to a side. They turn around in Arabic.
  /// Media controls (play, skip), clocks, checks and logos are not in this set.
  static final Set<IconData> directional = {
    back,
    forward,
    chevronEnd,
    login,
    logout,
    openExternal,
    trendDown,
  };
}
```

### Where this list comes from

Every icon in the Figma screens was collected by exporting the 14 sections of **Screens English** as SVG with **Outline text** turned off: each icon is then a `<text>` in the font *Material Symbols Rounded* whose content is its name (`arrow_back`, `contactless`...). That gave **178 icons**, all present in `material_symbols_icons`. `battery_full`, `wifi` and `signal_cellular_alt` in the status bar are drawn by the phone (doc 44); `wifi` and `signal` stay because screens use them too. `more`, `empty` and `videoOff` are kept for the shared widgets.

| Most used | Times in Figma |
|---|---|
| `chevronEnd` (chevron_right) | 118 |
| `back` (arrow_back) | 107 |
| `train` (fitness_center) | 41 |
| `check` (check_circle) | 28 |
| `video`, `map` | 21 |

Figma uses `ios_share` for sharing, so `AppIcons.share` is `Symbols.ios_share_rounded`, not `share`.

Need an icon that is not here? Find it on [Material Symbols](https://fonts.google.com/icons?icon.style=Rounded), add a line with a name by meaning, and add it to `directional` if it points to a side.

### `lib/core/design_system/icons/app_icon.dart`

```dart
import 'package:flutter/material.dart';

import '../tokens/app_sizes.dart';
import 'app_icons.dart';

/// The only way the app draws an icon.
///
/// It sets the Material Symbols axes the design uses, and turns
/// directional icons around in right-to-left languages.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.filled = false,
    this.semanticLabel,
  });

  final IconData icon;

  /// Defaults to 24 (`Icon/24`), scaled with `.r`.
  final double? size;

  /// Defaults to the surrounding [IconTheme] color.
  final Color? color;

  /// Material Symbols can be outlined (0) or filled (1).
  final bool filled;

  /// Give a label when the icon is alone and means something.
  /// Leave it empty when text next to it says the same.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final size = this.size ?? AppSizes.icon24;
    final Widget glyph = Icon(
      icon,
      size: size,
      color: color,
      fill: filled ? 1 : 0,
      weight: 400,
      grade: 0,
      opticalSize: size,
      semanticLabel: semanticLabel,
    );

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    if (isRtl && AppIcons.directional.contains(icon)) {
      return Transform.flip(flipX: true, child: glyph);
    }
    return glyph;
  }
}
```

## Usage

```dart
AppIcon(AppIcons.back, size: AppSizes.icon20);             // flips in Arabic
AppIcon(AppIcons.star, size: AppSizes.icon16, filled: true, color: c.fixedStar);
AppIcon(AppIcons.offline, semanticLabel: l10n.offline);    // alone, so it needs a label
```
