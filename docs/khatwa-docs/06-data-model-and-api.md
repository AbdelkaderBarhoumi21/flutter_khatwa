# 06. Data model and API

## Backend choice

**Decided (December 2026): Supabase is the backend as a service. Firebase adds the phone services. Five Supabase Edge Functions hold the secrets.**

| Part | Tool | Used for |
|---|---|---|
| Database, login, files | **Supabase** (PostgreSQL, Auth, Storage, Row Level Security) | Coaches, slots, bookings, payments, sessions, sync |
| Server code | **Supabase Edge Functions** (TypeScript, Deno) | The five jobs below |
| Phone services | **Firebase** (Cloud Messaging, Remote Config, Analytics, Performance, AI Logic) | Push, feature flags, metrics, Gemini |

Why Supabase for the data: Khatwa's data is relational. A booking links a member, a coach, a slot and a payment, and "one slot, one booking" is a database rule, not app code. PostgreSQL with Row Level Security gives that with little server code. Why Firebase next to it: push, Remote Config and Gemini (AI Logic) are best on Firebase, and they do not need the member's data.

### The five Edge Functions

These run on the server because they use secret keys or must not be trusted to the phone. The app calls them with `supabase.functions.invoke(...)`.

| Function | Job | Secret it holds |
|---|---|---|
| `hold-slot` | Hold a slot for 10 minutes, in one SQL transaction | none, but the rule must not run on the phone |
| `create-payment` | Create the payment and return a `clientSecret` | Payment provider secret key |
| `payment-webhook` | Receive payment and RevenueCat webhooks, check the signature, confirm the booking | Webhook signing secrets |
| `call-token` | Create a LiveKit token for a session or a live class, only inside the time window | LiveKit API secret |
| `check-access` | Check gym passes, Khatwa Plus and invitation rewards | none, but the rule must not run on the phone |

The app has only the Supabase URL and the **anon** key (in `env/dev.json`, not in git). The `service_role` key lives only in Edge Function secrets. Full setup: [project/03](../project/03-backend-supabase-and-firebase.md).

Only the `data` layer knows Supabase. If one day the API moves to another server (for example Rust with Axum), the domain and the screens do not change.

## Main entities

```mermaid
erDiagram
  PROFILE ||--o{ BOOKING : makes
  COACH ||--o{ SLOT : offers
  SLOT ||--o{ BOOKING : "is booked by"
  BOOKING ||--o{ PAYMENT : "is paid by"
  BOOKING ||--o| RATING : receives
  PROFILE ||--o{ WORKOUT : finishes
  WORKOUT ||--o{ WORKOUT_SET : contains
  PROFILE ||--o{ RUN : records
  PROFILE ||--o{ FOOD_ENTRY : adds
  GYM ||--o{ GYM_VISIT : receives
  PROFILE ||--o{ GYM_VISIT : makes
  PROFILE ||--o{ INVITE : sends
```

## Server tables

All times are UTC (`timestamptz`). All money is in millimes (`integer`). Every ID is a UUID.

| Table | Main columns |
|---|---|
| `profiles` | `id`, `name`, `email`, `photo_url`, `goal`, `locale`, `role` (member, coach), `height_cm`, `weight_kg` |
| `coaches` | `id`, `name_en`, `name_ar`, `sport`, `years`, `bio_en`, `bio_ar`, `video_price`, `home_price`, `area`, `rating`, `rating_count`, `active` |
| `slots` | `id`, `coach_id`, `kind` (video, home), `starts_at`, `ends_at` |
| `bookings` | `id`, `slot_id`, `member_id`, `status`, `price`, `fee`, `note`, `address`, `hold_expires_at`, `idempotency_key` |
| `payments` | `id`, `booking_id`, `provider`, `provider_ref`, `amount`, `currency`, `status`, `receipt_no` |
| `ratings` | `booking_id`, `stars`, `tags`, `created_at` |
| `workouts` | `id`, `member_id`, `title`, `started_at`, `finished_at`, `local_date`, `form_score` |
| `workout_sets` | `id`, `workout_id`, `exercise`, `reps`, `clean_reps`, `avg_knee_angle` |
| `runs` | `id`, `member_id`, `started_at`, `local_date`, `distance_m`, `moving_s`, `track_path` |
| `food_entries` | `id`, `member_id`, `product`, `portion_g`, `kcal`, `protein_g`, `sugar_g`, `eaten_at` |
| `gyms` | `id`, `name`, `lat`, `lng`, `opens_at`, `closes_at`, `day_pass_price` |
| `gym_visits` | `id`, `gym_id`, `member_id`, `local_date`, `method` (nfc, qr, geofence) |
| `day_passes` | `id`, `gym_id`, `email`, `people`, `valid_on`, `status`, `qr_secret` |
| `invites` | `code`, `inviter_id`, `friend_id`, `rewarded_at` |
| `subscriptions` | `member_id`, `entitlement`, `expires_at`, `source` (filled by the RevenueCat webhook) |
| `devices` | `member_id`, `push_token`, `platform`, `locale` |

### The two rules the database must protect

Code in the app cannot stop two people from booking the same slot. The database can.

```sql
-- BOOK-4: one active booking per slot
create unique index one_active_booking_per_slot
  on bookings (slot_id)
  where status in ('held', 'confirmed', 'in_progress', 'completed');

-- PAY-4: the same request twice gives the same booking
create unique index one_booking_per_key
  on bookings (member_id, idempotency_key);
```

An old hold also blocks the index, so the hold function first marks it expired, in the same transaction:

```sql
create or replace function hold_slot(p_slot uuid, p_key text)
returns bookings
language plpgsql security definer set search_path = public as $$
declare
  result bookings;
begin
  if auth.uid() is null then
    raise exception 'not_signed_in';
  end if;

  select * into result from bookings
   where member_id = auth.uid() and idempotency_key = p_key;
  if found then return result; end if;

  update bookings set status = 'expired'
   where slot_id = p_slot and status = 'held' and hold_expires_at < now();

  insert into bookings (slot_id, member_id, status, price, fee, hold_expires_at, idempotency_key)
  select s.id, auth.uid(), 'held',
         case s.kind when 'video' then c.video_price else c.home_price end,
         1500, now() + interval '10 minutes', p_key
    from slots s join coaches c on c.id = s.coach_id
   where s.id = p_slot and s.starts_at > now()
  returning * into result;

  if result.id is null then raise exception 'slot_not_available'; end if;
  return result;
exception when unique_violation then
  -- the same tap sent twice at once: return the booking the first one made
  select * into result from bookings
   where member_id = auth.uid() and idempotency_key = p_key;
  if found then return result; end if;
  raise exception 'slot_taken';
end $$;
```

Test it with two requests at the same moment. Also add BOOK-2 and BOOK-8 here.

**Late payment.** The webhook can arrive after the hold ended. If the slot is still free, confirm the booking. If someone else has it, refund automatically and send a notification.

### Security

Turn on **Row Level Security** for every table. A member reads only their own rows. Members can read coaches, slots and gyms, but nobody can write `status`, `price` or `payments` from the app. Only server functions can.

## API

| Method and path | Purpose | Possible failures |
|---|---|---|
| `GET /coaches?sport&kind&maxPrice&online` | *Coaches* | `NetworkFailure` |
| `GET /coaches/:id`, `GET /coaches/:id/slots?from&to` | *Coach profile, Book a session* | `not_found` |
| `POST /bookings` | Hold a slot | `slot_taken`, `too_late`, `overlap` |
| `POST /bookings/:id/payment` | Create a payment, returns `clientSecret` | `hold_expired` |
| `GET /bookings/:id`, `GET /bookings?tab=upcoming` | Status, *My sessions* | |
| `POST /bookings/:id/cancel` | Cancel and refund | `too_late` |
| `POST /bookings/:id/call-token` | LiveKit token | `not_in_window`, `not_yours` |
| `POST /bookings/:id/rating` | *Session ended* | `already_rated` |
| `POST /webhooks/payments` | From the payment provider | Check the signature |
| `POST /webhooks/revenuecat` | From RevenueCat | Check the authorization header |
| `POST /classes/:id/token` | *Live class* | `plus_required`, `closed` |
| `POST /sync/workouts`, `/sync/runs`, `/sync/food` | Outbox | Safe to repeat |
| `POST /gyms/:id/check-in` | NFC, QR or geofence | `no_pass`, `already_in` |
| `POST /day-passes` | App Clip | |
| `GET /w/:slug`, `GET /i/:code` | Shared links | `expired` |

Simple reads use the Supabase client directly (`supabase.from('coaches').select()`), protected by Row Level Security. Writes that touch money, slots or access go through the five Edge Functions above. The paths in this table are names for the operations; keep them, so the docs stay true.

One error format:

```json
{ "error": { "code": "slot_taken", "nearestSlotId": "..." } }
```

The app maps `code` to a `Failure`. It never shows a server message to the user.

## On the phone

| Storage | Holds | Never holds |
|---|---|---|
| **Drift** (SQLite) | Workouts, sets, runs, GPS points, food, cached lists, outbox | Tokens |
| **Secure storage** | Session tokens, PIN hash and salt | Large data |
| **Shared preferences** | Language, theme, "onboarding seen" | Anything private |
| **Files** | Offline map, shared images | |

### Outbox

```dart
class OutboxItems extends Table {
  TextColumn get id => text()();                 // UUID, sent to the server
  TextColumn get memberId => text()();           // AUTH-6
  TextColumn get type => text()();               // workout, run, food
  TextColumn get payload => text()();            // JSON
  IntColumn get bytes => integer()();            // SYNC-6
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextTryAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}
```

Save the workout and its outbox item in one transaction. Then either both exist or neither does.

### Caching

Show local data at once, then refresh from the network and write the result to Drift. The screen follows a Drift stream, so it updates by itself. Coaches are fresh for 10 minutes. Slots are never cached, because an old slot is a wrong slot.

## Entity and DTO

Keep them separate. The DTO follows the server, the entity follows the app.

```dart
@freezed
abstract class CoachDto with _$CoachDto {
  const factory CoachDto({
    required String id,
    @JsonKey(name: 'name_en') required String nameEn,
    @JsonKey(name: 'name_ar') required String nameAr,
    @JsonKey(name: 'video_price') required int videoPrice,
    double? rating,
  }) = _CoachDto;
  factory CoachDto.fromJson(Map<String, dynamic> json) => _$CoachDtoFromJson(json);
}

extension CoachDtoMapper on CoachDto {
  Coach toEntity() => Coach(
        id: id,
        name: LocalizedText(en: nameEn, ar: nameAr),
        videoPrice: Money.millimes(videoPrice),
        rating: rating,
      );
}
```

## Test data

Seed the three coaches from the design, so your app looks like Figma:

| Coach | Sport | Years | Video price | Rating |
|---|---|---|---|---|
| Nour Trabelsi, نور الطرابلسي | Strength | 8 | 45 TND | 4.9 |
| Amine Jaziri, أمين الجزيري | Running | 5 | 35 TND | 4.7 |
| Selma Ayari, سلمى العياري | Mobility | 11 | 50 TND | 4.8 |

Add slots for the next 14 days, one gym (Lac Fitness), one expired link and one coach without slots.
