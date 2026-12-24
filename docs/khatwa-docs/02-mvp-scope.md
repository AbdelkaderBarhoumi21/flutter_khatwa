# 02. MVP scope

## The MVP in one sentence

> A member signs in, finds a coach, books a time, pays, joins the video session, and rates it.

That one path is a complete product. It is also your roadmap's Priority 1, and it forces you to build the base every later feature needs: login, navigation, theme, Arabic, errors, offline cache and tests.

## In the MVP

| Feature | Screens | Rules |
|---|---|---|
| Language and onboarding | *Splash, Language, Onboarding 1 to 3* | AUTH-1 |
| Sign in with a phone code | *Sign in, Verify code, Wrong code* | AUTH-2 to AUTH-4 |
| Home | *Home, Home scrolled, Home loading* | PROG-1, PROG-2 |
| Coaches | *Coaches, Filter coaches, Coach profile, Coaches loading, Coach profile loading, No coaches found, Coaches did not load* | BOOK-1 |
| Booking | *Book a session, Time taken* | BOOK-2 to BOOK-6 |
| Card payment | *Checkout, Add card, Payment processing, Payment success, Payment failed* | PAY-1 to PAY-6 |
| Sessions | *My sessions, List loading, No sessions* | SESS-1, SESS-2 |
| Video call, one to one | *Check camera, Call connecting, Video session, Call dropped, Microphone off* | SESS-3 to SESS-6 |
| After the call | *Session ended* | SESS-7 |
| Account | *Me, Me loading, Settings, Language and appearance, Edit profile, About, Sign out* | AUTH-6 |
| Offline message | *Offline* | SYNC-1 |

## Not in the MVP, on purpose

| Left out | Why it can wait |
|---|---|
| Apple Pay, Google Pay | Same payment code path. Add once cards work |
| Plus subscription | Needs store accounts and products. It is the first thing after the MVP |
| Live class, incoming call screen, coach chat | One-to-one calls teach the hard part first |
| Camera, food, assistant, maps, NFC | Priority 2 |
| Real SMS | Use test phone numbers with fixed codes. No SMS cost |

On Home, hide shortcuts for features that are not built yet. A flag per feature (doc 10) makes this easy. Do not show buttons that do nothing.

## Releases

| Release | Adds | Roadmap month |
|---|---|---|
| **0.1 MVP** | The path above | Month 1 and 2 |
| **0.2 Payments complete** | Plus, wallets, invoices, live class, incoming call | Month 2 |
| **0.3 Train** | Rep counter, food scan, assistant, history | Month 3 |
| **0.4 Everywhere** | Deep links, background sync, reminders | Month 4 |
| **0.5 Move** | Runs, offline maps, geofence, NFC, app lock | Month 5 |
| **0.6 Lab** | Flags, A/B test, traces, funnel, shared Kotlin module, App Clip | Month 6 |

The months come from your roadmap. Move them as you like, but keep the order: each release uses parts of the one before.

## Build order inside the MVP

Each step ends with something you can run.

1. **Project base.** Folders, theme from tokens, Arabic and English, router with the five tabs, `State message` and `Skeleton card` widgets.
2. **Fake data first.** Build Coaches, profile and booking on a `FakeCoachRepository`. The whole flow is clickable without a server.
3. **Backend.** Create the tables in doc 06 and swap the fake repositories for real ones. No screen should change. If one does, the layers are leaking.
4. **Sign in.** Session storage and route guard.
5. **Booking hold.** The server holds a slot for 10 minutes.
6. **Payment.** Stripe test mode, webhook, then *Payment success*.
7. **Video call.** Token from the server, join, reconnect, end, rate.
8. **States.** Turn on airplane mode, deny the camera, use a declined test card. Each case must land on its designed screen.
9. **Tests and polish.** See the checklist below.

## Definition of done for the MVP

- [ ] A new user goes from *Splash* to *Session ended* on a real phone, in Arabic and in English.
- [ ] Two phones, one member and one coach account, complete a 5-minute video call.
- [ ] Turning Wi-Fi off and on during the call reconnects it.
- [ ] A declined card shows *Payment failed*, the slot stays held, and nothing is charged.
- [ ] Two members cannot book the same slot, even if they tap at the same moment.
- [ ] Tapping Pay twice creates one payment.
- [ ] Closing the app while paying and opening it again shows the correct booking status.
- [ ] Every MVP screen works in light, dark, Arabic and with text size at 130%.
- [ ] Rules BOOK-*, PAY-* and SESS-* have unit tests.
- [ ] No secret key is in the app or in Git.

## Risks to handle early

| Risk | What to do |
|---|---|
| Stripe does not list Tunisia for business accounts | Learn in test mode. Keep payments behind `PaymentGateway`, so a local provider such as Flouci can replace it |
| Store products take time to approve | Start the RevenueCat setup while you finish the MVP |
| Calls fail on some mobile networks | Test on 4G as well as Wi-Fi. Make sure a TURN relay is available (LiveKit Cloud includes one) |
| Too much scope | Finish a release before you start the next one |
