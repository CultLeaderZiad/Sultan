import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../cloud/session.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

class SultanApp extends ConsumerStatefulWidget {
  const SultanApp({super.key});

  @override
  ConsumerState<SultanApp> createState() => _SultanAppState();
}

class _SultanAppState extends ConsumerState<SultanApp> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref.invalidate(nowProvider),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    ref
      ..watch(profileSyncProvider)
      ..listen(syncErrorsProvider, (_, next) {
        final messenger = _messenger.currentState;
        if (!next.hasValue || messenger == null) return;
        messenger.showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(messenger.context).syncFailed),
          ),
        );
      });
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
      routerConfig: ref.watch(routerProvider),
      theme: _light,
      darkTheme: _dark,
      themeMode: switch (settings.theme) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      },
      locale: Locale(settings.arabic ? 'ar' : 'en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }

  static final _light = buildTheme(Brightness.light);
  static final _dark = buildTheme(Brightness.dark);
}
