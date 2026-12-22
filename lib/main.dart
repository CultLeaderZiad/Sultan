import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'cloud/firebase_setup.dart';
import 'cloud/session.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      ['Alexandria', 'IBM Plex Sans Arabic'],
      'Licensed under the SIL Open Font License 1.1: https://openfontlicense.org',
    );
  });
  final prefs = await SharedPreferences.getInstance();
  final hasFirebase = await startFirebase();
  runApp(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        firebaseAvailableProvider.overrideWithValue(hasFirebase),
      ],
      child: const SultanApp(),
    ),
  );
}
