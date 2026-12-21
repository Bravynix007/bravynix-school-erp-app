import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:flutter_test/flutter_test.dart';

FeeSummary _summary(String total, String paid, String pending) =>
    FeeSummary(studentCount: 3, totalFeesAmount: total, paidAmount: paid, pendingAmount: pending, owingStudentCount: 1);

void main() {
  group('collectedPercent', () {
    test('is what is paid of the total fees', () {
      expect(_summary('76000.00', '19000.00', '57000.00').collectedPercent, 25);
      expect(_summary('1830000.00', '1245000.00', '585000.00').collectedPercent, closeTo(68.03, 0.01));
    });
    test('works on paise, so no cent is lost to a float', () {
      expect(_summary('0.30', '0.10', '0.20').collectedPercent, closeTo(33.33, 0.01));
    });
    test('is null while nothing is billed', () => expect(_summary('0.00', '0.00', '0.00').collectedPercent, isNull));
  });

  group('shownPercent', () {
    test('is never 100 while something is pending, nor 0 once something is collected', () {
      expect(_summary('100000.00', '99800.00', '200.00').shownPercent, 99);
      expect(_summary('100000.00', '100.00', '99900.00').shownPercent, 1);
    });
    test('is 100 once all is paid, and 0 when none is', () {
      expect(_summary('100.00', '100.00', '0.00').shownPercent, 100);
      expect(_summary('100.00', '0.00', '100.00').shownPercent, 0);
    });
  });
}
