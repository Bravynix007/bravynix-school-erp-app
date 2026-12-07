import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_adjust_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fees.dart';
import '../../helpers/mocks.dart';

const _refused = ApiFailure(statusCode: 422, code: 'DISCOUNT_EXCEEDS_TOTAL', message: 'x');

void main() {
  late MockFeesRepository repository;
  setUp(() => repository = MockFeesRepository());

  FeeAdjustBloc build() => FeeAdjustBloc(repository, feeAccount);

  group('FeeAdjustBloc', () {
    blocTest<FeeAdjustBloc, FeeAdjustState>(
      'sets the concession from what was typed, as the two-decimal amount the API takes',
      build: build,
      setUp: () => when(
        () => repository.setConcession(feeAccount, amount: '1500.50', note: 'Sibling'),
      ).thenAnswer((_) async => feeAccount),
      act: (bloc) => bloc.add(const FeeConcessionSaved('1500.5', note: 'Sibling')),
      expect: () => [const FeeAdjusting(step: FeeAdjustStep.saving), const FeeAdjusted(feeAccount)],
    );

    blocTest<FeeAdjustBloc, FeeAdjustState>(
      'reverts the concession, with the reverting step on its way',
      build: build,
      setUp: () => when(() => repository.revertConcession(feeAccount)).thenAnswer((_) async => feeAccount),
      act: (bloc) => bloc.add(const FeeConcessionReverted()),
      expect: () => [const FeeAdjusting(step: FeeAdjustStep.reverting), const FeeAdjusted(feeAccount)],
    );

    blocTest<FeeAdjustBloc, FeeAdjustState>(
      'sets the discount of one category',
      build: build,
      setUp: () =>
          when(() => repository.setLineDiscount(feeAccount, 'k1', '250.00')).thenAnswer((_) async => feeAccount),
      act: (bloc) => bloc.add(const FeeLineDiscountSaved('k1', '250')),
      expect: () => [const FeeAdjusting(step: FeeAdjustStep.saving), const FeeAdjusted(feeAccount)],
    );

    blocTest<FeeAdjustBloc, FeeAdjustState>(
      'sets every instalment',
      build: build,
      setUp: () => when(
        () => repository.setInstalments(feeAccount, ['10000.00', '28000.00']),
      ).thenAnswer((_) async => feeAccount),
      act: (bloc) => bloc.add(const FeeInstalmentsSaved(['10000', '28000'])),
      expect: () => [const FeeAdjusting(step: FeeAdjustStep.saving), const FeeAdjusted(feeAccount)],
    );

    blocTest<FeeAdjustBloc, FeeAdjustState>(
      'keeps the sheet open with the refusal, and lets the person try again',
      build: build,
      setUp: () {
        var attempts = 0;
        when(() => repository.setLineDiscount(feeAccount, 'k1', '99999.00')).thenAnswer((_) async {
          if (++attempts == 1) throw _refused;
          return feeAccount;
        });
      },
      act: (bloc) async {
        bloc.add(const FeeLineDiscountSaved('k1', '99999'));
        await pumpEventQueue();
        bloc.add(const FeeLineDiscountSaved('k1', '99999'));
      },
      expect: () => [
        const FeeAdjusting(step: FeeAdjustStep.saving),
        const FeeAdjusting(failure: _refused),
        const FeeAdjusting(step: FeeAdjustStep.saving),
        const FeeAdjusted(feeAccount),
      ],
    );

    test('sends one change at a time, whatever is tapped meanwhile', () async {
      final slow = Completer<void>();
      when(() => repository.revertConcession(feeAccount)).thenAnswer((_) async {
        await slow.future;
        return feeAccount;
      });
      final bloc = build()
        ..add(const FeeConcessionReverted())
        ..add(const FeeConcessionReverted());
      await pumpEventQueue();
      slow.complete();
      await pumpEventQueue();
      verify(() => repository.revertConcession(feeAccount)).called(1);
      await bloc.close();
    });
  });
}
