# firebase_mini_project - Flutter Firebase mini project

A small app that signs users in with Firebase Authentication and stores profiles in Cloud Firestore.
Phase 1 is the login page, phase 2 is the form that writes to Firestore and the page that reads it
back.

Built with Flutter 3.50.3 (Dart 3.14.3), `firebase_core`, `firebase_auth` and `cloud_firestore`.

## Run it

```bash
flutter --version          # 3.50.3 or newer
flutter pub get
flutter run                # needs a Firebase project, see below
flutter analyze            # No issues found
flutter test               # 13 tests, all passing
```

Captured output of those commands is in `docs/command-output/`.

## What each phase delivers, and where it lives

| Phase | What it asks for | Where it is |
| --- | --- | --- |
| 1 Authentication | A login page with email and password, a button that signs in and opens the home screen, and a button that opens the sign-up page; Email/Password enabled in the console | `lib/screens/login_screen.dart`, `lib/screens/sign_up_screen.dart`, `lib/services/firebase_auth_service.dart` |
| 2 Firestore | Firestore initialised, a form with name, age and favourite hobby, a button that saves to Firestore, a button that opens the display page, and a page that reads every saved record | `lib/screens/profile_form_screen.dart`, `lib/screens/profiles_list_screen.dart`, `lib/services/profile_repository.dart` |

## Connecting a Firebase project

The code is written against the real SDKs. One file has to come from a Firebase project before the
app talks to a backend:

1. Install the CLI and sign in:
   ```bash
   npm install -g firebase-tools
   firebase login
   ```
2. Create a project and register the Android app:
   ```bash
   firebase projects:create <your-project-id>
   firebase apps:create android "firebase mini project" --package-name com.amrelsherif.firebase_mini_project
   firebase apps:sdkconfig android <app-id> > android/app/google-services.json
   ```
   Or do the same in the console: Project settings, **Add app**, Android, package
   `com.amrelsherif.firebase_mini_project`, then download `google-services.json` into
   `android/app/`.
3. Enable **Authentication**, then the **Email/Password** provider.
4. Create a **Firestore** database (production mode, `me-central1` or the region closest to you) and
   publish these rules, which let a signed-in user read and write the profiles collection:
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /profiles/{document} {
         allow read, write: if request.auth != null;
       }
     }
   }
   ```
5. Run the app. The login screen stops showing the demo banner once the file is in place.

## Demo mode, and why it exists

`ServiceLocator.build()` tries `Firebase.initializeApp()`. If it fails, because no
`google-services.json` is present or the platform has no Firebase configuration, the app starts with
in-memory services instead and the login screen shows a pink banner that says so. Accounts and
records then live in memory only.

The fallback is there so the screens can be reviewed without a project, and it is never silent. It is
also what the widget tests use.

## Honest status

The Firebase work was not wired to a live project while this was built. The browser session available
here is signed in to a Google account that cannot see the Firebase project on this machine
(the console answers "the project does not exist or you do not have permission"), and I did not
create a new project on someone else's account to work around it. So:

* `android/app/google-services.json` is **not** committed. Add it with the steps above.
* The Firebase implementations of the auth and repository interfaces are complete and use the current
  SDKs, but no sign-in or write has been executed against a real project from this machine.
* Everything that can be verified without a project is verified: the analyzer is clean, the thirteen
  tests pass, and the four screens render. The Firebase classes are the only part that needs the
  file above to run.
* The screenshots in `docs/screenshots/` are rendered from the real widgets by Flutter's test
  renderer, in demo mode, with sample records. They are genuine renders of the actual screens, not
  mockups, and they show the demo banner because that is what the app shows without a project.

## Structure

```
lib/
├── main.dart                     initialises Firebase, falls back to demo mode
├── app.dart                      MaterialApp, theme, login as home
├── models/profile_record.dart    the record, with fromMap and toMap
├── services/
│   ├── auth_service.dart         the auth contract, AppUser and AuthFailure
│   ├── firebase_auth_service.dart  Firebase Auth, with every error code translated
│   ├── demo_auth_service.dart    the in-memory stand-in
│   ├── profile_repository.dart   the Firestore repository and an in-memory one
│   ├── app_services.dart         carries the services down the tree
│   └── service_locator.dart      builds the services, chooses demo mode if needed
├── screens/                      login, sign up, home, profile form, saved profiles
├── widgets/                      text field, primary button, error banner, demo banner, profile tile
└── utils/validators.dart         the field validators
```

## Tests

`flutter test` runs thirteen tests with no Firebase project and no network: the demo auth service
(sign in, wrong password, duplicate account), the repository (save and read back, map round trip), the
screens (a valid sign in opens the home screen, a wrong password shows the error and stays put, the
form saves a record and the display page lists it, an invalid age is rejected), and four capture
tests that render the screens.
