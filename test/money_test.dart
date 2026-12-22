import 'package:flutter_test/flutter_test.dart';
import 'package:sultan/core/format.dart';
import 'package:sultan/core/money.dart';

void main() {
  group('Money.tryParse', () {
    test('reads Latin, Arabic and Persian digits', () {
      expect(Money.tryParse('1,250.5'), const Money(1250500));
      expect(Money.tryParse('١٬٢٥٠٫٥'), const Money(1250500));
      expect(Money.tryParse('۱۲'), const Money(12000));
      expect(Money.tryParse('.75'), const Money(750));
    });

    test('rejects what is not a plain amount', () {
      for (final bad in ['', '.', 'abc', '-5', '1.2.3', '1.2345', '1e9']) {
        expect(Money.tryParse(bad), isNull, reason: bad);
      }
    });
  });

  test('adding tenths never drifts', () {
    final tenth = Money.tryParse('0.1')!;
    expect(List.filled(1000, tenth).sum, const Money(100000));
  });

  group('Format', () {
    String plain(String s) => s.replaceAll(RegExp('[\u2066\u2067\u2069]'), '');

    test('shows decimals only when needed, by currency', () {
      const egp = Format(arabic: true, currency: Currency.egp);
      const kwd = Format(arabic: false, currency: Currency.kwd);
      expect(plain(egp.money(const Money(1500000))), '1,500 ج.م');
      expect(plain(egp.money(const Money(-1500500))), '\u22121,500.50 ج.م');
      expect(plain(kwd.money(const Money(1125))), 'KWD 1.125');
    });

    test('editable round-trips through tryParse', () {
      const f = Format(arabic: true, currency: Currency.egp);
      for (final m in [
        const Money(100000),
        const Money(1250),
        const Money(5),
      ]) {
        expect(Money.tryParse(f.editable(m.toDouble())), m);
      }
      expect(f.editable(0), '');
    });
  });
}
