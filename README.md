# Aquarium Club (Flutter + Firebase)

Android-first Flutter app for club management with Firebase Auth + Firestore.

## Implemented MVP features

- Email/password auth and profile creation.
- Announcements feed.
- Claim submission (breeding/plant) with proof link and optional photo URLs.
- Admin queue for pending claim review (approve/reject).
- Atomic approval flow using Firestore transaction:
  - claim status update
  - ledger transaction creation
  - member points update
  - total recompute
  - award auto-grant logic
- Leaderboards (Breeding/Plant/Overall, top 50).
- Profile page with points, awards, claim history, and Discord invite button.
- Firestore security rules that prevent members from editing points/role.

## Project structure

- `lib/config`: app constants.
- `lib/core/models`: Firestore model classes.
- `lib/core/services`: auth + firestore services.
- `lib/features/*`: feature UI screens.
- `firestore.rules`: Firestore Security Rules.

## Firebase setup

1. Create Firebase project.
2. Add Android app with package id (set in Android project once generated).
3. Enable Auth -> Email/Password.
4. Create Firestore in production mode.
5. Add FlutterFire config:
   - install FlutterFire CLI
   - run `flutterfire configure`
   - this generates `firebase_options.dart` and platform config files.
6. Deploy rules:
   - `firebase deploy --only firestore:rules`

> Note: this repository was authored in an environment without Flutter SDK binary, so platform folders may need to be generated with `flutter create .` before build.

## How to run

1. Install Flutter stable.
2. From repo root:
   - `flutter pub get`
   - `flutter run -d android`

## How to create first admin

Use Firebase Console -> Firestore -> `members/{uid}` document, set:

```json
{
  "role": "admin"
}
```

Only an existing admin should manage role updates afterward.

## Seed awards

Default award docs are seeded at startup in `main.dart` via `seedDefaultAwards()`:

- `first_breeding_approved`
- `first_plant_approved`
- `breeder_100`
- `plant_100`
- `overall_250`

## Release build (high-level)

1. Configure signing key in `android/key.properties` and `build.gradle`.
2. Run:
   - `flutter build appbundle --release`
3. Upload AAB to Google Play Console internal testing.

## Config placeholders

Update these constants in `lib/config/app_config.dart`:

- `clubName`: currently `[CLUB_NAME]`
- `discordInviteUrl`: currently `[DISCORD_INVITE_URL_HERE]`

