import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/student_fees_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/fees.dart';
import '../../helpers/mocks.dart';

final Uri _link = Uri.parse('https://files.test/r1.pdf');
const _notReady = ApiFailure(statusCode: 409, code: 'FILE_NOT_READY', message: 'x');

void main() {
  late MockFeesRepository repository;
  late MockFileOpening opening;
  late int yearReads;
  setUpAll(() => registerFallbackValue(Uri()));
  setUp(() {
    repository = MockFeesRepository();
    opening = MockFileOpening();
    yearReads = 0;
    when(() => repository.account('p1')).thenAnswer((_) async => feeAccount);
    when(() => opening.open(_link)).thenAnswer((_) async => true);
    when(() => repository.receiptLink('r1')).thenAnswer((_) async => _link);
  });

  StudentFeesBloc build({bool years = true}) => StudentFeesBloc(
    repository,
    opening,
    'p1',
    loadYears: years
        ? () async {
            yearReads++;
            return [currentYear, earlierYear];
          }
        : null,
  );

  const loaded = StudentFeesLoaded(feeAccount, [currentYear, earlierYear], 'y1');

  group('StudentFeesBloc', () {
    blocTest<StudentFeesBloc, StudentFeesState>(
      'reads the current year of the student with the years to choose among',
      build: build,
      act: (bloc) => bloc.add(const StudentFeesRequested()),
      expect: () => [const StudentFeesLoading(), loaded],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'offers no years to a caller who cannot read them',
      build: () => build(years: false),
      act: (bloc) => bloc.add(const StudentFeesRequested()),
      expect: () => [const StudentFeesLoading(), const StudentFeesLoaded(feeAccount, [], 'y1')],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'keeps the year asked for when no structure bills the student in it',
      build: build,
      setUp: () => when(() => repository.account('p1', academicYearId: 'y0')).thenAnswer((_) async => null),
      act: (bloc) => bloc.add(const StudentFeesYearChosen('y0')),
      expect: () => [
        const StudentFeesLoading(),
        const StudentFeesLoaded(null, [currentYear, earlierYear], 'y0'),
      ],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'shows the current year when none is named and no structure bills the student',
      build: build,
      setUp: () => when(() => repository.account('p1')).thenAnswer((_) async => null),
      act: (bloc) => bloc.add(const StudentFeesRequested()),
      expect: () => [
        const StudentFeesLoading(),
        const StudentFeesLoaded(null, [currentYear, earlierYear], 'y1'),
      ],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'reads the years once, and the account again for each year chosen',
      build: build,
      setUp: () => when(() => repository.account('p1', academicYearId: 'y0')).thenAnswer((_) async => feeAccount),
      act: (bloc) async {
        bloc.add(const StudentFeesRequested());
        await bloc.stream.firstWhere((state) => state is StudentFeesLoaded);
        bloc.add(const StudentFeesYearChosen('y0'));
      },
      verify: (_) {
        expect(yearReads, 1);
        verify(() => repository.account('p1', academicYearId: 'y0')).called(1);
      },
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'keeps the failure, and Try again reads again',
      build: build,
      setUp: () => when(() => repository.account('p1')).thenThrow(const ApiFailure.network()),
      act: (bloc) async {
        bloc.add(const StudentFeesRequested());
        await bloc.stream.firstWhere((state) => state is StudentFeesFailed);
        when(() => repository.account('p1')).thenAnswer((_) async => feeAccount);
        bloc.add(const StudentFeesRequested());
      },
      expect: () => [
        const StudentFeesLoading(),
        const StudentFeesFailed(ApiFailure.network()),
        const StudentFeesLoading(),
        loaded,
      ],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'fails when the years cannot be read',
      build: () => StudentFeesBloc(
        repository,
        opening,
        'p1',
        loadYears: () async => throw const ApiFailure.network(),
      ),
      act: (bloc) => bloc.add(const StudentFeesRequested()),
      expect: () => [const StudentFeesLoading(), const StudentFeesFailed(ApiFailure.network())],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'tells a teacher the tab is not theirs',
      build: () => build(years: false),
      setUp: () => when(
        () => repository.account('p1'),
      ).thenThrow(const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
      act: (bloc) => bloc.add(const StudentFeesRequested()),
      expect: () => [
        const StudentFeesLoading(),
        const StudentFeesFailed(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
      ],
    );

    test('drops the answer to a year that was replaced by a later choice', () async {
      final slow = Completer<FeeAccount?>();
      when(() => repository.account('p1', academicYearId: 'y0')).thenAnswer((_) => slow.future);
      when(() => repository.account('p1', academicYearId: 'y1')).thenAnswer((_) async => feeAccount);
      final bloc = build();
      final states = <StudentFeesState>[];
      final subscription = bloc.stream.listen(states.add);
      bloc
        ..add(const StudentFeesYearChosen('y0'))
        ..add(const StudentFeesYearChosen('y1'));
      await pumpEventQueue();
      slow.complete(null);
      await pumpEventQueue();
      expect(states.last, loaded);
      expect(states.whereType<StudentFeesLoaded>(), [loaded]);
      await subscription.cancel();
      await bloc.close();
    });
  });

  group('after a change in a Modify Fees sheet', () {
    const changed = FeeAccount(
      id: 'a1',
      version: 5,
      academicYearId: 'y1',
      summary: FeeAccountSummary(
        totalPayableAmount: '37000.00',
        paidAmount: '20000.00',
        balanceAmount: '17000.00',
        paymentStatus: FeePaymentStatus.partiallyPaid,
      ),
      breakdown: FeeBreakdown(
        lines: [],
        baseAmount: '42000.00',
        categoryDiscountAmount: '2500.00',
        additionalConcessionAmount: '2500.00',
      ),
      instalments: [],
      receipts: [],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'shows the account the server answered, with the years kept, and reads nothing again',
      build: build,
      seed: () => loaded,
      act: (bloc) => bloc.add(const StudentFeesAccountChanged(changed)),
      expect: () => [
        const StudentFeesLoaded(changed, [currentYear, earlierYear], 'y1'),
      ],
      verify: (_) => verifyNever(() => repository.account(any(), academicYearId: any(named: 'academicYearId'))),
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'ignores a change that arrives while no account is shown',
      build: build,
      act: (bloc) => bloc.add(const StudentFeesAccountChanged(changed)),
      expect: () => <StudentFeesState>[],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'reads the year shown again when someone else changed the fees',
      build: build,
      setUp: () => when(() => repository.account('p1', academicYearId: 'y0')).thenAnswer((_) async => feeAccount),
      seed: () => const StudentFeesLoaded(feeAccount, [currentYear, earlierYear], 'y0'),
      act: (bloc) => bloc.add(const StudentFeesRefreshed()),
      expect: () => [
        const StudentFeesLoading(),
        const StudentFeesLoaded(feeAccount, [currentYear, earlierYear], 'y1'),
      ],
      verify: (_) => verify(() => repository.account('p1', academicYearId: 'y0')).called(1),
    );
  });

  test('puts a receipt link answered after a Modify Fees change on the account as it now stands', () async {
    final slow = Completer<Uri>();
    when(() => repository.receiptLink('r1')).thenAnswer((_) => slow.future);
    final bloc = build()..add(const StudentFeesRequested());
    await bloc.stream.firstWhere((state) => state is StudentFeesLoaded);
    bloc.add(const StudentFeesReceiptOpened('r1'));
    await pumpEventQueue();
    const changed = FeeAccount(
      id: 'a1',
      version: 5,
      academicYearId: 'y1',
      summary: FeeAccountSummary(
        totalPayableAmount: '37000.00',
        paidAmount: '20000.00',
        balanceAmount: '17000.00',
        paymentStatus: FeePaymentStatus.partiallyPaid,
      ),
      breakdown: FeeBreakdown(
        lines: [],
        baseAmount: '42000.00',
        categoryDiscountAmount: '2500.00',
        additionalConcessionAmount: '2500.00',
      ),
      instalments: [],
      receipts: [],
    );
    bloc.add(const StudentFeesAccountChanged(changed));
    await pumpEventQueue();
    slow.complete(_link);
    await pumpEventQueue();
    final shown = bloc.state as StudentFeesLoaded;
    expect(shown.account, changed);
    expect(shown.opening, isNull);
    await bloc.close();
  });

  test('keeps the account as it now stands when the receipt link, asked for before a Modify Fees change, is refused after it', () async {
    final slow = Completer<Uri>();
    when(() => repository.receiptLink('r1')).thenAnswer((_) => slow.future);
    final bloc = build()..add(const StudentFeesRequested());
    await bloc.stream.firstWhere((state) => state is StudentFeesLoaded);
    bloc.add(const StudentFeesReceiptOpened('r1'));
    await pumpEventQueue();
    const changed = FeeAccount(
      id: 'a1',
      version: 5,
      academicYearId: 'y1',
      summary: FeeAccountSummary(
        totalPayableAmount: '37000.00',
        paidAmount: '20000.00',
        balanceAmount: '17000.00',
        paymentStatus: FeePaymentStatus.partiallyPaid,
      ),
      breakdown: FeeBreakdown(
        lines: [],
        baseAmount: '42000.00',
        categoryDiscountAmount: '2500.00',
        additionalConcessionAmount: '2500.00',
      ),
      instalments: [],
      receipts: [],
    );
    bloc.add(const StudentFeesAccountChanged(changed));
    await pumpEventQueue();
    slow.completeError(_notReady);
    await pumpEventQueue();
    final shown = bloc.state as StudentFeesLoaded;
    expect(shown.account, changed);
    expect(shown.opening, isNull);
    expect(shown.receiptFailure, _notReady);
    await bloc.close();
  });

  group('opening a receipt', () {
    blocTest<StudentFeesBloc, StudentFeesState>(
      'asks for the link and hands it to the phone',
      build: build,
      seed: () => loaded,
      act: (bloc) => bloc.add(const StudentFeesReceiptOpened('r1')),
      expect: () => [loaded.copyWith(opening: () => 'r1'), loaded],
      verify: (_) => verify(() => opening.open(_link)).called(1),
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'says when the phone has nothing to open it with',
      build: build,
      seed: () => loaded,
      setUp: () => when(() => opening.open(_link)).thenAnswer((_) async => false),
      act: (bloc) => bloc.add(const StudentFeesReceiptOpened('r1')),
      expect: () => [loaded.copyWith(opening: () => 'r1'), loaded.copyWith(phoneRefused: true)],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'says why the link was refused, and opens nothing',
      build: build,
      seed: () => loaded,
      setUp: () => when(() => repository.receiptLink('r1')).thenThrow(_notReady),
      act: (bloc) => bloc.add(const StudentFeesReceiptOpened('r1')),
      expect: () => [loaded.copyWith(opening: () => 'r1'), loaded.copyWith(receiptFailure: () => _notReady)],
      verify: (_) => verifyNever(() => opening.open(any())),
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'forgets the last refusal when another receipt is tried',
      build: build,
      seed: () => loaded.copyWith(receiptFailure: () => _notReady, phoneRefused: true),
      act: (bloc) => bloc.add(const StudentFeesReceiptOpened('r1')),
      expect: () => [loaded.copyWith(opening: () => 'r1'), loaded],
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'asks for one link at a time',
      build: build,
      seed: () => loaded.copyWith(opening: () => 'r2'),
      act: (bloc) => bloc.add(const StudentFeesReceiptOpened('r1')),
      expect: () => <StudentFeesState>[],
      verify: (_) => verifyNever(() => repository.receiptLink(any())),
    );

    blocTest<StudentFeesBloc, StudentFeesState>(
      'does nothing before the tab is read',
      build: build,
      act: (bloc) => bloc.add(const StudentFeesReceiptOpened('r1')),
      expect: () => <StudentFeesState>[],
    );

    test('does not show a link answered after another year was chosen', () async {
      final link = Completer<Uri>();
      when(() => repository.receiptLink('r1')).thenAnswer((_) => link.future);
      when(() => repository.account('p1', academicYearId: 'y0')).thenAnswer((_) async => null);
      final bloc = build()..add(const StudentFeesRequested());
      await pumpEventQueue();
      bloc.add(const StudentFeesReceiptOpened('r1'));
      await pumpEventQueue();
      bloc.add(const StudentFeesYearChosen('y0'));
      await pumpEventQueue();
      link.completeError(_notReady);
      await pumpEventQueue();
      expect(bloc.state, const StudentFeesLoaded(null, [currentYear, earlierYear], 'y0'));
      await bloc.close();
    });
  });
}
