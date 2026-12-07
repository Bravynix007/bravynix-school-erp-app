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
  });
}

typedef FeeSummaryPageAnswer = FeeSummaryPage Function(int page);
