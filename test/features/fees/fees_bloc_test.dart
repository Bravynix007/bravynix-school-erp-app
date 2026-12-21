import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fees_bloc.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fees.dart';
import '../../helpers/mocks.dart';

const _class = StudentFilter(classId: 'c1');
const _failure = ApiFailure(statusCode: 409, code: 'FEE_STRUCTURE_IN_USE', message: 'x');

void main() {
  late MockFeesRepository repository;
  setUp(() => repository = MockFeesRepository());

  FeesBloc build() => FeesBloc(repository, 'i1');

  void answers({FeeStructure? structure = feeStructure, FeeSummaryPageAnswer? page}) {
    when(
      () => repository.structure(
        institutionId: 'i1',
        classId: any(named: 'classId'),
        sectionId: any(named: 'sectionId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    ).thenAnswer((_) async => structure);
    when(
      () => repository.summary(
        institutionId: 'i1',
        classId: any(named: 'classId'),
        sectionId: any(named: 'sectionId'),
        academicYearId: any(named: 'academicYearId'),
        paymentStatus: any(named: 'paymentStatus'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((invocation) async => page?.call(invocation.namedArguments[#page]! as int) ?? feePage());
  }

  group('FeesBloc', () {
    test('waits for a class, because the fee endpoints want one', () {
      expect(build().state, const FeesChooseClass());
    });

    blocTest<FeesBloc, FeesState>(
      'reads the structure and the tiles of the class chosen, with the year and section chosen',
      build: build,
      setUp: answers,
      act: (bloc) => bloc.add(const FeesFiltered(StudentFilter(academicYearId: 'y1', classId: 'c1', sectionId: 'e1'))),
      expect: () => [
        const FeesLoading(),
        const FeesLoaded(
          StudentFilter(academicYearId: 'y1', classId: 'c1', sectionId: 'e1'),
          feeStructure,
          feeSummary,
          [ashaFees, balaFees],
        ),
      ],
      verify: (_) {
        verify(
          () => repository.structure(institutionId: 'i1', classId: 'c1', sectionId: 'e1', academicYearId: 'y1'),
        ).called(1);
        verify(
          () => repository.summary(institutionId: 'i1', classId: 'c1', sectionId: 'e1', academicYearId: 'y1'),
        ).called(1);
      },
    );

    blocTest<FeesBloc, FeesState>(
      'loads a class with no structure, which the screen says',
      build: build,
      setUp: () => answers(structure: null),
      act: (bloc) => bloc.add(const FeesFiltered(_class)),
      expect: () => [
        const FeesLoading(),
        const FeesLoaded(_class, null, feeSummary, [ashaFees, balaFees]),
      ],
    );

    blocTest<FeesBloc, FeesState>(
      'goes back to asking for a class when the class is cleared',
      build: build,
      setUp: answers,
      act: (bloc) async {
        bloc.add(const FeesFiltered(_class));
        await bloc.stream.firstWhere((state) => state is FeesLoaded);
        bloc.add(const FeesFiltered(StudentFilter()));
      },
      skip: 2,
      expect: () => [const FeesChooseClass()],
    );

    blocTest<FeesBloc, FeesState>(
      'keeps the failure for the screen, and Try again reads the same class again',
      build: build,
      setUp: () {
        when(
          () => repository.structure(
            institutionId: 'i1',
            classId: any(named: 'classId'),
            sectionId: any(named: 'sectionId'),
            academicYearId: any(named: 'academicYearId'),
          ),
        ).thenThrow(const ApiFailure.network());
      },
      act: (bloc) async {
        bloc.add(const FeesFiltered(_class));
        await bloc.stream.firstWhere((state) => state is FeesFailed);
        answers();
        bloc.add(const FeesRefreshed());
      },
      expect: () => [
        const FeesLoading(),
        const FeesFailed(ApiFailure.network()),
        const FeesLoading(),
        const FeesLoaded(_class, feeStructure, feeSummary, [ashaFees, balaFees]),
      ],
    );

    test('drops the failure of an earlier class when a later one has been chosen', () async {
      final slow = Completer<FeeStructure?>();
      answers();
      when(
        () => repository.structure(
          institutionId: 'i1',
          classId: 'c1',
          sectionId: any(named: 'sectionId'),
          academicYearId: any(named: 'academicYearId'),
        ),
      ).thenAnswer((_) => slow.future);
      final bloc = build();
      final states = <FeesState>[];
      final subscription = bloc.stream.listen(states.add);
      bloc
        ..add(const FeesFiltered(_class))
        ..add(const FeesFiltered(StudentFilter(classId: 'c2')));
      await pumpEventQueue();
      slow.completeError(const ApiFailure.network());
      await pumpEventQueue();
      expect(states.whereType<FeesFailed>(), isEmpty);
      expect(states.last, isA<FeesLoaded>());
      await subscription.cancel();
      await bloc.close();
    });

    test('keeps what a later read made when a delete that was refused answers after it', () async {
      final slow = Completer<void>();
      answers();
      when(() => repository.deactivate(any())).thenAnswer((_) => slow.future);
      final bloc = build()..add(const FeesFiltered(_class));
      await bloc.stream.firstWhere((state) => state is FeesLoaded);
      bloc.add(const FeesStructureDeactivated());
      await pumpEventQueue();
      expect((bloc.state as FeesLoaded).deleting, isTrue);
      // An Add saved meanwhile reads the class again.
      bloc.add(const FeesFiltered(StudentFilter(classId: 'c2')));
      await pumpEventQueue();
      final shown = bloc.state;
      slow.completeError(_failure);
      await pumpEventQueue();
      expect(bloc.state, shown);
      expect((bloc.state as FeesLoaded).deleteFailure, isNull);
      await bloc.close();
    });

    blocTest<FeesBloc, FeesState>(
      'reads the next page when asked, and adds its students to the list',
      build: build,
      setUp: () => answers(
        page: (page) => page == 1
            ? feePage(students: [ashaFees], totalPages: 2)
            : feePage(students: [balaFees], page: 2, totalPages: 2),
      ),
      act: (bloc) async {
        bloc.add(const FeesFiltered(_class));
        await bloc.stream.firstWhere((state) => state is FeesLoaded);
        bloc.add(const FeesMoreRequested());
      },
      skip: 2,
      expect: () => [
        isA<FeesLoaded>().having((state) => state.loadingMore, 'loadingMore', true),
        isA<FeesLoaded>()
            .having((state) => state.students, 'students', [ashaFees, balaFees])
            .having((state) => state.page, 'page', 2)
            .having((state) => state.hasMore, 'hasMore', false)
            .having((state) => state.loadingMore, 'loadingMore', false),
      ],
    );

    blocTest<FeesBloc, FeesState>(
      'keeps the students read and says why when the next page fails, and tries again on request',
      build: build,
      setUp: () => answers(
        page: (page) => page == 1 ? feePage(students: [ashaFees], totalPages: 2) : throw const ApiFailure.network(),
      ),
      act: (bloc) async {
        bloc.add(const FeesFiltered(_class));
        await bloc.stream.firstWhere((state) => state is FeesLoaded);
        bloc.add(const FeesMoreRequested());
      },
      skip: 2,
      expect: () => [
        isA<FeesLoaded>().having((state) => state.loadingMore, 'loadingMore', true),
        isA<FeesLoaded>()
            .having((state) => state.students, 'students', [ashaFees])
            .having((state) => state.moreFailure, 'moreFailure', const ApiFailure.network())
            .having((state) => state.hasMore, 'hasMore', true),
      ],
    );

    blocTest<FeesBloc, FeesState>(
      'does not ask for another page when there is none',
      build: build,
      setUp: answers,
      act: (bloc) async {
        bloc.add(const FeesFiltered(_class));
        await bloc.stream.firstWhere((state) => state is FeesLoaded);
        bloc.add(const FeesMoreRequested());
      },
      skip: 2,
      expect: () => <FeesState>[],
    );

    blocTest<FeesBloc, FeesState>(
      'deletes the structure, then reads the class again and says it is done',
      build: build,
      setUp: () {
        answers();
        when(() => repository.deactivate('f1')).thenAnswer((_) async {
          answers(structure: null);
        });
      },
      act: (bloc) async {
        bloc.add(const FeesFiltered(_class));
        await bloc.stream.firstWhere((state) => state is FeesLoaded);
        bloc.add(const FeesStructureDeactivated());
      },
      skip: 2,
      expect: () => [
        isA<FeesLoaded>().having((state) => state.deleting, 'deleting', true),
        const FeesLoading(),
        const FeesLoaded(_class, null, feeSummary, [ashaFees, balaFees]),
        const FeesLoaded(_class, null, feeSummary, [ashaFees, balaFees], deactivated: true),
      ],
      verify: (_) => verify(() => repository.deactivate('f1')).called(1),
    );

    blocTest<FeesBloc, FeesState>(
      'keeps the card and says why when the delete is refused',
      build: build,
      setUp: () {
        answers();
        when(() => repository.deactivate('f1')).thenThrow(_failure);
      },
      act: (bloc) async {
        bloc.add(const FeesFiltered(_class));
        await bloc.stream.firstWhere((state) => state is FeesLoaded);
        bloc.add(const FeesStructureDeactivated());
      },
      skip: 2,
      expect: () => [
        isA<FeesLoaded>().having((state) => state.deleting, 'deleting', true),
        const FeesLoaded(_class, feeStructure, feeSummary, [ashaFees, balaFees], deleteFailure: _failure),
      ],
    );

    blocTest<FeesBloc, FeesState>(
      'drops the answer to a class that is no longer the one chosen',
      build: build,
      setUp: () {
        answers();
        when(
          () => repository.structure(institutionId: 'i1', classId: 'c1'),
        ).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return feeStructure;
        });
        when(
          () => repository.structure(institutionId: 'i1', classId: 'c2'),
        ).thenAnswer((_) async => sectionFeeStructure);
      },
      act: (bloc) {
        bloc
          ..add(const FeesFiltered(_class))
          ..add(const FeesFiltered(StudentFilter(classId: 'c2')));
      },
      wait: const Duration(milliseconds: 60),
      expect: () => [
        const FeesLoading(),
        const FeesLoaded(StudentFilter(classId: 'c2'), sectionFeeStructure, feeSummary, [ashaFees, balaFees]),
      ],
    );

    group('status chips', () {
      const partial = FeePaymentStatus.partiallyPaid;

      void answersFor(FeePaymentStatus status, {Future<FeeSummaryPage> Function()? answer}) => when(
        () => repository.summary(
          institutionId: 'i1',
          classId: any(named: 'classId'),
          sectionId: any(named: 'sectionId'),
          academicYearId: any(named: 'academicYearId'),
          paymentStatus: status,
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) => (answer ?? () async => feePage(students: [ashaFees]))());

      Future<void> loaded(FeesBloc bloc) async {
        bloc.add(const FeesFiltered(_class));
        await bloc.stream.firstWhere((state) => state is FeesLoaded);
      }

      Future<void> settled(FeesBloc bloc) =>
          bloc.stream.firstWhere((state) => state is FeesLoaded && !state.changingStatus);

      blocTest<FeesBloc, FeesState>(
        'reads the list for the status, keeping the structure and the tiles on screen meanwhile',
        build: build,
        setUp: () {
          answers();
          answersFor(partial);
        },
        act: (bloc) async {
          await loaded(bloc);
          bloc.add(const FeesStatusChosen(partial));
        },
        skip: 2,
        expect: () => [
          isA<FeesLoaded>()
              .having((state) => state.status, 'status', partial)
              .having((state) => state.changingStatus, 'changingStatus', true)
              .having((state) => state.students, 'students', [ashaFees, balaFees])
              .having((state) => state.structure, 'structure', feeStructure),
          isA<FeesLoaded>()
              .having((state) => state.status, 'status', partial)
              .having((state) => state.changingStatus, 'changingStatus', false)
              .having((state) => state.students, 'students', [ashaFees])
              .having((state) => state.page, 'page', 1)
              .having((state) => state.structure, 'structure', feeStructure),
        ],
      );

      blocTest<FeesBloc, FeesState>(
        'goes back to every student on All',
        build: build,
        setUp: () {
          answers();
          answersFor(partial);
        },
        act: (bloc) async {
          await loaded(bloc);
          bloc.add(const FeesStatusChosen(partial));
          await settled(bloc);
          bloc.add(const FeesStatusChosen(null));
        },
        skip: 4,
        expect: () => [
          isA<FeesLoaded>()
              .having((state) => state.status, 'status', isNull)
              .having((state) => state.changingStatus, 'changingStatus', true),
          isA<FeesLoaded>().having((state) => state.status, 'status', isNull).having(
            (state) => state.students,
            'students',
            [ashaFees, balaFees],
          ),
        ],
      );

      blocTest<FeesBloc, FeesState>(
        'does nothing for the status already chosen',
        build: build,
        setUp: answers,
        act: (bloc) async {
          await loaded(bloc);
          bloc.add(const FeesStatusChosen(null));
        },
        skip: 2,
        expect: () => <FeesState>[],
      );

      blocTest<FeesBloc, FeesState>(
        'keeps the list and the chip of before, and says why, when the read fails',
        build: build,
        setUp: () {
          answers();
          answersFor(partial, answer: () async => throw const ApiFailure.network());
        },
        act: (bloc) async {
          await loaded(bloc);
          bloc.add(const FeesStatusChosen(partial));
        },
        skip: 3,
        expect: () => [
          isA<FeesLoaded>()
              .having((state) => state.status, 'status', isNull)
              .having((state) => state.changingStatus, 'changingStatus', false)
              .having((state) => state.students, 'students', [ashaFees, balaFees])
              .having((state) => state.statusFailure, 'statusFailure', const ApiFailure.network()),
        ],
      );

      test('drops the answer for a status that comes after another chosen since', () async {
        answers();
        final slow = Completer<FeeSummaryPage>();
        answersFor(partial, answer: () => slow.future);
        answersFor(FeePaymentStatus.notPaid, answer: () async => feePage(students: [balaFees]));
        final bloc = build();
        addTearDown(bloc.close);
        await loaded(bloc);
        bloc.add(const FeesStatusChosen(partial));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const FeesStatusChosen(FeePaymentStatus.notPaid));
        await settled(bloc);
        slow.complete(feePage(students: [ashaFees]));
        await Future<void>.delayed(Duration.zero);
        final state = bloc.state as FeesLoaded;
        expect(state.status, FeePaymentStatus.notPaid);
        expect(state.students, [balaFees]);
        expect(state.changingStatus, isFalse);
      });

      for (final fails in [false, true]) {
        test(
          'lets Load more work again after a chip was chosen while a next page was read${fails ? ' and failed' : ''}',
          () async {
            answers(
              page: (page) => page == 1
                  ? feePage(students: [ashaFees], totalPages: 3)
                  : feePage(students: [balaFees], page: 2, totalPages: 3),
            );
            final next = Completer<FeeSummaryPage>();
            when(
              () => repository.summary(
                institutionId: 'i1',
                classId: any(named: 'classId'),
                sectionId: any(named: 'sectionId'),
                academicYearId: any(named: 'academicYearId'),
                paymentStatus: any(named: 'paymentStatus'),
                page: 2,
              ),
            ).thenAnswer((_) => next.future);
            answersFor(
              partial,
              answer: () async =>
                  fails ? throw const ApiFailure.network() : feePage(students: [ashaFees], totalPages: 3),
            );
            final bloc = build();
            addTearDown(bloc.close);
            await loaded(bloc);
            bloc.add(const FeesMoreRequested());
            await Future<void>.delayed(Duration.zero);
            expect((bloc.state as FeesLoaded).loadingMore, isTrue);
            bloc.add(const FeesStatusChosen(partial));
            await settled(bloc);
            next.complete(feePage(students: [balaFees], page: 2, totalPages: 3));
            await Future<void>.delayed(Duration.zero);
            final state = bloc.state as FeesLoaded;
            expect(state.loadingMore, isFalse);
            bloc.add(const FeesMoreRequested());
            await Future<void>.delayed(Duration.zero);
            // The next page is asked for again (and held on the completer above), so the button works.
            verify(
              () => repository.summary(
                institutionId: 'i1',
                classId: 'c1',
                paymentStatus: any(named: 'paymentStatus'),
                page: 2,
              ),
            ).called(2);
          },
        );
      }

      test('asks for the second page of a status, not the third, when More was used before the chip', () async {
        answers(
          page: (page) => feePage(students: [ashaFees], page: page, totalPages: 3),
        );
        answersFor(partial, answer: () async => feePage(students: [ashaFees], totalPages: 3));
        final bloc = build();
        addTearDown(bloc.close);
        await loaded(bloc);
        bloc.add(const FeesMoreRequested());
        await bloc.stream.firstWhere((state) => state is FeesLoaded && state.page == 2 && !state.loadingMore);
        bloc.add(const FeesStatusChosen(partial));
        await settled(bloc);
        expect((bloc.state as FeesLoaded).page, 1);
        bloc.add(const FeesMoreRequested());
        await Future<void>.delayed(Duration.zero);
        verify(
          () => repository.summary(
            institutionId: 'i1',
            classId: 'c1',
            paymentStatus: partial,
            page: 2,
          ),
        ).called(1);
        verifyNever(
          () => repository.summary(
            institutionId: 'i1',
            classId: 'c1',
            paymentStatus: partial,
            page: 3,
          ),
        );
      });

      test('asks for no page while the list of a chosen status is being read', () async {
        answers(
          page: (page) => feePage(students: [ashaFees], page: page, totalPages: 3),
        );
        final reading = Completer<FeeSummaryPage>();
        answersFor(partial, answer: () => reading.future);
        final bloc = build();
        addTearDown(bloc.close);
        await loaded(bloc);
        bloc.add(const FeesStatusChosen(partial));
        await Future<void>.delayed(Duration.zero);
        expect((bloc.state as FeesLoaded).changingStatus, isTrue);
        bloc.add(const FeesMoreRequested());
        await Future<void>.delayed(Duration.zero);
        verifyNever(
          () => repository.summary(
            institutionId: 'i1',
            classId: 'c1',
            paymentStatus: any(named: 'paymentStatus'),
            page: 2,
          ),
        );
        expect((bloc.state as FeesLoaded).loadingMore, isFalse);
        reading.complete(feePage(students: [ashaFees], totalPages: 3));
      });

      blocTest<FeesBloc, FeesState>(
        'is read again with the status when the class is read again, and asked for with it on the next page',
        build: build,
        setUp: () {
          answers();
          answersFor(partial, answer: () async => feePage(students: [ashaFees], totalPages: 2));
        },
        act: (bloc) async {
          await loaded(bloc);
          bloc.add(const FeesStatusChosen(partial));
          await settled(bloc);
          bloc.add(const FeesRefreshed());
          await bloc.stream.firstWhere((state) => state is FeesLoaded);
          bloc.add(const FeesMoreRequested());
        },
        verify: (_) {
          verify(
            () => repository.summary(
              institutionId: 'i1',
              classId: 'c1',
              paymentStatus: partial,
              page: any(named: 'page'),
            ),
          ).called(greaterThanOrEqualTo(3));
        },
      );

      blocTest<FeesBloc, FeesState>(
        'starts again at All in another class',
        build: build,
        setUp: () {
          answers();
          answersFor(partial);
        },
        act: (bloc) async {
          await loaded(bloc);
          bloc.add(const FeesStatusChosen(partial));
          await settled(bloc);
          bloc.add(const FeesFiltered(StudentFilter(classId: 'c2')));
        },
        verify: (bloc) {
          expect((bloc.state as FeesLoaded).status, isNull);
          verify(
            () => repository.summary(
              institutionId: 'i1',
              classId: 'c2',
              page: any(named: 'page'),
            ),
          ).called(1);
        },
      );

      blocTest<FeesBloc, FeesState>(
        'is left alone before a class is read',
        build: build,
        act: (bloc) => bloc.add(const FeesStatusChosen(partial)),
        expect: () => <FeesState>[],
      );
    });
  });
}

typedef FeeSummaryPageAnswer = FeeSummaryPage Function(int page);
