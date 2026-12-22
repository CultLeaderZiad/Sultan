import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'env.dart';

/// Starts Firebase if this build has keys. Returns whether it is available.
///
/// A failure here must never keep people from their local records, so it is
/// logged and the app carries on without the cloud.
Future<bool> startFirebase() async {
  final options = Env.firebase;
  if (options == null) return false;
  try {
    await Firebase.initializeApp(options: options);
    if (Env.emulatorHost.isNotEmpty) {
      await FirebaseAuth.instance.useAuthEmulator(Env.emulatorHost, 9099);
      FirebaseFirestore.instance.useFirestoreEmulator(Env.emulatorHost, 8080);
      return true;
    }
    if (!kIsWeb || Env.recaptchaSiteKey.isNotEmpty) {
      await FirebaseAppCheck.instance.activate(
        providerWeb: kIsWeb ? ReCaptchaV3Provider(Env.recaptchaSiteKey) : null,
        providerAndroid: kDebugMode
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
        providerApple: kDebugMode
            ? const AppleDebugProvider()
            : const AppleDeviceCheckProvider(),
      );
    }
    return true;
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'startFirebase',
      ),
    );
    return Firebase.apps.isNotEmpty;
  }
}
