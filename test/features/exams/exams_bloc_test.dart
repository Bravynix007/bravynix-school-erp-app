import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_form_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_years_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exams_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/exams.dart';
import '../../helpers/mocks.dart';

const _inUse = ApiFailure(statusCode: 409, code: 'EXAM_IN_USE', message: 'x');
const _duplicate = ApiFailure(statusCode: 409, code: 'DUPLICATE', message: 'x');

void main() {
  late MockExamsRepository repository;
  setUpAll(() => registerFallbackValue(ExamType.midTerm));
  setUp(() => repository = MockExamsRepository());

  group('ExamsBloc', () {
    ExamsBloc build() => ExamsBloc(repository, 'i1');

    blocTest<ExamsBloc, ListState<Exam>>(
      'loads the exams of the current year of its Institution',
      build: build,
      setUp: () => when(() => repository.exams('i1')).thenAnswer((_) async => [termOne, termTwo]),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [
        const ListLoading<Exam>(),
        const ListLoaded<Exam>([termOne, termTwo]),
      ],
      verify: (bloc) => expect(bloc.academicYearId, isNull),
    );

    blocTest<ExamsBloc, ListState<Exam>>(
      'keeps the failure for the screen',
      build: build,
      setUp: () => when(() => repository.exams('i1')).thenThrow(const ApiFailure.network()),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [const ListLoading<Exam>(), const ListFailed<Exam>(ApiFailure.network())],
    );

    blocTest<ExamsBloc, ListState<Exam>>(
      'reads the year that is chosen, and keeps reading it after a change',
      build: build,
      setUp: () => when(() => repository.exams('i1', academicYearId: 'y0')).thenAnswer((_) async => [termOne]),
      act: (bloc) => bloc.add(const ExamYearChosen('y0')),
      expect: () => [
        const ListLoading<Exam>(),
        const ListLoaded<Exam>([termOne]),
      ],
      verify: (bloc) {
        expect(bloc.academicYearId, 'y0');
        verify(() => repository.exams('i1', academicYearId: 'y0')).called(1);
      },
    );

    blocTest<ExamsBloc, ListState<Exam>>(
      'deactivates an exam, then reads the exams again',
      build: build,
      setUp: () {
        var gone = false;
        when(() => repository.exams('i1')).thenAnswer((_) async => gone ? [termOne] : [termOne, termTwo]);
        when(() => repository.deactivate('e2')).thenAnswer((_) async => gone = true);
      },
      act: (bloc) async {
        bloc.add(const ListRequested());
        await bloc.stream.firstWhere((state) => state is ListLoaded<Exam>);
        bloc.add(const ExamDeactivated(termTwo));
      },
      skip: 2,
      expect: () => [
        const ListLoaded<Exam>([termOne, termTwo], busyId: 'e2'),
        const ListLoaded<Exam>([termOne], changed: termTwo),
      ],
    );

    blocTest<ExamsBloc, ListState<Exam>>(
      'keeps the exams and says why when an exam with papers is refused',
      build: build,
      setUp: () {
        when(() => repository.exams('i1')).thenAnswer((_) async => [termOne, termTwo]);
        when(() => repository.deactivate('e1')).thenThrow(_inUse);
      },
      act: (bloc) async {
        bloc.add(const ListRequested());
        await bloc.stream.firstWhere((state) => state is ListLoaded<Exam>);
        bloc.add(const ExamDeactivated(termOne));
      },
      skip: 2,
      expect: () => [
        const ListLoaded<Exam>([termOne, termTwo], busyId: 'e1'),
        const ListLoaded<Exam>([termOne, termTwo], actionFailure: _inUse),
      ],
    );
  });

  group('ExamYearsBloc', () {
    blocTest<ExamYearsBloc, ListState<AcademicYear>>(
      'loads the academic years of its Institution',
      build: () {
        final years = MockAcademicYearsRepository();
        when(() => years.years('i1')).thenAnswer((_) async => [currentYear, earlierYear]);
        return ExamYearsBloc(years, 'i1');
      },
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [
        const ListLoading<AcademicYear>(),
        const ListLoaded<AcademicYear>([currentYear, earlierYear]),
      ],
    );
  });

  group('ExamFormBloc', () {
    const fields = ExamFields(name: ' Term 1 ', type: ExamType.midTerm, startDate: '2026-08-10', endDate: '2026-08-14');

    blocTest<ExamFormBloc, ExamFormState>(
      'adds an exam with the name trimmed, to the year it was opened for',
      build: () => ExamFormBloc(repository, 'i1', academicYearId: 'y1'),
      setUp: () => when(
        () => repository.create(
          'i1',
          name: 'Term 1',
          type: ExamType.midTerm,
          startDate: '2026-08-10',
          endDate: '2026-08-14',
          academicYearId: 'y1',
        ),
      ).thenAnswer((_) async => termOne),
      act: (bloc) => bloc.add(const ExamFormSubmitted(fields)),
      expect: () => [const ExamFormEditing(saving: true), const ExamFormSaved(termOne)],
    );

    blocTest<ExamFormBloc, ExamFormState>(
      'changes the exam it was opened on, with the version it read',
      build: () => ExamFormBloc(repository, 'i1', existing: termOne),
      setUp: () => when(
        () => repository.update(
          termOne,
          name: 'Term 1',
          type: ExamType.midTerm,
          startDate: '2026-08-10',
          endDate: '2026-08-14',
        ),
      ).thenAnswer((_) async => termOne),
      act: (bloc) => bloc.add(const ExamFormSubmitted(fields)),
      expect: () => [const ExamFormEditing(saving: true), const ExamFormSaved(termOne)],
      verify: (_) => verifyNever(
        () => repository.create(
          any(),
          name: any(named: 'name'),
          type: any(named: 'type'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          academicYearId: any(named: 'academicYearId'),
        ),
      ),
    );

    blocTest<ExamFormBloc, ExamFormState>(
      'sends a second Save while the first is on its way once only',
      build: () => ExamFormBloc(repository, 'i1'),
      setUp: () =>
          when(
            () => repository.create(
              'i1',
              name: 'Term 1',
              type: ExamType.midTerm,
              startDate: '2026-08-10',
              endDate: '2026-08-14',
            ),
          ).thenAnswer((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            return termOne;
          }),
      act: (bloc) {
        bloc
          ..add(const ExamFormSubmitted(fields))
          ..add(const ExamFormSubmitted(fields));
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [const ExamFormEditing(saving: true), const ExamFormSaved(termOne)],
      verify: (_) => verify(
        () => repository.create(
          'i1',
          name: 'Term 1',
          type: ExamType.midTerm,
          startDate: '2026-08-10',
          endDate: '2026-08-14',
        ),
      ).called(1),
    );

    blocTest<ExamFormBloc, ExamFormState>(
      'names what is missing without asking the server',
      build: () => ExamFormBloc(repository, 'i1'),
      act: (bloc) => bloc.add(const ExamFormSubmitted(ExamFields(name: ' ', type: null, startDate: '', endDate: ''))),
      expect: () => [
        isA<ExamFormEditing>().having(
          (state) => state.failure?.fieldErrors.map((error) => error.field).toList(),
          'fields',
          ['name', 'examType', 'startDate', 'endDate'],
        ),
      ],
    );

    blocTest<ExamFormBloc, ExamFormState>(
      'refuses an end day before the start day without asking the server, and takes the same day',
      build: () => ExamFormBloc(repository, 'i1'),
      setUp: () => when(
        () => repository.create(
          'i1',
          name: 'Term 1',
          type: ExamType.midTerm,
          startDate: '2026-08-10',
          endDate: '2026-08-10',
        ),
      ).thenAnswer((_) async => termOne),
      act: (bloc) => bloc
        ..add(
          const ExamFormSubmitted(
            ExamFields(name: 'Term 1', type: ExamType.midTerm, startDate: '2026-08-10', endDate: '2026-08-09'),
          ),
        )
        ..add(
          const ExamFormSubmitted(
            ExamFields(name: 'Term 1', type: ExamType.midTerm, startDate: '2026-08-10', endDate: '2026-08-10'),
          ),
        ),
      expect: () => [
        isA<ExamFormEditing>().having(
          (state) => [for (final error in state.failure!.fieldErrors) (error.field, error.code)],
          'errors',
          [('endDate', 'OUT_OF_RANGE')],
        ),
        const ExamFormEditing(saving: true),
        const ExamFormSaved(termOne),
      ],
    );

    blocTest<ExamFormBloc, ExamFormState>(
      'keeps the form, with the refusal, so it can be fixed and sent again',
      build: () => ExamFormBloc(repository, 'i1'),
      setUp: () => when(
        () => repository.create(
          any(),
          name: any(named: 'name'),
          type: any(named: 'type'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
        ),
      ).thenThrow(_duplicate),
      act: (bloc) => bloc.add(const ExamFormSubmitted(fields)),
      expect: () => [const ExamFormEditing(saving: true), const ExamFormEditing(failure: _duplicate)],
    );
  });
}
