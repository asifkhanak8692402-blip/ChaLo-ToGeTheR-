# Deployment checklist

## Firebase
- [ ] Create separate development and production Firebase projects.
- [ ] Enable phone authentication and configure SMS region policy.
- [ ] Enable Firestore in an appropriate region.
- [ ] Add Android app with final applicationId.
- [ ] Add iOS app with final bundle identifier.
- [ ] Run `flutterfire configure`.
- [ ] Publish reviewed Firestore rules and indexes.
- [ ] Enable Firebase App Check.
- [ ] Configure FCM and APNs for iOS.
- [ ] Set billing alerts, quotas and abuse monitoring.

## Android
- [ ] Configure release keystore; never commit it.
- [ ] Configure SHA fingerprints.
- [ ] Test OTP on real devices.
- [ ] Test location permissions and background behaviour.
- [ ] `flutter build apk --release`
- [ ] Test signed APK on multiple Android devices.
- [ ] For Play Store, build AAB and complete Data safety declaration.

## iOS
- [ ] Build on macOS with Xcode.
- [ ] Configure bundle ID, signing and Apple Developer team.
- [ ] Configure APNs and push notification entitlements.
- [ ] Add required privacy usage descriptions.
- [ ] Test OTP on real iPhones.
- [ ] Archive and distribute via TestFlight.
- [ ] Complete App Privacy details and App Review requirements.

## Before public launch
- [ ] Confirm Telangana legal/regulatory requirements for private motorcycle ride sharing / aggregator activity.
- [ ] Obtain legal advice on liability, insurance and user terms.
- [ ] Verify driving licence, RC, insurance and PUC.
- [ ] Helmet and one-pillion rules.
- [ ] Publish privacy policy, terms, grievance/support contact and data deletion process.
- [ ] Implement moderation, report/block, SOS response and incident handling.
- [ ] Security review and penetration testing.
- [ ] Load test and operational monitoring.
