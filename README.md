# ChaLo ToGeTheR — no-OTP rebuild

This branch begins a clean Flutter implementation of the free ride-companion app.

## Decisions
- No phone OTP: Firebase Anonymous Authentication creates a guest account.
- Free companion travel only: no fare, payments or commission.
- One pillion seat per ride.
- Home, Offer, Find and Profile screens.
- Firebase Authentication + Cloud Firestore.

## Current MVP scope
- Basic Flutter screens are in `lib/main.dart`.
- Riders can post a free ride; other guest users can see open rides and send a request.
- No route-distance matching, maps, live trip sharing, SOS, identity/document checks, report/block, request acceptance or server-side seat locking yet.
- This is not production-ready and must not be treated as a safety guarantee.

## Firebase setup
1. Firebase Console → Authentication → Sign-in method → enable **Anonymous**.
2. Create/enable Cloud Firestore.
3. Keep `android/app/google-services.json` in place and configure the Google Services Gradle plugin in a generated Flutter Android project.
4. Run `flutter create . --platforms=android,ios` in a Flutter development environment if platform folders are missing/incomplete.
5. Publish `firestore.rules` to Firebase.
6. Run `flutter pub get` and `flutter run`.

The repository still needs a complete generated Flutter platform project and a build/test pass before an APK can be produced. iOS builds require Xcode on a Mac.

## Before real-world launch
Get local legal/regulatory advice. Add verified driver/vehicle checks, moderation, report/block, emergency workflows, consent-based live trip sharing, privacy controls, and trusted server-side request acceptance/seat locking. Do not invite public riders before these are complete and reviewed.
