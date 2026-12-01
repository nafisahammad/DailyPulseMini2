# DailyPulse

Namaz, Hydration & Sleep Tracker - a simple SwiftUI + Firebase iOS app.

## Features
- Sign up / log in (Firebase Authentication)
- Namaz tracker: prayer times from the Aladhan REST API (JSONDecoder), tick off completed prayers
- Hydration tracker: quick-add buttons and a progress bar toward a daily goal
- Sleep tracker: Stepper (hours) and Picker (rest quality)
- Cloud sync and history in Cloud Firestore

## Project structure
```
DailyPulse.xcodeproj
DailyPulse/
  DailyPulseApp.swift          App entry, Firebase setup
  GoogleService-Info.plist     Firebase config
  Assets.xcassets
  Models/Models.swift
  Services/FirebaseService.swift   Auth + Firestore + REST API
  Auth/        AuthView, AuthController
  Dashboard/   DashboardView, DashboardController
  Namaz/       NamazView, NamazController
  Hydration/   HydrationView, HydrationController
  Sleep/       SleepView, SleepController
```

## Run it
1. Open `DailyPulse.xcodeproj` in Xcode 15 or later.
2. Wait for Swift Package Manager to fetch `firebase-ios-sdk`.
3. Select the DailyPulse target > Signing & Capabilities > choose your Team.
4. In the Firebase Console enable **Authentication > Email/Password** and create a **Firestore Database**.
5. Run on an iOS 16+ simulator or device.

Firestore layout: `users/{uid}/days/{yyyy-MM-dd}` with fields `prayers`, `waterMl`, `sleepHours`, `sleepQuality`.

The bundle identifier in the project matches the one in `GoogleService-Info.plist`.
