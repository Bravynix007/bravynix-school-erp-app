import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_adjust.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fees.dart';

void main() {
  // Asha's account: ₹42,000 base, ₹2,500 of category discounts (so ₹39,500 to share), ₹1,500 additional discount and
  // ₹38,000 payable, in three instalments of 19,000, 9,500 and 9,500.
  group('the additional discount', () {
    test('can be at most what the categories leave to pay', () {
      expect(maxConcessionPaise(feeAccount), 3950000);
      expect(checkConcession(feeAccount, '39500'), isNull);
      expect(checkConcession(feeAccount, '39500.01'), FeeAdjustProblem.exceedsTotal);
    });

    test('can be nothing, which takes it off', () {
      expect(checkConcession(feeAccount, '0'), isNull);
      expect(checkConcession(feeAccount, '0.00'), isNull);
    });

    test('is refused when it is not an amount', () {
      for (final typed in ['', '  ', 'abc', '-5', '12.345', '1,000', '1.2.3']) {
        expect(checkConcession(feeAccount, typed), FeeAdjustProblem.invalidAmount, reason: '"$typed"');
      }
    });

    test('gives the Total Payable it leaves, in whole paise', () {
      expect(newTotalPaise(feeAccount, '1500'), 3800000);
      expect(newTotalPaise(feeAccount, '1500.5'), 3799950);
      expect(newTotalPaise(feeAccount, '40000'), -50000);
      expect(newTotalPaise(feeAccount, 'x'), isNull);
    });
  });

  group('the discount for one category', () {
    final tuition = feeAccount.breakdown.lines.first;

    test('can be at most what the category costs after the structure discount', () {
      expect(maxLineDiscountPaise(tuition), 2800000);
      expect(checkLineDiscount(tuition, '28000'), isNull);
      expect(checkLineDiscount(tuition, '28000.01'), FeeAdjustProblem.exceedsTotal);
      expect(checkLineDiscount(tuition, '0'), isNull);
      expect(checkLineDiscount(tuition, 'x'), FeeAdjustProblem.invalidAmount);
    });
  });

  group('the instalments', () {
    test('add up when they come to the Total Payable', () {
      final check = checkInstalments(feeAccount, ['19000', '9500.00', '9500']);
      expect(check.addsUp, isTrue);
      expect(check.differencePaise, 0);
    });

    test('say how much is left to share, or how much is over', () {
      expect(checkInstalments(feeAccount, ['19000', '9500', '9000']).differencePaise, 50000);
      expect(checkInstalments(feeAccount, ['19000', '9500', '10000']).differencePaise, -50000);
      expect(checkInstalments(feeAccount, ['19000', '9500', '9000']).addsUp, isFalse);
    });

    test('allow an instalment of nothing, which reads as paid', () {
      expect(checkInstalments(feeAccount, ['38000', '0', '0.00']).addsUp, isTrue);
    });

    test('name the fields that are not amounts, and do not add up while there is one', () {
      final check = checkInstalments(feeAccount, ['19000', '', 'x']);
      expect(check.invalid, {1, 2});
      expect(check.addsUp, isFalse);
    });

    test('are written the way the API takes them', () {
      expect(apiAmount('2000'), '2000.00');
      expect(apiAmount('2000.5'), '2000.50');
      expect(apiAmount('0'), '0.00');
    });
  });

  test('an account of no instalments adds up to nothing', () {
    final account = FeeAccount(
      id: feeAccount.id,
      version: 1,
      academicYearId: 'y1',
      summary: const FeeAccountSummary(
        totalPayableAmount: '0.00',
        paidAmount: '0.00',
        balanceAmount: '0.00',
        paymentStatus: FeePaymentStatus.notPaid,
      ),
      breakdown: feeAccount.breakdown,
      instalments: const [],
      receipts: const [],
    );
    expect(checkInstalments(account, const []).addsUp, isTrue);
  });
}
