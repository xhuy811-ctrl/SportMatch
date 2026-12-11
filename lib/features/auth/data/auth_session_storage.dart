import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthSessionStorage {
  AuthSessionStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _uidKey = 'auth.session.uid';
  static const _idTokenKey = 'auth.session.idToken';
  static const _emailKey = 'auth.session.email';
  static const _displayNameKey = 'auth.session.displayName';
  static const _photoUrlKey = 'auth.session.photoUrl';
  static const _emailVerifiedKey = 'auth.session.emailVerified';
  static const _lastSignInAtKey = 'auth.session.lastSignInAt';

  static const _sessionKeys = [
    _uidKey,
    _idTokenKey,
    _emailKey,
    _displayNameKey,
    _photoUrlKey,
    _emailVerifiedKey,
    _lastSignInAtKey,
  ];

  final FlutterSecureStorage _storage;

  Future<void> saveUser(fb.User user) async {
    await _storage.write(key: _uidKey, value: user.uid);
    // This is a cached snapshot. Request a fresh token from Firebase Auth
    // before using it for an authenticated request.
    await _writeOptional(_idTokenKey, await user.getIdToken());
    await _writeOptional(_emailKey, user.email);
    await _writeOptional(_displayNameKey, user.displayName);
    await _writeOptional(_photoUrlKey, user.photoURL);
    await _storage.write(
      key: _emailVerifiedKey,
      value: user.emailVerified.toString(),
    );
    await _writeOptional(
      _lastSignInAtKey,
      user.metadata.lastSignInTime?.toIso8601String(),
    );
  }

  Future<Map<String, String?>> readSession() async {
    final values = await Future.wait(
      _sessionKeys.map((key) => _storage.read(key: key)),
    );
    return Map.fromIterables(_sessionKeys, values);
  }

  Future<void> clear() async {
    await Future.wait(_sessionKeys.map((key) => _storage.delete(key: key)));
  }

  Future<void> _writeOptional(String key, String? value) async {
    if (value == null || value.isEmpty) {
      await _storage.delete(key: key);
      return;
    }
    await _storage.write(key: key, value: value);
  }
}
