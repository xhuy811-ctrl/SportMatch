# SportMatch

## Firebase and access management setup

1. Enable Firebase Authentication with email/password and create a Cloud Firestore database.
2. Copy `.env.example` to `.env` and set the Firebase client configuration for the target platform.
3. Deploy the Firestore security rules with `firebase deploy --only firestore:rules --project <your-project-id>`.
4. Set `FIREBASE_SUPER_ADMIN_EMAIL` in `.env` to the existing Firebase Auth account's email, and keep the same email in `firestore.rules`'s `isSuperAdmin()` check.
5. Verify the account's email in Firebase Authentication, deploy the updated rules, sign in with that account, open `/admin/roles`, and choose **Đồng bộ danh mục quyền** to publish the hard-coded permission catalog and missing built-in roles.

The email is an identifier, not a credential; never put the account password in `.env`. Create the super-admin account manually in Firebase Authentication. Firestore Rules provide the actual server-side authorization. User documents store `roles` as an array of strings; the only accepted values are `admin`, `player`, and `host`. New signups receive `roles: ["player"]`; sign-in does not create admin accounts or automatically assign the `admin` role. Existing user documents must be migrated from `roleId` to `roles` before deploying the new Firestore rules. Publish the built-in roles and permission catalog from `/admin/roles` using **Đồng bộ danh mục quyền**. User access is managed at `/admin`, while roles and the permission catalog are managed at `/admin/roles`.

After login, the app routes to the landing page for the Firestore profile role and the shared bottom navigation reflects it: players see the five player destinations, hosts see court and booking management, and admins see the access-management page. Host management pages are initial placeholders.
