import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sultan/core/dates.dart';
import 'package:sultan/core/money.dart';
import 'package:sultan/data/metal_price_service.dart';
import 'package:sultan/features/zakat/zakat.dart';

void main() {
  const prices = MetalPrices(gold: 100, silver: 1);

  group('calculateZakat', () {
    test('takes 2.5% at exactly the gold nisab', () {
      final r = calculateZakat(const ZakatAssets(cash: Money(8500000)), prices);
      expect(r.nisab, const Money(8500000));
      expect(r.due, const Money(212500));
    });

    test('takes nothing just below it', () {
      final r = calculateZakat(const ZakatAssets(cash: Money(8499999)), prices);
      expect(r.reachesNisab, isFalse);
      expect(r.due, Money.zero);
    });

    test('silver basis gives the lower nisab here', () {
      final r = calculateZakat(
        const ZakatAssets(cash: Money(1000000), basis: NisabBasis.silver),
        prices,
      );
      expect(r.nisab, const Money(595000));
      expect(r.due, const Money(25000));
    });

    test('weighs gold by purity and deducts debts', () {
      final r = calculateZakat(
        const ZakatAssets(
          goldGrams: {24: 100, 18: 40},
          silverGrams: 500,
          tradeGoods: Money(1000000),
          owedToMe: Money(500000),
          debtsDue: Money(2000000),
        ),
        prices,
      );
      expect(r.metals, const Money(13500000));
      expect(r.zakatable, const Money(13000000));
    });

    test('debts larger than wealth give zero, not a negative', () {
      final r = calculateZakat(
        const ZakatAssets(cash: Money(1), debtsDue: Money(1000)),
        prices,
      );
      expect(r.zakatable, Money.zero);
    });
  });

  test('assets survive a JSON round trip', () {
    final assets = ZakatAssets(
      cash: const Money(1234),
      goldGrams: const {21: 12.5},
      basis: NisabBasis.silver,
      hawlStart: DateTime(2026, 3, 1),
    );
    final copy = ZakatAssets.fromJson(
      jsonDecode(jsonEncode(assets.toJson())) as Map<String, dynamic>,
    );
    expect(copy.toJson(), assets.toJson());
  });

  group('hawl', () {
    test('is a lunar year: 354 or 355 days', () {
      final start = DateTime(2026, 1, 10);
      expect(Hawl(start, start).daysLeft, inInclusiveRange(354, 355));
    });

    test('rolls over to the next year after the due date', () {
      final start = DateTime(2024, 1, 10);
      final due = Hawl(start, start).dueDate;
      expect(Hawl(start, due).daysLeft, 0);
      final after = due.add(const Duration(days: 1));
      expect(Hawl(start, after).daysLeft, greaterThan(350));
    });
  });

  test('converts known dates to Umm al-Qura', () {
    // 1 Ramadan 1445 and 1 Muharram 1446 in Saudi Arabia.
    final ramadan = HijriDate.fromGregorian(DateTime(2024, 3, 11));
    expect((ramadan.year, ramadan.month, ramadan.day), (1445, 9, 1));
    expect(const HijriDate(1446, 1, 1).toGregorian(), DateTime(2024, 7, 7));
  });

  group('MetalPriceService', () {
    MockClient client({int status = 200}) => MockClient((request) async {
      final body = switch (request.url.pathSegments.last) {
        'XAU' => {'price': 3110.34768},
        'XAG' => {'price': 31.1034768},
        _ => {
          'rates': {'EGP': 50},
        },
      };
      return http.Response(jsonEncode(body), status);
    });

    test('converts ounces in dollars to grams in local currency', () async {
      final p = await MetalPriceService(client())
          .fetch(Currency.egp, DateTime(2026));
      expect(p.gold, closeTo(5000, .001));
      expect(p.silver, closeTo(50, .001));
      expect(p.goldAt(21), closeTo(4375, .001));
    });

    test('throws on an error or a missing rate', () {
      expect(
        MetalPriceService(client(status: 500))
            .fetch(Currency.egp, DateTime(2026)),
        throwsA(isA<http.ClientException>()),
      );
      expect(
        MetalPriceService(client()).fetch(Currency.kwd, DateTime(2026)),
        throwsFormatException,
      );
    });
  });
}
