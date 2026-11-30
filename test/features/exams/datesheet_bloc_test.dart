import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_publish_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_sections_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/paper_form_bloc.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_member.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/classes.dart';
import '../../helpers/exam_papers.dart';
import '../../helpers/exams.dart';
import '../../helpers/mocks.dart';
import '../../helpers/sections.dart';
import '../../helpers/staff.dart';
import '../../helpers/subjects.dart';

const _hasMarks = ApiFailure(statusCode: 409, code: 'PAPER_HAS_MARKS', message: 'x');
const _empty = ApiFailure(statusCode: 422, code: 'DATESHEET_EMPTY', message: 'x');
const _overlap = ApiFailure(statusCode: 409, code: 'PAPER_OVERLAP', message: 'x');

void main() {
  late MockExamPapersRepository papers;
  late MockExamsRepository exams;
  setUp(() {
    papers = MockExamPapersRepository();
    exams = MockExamsRepository();
  });

  group('DatesheetBloc', () {
    DatesheetBloc build() => DatesheetBloc(papers, 'e1');

    blocTest<DatesheetBloc, ListState<ExamPaper>>(
      'loads the papers of every section of the exam',
      build: build,
      setUp: () => when(() => papers.papers('e1')).thenAnswer((_) async => [mathsPaper, artPaper]),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [
        const ListLoading<ExamPaper>(),
        const ListLoaded<ExamPaper>([mathsPaper, artPaper]),
      ],
      verify: (bloc) => expect(bloc.sectionId, isNull),
    );

    blocTest<DatesheetBloc, ListState<ExamPaper>>(
      'keeps the failure for the screen',
      build: build,
      setUp: () => when(() => papers.papers('e1')).thenThrow(const ApiFailure.network()),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [const ListLoading<ExamPaper>(), const ListFailed<ExamPaper>(ApiFailure.network())],
    );

    blocTest<DatesheetBloc, ListState<ExamPaper>>(
      'reads one section when it is chosen, and every section again when none is',
      build: build,
      setUp: () {
        when(() => papers.papers('e1', sectionId: 'e2')).thenAnswer((_) async => [scienceBPaper]);
        when(() => papers.papers('e1')).thenAnswer((_) async => [mathsPaper]);
      },
      act: (bloc) async {
        bloc.add(const DatesheetSectionChosen('e2'));
        await bloc.stream.firstWhere((state) => state is ListLoaded<ExamPaper>);
        expect(bloc.sectionId, 'e2');
        bloc.add(const DatesheetSectionChosen(null));
      },
      expect: () => [
        const ListLoading<ExamPaper>(),
        const ListLoaded<ExamPaper>([scienceBPaper]),
        const ListLoading<ExamPaper>(),
        const ListLoaded<ExamPaper>([mathsPaper]),
      ],
      verify: (bloc) => expect(bloc.sectionId, isNull),
    );

    blocTest<DatesheetBloc, ListState<ExamPaper>>(
      'removes a paper, then reads the papers again',
      build: build,
      setUp: () {
        var gone = false;
        when(() => papers.papers('e1')).thenAnswer((_) async => gone ? [mathsPaper] : [mathsPaper, artPaper]);
        when(() => papers.remove('p2')).thenAnswer((_) async => gone = true);
      },
      act: (bloc) async {
        bloc.add(const ListRequested());
        await bloc.stream.firstWhere((state) => state is ListLoaded<ExamPaper>);
        bloc.add(const PaperRemoved(artPaper));
      },
      skip: 2,
      expect: () => [
        const ListLoaded<ExamPaper>([mathsPaper, artPaper], busyId: 'p2'),
        const ListLoaded<ExamPaper>([mathsPaper], changed: artPaper),
      ],
    );

    blocTest<DatesheetBloc, ListState<ExamPaper>>(
      'keeps the papers and says why when a paper with marks is refused',
      build: build,
      setUp: () {
        when(() => papers.papers('e1')).thenAnswer((_) async => [mathsPaper]);
        when(() => papers.remove('p1')).thenThrow(_hasMarks);
      },
      act: (bloc) async {
        bloc.add(const ListRequested());
        await bloc.stream.firstWhere((state) => state is ListLoaded<ExamPaper>);
        bloc.add(const PaperRemoved(mathsPaper));
      },
      skip: 2,
      expect: () => [
        const ListLoaded<ExamPaper>([mathsPaper], busyId: 'p1'),
        const ListLoaded<ExamPaper>([mathsPaper], actionFailure: _hasMarks),
      ],
    );
  });

  group('DatesheetSectionsBloc', () {
    blocTest<DatesheetSectionsBloc, ListState<SectionChoice>>(
      'loads the sections of the Institution to choose from',
      build: () {
        final years = MockAcademicYearsRepository();
        final classes = MockClassesRepository();
        final sections = MockSectionsRepository();
        when(() => years.years('i1')).thenAnswer((_) async => [currentYear]);
        when(() => classes.classes('i1')).thenAnswer((_) async => [class1]);
        when(() => sections.sections('k1')).thenAnswer((_) async => [sectionA, sectionB]);
        return DatesheetSectionsBloc(SectionOptionsSource(years: years, classes: classes, sections: sections), 'i1');
      },
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [
        const ListLoading<SectionChoice>(),
        const ListLoaded<SectionChoice>([
          SectionChoice(id: 'e1', name: 'Class 1 · Section A', classId: 'k1'),
          SectionChoice(id: 'e2', name: 'Class 1 · Blue', classId: 'k1'),
        ]),
      ],
    );
  });

  group('DatesheetPublishBloc', () {
    const published = DatesheetPublished(termOneOut);

    blocTest<DatesheetPublishBloc, DatesheetPublishState>(
      'starts unpublished for an exam whose datesheet is not out, and published for one that is',
      build: () => DatesheetPublishBloc(exams, termOne),
      verify: (bloc) {
        expect(bloc.state, const DatesheetUnpublished(termOne));
        expect(DatesheetPublishBloc(exams, termTwo).state, const DatesheetPublished(termTwo));
      },
    );

    blocTest<DatesheetPublishBloc, DatesheetPublishState>(
      'publishes the datesheet and keeps the exam as the server answers it',
      build: () => DatesheetPublishBloc(exams, termOne),
      setUp: () => when(() => exams.publishDatesheet('e1')).thenAnswer((_) async => termOneOut),
      act: (bloc) => bloc.add(const DatesheetPublishRequested()),
      expect: () => [const DatesheetUnpublished(termOne, publishing: true), published],
    );

    blocTest<DatesheetPublishBloc, DatesheetPublishState>(
      'stays unpublished and says why when it is refused',
      build: () => DatesheetPublishBloc(exams, termOne),
      setUp: () => when(() => exams.publishDatesheet('e1')).thenThrow(_empty),
      act: (bloc) => bloc.add(const DatesheetPublishRequested()),
      expect: () => [
        const DatesheetUnpublished(termOne, publishing: true),
        const DatesheetUnpublished(termOne, failure: _empty),
      ],
    );

    blocTest<DatesheetPublishBloc, DatesheetPublishState>(
      'publishes once for two requests in a row, and not at all when it is already out',
      build: () => DatesheetPublishBloc(exams, termOne),
      setUp: () => when(() => exams.publishDatesheet('e1')).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return termOneOut;
      }),
      act: (bloc) async {
        bloc
          ..add(const DatesheetPublishRequested())
          ..add(const DatesheetPublishRequested());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(const DatesheetPublishRequested());
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [const DatesheetUnpublished(termOne, publishing: true), published],
      verify: (_) => verify(() => exams.publishDatesheet('e1')).called(1),
    );
  });

  group('PaperFormBloc', () {
    late MockAcademicYearsRepository years;
    late MockClassesRepository classes;
    late MockSectionsRepository sections;
    late MockSubjectsRepository subjects;
    late MockStaffRepository staff;
    const options = PaperOptions(
      sections: [
        SectionChoice(id: 'e1', name: 'Class 1 · Section A', classId: 'k1'),
        SectionChoice(id: 'e2', name: 'Class 1 · Blue', classId: 'k1'),
      ],
      subjects: [maths, art],
      staff: [kavya],
    );
    const fields = PaperFields(
      sectionId: 'e1',
      subjectId: 'u1',
      examDate: '2026-08-10',
      startTime: '09:00',
      endTime: '11:00',
      maxMarks: '100',
      passingMarks: '35',
      roomName: ' 12A ',
      subjectTeacherId: 'f1',
      invigilatorId: 'f3',
    );

    setUpAll(() {
      registerFallbackValue(mathsPaper);
      registerFallbackValue(mathsDetails);
    });
    setUp(() {
      years = MockAcademicYearsRepository();
      classes = MockClassesRepository();
      sections = MockSectionsRepository();
      subjects = MockSubjectsRepository();
      staff = MockStaffRepository();
      when(() => years.years('i1')).thenAnswer((_) async => [currentYear]);
      when(() => classes.classes('i1')).thenAnswer((_) async => [class1]);
      when(() => sections.sections('k1')).thenAnswer((_) async => [sectionA, sectionB]);
      when(subjects.subjects).thenAnswer((_) async => [maths, art]);
      when(() => staff.staff('i1')).thenAnswer(
        (_) async => const ItemsPage<StaffSummary>([kavya, ravi], page: 1, totalPages: 1),
      );
    });

    PaperFormBloc make({ExamPaper? existing}) => PaperFormBloc(
      papers,
      SectionOptionsSource(years: years, classes: classes, sections: sections),
      subjects,
      staff,
      exam: termOne,
      existing: existing,
    );

    Future<void> opened(PaperFormBloc bloc) async {
      bloc.add(const PaperFormStarted());
      await bloc.stream.firstWhere((state) => state is PaperFormEditing);
    }

    blocTest<PaperFormBloc, PaperFormState>(
      'offers the sections, the subjects, and the staff who are not blocked',
      build: make,
      act: (bloc) => bloc.add(const PaperFormStarted()),
      expect: () => [const PaperFormLoading(), const PaperFormEditing(options)],
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'keeps why it could not read, and reads again on retry',
      build: make,
      setUp: () {
        var calls = 0;
        when(subjects.subjects).thenAnswer((_) async {
          if (++calls == 1) throw const ApiFailure.network();
          return [maths, art];
        });
      },
      act: (bloc) async {
        bloc.add(const PaperFormStarted());
        await bloc.stream.firstWhere((state) => state is PaperFormLoadFailed);
        bloc.add(const PaperFormStarted());
      },
      expect: () => [
        const PaperFormLoading(),
        const PaperFormLoadFailed(ApiFailure.network()),
        const PaperFormLoading(),
        const PaperFormEditing(options),
      ],
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'adds a paper to the exam with EXM-06, the room trimmed',
      build: make,
      setUp: () => when(
        () => papers.add('e1', sectionId: 'e1', subjectId: 'u1', details: mathsDetails),
      ).thenAnswer((_) async => mathsPaper),
      act: (bloc) async {
        await opened(bloc);
        bloc.add(const PaperFormSubmitted(fields));
      },
      skip: 2,
      expect: () => [const PaperFormEditing(options, saving: true), const PaperFormSaved(mathsPaper)],
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'sends no room and no people when none is chosen',
      build: make,
      setUp: () => when(
        () => papers.add(
          'e1',
          sectionId: 'e2',
          subjectId: 'u2',
          details: const PaperDetails(
            examDate: '2026-08-11',
            startTime: '10:00',
            endTime: '11:00',
            maxMarks: 50,
            passingMarks: 20,
          ),
        ),
      ).thenAnswer((_) async => artPaper),
      act: (bloc) async {
        await opened(bloc);
        bloc.add(
          const PaperFormSubmitted(
            PaperFields(
              sectionId: 'e2',
              subjectId: 'u2',
              examDate: '2026-08-11',
              startTime: '10:00',
              endTime: '11:00',
              maxMarks: '50',
              passingMarks: '20',
              roomName: '  ',
            ),
          ),
        );
      },
      skip: 2,
      expect: () => [const PaperFormEditing(options, saving: true), const PaperFormSaved(artPaper)],
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'changes the paper it was opened on with EXM-07, never adding one',
      build: () => make(existing: mathsPaper),
      setUp: () => when(() => papers.change(mathsPaper, mathsDetails)).thenAnswer((_) async => mathsPaper),
      act: (bloc) async {
        await opened(bloc);
        bloc.add(const PaperFormSubmitted(fields));
      },
      skip: 2,
      expect: () => [const PaperFormEditing(options, saving: true), const PaperFormSaved(mathsPaper)],
      verify: (_) => verifyNever(
        () => papers.add(
          any(),
          sectionId: any(named: 'sectionId'),
          subjectId: any(named: 'subjectId'),
          details: any(named: 'details'),
        ),
      ),
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'changes a paper whose section and subject are no longer offered, asking for neither',
      build: () => make(existing: mathsPaper),
      setUp: () => when(() => papers.change(mathsPaper, mathsDetails)).thenAnswer((_) async => mathsPaper),
      act: (bloc) async {
        await opened(bloc);
        bloc.add(
          PaperFormSubmitted(
            PaperFields(
              examDate: mathsDetails.examDate,
              startTime: mathsDetails.startTime,
              endTime: mathsDetails.endTime,
              maxMarks: '${mathsDetails.maxMarks}',
              passingMarks: '${mathsDetails.passingMarks}',
              roomName: mathsDetails.roomName ?? '',
              subjectTeacherId: mathsDetails.subjectTeacherId,
              invigilatorId: mathsDetails.invigilatorId,
            ),
          ),
        );
      },
      skip: 2,
      expect: () => [const PaperFormEditing(options, saving: true), const PaperFormSaved(mathsPaper)],
      verify: (_) => verify(() => papers.change(mathsPaper, mathsDetails)).called(1),
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'names what is missing without asking the server',
      build: make,
      act: (bloc) async {
        await opened(bloc);
        bloc.add(
          const PaperFormSubmitted(
            PaperFields(examDate: '', startTime: '', endTime: '', maxMarks: '', passingMarks: ''),
          ),
        );
      },
      skip: 2,
      expect: () => [
        const PaperFormEditing(
          options,
          failure: ApiFailure.invalid([
            FieldError.required('sectionId'),
            FieldError.required('subjectId'),
            FieldError.required('examDate'),
            FieldError.required('startTime'),
            FieldError.required('endTime'),
            FieldError.required('maxMarks'),
            FieldError.required('passingMarks'),
          ]),
        ),
      ],
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'refuses marks and times that cannot be right before sending anything',
      build: make,
      act: (bloc) async {
        await opened(bloc);
        bloc.add(
          const PaperFormSubmitted(
            PaperFields(
              sectionId: 'e1',
              subjectId: 'u1',
              examDate: '2026-08-10',
              startTime: '11:00',
              endTime: '11:00',
              maxMarks: '0',
              passingMarks: '1',
            ),
          ),
        );
      },
      skip: 2,
      expect: () => [
        const PaperFormEditing(
          options,
          failure: ApiFailure.invalid([
            FieldError(field: 'endTime', code: 'OUT_OF_RANGE', message: ''),
            FieldError(field: 'maxMarks', code: 'OUT_OF_RANGE', message: ''),
            FieldError(field: 'passingMarks', code: 'OUT_OF_RANGE', message: ''),
          ]),
        ),
      ],
      verify: (_) => verifyZeroInteractions(papers),
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'refuses passing marks above the maximum, and marks that are not a number',
      build: make,
      act: (bloc) async {
        await opened(bloc);
        bloc.add(
          const PaperFormSubmitted(
            PaperFields(
              sectionId: 'e1',
              subjectId: 'u1',
              examDate: '2026-08-10',
              startTime: '09:00',
              endTime: '11:00',
              maxMarks: '50',
              passingMarks: '51',
            ),
          ),
        );
        await bloc.stream.firstWhere((state) => state is PaperFormEditing && state.failure != null);
        bloc.add(
          const PaperFormSubmitted(
            PaperFields(
              sectionId: 'e1',
              subjectId: 'u1',
              examDate: '2026-08-10',
              startTime: '09:00',
              endTime: '11:00',
              maxMarks: '5x',
              passingMarks: '-',
            ),
          ),
        );
      },
      skip: 2,
      expect: () => [
        const PaperFormEditing(
          options,
          failure: ApiFailure.invalid([FieldError(field: 'passingMarks', code: 'OUT_OF_RANGE', message: '')]),
        ),
        const PaperFormEditing(
          options,
          failure: ApiFailure.invalid([
            FieldError(field: 'maxMarks', code: 'INVALID_NUMBER', message: ''),
            FieldError(field: 'passingMarks', code: 'INVALID_NUMBER', message: ''),
          ]),
        ),
      ],
      verify: (_) => verifyZeroInteractions(papers),
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'keeps the form open with the clash the server found',
      build: make,
      setUp: () => when(
        () => papers.add('e1', sectionId: 'e1', subjectId: 'u1', details: mathsDetails),
      ).thenThrow(_overlap),
      act: (bloc) async {
        await opened(bloc);
        bloc.add(const PaperFormSubmitted(fields));
      },
      skip: 2,
      expect: () => [
        const PaperFormEditing(options, saving: true),
        const PaperFormEditing(options, failure: _overlap),
      ],
    );

    blocTest<PaperFormBloc, PaperFormState>(
      'ignores a second save while one is on its way',
      build: make,
      setUp: () =>
          when(() => papers.add('e1', sectionId: 'e1', subjectId: 'u1', details: mathsDetails)).thenAnswer((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            return mathsPaper;
          }),
      act: (bloc) async {
        await opened(bloc);
        bloc
          ..add(const PaperFormSubmitted(fields))
          ..add(const PaperFormSubmitted(fields));
      },
      skip: 2,
      wait: const Duration(milliseconds: 50),
      expect: () => [const PaperFormEditing(options, saving: true), const PaperFormSaved(mathsPaper)],
      verify: (_) => verify(() => papers.add('e1', sectionId: 'e1', subjectId: 'u1', details: mathsDetails)).called(1),
    );
  });
}
