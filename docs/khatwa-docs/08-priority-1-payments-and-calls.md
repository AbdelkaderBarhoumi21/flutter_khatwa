# 08. Priority 1: payments and calls

**What you learn:** card payments, wallets, subscriptions, WebRTC video.
**Screens:** Figma sections 03 and 04.
**Rules:** BOOK, PAY, SUB and SESS in [doc 04](04-business-logic.md).

---

## Part A. Card payments

### Read this first: Stripe and Tunisia

[Stripe's list of supported countries](https://stripe.com/global) does not include Tunisia, so a Tunisian business cannot simply open a live account. For this project that is fine: learn with **test mode** and test cards. For a real launch in Tunisia, use a local provider such as Flouci, after checking its current terms and API.

This is why the app talks to an interface. Changing the provider should change one class.

```dart
abstract interface class PaymentGateway {
  /// Shows the provider's sheet. Completes when the user finishes.
  /// This is only a hint. The server decides if the payment worked (PAY-5).
  Future<PaymentSheetResult> pay(PaymentTicket ticket);
}

enum PaymentSheetResult { submitted, cancelled }
```

`StripePaymentGateway`, `FakePaymentGateway` and later `FlouciPaymentGateway` all implement it. This is the Strategy pattern.

### Classes

| Layer | Class | Job |
|---|---|---|
| Domain | `Booking`, `BookingStatus`, `Money`, `PaymentTicket` | Data and rules |
| Domain | `BookingRepository`, `PaymentGateway` | Interfaces |
| Domain | `PayForBookingUseCase` | Use case (`domain/usecases/`): ticket, sheet, then wait for confirmation |
| Data | `BookingRemoteDataSource` | Supabase table, Realtime and the `create-payment` Edge Function |
| Data | `BookingRepositoryImpl`, `StripePaymentGateway` | Map models and errors; drive the payment sheet |
| Presentation | `BookingNotifier`, `CheckoutNotifier` | State for the screens (`presentation/notifiers/`) |

### The use case

```dart
final class PayForBookingUseCase {
  const PayForBookingUseCase(this._bookings, this._gateway);
  final BookingRepository _bookings;
  final PaymentGateway _gateway;

  Future<PayOutcome> call(String bookingId) async {
    final ticket = await _bookings.createPayment(bookingId);   // server sets the amount
    final result = await _gateway.pay(ticket);
    if (result == PaymentSheetResult.cancelled) return const PayCancelled();

    final booking = await _bookings.waitUntilSettled(
      bookingId,
      timeout: const Duration(seconds: 30),                    // PAY-6
    );
    return switch (booking.status) {
      BookingStatus.confirmed => PayConfirmed(booking),
      _ => const PayStillChecking(),
    };
  }
}
```

A declined card is thrown by the gateway as `PaymentDeclinedFailure`.

### The Stripe class

```dart
final class StripePaymentGateway implements PaymentGateway {
  @override
  Future<PaymentSheetResult> pay(PaymentTicket ticket) async {
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: ticket.clientSecret,
          merchantDisplayName: 'Khatwa',
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return PaymentSheetResult.submitted;
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) return PaymentSheetResult.cancelled;
      throw const PaymentDeclinedFailure();
    }
  }
}
```

**Start with Stripe's own sheet.** It handles 3-D Secure, saved cards and wallets. Later, build the *Add card* design with Stripe's card widget (`CardFormField`) and a SetupIntent. The card number must be typed into Stripe's widget, never into your own `TextField` (PAY-7).

### The server

```ts
// Edge function: POST /bookings/:id/payment
const booking = await db.heldBooking(bookingId, userId);
if (!booking) return error(409, "hold_expired");

const intent = await stripe.paymentIntents.create(
  {
    amount: booking.price + booking.fee,     // 46500 millimes
    currency: "tnd",
    automatic_payment_methods: { enabled: true },
    metadata: { bookingId: booking.id },
  },
  { idempotencyKey: `booking-${booking.id}` },
);
return json({ clientSecret: intent.client_secret });
```

If your test account does not accept `tnd`, use `eur` for testing. Remember that the euro has two decimals and the dinar has three.

The webhook:

1. Check the signature with the raw request body.
2. Save the event ID and ignore an event you already handled. Providers send the same event more than once.
3. On success, confirm the booking and create the receipt number.
4. On failure, mark only the payment as failed. The booking stays held (BOOK-6).
5. Answer 200 quickly.

### States of the checkout screen

```dart
sealed class CheckoutState { const CheckoutState(); }
final class CheckoutReady extends CheckoutState {
  const CheckoutReady(this.booking);
  final Booking booking;
}
final class CheckoutProcessing extends CheckoutState { const CheckoutProcessing(); }
final class CheckoutPaid extends CheckoutState { const CheckoutPaid(this.booking); final Booking booking; }
final class CheckoutDeclined extends CheckoutState { const CheckoutDeclined(this.holdExpiresAt); final DateTime holdExpiresAt; }
final class CheckoutStillChecking extends CheckoutState { const CheckoutStillChecking(); }
final class CheckoutHoldEnded extends CheckoutState { const CheckoutHoldEnded(); }
```

| State | Screen |
|---|---|
| Ready | *Checkout*, with the time left on the hold |
| Processing | *Payment processing*. Block the back gesture |
| Paid | *Payment success* |
| Declined | *Payment failed*, with the time left |
| StillChecking | A calm message and a link to *My sessions* |
| HoldEnded | *Time taken* |

### If the app closes while paying

When the app opens, ask the server for a `held` booking. If there is one, take the user back to *Checkout*. Never create a new payment by yourself.

### Apple Pay and Google Pay

Stripe's sheet can show both. You need an Apple merchant ID, the Apple Pay capability in Xcode, and Google Pay in test mode on Android. Show each button only on its own platform and only if the device supports it. The roadmap's `pay` package draws the native buttons if you later build your own checkout.

### Test cards

| Card | Result |
|---|---|
| `4242 4242 4242 4242` | Works |
| `4000 0025 0000 3155` | Asks for 3-D Secure |
| `4000 0000 0000 9995` | Declined, not enough money |

---

## Part B. Khatwa Plus with RevenueCat

**Why not Stripe here?** Plus unlocks digital content and live classes, so the store requires in-app purchase.

### Steps

1. Create `plus_monthly` and `plus_yearly` in App Store Connect and Google Play, with a 7-day trial.
2. In RevenueCat, create one entitlement called `plus`, attach both products, and put them in an offering.
3. After sign-in, call `Purchases.logIn(userId)`. After sign-out, `Purchases.logOut()`. Without this, one user's Plus can appear on another account.
4. Hide RevenueCat behind your own interface.

```dart
abstract interface class SubscriptionRepository {
  Stream<PlusStatus> watch();
  Future<List<PlusPlan>> plans();
  Future<PlusStatus> buy(PlusPlan plan);
  Future<PlusStatus> restore();
}
```

```dart
@Riverpod(keepAlive: true)
Stream<PlusStatus> plusStatus(Ref ref) =>
    ref.watch(subscriptionRepositoryProvider).watch();

@riverpod
bool hasPlus(Ref ref) => ref.watch(plusStatusProvider).value?.isActive ?? false;
```

Everything in the app asks `hasPlusProvider`. Nothing else asks about products or prices.

### Screens

| Case | Screen |
|---|---|
| Prices loading | *Plans loading*. The button is off |
| Store does not answer | *Plans did not load* |
| User closes the store sheet | Stay on *Khatwa Plus*, no error |
| Payment waits for approval (Ask to Buy, cash) | "We will tell you when it is approved" |
| Already has Plus | *Subscription* |
| New phone | *Restore purchase*. Apple requires this button |

The server also needs to know, because it gives class tokens (SESS-9). RevenueCat sends it a webhook.

The paywall must show the price, the period, that it renews, and links to the terms and privacy policy. Reviewers check this.

---

## Part C. Video calls with LiveKit

**Why LiveKit and not Agora?** It is open source, you can host it yourself, and its concepts are plain WebRTC. After this you will understand Agora in a day.

### How it works

```mermaid
sequenceDiagram
  participant A as Member app
  participant S as Khatwa API
  participant L as LiveKit
  participant B as Coach app
  A->>S: POST /bookings/id/call-token
  S->>S: check person and time (SESS-3)
  S-->>A: url and token
  A->>L: connect
  B->>L: connect
  L-->>A: coach's audio and video
  L-->>B: member's audio and video
```

LiveKit is an **SFU**: each phone sends its video once to the server, and the server passes it on. That is why a class with 18 people works.

### The adapter

```dart
abstract interface class CallService {
  Stream<CallState> get states;
  Future<void> join(CallTicket ticket);
  Future<void> setMicrophone({required bool on});
  Future<void> setCamera({required bool on});
  Future<void> flipCamera();
  Future<void> leave();
}
```

Inside `LiveKitCallService`, based on the [package page](https://pub.dev/packages/livekit_client):

```dart
final room = Room();
await room.connect(
  ticket.url,
  ticket.token,
  roomOptions: const RoomOptions(adaptiveStream: true, dynacast: true),
);
await room.localParticipant?.setCameraEnabled(true);
await room.localParticipant?.setMicrophoneEnabled(true);
```

`adaptiveStream` and `dynacast` lower the video quality when the picture is small or the network is weak. Call `LiveKitClient.initialize()` once when the app starts.

| LiveKit event | Your state |
|---|---|
| Connected | `CallLive` |
| Reconnecting | `CallReconnecting`. Start the 30-second timer |
| Reconnected | `CallLive`. Stop the timer |
| Disconnected by you | `CallEnded` |
| Disconnected by the network, or the timer ends | `CallDropped` |

Keep the call in a `keepAlive` provider and close it in `ref.onDispose`. A call must survive moving to another screen, and must not survive signing out.

### Phone setup

- **iOS:** camera and microphone texts in `Info.plist`, and the background mode "Audio, AirPlay, and Picture in Picture".
- **Android:** camera, microphone, network and Bluetooth permissions. To continue in the background you also need a foreground service of type microphone and camera.
- Turn off the screen lock during a call (`wakelock_plus`).
- Test on two real phones. The iOS simulator has no camera.

### Incoming call, after the MVP

For the MVP, a normal push says "Nour is waiting" and opens *Check camera*. The full-screen *Incoming call* needs CallKit with a VoIP push on iOS and a full-screen notification on Android. On iOS, every VoIP push must show a call immediately, or the system stops sending them.

### Live class

Same service, different token: members can watch but not publish until the coach allows it. Check Plus on the server. Show at most 5 video tiles, as in the design, and the rest as a number.

---

## Tests for this priority

| Test | Rule |
|---|---|
| 45000 + 1500 = 46500 | PAY-2 |
| Every booking state change, allowed and not | Booking states |
| Pay tapped twice creates one payment | PAY-4 |
| Sheet says success, server still `held`: shows StillChecking | PAY-5, PAY-6 |
| Declined: booking still held | BOOK-6 |
| Two holds at the same time: one wins | BOOK-4 |
| Same webhook twice: one confirmation | PAY-5 |
| Entitlement expired while offline: no Plus | SUB-8 |
| Token refused 11 minutes before the start | SESS-2, SESS-3 |
| 31 seconds without network: CallDropped | SESS-4 |

## Done when

- [ ] All three test cards end on the right screen.
- [ ] You killed the app during payment and it recovered.
- [ ] You bought, cancelled and restored Plus in the store's test environment.
- [ ] A 10-minute call survived a change from Wi-Fi to 4G.
- [ ] You replaced `StripePaymentGateway` with the fake, and nothing else changed.

## Sources

- [Apple: person-to-person and one-to-many services](https://developer.apple.com/news/?id=xqk627qu)
- [Stripe: supported currencies and minor units](https://docs.stripe.com/currencies)
- [LiveKit Flutter quickstart](https://docs.livekit.io/transport/sdk-platforms/flutter/)
