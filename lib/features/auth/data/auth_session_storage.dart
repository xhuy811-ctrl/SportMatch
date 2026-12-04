import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores the available Firebase sign-in response fields securely.
/// Firebase Auth itself manages and refreshes the refresh token.
class AuthSessionStorage {
  AuthSessionStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _sessionKey = 'firebase_auth_session';
  final FlutterSecureStorage _storage;

  Future<void> save(User user) async {
    final token = await user.getIdToken();
    if (token == null) {
      throw StateError('Firebase không trả về ID token.');
    }
    final tokenResult = await user.getIdTokenResult();
    final expiresIn = tokenResult.expirationTime
        ?.difference(DateTime.now())
        .inSeconds;

    final response = <String, dynamic>{
      'kind': 'identitytoolkit#VerifyPasswordResponse',
      'localId': user.uid,
      'email': user.email,
      'displayName': user.displayName ?? '',
      'idToken': token,
      'registered': true,
      'expiresIn': (expiresIn == null || expiresIn < 0 ? 0 : expiresIn)
          .toString(),
    };
    await _storage.write(key: _sessionKey, value: jsonEncode(response));
  }

  Future<Map<String, dynamic>?> read() async {
    final value = await _storage.read(key: _sessionKey);
    if (value == null) return null;
    return jsonDecode(value) as Map<String, dynamic>;
  }

  Future<void> clearAll() => _storage.deleteAll();
}
