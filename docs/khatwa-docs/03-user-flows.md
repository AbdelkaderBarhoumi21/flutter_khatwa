# 03. User flows and navigation

The diagrams use Mermaid. GitHub, GitLab and VS Code (with a Mermaid extension) draw them.

## 1. First open

```mermaid
flowchart TD
  A[Splash] --> B{Language chosen?}
  B -- No --> C[Language] --> D[Onboarding 1 to 3] --> E[Sign in]
  B -- Yes --> F{Signed in?}
  F -- No --> E
  E --> G[Verify code]
  G -- Wrong --> H[Wrong code] --> G
  G -- Right --> I{Profile complete?}
  I -- No --> J[Goal] --> K[Permissions] --> L[Home]
  I -- Yes --> L
  F -- Yes --> M{App lock on?}
  M -- No --> L
  M -- Yes --> N[Unlock]
  N -- Face ID works --> L
  N -- Face ID fails --> O[Face ID failed] --> P[Enter PIN] --> L
```

*Permissions* explains each permission. The system dialog appears later, when the user first uses that feature. Asking for everything on day one is the fastest way to be refused.

## 2. Book and pay (the MVP path)

```mermaid
flowchart TD
  A[Coaches] --> B[Coach profile] --> C[Book a session]
  C -->|Continue: server holds the slot| D{Slot still free?}
  D -- No --> E[Time taken] --> C
  D -- Yes --> F[Checkout]
  F -->|No card yet| G[Add card] --> F
  F -->|Pay| H[Payment processing]
  H -- Confirmed --> I[Payment success]
  H -- Declined --> J[Payment failed] --> F
  F -->|10 minutes pass| E
  I --> K[My sessions]
```

What happens between the app and the servers:

```mermaid
sequenceDiagram
  participant App
  participant API as Khatwa API
  participant Pay as Payment provider
  App->>API: POST /bookings (slotId, idempotencyKey)
  API-->>App: booking HELD, holdExpiresAt
  App->>API: POST /bookings/id/payment
  API->>Pay: create payment (amount from the server)
  Pay-->>API: clientSecret
  API-->>App: clientSecret
  App->>Pay: confirm in the payment sheet
  Pay-->>App: result (only a hint)
  Pay->>API: webhook: payment succeeded
  API->>API: booking CONFIRMED
  App->>API: GET /bookings/id
  API-->>App: CONFIRMED
```

The app never decides that a payment worked. It waits for the server, and the server waits for the webhook.

## 3. Join a video session

```mermaid
flowchart TD
  A[My sessions] -->|10 minutes before| B[Check camera]
  P[Push: session starts] --> B
  Q[Incoming call] -->|Answer| D
  B -->|Permission denied| C[Microphone off] --> B
  B -->|Join| D[Call connecting]
  D --> E[Video session]
  E -->|Network lost| F{Back within 30 s?}
  F -- Yes --> E
  F -- No --> G[Call dropped]
  G -->|Rejoin| D
  E -->|End| H[Session ended] --> I[Rating saved]
```

## 4. Home session

```mermaid
flowchart LR
  A[Booking confirmed] --> B[Coach starts the trip] --> C[Coach on the way]
  C -->|Coach is within 300 m| D[Notification]
  D --> E[Coach arrives] --> F[Session ended]
```

## 5. Train with the camera

```mermaid
flowchart TD
  A[Train] --> B[Exercise detail] --> C{Camera allowed?}
  C -- No --> D[Camera off] -->|Count by hand| G
  C -- Yes --> E[Rep counter] --> F[Set result]
  F --> G{More sets?}
  G -- Yes --> H[Rest timer] --> E
  G -- No --> I[Workout done] --> J[(Saved on the phone)] --> K[Sync later]
```

## 6. Scan food

```mermaid
flowchart TD
  A[Scan food] -->|Barcode| B{Product known?}
  B -- Yes --> C[Product result] --> D[Food today]
  B -- No --> E[Product not found] -->|Scan the label| F
  A -->|Label| F[Reading label]
  F -- Clear --> G[Check label] --> C
  F -- Blurry --> H[Label not readable] --> A
```

## 7. Record a run

```mermaid
flowchart TD
  A[Map] --> B{Location on?}
  B -- No --> C[Location off] --> B
  B -- Yes --> D[Live run]
  D -->|Phone locked| E[Run lock screen] --> D
  D -->|Signal lost| F[GPS lost] -->|Signal back| D
  D -->|Finish| G[Run summary] --> H[(Saved on the phone)]
```

## 8. Arrive at the gym

```mermaid
flowchart TD
  A[Arrive at the gym] --> B{How?}
  B -->|Tap the tag| C[Gym check-in] --> D[Checked in]
  B -->|Geofence, 150 m| E[Notification: checked in] --> D
  B -->|Phone has no NFC| F[NFC not available] -->|Scan the QR| D
  C -->|Tag did not read| G[Tag not read] --> C
```

## 9. Open a shared link

```mermaid
flowchart TD
  A[khatwa.app/w/lower-body] --> B{App installed?}
  B -- No --> C[Website with store buttons]
  B -- Yes --> D{Signed in?}
  D -- No --> E[Sign in, remember the link] --> F
  D -- Yes --> F{Link valid?}
  F -- Yes --> G[Opened from link]
  F -- No --> H[Link expired]
```

## 10. Day pass without the app

```mermaid
flowchart LR
  A[Gym door poster] -->|Scan the QR on iPhone| B[App Clip card] --> C[Day pass checkout]
  C -->|Apple Pay| D[Day pass ready] --> E[Get the full app]
  A -->|Scan on Android| F[App if installed, otherwise the website]
```

## Navigation

Five tabs: Home, Train, Map, Coaches, Me. Each tab keeps its own history (`StatefulShellRoute.indexedStack` in go_router). Calls, scanning, checkout and the rep counter open above the tabs, so the bottom bar is hidden.

### Routes

| Route | Screen | Bottom bar | Needs sign-in |
|---|---|---|---|
| `/language`, `/onboarding` | *Language, Onboarding* | No | No |
| `/sign-in`, `/sign-in/verify` | *Sign in, Verify code* | No | No |
| `/setup/goal`, `/setup/permissions` | *Goal, Permissions* | No | Yes |
| `/unlock`, `/unlock/pin` | *Unlock, Enter PIN* | No | Yes |
| `/home` | *Home* | Yes | Yes |
| `/notifications` | *Notifications* | No | Yes |
| `/train`, `/train/history` | *Train, Workout history* | Yes | Yes |
| `/train/exercise/:id` | *Exercise detail* | No | Yes |
| `/workout/:id/counter`, `/result`, `/rest`, `/done` | *Rep counter, Set result, Rest timer, Workout done* | No | Yes |
| `/food`, `/food/scan`, `/food/product/:code`, `/food/label` | *Food today, Scan food, Product result, Check label* | No | Yes |
| `/assistant` | *Assistant* | No | Yes |
| `/map`, `/map/gym/:id` | *Map, Gym detail* | Yes, No | Yes |
| `/run`, `/run/:id` | *Live run, Run summary* | No | Yes |
| `/map/offline` | *Offline maps* | No | Yes |
| `/coaches`, `/coaches/:id` | *Coaches, Coach profile* | Yes, No | Yes |
| `/coaches/:id/book` | *Book a session* | No | Yes |
| `/checkout/:bookingId` | *Checkout, Payment processing, Payment success, Payment failed* | No | Yes |
| `/cards/add` | *Add card* | No | Yes |
| `/sessions` | *My sessions* | No | Yes |
| `/sessions/:id/check`, `/call`, `/ended`, `/track`, `/chat` | *Check camera, Video session, Session ended, Coach on the way, Coach chat* | No | Yes |
| `/classes/:id` | *Live class* | No | Yes + Plus |
| `/plus`, `/plus/manage`, `/invoices` | *Khatwa Plus, Subscription, Invoices* | No | Yes |
| `/check-in`, `/check-in/done` | *Gym check-in, Checked in* | No | Yes |
| `/me`, `/me/progress`, `/me/edit` | *Me, Progress, Edit profile* | Yes, No, No | Yes |
| `/settings` and `/language`, `/security`, `/sync`, `/reminders`, `/arrival`, `/privacy`, `/about`, `/tags` below it | *Settings, Language and appearance, Security, Sync, Reminders, Arrival alerts, Privacy, About, Write a tag* | No | Yes |
| `/invite` | *Invite a friend* | No | Yes |
| `/lab` and `/flags`, `/performance`, `/funnel`, `/crashes`, `/shared` below it | *Developer lab, Feature flags, Performance, Booking funnel, Crash reports, Shared module* | No | Debug builds only |

### Public links

| Link | Opens |
|---|---|
| `https://khatwa.app/i/:code` | Invitation from a friend |
| `https://khatwa.app/w/:slug` | *Opened from link* |
| `https://khatwa.app/c/:coachId` | *Coach profile* |
| `https://khatwa.app/e/:exercise` | *Exercise detail* (written on NFC tags) |
| `https://khatwa.app/g/:gymId` | App Clip or *Gym detail* |

`khatwa.app` is a placeholder. Check that the name and domain are free before you use them.

### Sheets

*Filter coaches*, *Cancel Plus* and *Sign out* are bottom sheets, not routes.

## When to show which state

| Situation | Show |
|---|---|
| First load, nothing cached | Skeleton |
| Refresh with old data on screen | Keep the old data, small progress line |
| Loaded, list is empty | Empty screen with one action |
| Failed, nothing cached | Error screen with Try again |
| Failed, cached data exists | Keep the data and show a banner |
| Offline | *Offline*, or cached data with a banner |

### State screens for each feature

This is the **State coverage** table from the Design System page in Figma. The names are Figma screens. In Riverpod they are the loading, data (empty list) and error cases of `AsyncValue`.

| Feature | Loading | Empty | Error |
|---|---|---|---|
| Home | *Home loading* | *No sessions* | *Offline* |
| Sign in and unlock | Button turns grey | Not needed | *Wrong code, Face ID failed* |
| Coaches | *Coaches loading, Coach profile loading* | *No coaches found* | *Coaches did not load* |
| Booking and payment | *Payment processing* | *No saved card, No invoices* | *Payment failed, Time taken* |
| Khatwa Plus | *Plans loading* | Not needed | *Plans did not load* |
| Sessions and calls | *List loading, Call connecting* | *No sessions, No messages* | *Call dropped, Microphone off* |
| Workouts | *List loading* | *No workouts yet* | *Camera off* |
| Food scan | *Reading label* | *No food today* | *Product not found, Label not readable* |
| Assistant | *Assistant thinking* | Hint in the text field | *Assistant failed* |
| Map and runs | *Map loading* | *No offline maps* | *Location off, GPS lost, Download failed* |
| NFC | *Gym check-in* waits for the tag | Not needed | *Tag not read, NFC not available* |
| Links | *List loading* | Not needed | *Link expired* |
| Sync and reminders | *Syncing* | *No reminders* | *Sync failed* |
| Notifications | *List loading* | *No notifications* | *Offline* |
| Me | *Me loading* | Not needed | *Offline* |
