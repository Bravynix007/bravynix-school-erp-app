import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_sheet_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/student_marks_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/results.dart';

void main() {
  late MockMarksSheetsRepository repository;
  setUp(() => repository = MockMarksSheetsRepository());

  const papers = [ashaMathsMark, ashaScienceMark, ashaPhysicsMark];
  StudentMarksBloc build() => StudentMarksBloc(repository, 'e1', 's1', papers);

  void saves() => when(() => repository.saveStudentMarks(any(), any(), any())).thenAnswer((_) async {});

  FieldError? under(StudentMarksState state, String paperId) =>
      state is StudentMarksEditing ? state.failure?.fieldError(MarksSheetBloc.fieldOf(paperId)) : null;

  group('saving', () {
    blocTest<StudentMarksBloc, StudentMarksState>(
      'sends only the papers typed for, as lines, and is saved',
      build: build,
      setUp: saves,
      act: (bloc) => bloc.add(
        const StudentMarksSaveRequested([
          PaperEntry(paperId: 'p1', marks: '90.5', isAbsent: false),
          PaperEntry(paperId: 'p2', marks: '', isAbsent: true),
        ]),
      ),
      expect: () => [const StudentMarksSaving(), const StudentMarksSaved()],
      verify: (_) => verify(
        () => repository.saveStudentMarks('e1', 's1', const [
          PaperMarkLine(paperId: 'p1', isAbsent: false, marks: 90.5),
          PaperMarkLine(paperId: 'p2', isAbsent: true),
        ]),
      ).called(1),
    );

    blocTest<StudentMarksBloc, StudentMarksState>(
      'saves once for a second request that comes while the first is on its way',
      build: build,
      setUp: () => when(() => repository.saveStudentMarks(any(), any(), any())).thenAnswer(
        (_) => Future<void>.delayed(const Duration(milliseconds: 10)),
      ),
      act: (bloc) => bloc
        ..add(const StudentMarksSaveRequested([PaperEntry(paperId: 'p1', marks: '90', isAbsent: false)]))
        ..add(const StudentMarksSaveRequested([PaperEntry(paperId: 'p1', marks: '90', isAbsent: false)])),
      wait: const Duration(milliseconds: 50),
      expect: () => [const StudentMarksSaving(), const StudentMarksSaved()],
      verify: (_) => verify(() => repository.saveStudentMarks(any(), any(), any())).called(1),
    );

    blocTest<StudentMarksBloc, StudentMarksState>(
      'leaves a paper with no mark and nothing typed as it is, and never sends a Locked paper',
      build: build,
      setUp: saves,
      act: (bloc) => bloc.add(
        const StudentMarksSaveRequested([
          PaperEntry(paperId: 'p1', marks: '81', isAbsent: false),
          PaperEntry(paperId: 'p2', marks: ' ', isAbsent: false),
          PaperEntry(paperId: 'p3', marks: '50', isAbsent: false),
        ]),
      ),
      expect: () => [const StudentMarksSaving(), const StudentMarksSaved()],
      verify: (_) => verify(
        () => repository.saveStudentMarks('e1', 's1', const [PaperMarkLine(paperId: 'p1', isAbsent: false, marks: 81)]),
      ).called(1),
    );
  });

  group('what is typed', () {
    blocTest<StudentMarksBloc, StudentMarksState>(
      'says under its paper a mark above the maximum or not a number, and sends nothing',
      build: build,
      act: (bloc) => bloc.add(
        const StudentMarksSaveRequested([
          PaperEntry(paperId: 'p1', marks: '100.5', isAbsent: false),
          PaperEntry(paperId: 'p2', marks: '4.2.1', isAbsent: false),
        ]),
      ),
      verify: (bloc) {
        expect(under(bloc.state, 'p1')?.code, 'MARKS_ABOVE_MAX');
        expect(under(bloc.state, 'p2')?.code, 'INVALID_NUMBER');
        verifyNever(() => repository.saveStudentMarks(any(), any(), any()));
      },
    );

    blocTest<StudentMarksBloc, StudentMarksState>(
      'does not take away a mark already held: it is changed or the student is made Absent',
      build: build,
      act: (bloc) => bloc.add(const StudentMarksSaveRequested([PaperEntry(paperId: 'p1', marks: '', isAbsent: false)])),
      verify: (bloc) {
        expect(under(bloc.state, 'p1')?.code, FieldError.requiredCode);
        verifyNever(() => repository.saveStudentMarks(any(), any(), any()));
      },
    );

    blocTest<StudentMarksBloc, StudentMarksState>(
      'has nothing to save when nothing was changed',
      build: build,
      act: (bloc) => bloc.add(const StudentMarksSaveRequested([])),
      verify: (bloc) {
        expect(
          bloc.state,
          isA<StudentMarksEditing>().having((state) => state.failure?.code, 'code', MarksSheetBloc.noMarksCode),
        );
        verifyNever(() => repository.saveStudentMarks(any(), any(), any()));
      },
    );
  });

  group('a refusal', () {
    blocTest<StudentMarksBloc, StudentMarksState>(
      'is said under the paper the server names by its place in what was sent',
      build: build,
      setUp: () => when(() => repository.saveStudentMarks(any(), any(), any())).thenAnswer(
        (_) async => throw const ApiFailure.invalid([
          FieldError(field: 'marks[1].examPaperId', code: 'STUDENT_NOT_IN_SECTION', message: ''),
        ]),
      ),
      act: (bloc) => bloc.add(
        const StudentMarksSaveRequested([
          PaperEntry(paperId: 'p1', marks: '90', isAbsent: false),
          PaperEntry(paperId: 'p2', marks: '40', isAbsent: false),
        ]),
      ),
      verify: (bloc) => expect(under(bloc.state, 'p2')?.code, 'STUDENT_NOT_IN_SECTION'),
    );

    blocTest<StudentMarksBloc, StudentMarksState>(
      'that names no paper, such as a sheet locked meanwhile, is kept whole to be said above the button',
      build: build,
      setUp: () => when(() => repository.saveStudentMarks(any(), any(), any())).thenAnswer(
        (_) async => throw const ApiFailure(statusCode: 409, code: 'SHEET_NOT_EDITABLE', message: 'x'),
      ),
      act: (bloc) =>
          bloc.add(const StudentMarksSaveRequested([PaperEntry(paperId: 'p1', marks: '90', isAbsent: false)])),
      expect: () => [
        const StudentMarksSaving(),
        const StudentMarksEditing(
          failure: ApiFailure(statusCode: 409, code: 'SHEET_NOT_EDITABLE', message: 'x'),
        ),
      ],
    );

    blocTest<StudentMarksBloc, StudentMarksState>(
      'saves again after a refusal, once the typing is mended',
      build: build,
      setUp: saves,
      seed: () => const StudentMarksEditing(
        failure: ApiFailure(statusCode: 409, code: 'SHEET_NOT_EDITABLE', message: 'x'),
      ),
      act: (bloc) =>
          bloc.add(const StudentMarksSaveRequested([PaperEntry(paperId: 'p1', marks: '90', isAbsent: false)])),
      expect: () => [const StudentMarksSaving(), const StudentMarksSaved()],
    );
  });
}
