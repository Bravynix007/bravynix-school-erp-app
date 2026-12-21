import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatRupees', () {
    test('groups digits the Indian way', () {
      expect(formatRupees('0'), '₹0.00');
      expect(formatRupees('7'), '₹7.00');
      expect(formatRupees('999.5'), '₹999.50');
      expect(formatRupees('1000'), '₹1,000.00');
      expect(formatRupees('12500.00'), '₹12,500.00');
      expect(formatRupees('124500.00'), '₹1,24,500.00');
      expect(formatRupees('1234567.89'), '₹12,34,567.89');
      expect(formatRupees('123456789.01'), '₹12,34,56,789.01');
    });

    test('keeps the paise exactly as sent, with no rounding', () {
      expect(formatRupees('0.05'), '₹0.05');
      expect(formatRupees('10.1'), '₹10.10');
      expect(formatRupees('9007199254740993.99'), '₹9,00,71,99,25,47,40,993.99', reason: 'beyond what a double holds');
    });

    test('negative amounts, leading zeros and the symbol switch', () {
      expect(formatRupees('-250'), '-₹250.00');
      expect(formatRupees('-1234.5'), '-₹1,234.50');
      expect(formatRupees('-0.00'), '₹0.00');
      expect(formatRupees('00012'), '₹12.00');
      expect(formatRupees('124500', withSymbol: false), '1,24,500.00');
    });

    test('refuses what is not a plain decimal, instead of showing a wrong amount', () {
      for (final bad in ['', 'abc', '1,250.00', '12.345', '1e5', '.5', '₹10', '1.', '--5']) {
        expect(() => formatRupees(bad), throwsFormatException, reason: bad);
      }
    });
  });

  test('isZeroAmount knows zero however it is written, and only zero', () {
    for (final zero in ['0', '0.00', '-0.0', '000.00']) {
      expect(isZeroAmount(zero), isTrue, reason: zero);
    }
    for (final other in ['0.01', '-2500.00', '10']) {
      expect(isZeroAmount(other), isFalse, reason: other);
    }
  });

  test('paiseOf counts whole paise, and refuses what is not a plain decimal', () {
    expect(paiseOf('1250.50'), 125050);
    expect(paiseOf('1250.5'), 125050);
    expect(paiseOf('0.07'), 7);
    expect(paiseOf('9999999999.99'), 999999999999);
    expect(paiseOf('-2.50'), -250);
    for (final bad in ['', '1,250', '12.345', '.5', '1.', 'abc']) {
      expect(paiseOf(bad), isNull, reason: bad);
    }
  });

  test('decimalOfPaise writes the API form, two decimals always', () {
    expect(decimalOfPaise(125050), '1250.50');
    expect(decimalOfPaise(7), '0.07');
    expect(decimalOfPaise(0), '0.00');
    expect(decimalOfPaise(-250), '-2.50');
    expect(decimalOfPaise(paiseOf('30000.10')!), '30000.10');
  });

  group('shownPercentOf', () {
    int? shown(String collected, String pending, double? percent) =>
        shownPercentOf(collected: collected, pending: pending, percent: percent);

    test('rounds to a whole percent', () {
      expect(shown('68.00', '32.00', 68.4), 68);
      expect(shown('68.00', '32.00', 68.5), 69);
    });
    test('is never 100 while something is pending', () => expect(shown('99.80', '0.20', 99.8), 99));
    test('is never 0 once something is collected', () => expect(shown('0.10', '99.90', 0.1), 1));
    test('is 0 when nothing is collected and 100 when nothing is pending', () {
      expect(shown('0.00', '100.00', 0), 0);
      expect(shown('100.00', '0.00', 100), 100);
    });
    test('is null while nothing is billed', () => expect(shown('0.00', '0.00', null), isNull));
  });
}
