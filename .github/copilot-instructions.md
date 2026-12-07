# Copilot instructions

## Project commands

Run Flutter commands from the repository root, where the active `pubspec.yaml`, `lib/`, and `test/` directories are located.

- Resolve dependencies: `flutter pub get`
- Analyze Dart and Flutter code: `flutter analyze`
- Format app and test code: `dart format lib test`
- Run the full test suite: `flutter test`
- Run the widget test file: `flutter test test/widget_test.dart`
- Run one test by name: `flutter test test/widget_test.dart --plain-name "SportMatch app smoke test"`
- Build Android: `flutter build apk`
- Build web: `flutter build web`

Builds require the corresponding Flutter platform toolchain to be installed and configured.

## Architecture

- `lib/main.dart` initializes Flutter and installs app-wide providers. `lib/app.dart` creates the `MaterialApp.router` and connects the theme and router.
- `lib/core/routing/app_go_router.dart` owns the GoRouter configuration; `app_routes.dart` holds route path constants. The five player pages are children of a `ShellRoute` that keeps the shared header (notification icon followed by the avatar at the far right) and bottom navigation visible; `/login` and `/signup` are standalone auth routes outside that shell. Firebase Auth requires project setup before credentials can be verified.
- Every authenticated API request must attach the current Firebase ID token as `Authorization: Bearer <token>`; obtain it from `FirebaseAuth.currentUser.getIdToken()` rather than reusing a stale token from storage. `AuthSessionChecker.checkSession()` validates the current Firebase session and is called by `AppGoRouter` before protected routes are shown. If there is no signed-in user or Firebase rejects the refreshed token as invalid/expired, clear the saved session, sign out through Firebase Auth, and immediately navigate to `/login`. Do not treat authorization/permission failures (HTTP 403) or temporary network errors as an invalid session. Keep this behavior centralized in the shared API client/interceptor and session handling rather than reimplementing it per screen. Firebase SDK calls such as Firestore already attach Firebase credentials through the SDK.
- Firebase client configuration is loaded from the root `.env` by `FirebaseConfig` before the app starts. Copy `.env.example` to `.env` and fill the values for the target platform; `.env` is ignored by Git. Firebase initialization is skipped with a diagnostic when required values are missing.
- Successful sign-in stores the available Firebase identity response fields, including the ID token, in platform secure storage via `AuthSessionStorage`; passwords and refresh tokens are not copied there. Firebase Auth manages the refresh token and refresh lifecycle. Logout clears all keys in app secure storage and signs out Firebase Auth, which clears Firebase's persisted session.
- Feature areas are grouped under `lib/features/` by role: `admins`, `auth`, `hosts`, and `players`. Auth code is organized into `data/`, `domain/`, and `presentation/pages/`; player capability screens are nested at `lib/features/players/<capability>/presentation/pages/` (for example `home`, `find_opponent`, `match_history`, `court_booking`, and `leaderboard`).
- Feature screens follow `lib/features/<role>/<capability>/presentation/pages/`. Admin has independent `user_management` and `role_management` features, each organized into `data/`, `domain/`, and `presentation/`; each owns its controller, pages, widgets, authorization checks, and repository flow. The router provides a feature-specific controller to `/users` and `/roles`; host destinations use `/courts` and `/bookings`. `RoleFormDialog` groups permissions by resource and uses tri-state checkboxes for bulk selection. Shared `UserEntity`, `RoleEntity`, and the fixed `PermissionEntity` catalog live under `lib/features/auth/domain/entities/`; admin data is stored in Firestore `users` and `roles` collections; the permission catalog is hard-coded in Flutter. Roles are created only through explicit role-management actions. Role documents store the hard-coded permission keys, such as `bookings.create`, as a string list in `permissions`; Firestore Rules authorize against this list. The app does not store permission catalog documents in Firestore. Roles assigned to users cannot be deleted. Signup and login create or backfill user profiles without automatically creating an admin account or assigning the `admin` role.
- `UserManagementController` and `RoleManagementController` currently have temporary UI permission bypasses so signed-in users can open their respective admin feature without a stored role. Keep Firestore Rules as the server-side authorization boundary; remove the bypasses after bootstrap. In `RoleFormDialog`, permission bulk selection uses tri-state checkboxes: each resource checkbox selects or clears every permission in that resource, and the global checkbox applies to the full catalog; partial selections show the indeterminate state.
- When the temporary UI bypass is disabled, a missing Firestore role document leaves admin access disabled and should use the standard no-permission state rather than displaying a raw diagnostic.
- Firestore authorization is enforced by the root `firestore.rules`, registered in `firebase.json`; UI permission checks are not a security boundary. `FIREBASE_SUPER_ADMIN_EMAIL` is a public account identifier in `.env`, and must match the verified-email allowlist in `firestore.rules`; never store its password in `.env`. Admin user management is at `/users`, while role management is at `/roles`; host court and booking management are at `/courts` and `/bookings`. Permission and built-in role definitions are hard-coded in Flutter.
- Shared configuration, providers, data sources, and presentation components live under `lib/core/`.
- Theme definitions are centralized in `lib/core/config/app_theme.dart`; `ThemeProvider` owns the selected `ThemeMode`. The app watches it in `MyApp`, while event handlers can read it with Provider.
- `test/widget_test.dart` pumps `MyApp` with a `ThemeProvider` in a `MultiProvider`; keep that provider context when writing tests for the app.
- The nested `sportmatch/` directory has its own starter Flutter project and manifest. The active package and app tests are at the repository root; do not treat the nested scaffold as the app source.

## Codebase conventions

- Use Provider for app state: register `ChangeNotifierProvider` at the app composition root, use `Consumer` when building UI from changing state, and `context.read<T>()` for event callbacks that invoke provider methods.
- Keep route paths in `AppRoutes` and route-to-page wiring in `AppGoRouter`; do not rely on a path constant alone to make a screen navigable.
- When adding or changing a primary bottom-navigation destination, keep its `AppRoutes` path, `AppGoRouter` child route, and `SportMatchBottomNav` item and selected-path mapping in sync.
- `CurrentUserRoleProvider` observes the signed-in user's Firestore profile. Login routes by the stored role; the shared shell shows player, host, or admin navigation for that role. Keep each role's `AppRoutes`, shell child routes, and bottom-navigation destinations synchronized.
- Put shared visual tokens in `AppTheme` and shared UI components in `lib/core/presentation/`; keep each player screen inside its capability folder under `lib/features/players/`.
- Keep shared shell UI such as the app header in `lib/core/presentation/` so it remains consistent across routed pages. The header avatar opens account information and sign-out actions; sign-out clears all keys in `AuthSessionStorage`, signs out Firebase Auth, and routes to `/login`.
- The root `analysis_options.yaml` includes `flutter_lints/flutter.yaml`; run `flutter analyze` after Dart changes.

## Keeping these instructions current

- Every time Copilot changes application code, update this file in the same change to reflect any lasting impact on project commands, architecture, or codebase conventions. Review this file with each code change, and do not leave it stale.
