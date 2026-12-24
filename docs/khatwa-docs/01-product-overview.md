# 01. Product overview

## The idea in one paragraph

Many people start training and stop, because nobody checks their form and nobody notices when they skip a week. Khatwa ("step") gives them one small step a day. The phone camera counts reps and points out mistakes, a real coach is one booking away, and the week is drawn as seven rising steps. It works in Arabic and English, and the training parts work without internet.

## Who it is for

| Person | Situation | What they need most |
|---|---|---|
| **Yassine**, member | Trains at home and at a gym three times a week | To know if his form is right, and a reason to come back tomorrow |
| **Nour**, coach | Gives sessions by video and at people's homes | Paid bookings and a video call that works |
| **Karim**, visitor | Walks past a gym and wants to try it once | To pay for one day without creating an account |

You build the **member** app. The coach side is only a test account (see "Not in this project").

## What the app does

| Area | The user can | Roadmap skill it teaches |
|---|---|---|
| Coaches | Find, filter, book and pay a coach | Stripe, Apple Pay, Google Pay |
| Plus | Subscribe monthly or yearly | RevenueCat, in-app purchase |
| Live sessions | Join a one-to-one video session or a live class | LiveKit (WebRTC) |
| Training | Let the camera count reps and score form | ML Kit pose, TFLite |
| Food | Scan a barcode or a nutrition label | ML Kit barcode and text recognition |
| Assistant | Ask about training and food | Gemini through Firebase AI Logic |
| Map and runs | Find gyms, record runs, download maps | flutter_map, background location, offline tiles |
| Home visit | Watch the coach arrive | Live tracking, geofence |
| Gym | Check in with a tap or on arrival | NFC, geofence |
| Security | Lock the app, protect tokens | Biometrics, secure storage |
| Sharing | Invite a friend, share a workout | Universal Links and App Links |
| Reliability | Work offline and sync later | Background jobs, outbox |
| Developer lab | See flags, traces, funnel and crashes | Remote Config, Performance, Analytics, Sentry |
| Shared code | Read workouts through a Kotlin module | Kotlin Multiplatform |
| Day pass | Pay at the gym door without installing | iOS App Clip |

## How it makes money

| Source | Price in the design | Paid through |
|---|---|---|
| Video session, 45 minutes | 45 TND, set by the coach | Card or wallet |
| Home session, 60 minutes | 80 TND, set by the coach | Card or wallet |
| Service fee | 1.500 TND per booking | Added at checkout |
| Khatwa Plus, monthly | 19 TND | App Store / Google Play |
| Khatwa Plus, yearly | 150 TND (12.500 a month) | App Store / Google Play |
| Gym day pass | 12 TND for one, 20 TND for two | Card or wallet |

**Why two payment systems?** Apple lets you charge for a live service between two people outside in-app purchase, and names fitness training as an example. Live services with several viewers [must use in-app purchase](https://developer.apple.com/news/?id=xqk627qu). So coach sessions go through Stripe, and Plus (which includes live classes) goes through the store. Google Play has its own payments policy, so read it before you publish.

## What makes it different

1. **The camera check stays on the phone.** No video is uploaded for rep counting. This is a promise on the *Permissions* and *Privacy* screens, so the code must keep it.
2. **Training never needs internet.** Workouts, runs and saved maps work offline.
3. **Arabic is a first language**, not a translation added later.
4. **One progress idea:** seven steps. The same bars appear on Home, Progress, sets and Workout done.

## How you know it works

As a product, watch one number: **members with 3 or more active days a week**.

As a learning project, a feature counts as learned when all four are true:

- It works on a real iPhone or Android phone, not only on a simulator.
- Its loading, empty and error screens work.
- Its business rules have unit tests.
- You can explain in two minutes why it is built that way.

## Not in this project

- A coach app or admin panel. Seed coaches in the database and sign in on a second phone with a `coach` role to answer calls.
- Paying money out to coaches.
- Medical advice. The assistant and the form check are for general fitness, and both say so.
- Social feed, comments and leaderboards.
- Tablet and web layouts.
