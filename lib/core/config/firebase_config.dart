import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class FirebaseConfig {
  static String? get superAdminEmail =>
      _optionalValue('FIREBASE_SUPER_ADMIN_EMAIL');

  static Future<void> initialize() async {
    final appIdKey = _appIdEnvironmentKey();
    const requiredKeys = [
      'FIREBASE_API_KEY',
      'FIREBASE_PROJECT_ID',
      'FIREBASE_MESSAGING_SENDER_ID',
    ];
    final missingKeys = [
      ...requiredKeys.where(_isMissing),
      if (_isMissing(appIdKey)) appIdKey,
    ];

    if (missingKeys.isNotEmpty) {
      debugPrint(
        'Firebase initialization skipped; missing .env values: '
        '${missingKeys.join(', ')}',
      );
      return;
    }

    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: dotenv.env['FIREBASE_API_KEY']!.trim(),
        appId: dotenv.env[appIdKey]!.trim(),
        messagingSenderId: dotenv.env['FIREBASE_MESSAGING_SENDER_ID']!.trim(),
        projectId: dotenv.env['FIREBASE_PROJECT_ID']!.trim(),
        authDomain: _optionalValue('FIREBASE_AUTH_DOMAIN'),
        storageBucket: _optionalValue('FIREBASE_STORAGE_BUCKET'),
        measurementId: _optionalValue('FIREBASE_MEASUREMENT_ID'),
      ),
    );
  }

  static bool _isMissing(String key) {
    return dotenv.env[key]?.trim().isNotEmpty != true;
  }

  static String? _optionalValue(String key) {
    final value = dotenv.env[key]?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  static String _appIdEnvironmentKey() {
    if (kIsWeb) return 'FIREBASE_APP_ID_WEB';

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'FIREBASE_APP_ID_ANDROID',
      TargetPlatform.iOS => 'FIREBASE_APP_ID_IOS',
      TargetPlatform.macOS => 'FIREBASE_APP_ID_MACOS',
      TargetPlatform.windows => 'FIREBASE_APP_ID_WINDOWS',
      TargetPlatform.linux => 'FIREBASE_APP_ID_LINUX',
      TargetPlatform.fuchsia => 'FIREBASE_APP_ID_FUCHSIA',
    };
  }
}
