import 'dart:convert';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../cloud/session.dart';
import '../core/dates.dart';
import '../core/money.dart';
import '../features/prayer/prayer.dart';
import '../features/zakat/zakat.dart';
import 'database.dart';
import 'ledger.dart';
import 'metal_price_service.dart';
import 'store.dart';

/// Overridden in `main` and in tests.
final prefsProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError(),
);

/// The on-device records.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Where records are read and written: the account when signed in, otherwise
/// the device.
final storeProvider = Provider<Store>(
  (ref) => ref.watch(cloudStoreProvider) ?? ref.watch(databaseProvider),
);

/// The current time. Invalidated when the app resumes, so that a phone left
/// open overnight moves on to the new day.
final nowProvider = Provider<DateTime>((_) => DateTime.now());

final entriesProvider = StreamProvider<List<Entry>>(
  (ref) => ref.watch(storeProvider).watchEntries(),
);
final budgetsProvider = StreamProvider<List<Budget>>(
  (ref) => ref.watch(storeProvider).watchBudgets(),
);
final goalsProvider = StreamProvider<List<Goal>>(
  (ref) => ref.watch(storeProvider).watchGoals(),
);
final gamiyatProvider = StreamProvider<List<Gamiya>>(
  (ref) => ref.watch(storeProvider).watchGamiyat(),
);

final holdingsProvider = StreamProvider<List<Holding>>(
  (ref) => ref.watch(storeProvider).watchHoldings(),
);

final ledgerProvider = Provider<Ledger>(
  (ref) => Ledger(ref.watch(entriesProvider).value ?? const []),
);

final gamiyaStatusesProvider = Provider<List<GamiyaStatus>>((ref) {
  final ledger = ref.watch(ledgerProvider);
  final now = ref.watch(nowProvider);
  return [
    for (final g in ref.watch(gamiyatProvider).value ?? const <Gamiya>[])
      ledger.gamiyaStatus(g, now),
  ];
});

final allowanceProvider = Provider<DailyAllowance>((ref) {
  final reserved = ref
      .watch(gamiyaStatusesProvider)
      .map((s) => s.dueThisMonth)
      .sum;
  return ref
      .watch(ledgerProvider)
      .allowance(ref.watch(nowProvider), reserved: reserved);
});

enum ThemeChoice { system, light, dark }

class Settings {
  const Settings({
    required this.name,
    required this.arabic,
    required this.currency,
    required this.theme,
    required this.onboarded,
    required this.city,
    this.demo = false,
  });

  final String name;
  final bool arabic;
  final Currency currency;
  final ThemeChoice theme;
  final bool onboarded;
  final City city;

  /// The device holds sample data, which must never reach an account.
  final bool demo;

  Settings copyWith({
    String? name,
    bool? arabic,
    Currency? currency,
    ThemeChoice? theme,
    bool? onboarded,
    City? city,
    bool? demo,
  }) => Settings(
    name: name ?? this.name,
    arabic: arabic ?? this.arabic,
    currency: currency ?? this.currency,
    theme: theme ?? this.theme,
    onboarded: onboarded ?? this.onboarded,
    city: city ?? this.city,
    demo: demo ?? this.demo,
  );
}

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<Settings> {
  SharedPreferences get _prefs => ref.read(prefsProvider);

  @override
  Settings build() {
    final prefs = ref.watch(prefsProvider);
    // Arabic unless the phone is set to English.
    final deviceIsEnglish =
        PlatformDispatcher.instance.locale.languageCode == 'en';
    return Settings(
      name: prefs.getString('name') ?? '',
      arabic: prefs.getBool('arabic') ?? !deviceIsEnglish,
      currency:
          Currency.values.asNameMap()[prefs.getString('currency')] ??
          Currency.egp,
      theme:
          ThemeChoice.values.asNameMap()[prefs.getString('theme')] ??
          ThemeChoice.system,
      onboarded: prefs.getBool('onboarded') ?? false,
      city: City.values.asNameMap()[prefs.getString('city')] ?? City.cairo,
      demo: prefs.getBool('demo') ?? false,
    );
  }

  void change(Settings next) {
    final currencyChanged = next.currency != state.currency;
    state = next;
    _prefs
      ..setString('name', next.name)
      ..setBool('arabic', next.arabic)
      ..setString('currency', next.currency.name)
      ..setString('theme', next.theme.name)
      ..setBool('onboarded', next.onboarded)
      ..setString('city', next.city.name)
      ..setBool('demo', next.demo);
    // Prices are quoted in the old currency, so they no longer apply.
    if (currencyChanged) ref.read(metalPricesProvider.notifier).clear();
  }
}

final zakatAssetsProvider = NotifierProvider<ZakatAssetsNotifier, ZakatAssets>(
  ZakatAssetsNotifier.new,
);

class ZakatAssetsNotifier extends Notifier<ZakatAssets> {
  @override
  ZakatAssets build() {
    final saved = ref.watch(prefsProvider).getString('zakat');
    return saved == null
        ? const ZakatAssets()
        : ZakatAssets.fromJson(jsonDecode(saved) as Map<String, dynamic>);
  }

  void change(ZakatAssets next) {
    state = next;
    ref.read(prefsProvider).setString('zakat', jsonEncode(next.toJson()));
  }
}

final metalPriceServiceProvider = Provider(
  (_) => MetalPriceService(http.Client()),
);

final metalPricesProvider = NotifierProvider<MetalPricesNotifier, MetalPrices?>(
  MetalPricesNotifier.new,
);

class MetalPricesNotifier extends Notifier<MetalPrices?> {
  @override
  MetalPrices? build() {
    final saved = ref.watch(prefsProvider).getString('metalPrices');
    return saved == null
        ? null
        : MetalPrices.fromJson(jsonDecode(saved) as Map<String, Object?>);
  }

  /// Returns false, keeping the old prices, when the fetch fails.
  Future<bool> refresh() async {
    final currency = ref.read(settingsProvider).currency;
    try {
      final prices = await ref
          .read(metalPriceServiceProvider)
          .fetch(currency, DateTime.now());
      // The user may have switched currency while the request was running.
      if (ref.read(settingsProvider).currency != currency) return false;
      change(prices);
      return true;
    } catch (_) {
      return false;
    }
  }

  void change(MetalPrices prices) {
    state = prices;
    ref
        .read(prefsProvider)
        .setString('metalPrices', jsonEncode(prices.toJson()));
  }

  void clear() {
    state = null;
    ref.read(prefsProvider).remove('metalPrices');
  }
}

final zakatResultProvider = Provider<ZakatResult?>((ref) {
  final prices = ref.watch(metalPricesProvider);
  return prices == null
      ? null
      : calculateZakat(ref.watch(zakatAssetsProvider), prices);
});

final hawlProvider = Provider<Hawl?>((ref) {
  final start = ref.watch(zakatAssetsProvider.select((a) => a.hawlStart));
  return start == null
      ? null
      : Hawl(dateOnly(start), dateOnly(ref.watch(nowProvider)));
});
