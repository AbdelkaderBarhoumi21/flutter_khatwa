# 03. Backend: Supabase and Firebase

## The decision

A **backend as a service** is enough. We do not build a full REST API.

- **Supabase** is the main backend: database, sign-in, files and small server functions.
- **Firebase** gives the phone services.

| Part | Use |
|---|---|
| Coaches, bookings, workouts, runs, sign-in, files | Supabase |
| The five server jobs below | Supabase Edge Functions or SQL functions |
| Push, Remote Config, Analytics, Performance, Gemini | Firebase |
| Video | LiveKit |
| Subscriptions | RevenueCat |

## Some code must still run on a server

Some things can never run in the app: their secret keys would leak, or users could cheat. In Supabase they are small Edge Functions or SQL functions:

1. **Hold a slot** (`hold-slot`), so two people cannot book the same time.
2. **Create a payment** (`create-payment`), with the amount set by the server, not the app.
3. **Receive the payment and subscription webhooks** (`payment-webhook`).
4. **Create the video call token** (`call-token`).
5. **Check passes, Plus access and invitation rewards** (`check-access`).

The full table, with the secret each one holds, is in [khatwa-docs/06](../khatwa-docs/06-data-model-and-api.md).

## Why Supabase and not only Firebase

Khatwa's data is relational: a coach has slots, a slot has a booking, and a booking has payments.

In PostgreSQL, **one unique index blocks double booking**. Firestore can do it with transactions, but you have to design the data around it, and filters and reports are harder.

## When a REST API would be better

- You want to practise backend work too. A Rust API with Axum would be a good second step.
- The business rules grow a lot, or you add a coach app and an admin panel.
- You need full control over hosting.

## You can switch later without redoing the app

Screens only talk to **repository interfaces** (see [Clean Architecture](../architecture/01-clean-architecture.md)). Moving from Supabase to your own API changes the `data` layer only, not the screens or the business rules.

```mermaid
flowchart LR
  S[Screen] --> N[Notifier]
  N --> R[BookingRepository interface]
  RI[BookingRepositoryImpl] -. implements .-> R
  RI --> D[BookingRemoteDataSource interface]
  D -. today .-> SB[SupabaseBookingRemoteDataSource]
  D -. later .-> AX[AxumBookingRemoteDataSource]
```

**Plan:** build the MVP with Supabase, because the goal here is to learn Flutter. For backend practice afterwards, rebuild just the booking and payment part in Axum. It is also a good test of the architecture: if only one new data source class in `data/datasources/` is needed, the architecture works.

## Set up Firebase

1. Create a project in the [Firebase console](https://console.firebase.google.com).
2. Install the tools once:
   ```sh
   dart pub global activate flutterfire_cli
   ```
3. In the project folder:
   ```sh
   flutterfire configure
   ```
   It registers the iOS and Android apps and writes `lib/firebase_options.dart`. **Do not type that file.** Commit it: it holds only public identifiers.

`bootstrap()` calls `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` (see [05-app-startup-router-and-shell.md](../architecture/05-app-startup-router-and-shell.md)). Add `firebase_messaging`, `firebase_remote_config` and the others when their feature starts.

## Set up Supabase

1. Create a project at [supabase.com](https://supabase.com).
2. In **Project Settings > API**, copy the project URL and the `anon` public key into `env/dev.json`.
3. Never put the `service_role` key in the app. It ignores Row Level Security and belongs only in Edge Functions.

The tables, security rules and the slot function are in [khatwa-docs/06](../khatwa-docs/06-data-model-and-api.md).

## Where the backend lives in the code

| File | Role |
|---|---|
| `lib/app/env.dart` | Reads the URL and key given at build time |
| `lib/app/bootstrap.dart` | Starts Firebase and Supabase before the first frame |
| `lib/core/network/supabase_client_provider.dart` | Gives the client to data sources |
| `lib/features/*/data/datasources/` | The only folders that import `supabase_flutter` |
| `lib/core/firebase/` | Push, Remote Config and Analytics behind small interfaces; features never import `firebase_*` |
