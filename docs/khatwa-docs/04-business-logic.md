# 04. Business logic

These are the rules of the app, without any Flutter in them. Each rule has an ID. Put the ID in the test name.

**(P)** means *proposed*: the design does not decide it, so I chose a simple default. Change it here first, then in code.

## Where a rule must live

| Kind of rule | Lives in | Why |
|---|---|---|
| Price, slot, payment, Plus access, day pass | **Server**, and the app shows the result | A phone can be modified |
| Rep counting, form score, pace, streak | **App domain layer** | Must work offline |
| "Can I tap this button now?" | **App domain layer** | Gives instant feedback. The server checks again |

## 1. Account (AUTH)

| ID | Rule |
|---|---|
| AUTH-1 | Language is chosen once, before sign-in. It can change in Settings without a restart |
| AUTH-2 | The code has 6 digits and is valid for 5 minutes (P) |
| AUTH-3 | A new code can be requested after 60 seconds (P). The screen shows the countdown |
| AUTH-4 | 3 wrong tries cancel the code, and the user must request a new one (P) |
| AUTH-5 | App lock is optional. If on, it locks after 1 minute in the background (P). Face ID first, then a 4-digit PIN. 5 wrong PINs sign the user out (P) |
| AUTH-6 | Signing out with unsynced items warns first. The items stay on the phone, linked to that user, and never appear for another account |

## 2. Booking (BOOK)

| ID | Rule |
|---|---|
| BOOK-1 | A coach appears in search only if active and with at least one free slot in the next 14 days (P) |
| BOOK-2 | A slot can be booked up to 60 minutes before it starts for video, 3 hours for a home visit (P) |
| BOOK-3 | Choosing a time holds the slot for **10 minutes**. The hold is made by the server |
| BOOK-4 | One slot has one active booking. If two members try, the first request wins and the other sees *Time taken* with the nearest free slot |
| BOOK-5 | If the hold ends without payment, the booking becomes `expired` and the slot is free again |
| BOOK-6 | A failed payment does not release the slot. The member can try again until the hold ends |
| BOOK-7 | A home session needs an address inside the coach's area |
| BOOK-8 | A member cannot hold two bookings that overlap |

### Booking states

```mermaid
stateDiagram-v2
  [*] --> held: slot chosen
  held --> confirmed: payment succeeded
  held --> expired: 10 minutes pass
  held --> cancelled: member cancels
  confirmed --> inProgress: someone joins
  confirmed --> cancelled: cancelled in time
  confirmed --> noShow: nobody joined for 15 minutes
  inProgress --> completed: session ends
  completed --> [*]
  expired --> [*]
  cancelled --> [*]
  noShow --> [*]
```

Any other change is a bug. Write one function `canMove(from, to)` and test every pair.

### Cancelling (P)

| When the member cancels | Refund |
|---|---|
| More than 12 hours before | Full price and service fee |
| 12 hours to 2 hours before | 50% of the session price |
| Less than 2 hours before, or no-show | Nothing |
| The coach cancels or does not come | Everything, always |

## 3. Money (PAY)

| ID | Rule |
|---|---|
| PAY-1 | Money is a whole number of **millimes**. 45 TND is `45000`. Never use `double` for money |
| PAY-2 | Total = session price + service fee. The fee is 1.500 TND (`1500`) per booking |
| PAY-3 | The server calculates the amount. The app only displays it |
| PAY-4 | Every payment request has an **idempotency key**, created once per booking attempt. Sending it twice returns the same payment |
| PAY-5 | Only the provider's webhook can confirm a booking |
| PAY-6 | *Payment processing* polls the booking for up to 30 seconds. After that, say "We are still confirming. You will get a notification", never "failed" |
| PAY-7 | The app never sees or stores a card number. It keeps the brand, last 4 digits and expiry from the provider |
| PAY-8 | If "Confirm payments" is on in *Security*, ask for Face ID before every payment |
| PAY-9 | A receipt number (`KH-20418`) is created by the server when the payment succeeds |

Worked example: 45.000 + 1.500 = **46.500 TND** = `46500` millimes.

The dinar has three decimals, so check your provider's rule for three-decimal currencies before going live. Some accept only amounts that end in 0. All prices here already do.

### Payment states

```mermaid
stateDiagram-v2
  [*] --> created
  created --> processing: user confirms
  processing --> requiresAction: bank asks for 3-D Secure
  requiresAction --> processing
  processing --> succeeded
  processing --> failed
  failed --> processing: try again
  succeeded --> refunded
```

## 4. Khatwa Plus (SUB)

| ID | Rule |
|---|---|
| SUB-1 | Plus gives: every live class, form feedback on every set, and offline maps for all of Tunisia |
| SUB-2 | Free members can book coaches, count reps, record runs and download one map area (P). They get form feedback on the first set of each workout (P) |
| SUB-3 | Prices always come from the store through RevenueCat. Never write 19 or 150 in the code |
| SUB-4 | The trial is 7 days, once per store account. The store decides who can have it, so show the trial text only when the store offers it |
| SUB-5 | Access depends on the entitlement `plus` being active, not on which product was bought |
| SUB-6 | After cancelling, Plus stays active until the paid period ends |
| SUB-7 | If the renewal payment fails, keep access during the store's grace period and show a banner |
| SUB-8 | When offline, trust the last known entitlement until its expiry date |
| SUB-9 | Cancelling opens the store's subscription page. An app cannot cancel a store subscription itself |

```mermaid
stateDiagram-v2
  [*] --> free
  free --> trial: starts 7 days
  free --> active: buys without trial
  trial --> active: first payment
  trial --> free: cancels, trial ends
  active --> cancelled: turns off renewal
  cancelled --> active: turns it on again
  cancelled --> free: period ends
  active --> grace: payment fails
  grace --> active: payment works
  grace --> free: grace ends
```

## 5. Sessions and calls (SESS)

| ID | Rule |
|---|---|
| SESS-1 | "Upcoming" is `confirmed` or `inProgress`, sorted by start time. "Past" is everything finished, newest first |
| SESS-2 | The Join button works from 10 minutes before the start until the planned end |
| SESS-3 | The server gives a call token only to the booked member and coach, only in that window |
| SESS-4 | If the connection drops, try to reconnect for 30 seconds, then show *Call dropped* |
| SESS-5 | Leaving is not ending. The member can rejoin until the planned end |
| SESS-6 | On a weak network, lower the video first and keep the audio |
| SESS-7 | Rating: 1 to 5 stars, optional tags, once per session, within 7 days (P). A coach's rating is the average, shown after 5 ratings (P) |
| SESS-8 | A home session shares the coach's location only between "on the way" and "arrived". The member is told when the coach is within **300 m** |
| SESS-9 | A live class needs Plus, and stops accepting people 10 minutes after it starts (P) |

## 6. Training (TRAIN)

Rep counting uses body points from the camera. For a squat, the angle that matters is the **knee**: hip, knee, ankle.

```mermaid
stateDiagram-v2
  [*] --> standing
  standing --> goingDown: knee below 160 degrees
  goingDown --> bottom: knee below 100 degrees
  goingDown --> standing: back above 160, shallow or ignored
  bottom --> goingUp: knee above 100 degrees
  goingUp --> standing: knee above 160, count 1 rep
```

| ID | Rule |
|---|---|
| TRAIN-1 | A rep counts when the full down and up movement is done |
| TRAIN-2 | Going below 130° but not reaching 100° is a **shallow** rep. It counts as a rep, but not a clean one. A small bend that stays above 130° is ignored |
| TRAIN-3 | A rep is **clean** when all checks pass: depth reached, knee behind the toes, back straight |
| TRAIN-4 | Ignore frames where the needed points have low confidence. After 2 seconds without a good view, show "Step back into the frame" |
| TRAIN-5 | Smooth the angle over about 5 frames, or the count will jump |
| TRAIN-6 | **Form score** = clean reps ÷ all reps. 10 of 12 is 83% |
| TRAIN-7 | Workout form score = average of its exercises. (84 + 88 + 87) ÷ 3 = 86% |
| TRAIN-8 | Without a camera, the user counts by hand and the set has no form score. Show "Not measured", never 0% |
| TRAIN-9 | A workout is saved on the phone after every set, so closing the app loses at most one set |

The angles are starting values. Record yourself, test them and adjust. Keep them in one settings object per exercise, not inside the code.

## 7. Runs (RUN)

| ID | Rule |
|---|---|
| RUN-1 | Distance is the sum of the distances between accepted GPS points |
| RUN-2 | Drop a point if its accuracy is worse than 25 m, or if it means a speed above 12 m/s (P) |
| RUN-3 | Pace = moving time ÷ distance. 26:41 for 5.02 km is 5:19 per km |
| RUN-4 | Pausing stops time and distance. Losing GPS stops only distance, and time continues |
| RUN-5 | Runs under 100 m or 1 minute are not saved unless the user confirms (P) |
| RUN-6 | Save points to the local database every few seconds. If the app is killed, offer to continue the run |

## 8. Food (FOOD)

| ID | Rule |
|---|---|
| FOOD-1 | Barcode first. If the product is unknown, offer the label scan |
| FOOD-2 | Values read from a label are always shown for checking before saving |
| FOOD-3 | Mark a value as unclear if the reading has low confidence or is impossible, for example more than 100 g of sugar per 100 g |
| FOOD-4 | Values are stored per 100 g and calculated for the portion |
| FOOD-5 | Totals are shown as information. Do not use warnings, red colors or streaks for food |

## 9. Assistant (AI)

| ID | Rule |
|---|---|
| AI-1 | It answers about training and food. For anything else it says so politely |
| AI-2 | It never diagnoses. For pain that lasts, injury or illness, it suggests a doctor |
| AI-3 | It can **propose** a change to the plan. Nothing changes until the user taps the button |
| AI-4 | It gets only what it needs: goal, last workout and today's food. Never the phone number, address or payment data |
| AI-5 | If it fails, the question stays in the box and can be sent again |
| AI-6 | Limit: 30 messages a day for each user (P), checked on the server |

## 10. Check-in and tags (GYM)

| ID | Rule |
|---|---|
| GYM-1 | A check-in needs a valid pass or membership for that gym |
| GYM-2 | One visit is counted per gym per day, even with several taps |
| GYM-3 | Automatic check-in uses a 150 m circle and works only if the user turned it on for that gym |
| GYM-4 | An NFC tag holds only a public link. It is easy to copy, so it proves nothing by itself. The server checks the pass |
| GYM-5 | Locking a tag is permanent, so ask twice |
| GYM-6 | A day pass is valid until the gym closes on the day it was bought |

## 11. Progress (PROG)

| ID | Rule |
|---|---|
| PROG-1 | An **active day** has at least one finished workout, run or session |
| PROG-2 | The week starts on Monday. The seven steps show active days this week. 4 active days fills 4 steps |
| PROG-3 | A **week streak** grows when a week has at least 3 active days. The current week does not break the streak until it ends |
| PROG-4 | For anything else drawn as steps, filled = round(part × 7). 8 of 12 reps fills 5, and 83% fills 6 |
| PROG-5 | Days use the phone's local time zone. Store the date with the activity, so travelling does not move old days |

## 12. Sharing (LINK)

| ID | Rule |
|---|---|
| LINK-1 | Both friends get one free video session after the new friend finishes a first paid session (P). This stops fake accounts |
| LINK-2 | You cannot invite yourself, and a person can be invited once |
| LINK-3 | A shared workout link works for 30 days (P) |
| LINK-4 | If a link needs sign-in, remember it and open it after sign-in |

## 13. Offline and sync (SYNC)

| ID | Rule |
|---|---|
| SYNC-1 | These work offline: workouts, rep counting, runs, saved maps, food history and cached lists |
| SYNC-2 | These need internet: booking, paying, calls, assistant and unknown barcodes |
| SYNC-3 | Every offline change is written to the **outbox** in the same database transaction as the data |
| SYNC-4 | Items are sent oldest first. Each one has a unique ID, so sending twice is safe |
| SYNC-5 | Failed items wait longer each time: 1, 5, 15 minutes, then every hour. After 10 failures, show the item and let the user decide |
| SYNC-6 | Files over 1 MB wait for Wi-Fi if "Wi-Fi only" is on |
| SYNC-7 | Conflicts: finished workouts and runs never change, so there is no conflict. For profile and settings, the latest change wins |

## Decisions I need from you

These change code or money, so decide before you build that part:

1. The cancellation table in section 2.
2. What free members get (SUB-2).
3. When the invitation reward is given (LINK-1).
4. Whether the service fee stays a fixed 1.500 TND or becomes a percentage.
