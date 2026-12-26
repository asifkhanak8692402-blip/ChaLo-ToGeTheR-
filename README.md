# ChaLo ToGeTheR — fresh no-OTP app

A Flutter Android app for free, same-direction bike ride companionship.

## App decisions
- No phone OTP. The intended sign-in method is Firebase Anonymous Authentication.
- No fare, payment, commission, or paid ride.
- One available pillion seat per ride.
- Main screens: Home, Offer, Find, Profile.
- Backend: Firebase Authentication + Cloud Firestore.

## Current features
- Offer a free ride with starting point, destination, and departure text.
- View open rides posted by other guest users.
- Send a ride request to a rider.
- Guest account; no phone number or OTP prompt.

## Important: Firebase setup is still required
The app code calls Firebase at startup. The repository's previously committed Google Services file was for a different Firebase project and must not be used for this app.

1. Open Firebase Console and select project `chalo-together-v2-1214`.
2. Open Project settings → Your apps → Android app.
3. Confirm the Android package name used by this repository's generated Android project. Download a fresh `google-services.json` for that exact Android app.
4. Replace `android/app/google-services.json` with that downloaded file. Do not share API keys or passwords in chat.
5. In Firebase Authentication → Sign-in method, enable **Anonymous**.
6. Create Firestore Database and publish this repository's `firestore.rules`.

If the Android app has not yet been registered in Firebase, register it first using the package name in `android/app/build.gradle` after the Android project is generated.

## Build an APK using GitHub Actions
A workflow is included at `.github/workflows/android-apk.yml`. It generates the missing Android platform project, installs packages, runs `flutter analyze`, builds a debug APK, and uploads it as a workflow artifact.

To run it from a phone:
1. Open the repository → Actions.
2. Select **Build Android APK**.
3. Tap **Run workflow** on branch `fresh-app-no-otp`.
4. Wait for the run to finish successfully.
5. Open the run and download **chalo-together-debug-apk** from Artifacts.

The workflow build checks Dart compilation. Firebase runtime connection still depends on the correct `google-services.json` and Firestore setup above.

## Not production-ready yet
No route/geospatial matching, maps, driver/vehicle verification, SOS, live trip sharing, report/block, request acceptance, or server-side seat locking is implemented. Anonymous accounts do not verify a person's identity. Do not use this as a safety guarantee or invite public riders until safety, moderation, privacy, and legal review are complete.


## Android build
The GitHub Actions workflow validates the Firebase configuration, runs Flutter checks, and builds a debug APK for testing.
