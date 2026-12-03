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
- `lib/core/routing/app_router.dart` owns the GoRouter configuration; `app_routes.dart` holds route path constants. The five player pages are children of a `ShellRoute` that keeps the shared header (notification icon followed by the avatar at the far right) and bottom navigation visible; `/login` and `/signup` are standalone auth routes outside that shell. Firebase Auth requires project setup before credentials can be verified.
- Firebase client configuration is loaded from the root `.env` by `FirebaseConfig` before the app starts. Copy `.env.example` to `.env` and fill the values for the target platform; `.env` is ignored by Git. Firebase initialization is skipped with a diagnostic when required values are missing.
- Feature areas are grouped under `lib/features/` by role: `admins`, `auth`, `hosts`, and `players`. Auth code is organized into `data/`, `domain/`, and `presentation/pages/`; player capability screens are nested at `lib/features/players/<capability>/presentation/pages/` (for example `home`, `find_opponent`, `match_history`, `court_booking`, and `leaderboard`).
- Feature screens follow `lib/features/<role>/<capability>/presentation/pages/`; admin access management keeps its clean-architecture layers under `lib/features/admins/access_management/{data,domain,presentation}`. Shared `UserEntity`, `RoleEntity`, and the fixed `PermissionEntity` catalog live under `lib/features/auth/domain/entities/`; admin data is stored in Firestore `users`, `roles`, and `permissions` collections. User profiles are created on signup and backfilled on login without overwriting an existing role.
- Firestore authorization is enforced by the root `firestore.rules`, registered in `firebase.json`; UI permission checks are not a security boundary. `FIREBASE_SUPER_ADMIN_EMAIL` is a public account identifier in `.env`, and must match the verified-email allowlist in `firestore.rules`; never store its password in `.env`. Admin user management is at `/admin`, while role management and permission sync are at `/admin/roles`; permission and built-in role definitions are hard-coded in Flutter.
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
- Keep shared shell UI such as the app header in `lib/core/presentation/` so it remains consistent across routed pages.
- The root `analysis_options.yaml` includes `flutter_lints/flutter.yaml`; run `flutter analyze` after Dart changes.

## Keeping these instructions current

- Every time Copilot changes application code, update this file in the same change to reflect any lasting impact on project commands, architecture, or codebase conventions. Review this file with each code change, and do not leave it stale.
