import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fees.dart';

/// Recording a payment (FEE-12): what the sheet checks before it asks, and the request it builds.
void main() {
  // The account owes 18000.00.
  Map<FeePaymentField, FeePaymentProblem> check({
    String amount = '5000',
    String paidDate = '2026-12-06',
    String today = '2026-12-06',
    FeePaymentMode mode = FeePaymentMode.cash,
    String reference = '',
  }) => checkPayment(feeAccount, amount: amount, paidDate: paidDate, today: today, mode: mode, reference: reference);

  group('checkPayment', () {
    test('accepts an amount up to the balance, paid today, in cash without a reference', () {
      expect(check(), isEmpty);
      expect(check(amount: '18000'), isEmpty);
      expect(check(amount: '0.01'), isEmpty);
    });

    test('refuses what is not an amount above zero', () {
      for (final amount in ['', 'abc', '0', '0.00', '-5', '10.999']) {
        expect(check(amount: amount), {FeePaymentField.amount: FeePaymentProblem.invalidAmount}, reason: amount);
      }
    });

    test('refuses more than the balance', () {
      expect(check(amount: '18000.01'), {FeePaymentField.amount: FeePaymentProblem.exceedsBalance});
    });

    test('refuses a day that has not come, and takes today and the days before', () {
      expect(check(paidDate: '2026-12-07'), {FeePaymentField.paidDate: FeePaymentProblem.futureDate});
      expect(check(paidDate: '2026-12-05'), isEmpty);
    });

    test('asks for a reference unless it is cash', () {
      for (final mode in [FeePaymentMode.bankTransfer, FeePaymentMode.upi, FeePaymentMode.cheque]) {
        expect(check(mode: mode), {FeePaymentField.reference: FeePaymentProblem.referenceRequired}, reason: '$mode');
        expect(check(mode: mode, reference: '   '), {
          FeePaymentField.reference: FeePaymentProblem.referenceRequired,
        });
        expect(check(mode: mode, reference: 'UTR-1'), isEmpty);
      }
    });

    test('reports every field that is wrong', () {
      expect(check(amount: '0', paidDate: '2027-01-01', mode: FeePaymentMode.upi), {
        FeePaymentField.amount: FeePaymentProblem.invalidAmount,
        FeePaymentField.paidDate: FeePaymentProblem.futureDate,
        FeePaymentField.reference: FeePaymentProblem.referenceRequired,
      });
    });
  });

  group('paymentRequest', () {
    test('writes the amount as the API does and trims the texts', () {
      expect(
        paymentRequest(
          amount: '5000.5',
          paidDate: '2026-12-06',
          mode: FeePaymentMode.upi,
          reference: '  UPI-9  ',
          note: ' at the office ',
          proofFileId: 'f1',
        ),
        const FeePaymentRequest(
          amount: '5000.50',
          paidDate: '2026-12-06',
          mode: FeePaymentMode.upi,
          referenceNo: 'UPI-9',
          note: 'at the office',
          proofFileId: 'f1',
        ),
      );
    });

    test('leaves out a reference and a note that are blank', () {
      final request = paymentRequest(
        amount: '100',
        paidDate: '2026-12-06',
        mode: FeePaymentMode.cash,
        reference: '  ',
        note: '',
      );
      expect(request.referenceNo, isNull);
      expect(request.note, isNull);
      expect(request.proofFileId, isNull);
    });

    test('cash is the only mode that needs no reference, and online is not recorded by hand', () {
      expect(feePaymentNeedsReference(FeePaymentMode.cash), isFalse);
      expect(feePaymentNeedsReference(FeePaymentMode.cheque), isTrue);
      expect(recordableFeePaymentModes, isNot(contains(FeePaymentMode.online)));
    });
  });
}
