import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formatters.parseDay', () {
    test('reads the API day as a local date, and nothing else', () {
      expect(Formatters.parseDay('2026-11-17'), DateTime(2026, 11, 17));
      expect(Formatters.parseDay('2026-11-17')!.isUtc, isFalse);
      for (final bad in ['17-11-2026', '2026-11-17T00:00:00Z', '2026-1-7', '', 'x']) {
        expect(Formatters.parseDay(bad), isNull, reason: bad);
      }
    });
  });

  group('Formatters.schoolDay', () {
    test('is the day in India, which is already tomorrow late in the evening UTC', () {
      expect(Formatters.schoolDay(DateTime.utc(2026, 10, 23, 12)), '2026-10-23');
      expect(Formatters.schoolDay(DateTime.utc(2026, 10, 23, 18, 29)), '2026-10-23');
      expect(Formatters.schoolDay(DateTime.utc(2026, 10, 23, 18, 30)), '2026-10-24');
      expect(Formatters.schoolDay(DateTime.utc(2026, 12, 31, 20)), '2027-01-01');
    });
  });

  group('Formatters.fileSize', () {
    test('says bytes, then whole kilobytes, then megabytes with one decimal', () {
      expect(Formatters.fileSize(0), '0 B');
      expect(Formatters.fileSize(912), '912 B');
      expect(Formatters.fileSize(1023), '1023 B');
      expect(Formatters.fileSize(1024), '1 KB');
      expect(Formatters.fileSize(421888), '412 KB');
      expect(Formatters.fileSize(1040000), '1016 KB');
      expect(Formatters.fileSize(1258291), '1.2 MB');
      expect(Formatters.fileSize(5242880), '5.0 MB');
    });
  });

  group('Formatters.count', () {
    const cases = {0: '0', 86: '86', 1240: '1,240', 124500: '1,24,500', 12345678: '1,23,45,678', -1240: '-1,240'};
    cases.forEach((input, expected) {
      test('$input → $expected', () => expect(Formatters.count(input), expected));
    });
  });

  group('Formatters.schoolMinuteOfDay', () {
    test('is the minute of the day in IST, whatever the zone of the instant', () {
      expect(Formatters.schoolMinuteOfDay(DateTime.utc(2026, 12, 13, 4, 30)), 10 * 60);
      expect(Formatters.schoolMinuteOfDay(DateTime.utc(2026, 12, 13, 2, 45)), 8 * 60 + 15);
      expect(
        Formatters.schoolMinuteOfDay(DateTime.utc(2026, 12, 13, 18, 29)),
        23 * 60 + 59,
        reason: 'just before midnight',
      );
      expect(Formatters.schoolMinuteOfDay(DateTime.utc(2026, 12, 13, 18, 30)), 0, reason: 'midnight in IST');
    });
  });

  group('Formatters.rupees', () {
    const cases = {
      '1245000.00': '₹12,45,000',
      '320500.99': '₹3,20,500',
      '0.00': '₹0',
      '999': '₹999',
      '12345678.9': '₹1,23,45,678',
      '-94725.00': '-₹94,725',
      '007.10': '₹7',
    };
    cases.forEach((input, expected) {
      test('$input → $expected', () => expect(Formatters.rupees(input), expected));
    });
    test('leaves what is not an amount as it came', () => expect(Formatters.rupees('n/a'), 'n/a'));
  });

  group('Formatters.money', () {
    const cases = {
      '124500.00': '₹1,24,500.00',
      '0.00': '₹0.00',
      '999': '₹999.00',
      '1000.5': '₹1,000.50',
      '12345678.90': '₹1,23,45,678.90',
      '-94725.00': '-₹94,725.00',
      '007.10': '₹7.10',
    };
    cases.forEach((input, expected) {
      test('$input → $expected', () => expect(Formatters.money(input), expected));
    });

    test('keeps digits a double would lose', () {
      expect(Formatters.money('90071992547409.99'), '₹9,00,71,99,25,47,409.99');
    });

    test('returns anything else unchanged', () => expect(Formatters.money('n/a'), 'n/a'));
    test('writes a negative zero as plain zero', () => expect(Formatters.money('-0.00'), '₹0.00'));
  });

  group('dates', () {
    test('a school day has no time zone shift', () => expect(Formatters.schoolDate('2026-10-23'), '23-10-2026'));

    test('a picked day is written as it was picked, padded', () {
      expect(Formatters.isoDay(DateTime(2026, 6)), '2026-06-01');
      expect(Formatters.isoDay(DateTime(2027, 12, 31, 23, 59)), '2027-12-31');
    });

    test('instants show in IST, 24 h', () {
      expect(Formatters.instant(DateTime.utc(2026, 10, 23, 4, 45)), '23-10-2026 10:15');
      // 18:30 UTC is already the next day in India.
      expect(Formatters.instant(DateTime.utc(2026, 10, 23, 18, 30)), '24-10-2026 00:00');
    });
  });
}
