import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Build-time configuration, from `--dart-define-from-file=.env`.
///
/// Firebase client keys identify the project; they do not grant access. What
/// protects the data is `firestore.rules` and App Check.
abstract final class Env {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _senderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const _androidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const _iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const _webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');

  static const recaptchaSiteKey = String.fromEnvironment('RECAPTCHA_SITE_KEY');
  static const geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-4-hydrogen',
  );

  /// Host of the Firebase emulators, for local development.
  static const emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

  /// Null when this build has no Firebase keys. The app then runs on the
  /// device alone, without accounts.
  static FirebaseOptions? get firebase {
    final appId = kIsWeb
        ? _webAppId
        : switch (defaultTargetPlatform) {
            TargetPlatform.android => _androidAppId,
            TargetPlatform.iOS => _iosAppId,
            _ => '',
          };
    if (_apiKey.isEmpty || _projectId.isEmpty || appId.isEmpty) return null;
    return FirebaseOptions(
      apiKey: _apiKey,
      appId: appId,
      messagingSenderId: _senderId,
      projectId: _projectId,
      authDomain: _authDomain.isEmpty ? null : _authDomain,
      iosBundleId: 'com.cultleaderziad.sultan',
    );
  }
}
