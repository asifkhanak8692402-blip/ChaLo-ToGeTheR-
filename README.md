# Chalo Together — Flutter + Firebase starter

A cross-platform (Android/iOS) free ride-sharing app starter for the Chalo Together concept.

## Important status
This is a development starter, not a production-ready deployed service. Real OTP, maps, push notifications, app signing, moderation, privacy/legal review, and live backend configuration require your own Firebase/Google Cloud projects and credentials. Do not invite public users until the launch checklist is complete.

## Stack
- Flutter / Dart
- Firebase Authentication (phone OTP)
- Cloud Firestore
- Firebase Cloud Messaging (FCM)
- Google Maps Flutter (integration point)
- Cloud Functions (server-side validation and notifications; add before public launch)

## Included
- Flutter app source with Home, Offer Ride, Find Ride, Requests, Profile tabs
- Phone OTP sign-in flow
- Firestore data model and security rules
- Firebase setup and build/deploy instructions
- Basic ride publishing/search/request workflow

## Prerequisites
1. Flutter stable SDK and Dart
2. Android Studio + Android SDK for APK builds
3. Xcode on a Mac for iOS builds and App Store submission
4. Firebase project with Authentication, Firestore and FCM enabled
5. Google Maps API key if enabling maps
6. Apple Developer account for App Store distribution

## Create native platform folders
From this directory run:
```bash
flutter create . --platforms=android,ios
```
Then add Firebase packages and configure FlutterFire:
```bash
dart pub global activate flutterfire_cli
flutter pub add firebase_core firebase_auth cloud_firestore firebase_messaging
flutterfire configure
```
This generates `lib/firebase_options.dart` for your Firebase project. It is intentionally not included because it contains project-specific configuration.

## Run
```bash
flutter pub get
flutter run
```

## Firestore setup
1. Create a Firestore database in Firebase Console.
2. Publish `firestore.rules`.
3. Create indexes described in `firestore.indexes.json` if Firebase requests them.
4. Enable Phone provider in Firebase Authentication.
5. Configure Android SHA-1/SHA-256 fingerprints and iOS APNs capabilities for phone auth/push as required.
6. Add authorized phone numbers for development testing; use real SMS only after configuring billing and quotas.

## Build Android APK
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

For Play Store, prefer:
```bash
flutter build appbundle --release
```

## Build iOS
On a Mac with Xcode:
```bash
flutter build ios --release
```
Then open `ios/Runner.xcworkspace` in Xcode, configure signing/team/bundle identifier, test on devices, and archive/upload using Xcode Organizer. An iPhone app cannot be compiled or signed from a Windows/Linux-only environment.

## Firebase deployment
Install Firebase CLI and sign in:
```bash
npm install -g firebase-tools
firebase login
firebase init firestore
firebase deploy --only firestore:rules,firestore:indexes
```
Cloud Functions are not included as production logic yet. Add them for server-side matching, push notifications, moderation and anti-abuse checks before public launch.

## Data model
- `users/{uid}` — public profile and verification status
- `rides/{rideId}` — published journey
- `rides/{rideId}/requests/{requestId}` — passenger request
- `users/{uid}/devices/{deviceId}` — FCM token (optional)

See `docs/DATABASE.md`.

## Safety and legal launch gate
A free ride is not automatically exempt from transport, aggregator, insurance or liability rules. Before enabling real-world rides in Telangana, obtain local legal/regulatory advice and confirm current state requirements, vehicle/driver eligibility, passenger insurance, privacy obligations and emergency procedures. Do not market this as a licensed taxi or guarantee safety. Require valid licence, registration, insurance, PUC and helmets; enforce one pillion passenger only. Add report/block, moderation and incident response before public launch.

## Production gaps to complete
- Server-side Cloud Functions for ride creation, request acceptance, seat locking and notifications
- App Check, rate limiting, abuse/fraud detection
- Identity and document verification workflow with secure storage and restricted access
- Route matching and actual Maps/Places/Geocoding integration
- Live trip sharing with explicit consent and automatic expiry
- Emergency contact/SOS escalation design
- Admin moderation dashboard and support process
- Privacy policy, terms, consent, data retention/deletion and grievance contact
- Automated tests, security review, accessibility, localization and store compliance
- App signing, TestFlight / internal testing, Play Console and App Store Connect setup

