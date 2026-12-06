# Database schema

## users/{uid}
- phoneNumber: string (private; do not expose broadly in production)
- displayName: string
- role: `both` initially
- verificationStatus: `unverified | pending | verified | rejected`
- createdAt: server timestamp

Production recommendation: separate public profile data from private PII:
- `publicProfiles/{uid}`: display name, photo URL, rating summary, verification badge
- `privateUsers/{uid}`: phone, email, emergency contact; owner/admin restricted

## rides/{rideId}
- riderUid: authenticated user id
- originText / destinationText: human-readable labels
- originGeohash / destinationGeohash: geospatial search fields (not implemented)
- departureAt: Firestore Timestamp (use instead of free-text departureText)
- availableSeats: integer, maximum 1
- status: `open | matched | in_progress | completed | cancelled`
- isFree: true
- createdAt: server timestamp

## rides/{rideId}/requests/{requestId}
- passengerUid
- status: `pending | accepted | rejected | cancelled`
- createdAt
- respondedAt

## Production workflow
Use Cloud Functions / transactions:
1. Validate rider eligibility and active account.
2. Validate only one pillion seat and free ride.
3. Create request only if ride open and passenger != rider.
4. Rider accepts via transaction; atomically set ride matched and request accepted.
5. Reject competing pending requests or mark unavailable.
6. Send push notifications to rider/passenger.
7. Transition trip status through authenticated, server-validated actions.
8. Expire location-sharing data automatically after trip completion.

Never store precise live location in public ride documents. Store it in short-lived, access-controlled trip documents and delete/expire it after the trip.
