import 'package:firebase_auth/firebase_auth.dart';

import 'auth_session_storage.dart';

class AuthSessionChecker {
  AuthSessionChecker({
    FirebaseAuth? auth,
    AuthSessionStorage? sessionStorage,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _sessionStorage = sessionStorage ?? AuthSessionStorage();

  final FirebaseAuth _auth;
  final AuthSessionStorage _sessionStorage;

  /// Returns false when there is no signed-in user or Firebase rejects the
  /// refreshed ID token. Transient errors do not invalidate a session.
  Future<bool> checkSession() async {
    final user = _auth.currentUser;
    if (user == null) {
      await _clearStoredSession();
      return false;
    }

    try {
      final token = await user.getIdToken(true);
      if (token == null) return _invalidateSession();
      return true;
    } on FirebaseAuthException catch (error) {
      const invalidSessionCodes = {
        'invalid-user-token',
        'user-token-expired',
        'user-disabled',
        'user-not-found',
        'session-cookie-revoked',
      };
      if (invalidSessionCodes.contains(error.code)) {
        return _invalidateSession();
      }

      // Keep the user signed in for errors such as a temporary network issue.
      return true;
    }
  }

  Future<bool> _invalidateSession() async {
    await _clearStoredSession();
    await _auth.signOut();
    return false;
  }

  Future<void> _clearStoredSession() async {
    try {
      await _sessionStorage.clearAll();
    } on Exception {
      // Firebase sign-out and routing must still proceed if secure storage
      // cannot be reached.
    }
  }
}
