import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_payment_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fees.dart';
import '../../helpers/mocks.dart';

const _request = FeePaymentRequest(amount: '5000.00', paidDate: '2026-12-06', mode: FeePaymentMode.cash);
const _other = FeePaymentRequest(amount: '6000.00', paidDate: '2026-12-06', mode: FeePaymentMode.cash);
const _refused = ApiFailure(statusCode: 422, code: 'AMOUNT_EXCEEDS_BALANCE', message: 'x');
final FeeReceipt _receipt = feeAccount.receipts.first;

void main() {
  late MockFeesRepository repository;
  late int keys;
  setUpAll(() {
    registerFallbackValue(feeAccount);
    registerFallbackValue(_request);
    registerFallbackValue(_receipt);
  });
  setUp(() {
    repository = MockFeesRepository();
    keys = 0;
  });

  FeePaymentBloc payer() => FeePaymentBloc(repository, account: feeAccount, newKey: () => 'key-${++keys}');

  group('FeePaymentBloc, recording a payment', () {
    blocTest<FeePaymentBloc, FeePaymentState>(
      'records it on the account with a key and gives the receipt',
      build: payer,
      setUp: () => when(
        () => repository.recordPayment(feeAccount, _request, idempotencyKey: 'key-1'),
      ).thenAnswer((_) async => _receipt),
      act: (bloc) => bloc.add(const FeePaymentSubmitted(_request)),
      expect: () => [const FeePaymentOpen(busy: true), FeePaymentDone(_receipt)],
    );

    blocTest<FeePaymentBloc, FeePaymentState>(
      'says why it was refused and stays open',
      build: payer,
      setUp: () => when(
        () => repository.recordPayment(any(), any(), idempotencyKey: any(named: 'idempotencyKey')),
      ).thenThrow(_refused),
      act: (bloc) => bloc.add(const FeePaymentSubmitted(_request)),
      expect: () => [const FeePaymentOpen(busy: true), const FeePaymentOpen(failure: _refused)],
    );

    test('tries the same payment again with the same key, so the server takes it once', () async {
      when(
        () => repository.recordPayment(any(), any(), idempotencyKey: any(named: 'idempotencyKey')),
      ).thenThrow(const ApiFailure(statusCode: 409, code: 'IDEMPOTENCY_IN_PROGRESS', message: 'x'));
      final bloc = payer()..add(const FeePaymentSubmitted(_request));
      await bloc.stream.firstWhere((state) => state is FeePaymentOpen && !state.busy);
      bloc.add(const FeePaymentSubmitted(_request));
      await bloc.stream.firstWhere((state) => state is FeePaymentOpen && !state.busy);

      verify(() => repository.recordPayment(feeAccount, _request, idempotencyKey: 'key-1')).called(2);
      expect(keys, 1);
      await bloc.close();
    });

    test('gives a payment that was changed another key', () async {
      when(
        () => repository.recordPayment(any(), any(), idempotencyKey: any(named: 'idempotencyKey')),
      ).thenThrow(_refused);
      final bloc = payer()..add(const FeePaymentSubmitted(_request));
      await bloc.stream.firstWhere((state) => state is FeePaymentOpen && !state.busy);
      bloc.add(const FeePaymentSubmitted(_other));
      await bloc.stream.firstWhere((state) => state is FeePaymentOpen && !state.busy);

      verify(() => repository.recordPayment(feeAccount, _request, idempotencyKey: 'key-1')).called(1);
      verify(() => repository.recordPayment(feeAccount, _other, idempotencyKey: 'key-2')).called(1);
      await bloc.close();
    });

    test('takes one step at a time', () async {
      final answer = Completer<FeeReceipt>();
      when(
        () => repository.recordPayment(any(), any(), idempotencyKey: any(named: 'idempotencyKey')),
      ).thenAnswer((_) => answer.future);
      final bloc = payer()..add(const FeePaymentSubmitted(_request));
      await bloc.stream.firstWhere((state) => state is FeePaymentOpen && state.busy);
      bloc.add(const FeePaymentSubmitted(_other));
      await Future<void>.delayed(Duration.zero);
      answer.complete(_receipt);
      await bloc.stream.firstWhere((state) => state is FeePaymentDone);
      await bloc.close();

      verify(() => repository.recordPayment(any(), any(), idempotencyKey: any(named: 'idempotencyKey'))).called(1);
    });

    test('does not cancel a receipt when it is for an account', () async {
      final bloc = payer()..add(const FeeReceiptCancelSubmitted('Wrong student'));
      await Future<void>.delayed(Duration.zero);
      await bloc.close();

      verifyNever(() => repository.cancelReceipt(any(), reason: any(named: 'reason')));
    });
  });

  group('FeePaymentBloc, cancelling a receipt', () {
    FeePaymentBloc canceller() => FeePaymentBloc(repository, receipt: _receipt);

    blocTest<FeePaymentBloc, FeePaymentState>(
      'cancels the receipt for the reason and gives it back',
      build: canceller,
      setUp: () =>
          when(() => repository.cancelReceipt(_receipt, reason: 'Wrong student')).thenAnswer((_) async => _receipt),
      act: (bloc) => bloc.add(const FeeReceiptCancelSubmitted('Wrong student')),
      expect: () => [const FeePaymentOpen(busy: true), FeePaymentDone(_receipt)],
    );

    blocTest<FeePaymentBloc, FeePaymentState>(
      'says why it was refused',
      build: canceller,
      setUp: () => when(() => repository.cancelReceipt(any(), reason: any(named: 'reason'))).thenThrow(
        const ApiFailure(statusCode: 409, code: 'ALREADY_CANCELLED', message: 'x'),
      ),
      act: (bloc) => bloc.add(const FeeReceiptCancelSubmitted('Wrong student')),
      expect: () => [
        const FeePaymentOpen(busy: true),
        const FeePaymentOpen(
          failure: ApiFailure(statusCode: 409, code: 'ALREADY_CANCELLED', message: 'x'),
        ),
      ],
    );

    test('does not record a payment when it is for a receipt', () async {
      final bloc = canceller()..add(const FeePaymentSubmitted(_request));
      await Future<void>.delayed(Duration.zero);
      await bloc.close();

      verifyNever(() => repository.recordPayment(any(), any(), idempotencyKey: any(named: 'idempotencyKey')));
    });
  });

  test('is for an account or a receipt, not both and not neither', () {
    expect(() => FeePaymentBloc(repository), throwsAssertionError);
    expect(() => FeePaymentBloc(repository, account: feeAccount, receipt: _receipt), throwsAssertionError);
  });
}
