# SportMatch

## Firebase and access management setup

1. Enable Firebase Authentication with email/password and create a Cloud Firestore database.
2. Copy `.env.example` to `.env` and set the Firebase client configuration for the target platform.
3. Deploy the Firestore security rules with `firebase deploy --only firestore:rules --project <your-project-id>`.
4. Set `FIREBASE_SUPER_ADMIN_EMAIL` in `.env` to the existing Firebase Auth account's email, and keep the same email in `firestore.rules`'s `isSuperAdmin()` check.
5. Deploy the updated rules, sign in with that account, open `/admin`, and choose **Đồng bộ danh mục quyền** to publish the hard-coded permission catalog and missing built-in roles.

The email is an identifier, not a credential; never put the account password in `.env`. Firestore Rules provide the actual server-side authorization. New signups receive the `player` role; the configured super-admin profile is assigned `admin` on login. Custom roles can be created from `/admin` using the fixed Flutter permission catalog.
