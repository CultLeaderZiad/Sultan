import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/money.dart';
import '../features/zakat/zakat.dart';

/// World spot prices for gold and silver, converted to the user's currency.
/// Sends nothing about the user: both endpoints are public and keyless.
class MetalPriceService {
  MetalPriceService(this._client);

  final http.Client _client;
  static const _gramsPerOunce = 31.1034768;

  /// Throws when any of the three requests fails or returns nonsense.
  Future<MetalPrices> fetch(Currency currency, DateTime now) async {
    final [gold, silver, rates] = await Future.wait([
      _get('https://api.gold-api.com/price/XAU'),
      _get('https://api.gold-api.com/price/XAG'),
      _get('https://open.er-api.com/v6/latest/USD'),
    ]);
    final rate = _positive((rates['rates'] as Map?)?[currency.code]);
    return MetalPrices(
      gold: _positive(gold['price']) * rate / _gramsPerOunce,
      silver: _positive(silver['price']) * rate / _gramsPerOunce,
      fetchedAt: now,
    );
  }

  Future<Map<String, dynamic>> _get(String url) async {
    final response = await _client
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', Uri.parse(url));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static double _positive(Object? value) {
    if (value is num && value > 0) return value.toDouble();
    throw const FormatException('Missing price');
  }
}
