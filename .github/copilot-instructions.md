# Copilot instructions

## Project overview

- SportMatch is a Flutter application written in Dart. The active Flutter project is at the repository root (`pubspec.yaml`, `lib/`, and `test/`).
- Firebase Authentication and Cloud Firestore provide authentication and app data. Firebase client settings are read from the root `.env` file through `lib/core/config/firebase_env.dart`; use `.env.example` as the template and never commit secrets.
- The app currently routes between login, signup, restaurant home/detail/order flows, saved restaurants, history, profile, and settings.

## Project structure

- `lib/main.dart` initializes Flutter, loads `.env`, initializes Firebase, and installs the theme provider.
- `lib/app.dart` waits for Firebase Auth's initial `authStateChanges()` event with `StreamBuilder<User?>` before building the router. Keep the loading state so protected routes do not render before session restoration; `AppGoRouter` refreshes redirects as auth state changes.
- `lib/core/` contains Firebase data access, routing, theme state, shared theme definitions, and shared widgets.
- `lib/features/auth/` contains login and signup UI and authentication domain/data code.
- `lib/features/admin/` contains the current restaurant, saved restaurant, history, comment, and profile feature implementations. Each feature is generally divided into `data/`, `domain/`, and `presentation/` layers.
- The admin profile `User` entity and `UserModel` map Firestore `users` fields including `uid`, `displayName`, `email`, `emailVerified`, `isActive`, `phoneNumber`, `photoUrl`, `roles`, `createdAt`, and `updatedAt`. The domain uses `List<AppRole>` from `app_role.dart`; Firestore stores each role's enum name as a string. The only valid roles are `admin`, `player`, and `host`.
- `test/` contains Flutter tests. The root `sportmatch` directory is excluded from analysis; do not treat it as the active application.

## Imports and architecture

- Use package imports for project files: `package:sportmatch/...`. Keep imports aligned with the actual file location. Feature files currently live under `lib/features/admin/<feature>/`; do not import them from the removed `lib/features/<feature>/` paths.
- Keep Firebase/Firestore access in data sources and repositories. Keep domain entities and use cases independent of widgets where practical, and let presentation code call use cases.
- Put shared routing, theme, and reusable UI in `lib/core/` rather than duplicating them across features.
- Define route paths in `lib/core/routing/app_routes.dart` and wire pages in `app_go_router.dart`. When changing a route, update its path and router entry together, including required path parameters.
- Firebase Auth owns and refreshes the signed-in user session. `AuthSessionStorage` saves the signed-in identity and a cached ID token in `flutter_secure_storage`; clear it on sign-out. Never use that cached token for requests: `FirebaseRemoteDS` checks the current Firebase user and obtains the current token before each Firestore operation, while Firestore SDK attaches the token and Firestore Rules authorize the request.

## Commands

Run Flutter and Dart commands from the repository root:

- `flutter pub get` resolves dependencies.
- `flutter analyze` checks the Dart/Flutter code and import paths.
- `dart format lib test` formats application and test code.
- `flutter test` runs the test suite.
- `flutter run` starts the app on a configured device or emulator.

## Change guidance

- Preserve the existing feature structure and naming when making focused changes. Avoid unrelated rewrites.
- When moving or renaming Dart files, update every import that references them and check for stale paths.
- Keep this file accurate when project structure, commands, or architectural conventions change.
