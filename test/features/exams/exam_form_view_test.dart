import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_form_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_form_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/exams.dart';
import '../../helpers/leaving_a_form.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockFormBloc extends MockBloc<ExamFormEvent, ExamFormState> implements ExamFormBloc;

ApiFailure _failure(int status, String code, {List<FieldError> fields = const []}) =>
    ApiFailure(statusCode: status, code: code, message: 'server words', fieldErrors: fields);

void main() {
  late _MockFormBloc bloc;
  setUpAll(() {
    registerFallbackValue(const ExamFormSubmitted(ExamFields(name: '', type: null, startDate: '', endDate: '')));
    registerFallbackValue(ExamType.midTerm);
    registerFallbackValue(termOne);
  });
  setUp(() => bloc = _MockFormBloc());

  Future<void> pump(
    WidgetTester tester,
    ExamFormState state, {
    Exam? exam,
    AcademicYear? year = currentYear,
    double textScale = 1,
    Size size = const Size(400, 1400),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<ExamFormBloc>.value(
        value: bloc,
        child: ExamFormView(exam: exam, year: year),
      ),
      textScale: textScale,
      size: size,
    );
  }

  Finder inputOf(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

  ExamFormSubmitted submitted() => verify(() => bloc.add(captureAny())).captured.single as ExamFormSubmitted;

  Future<void> pickDay(WidgetTester tester, String field, String day) async {
    await tester.tap(find.byKey(Key(field)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(day));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  Future<void> pickType(WidgetTester tester, String name) async {
    await tester.tap(find.byKey(const Key('examForm.type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  testWidgets('an empty form to add, saying which year the days must fall in', (tester) async {
    await pump(tester, const ExamFormEditing());
    expect(find.text('Add exam'), findsOneWidget);
    expect(tester.widget<TextField>(inputOf('examForm.name')).controller!.text, isEmpty);
    expect(find.text('Academic year 2026-2027. The exam days must fall inside it.'), findsOneWidget);
  });

  testWidgets('a form with no year known says nothing of one', (tester) async {
    await pump(tester, const ExamFormEditing(), year: null);
    expect(find.byKey(const Key('examForm.year')), findsNothing);
  });

  testWidgets('an edit starts from the exam', (tester) async {
    await pump(tester, const ExamFormEditing(), exam: termOne);
    expect(find.text('Edit exam'), findsOneWidget);
    expect(tester.widget<TextField>(inputOf('examForm.name')).controller!.text, 'Term 1');
    expect(find.text('Mid term'), findsOneWidget);
    expect(find.text('10-08-2026'), findsOneWidget);
    expect(find.text('14-08-2026'), findsOneWidget);
  });

  testWidgets('Save sends what is typed, the kind chosen and the days picked inside the year', (tester) async {
    await pump(tester, const ExamFormEditing());
    await tester.enterText(inputOf('examForm.name'), 'Term 2');
    await pickType(tester, 'Final');
    await pickDay(tester, 'examForm.start', '10');
    await pickDay(tester, 'examForm.end', '12');
    await tester.tap(find.text('Save'));
    final fields = submitted().fields;
    expect(fields.name, 'Term 2');
    expect(fields.type, ExamType.finalExam);
    // The calendar opens on the month the clock shows, kept inside the year, so only the day and the bounds are fixed.
    expect(fields.startDate, matches(RegExp(r'^\d{4}-\d{2}-10$')));
    expect(fields.endDate, matches(RegExp(r'^\d{4}-\d{2}-12$')));
    for (final day in [fields.startDate, fields.endDate]) {
      expect(day.compareTo(currentYear.startDate), greaterThanOrEqualTo(0));
      expect(day.compareTo(currentYear.endDate), lessThanOrEqualTo(0));
    }
  });

  testWidgets('offers the six kinds of exam', (tester) async {
    await pump(tester, const ExamFormEditing());
    await tester.tap(find.byKey(const Key('examForm.type')));
    await tester.pumpAndSettle();
    for (final name in ['Unit test', 'Mid term', 'Final', 'Quarterly', 'Half yearly', 'Annual']) {
      expect(find.text(name), findsWidgets);
    }
  });

  testWidgets("opens each calendar on the year's first and last day, or on a wide range without the year", (
    tester,
  ) async {
    DatePickerDialog dialog() => tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
    for (final field in ['examForm.start', 'examForm.end']) {
      await pump(tester, const ExamFormEditing());
      await tester.tap(find.byKey(Key(field)));
      await tester.pumpAndSettle();
      expect(dialog().firstDate, DateTime(2026, 6));
      expect(dialog().lastDate, DateTime(2027, 3, 31));
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Cancel')));
      await tester.pumpAndSettle();
    }
    await pump(tester, const ExamFormEditing(), year: null);
    await tester.tap(find.byKey(const Key('examForm.start')));
    await tester.pumpAndSettle();
    expect(dialog().firstDate, DateTime(2000));
    expect(dialog().lastDate, DateTime(2100));
  });

  testWidgets('a calendar that is cancelled changes nothing', (tester) async {
    await pump(tester, const ExamFormEditing(), exam: termOne);
    await tester.tap(find.byKey(const Key('examForm.end')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Cancel')));
    await tester.pumpAndSettle();
    expect(find.text('14-08-2026'), findsOneWidget);
  });

  testWidgets('the name holds 100 characters', (tester) async {
    await pump(tester, const ExamFormEditing());
    await tester.enterText(inputOf('examForm.name'), 'x' * 120);
    expect(tester.widget<TextField>(inputOf('examForm.name')).controller!.text, hasLength(100));
  });

  testWidgets('while saving, Save does nothing', (tester) async {
    await pump(tester, const ExamFormEditing(saving: true), exam: termOne);
    final save = find.descendant(of: find.byType(StickyBottomActions), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });

  testWidgets('shows a field left empty as required, under that field', (tester) async {
    await pump(
      tester,
      const ExamFormEditing(
        failure: ApiFailure.invalid([FieldError.required('examType'), FieldError.required('startDate')]),
      ),
    );
    expect(find.text('This field is required.'), findsNWidgets(2));
    expect(find.byKey(const Key('examForm.error')), findsNothing);
  });

  testWidgets('says a date outside the year under it in the app words, and a taken name in the app words', (
    tester,
  ) async {
    await pump(
      tester,
      ExamFormEditing(
        failure: _failure(
          409,
          'DUPLICATE',
          fields: const [
            FieldError(field: 'endDate', code: 'OUT_OF_RANGE', message: 'After the year ends.'),
            FieldError(field: 'name', code: 'DUPLICATE', message: 'x'),
          ],
        ),
      ),
    );
    Finder under(String key, String text) =>
        find.descendant(of: find.byKey(Key(key)), matching: find.textContaining(text));
    expect(under('examForm.end', 'inside the academic year'), findsOneWidget);
    expect(under('examForm.name', 'has this name'), findsOneWidget);
    expect(find.byKey(const Key('examForm.error')), findsNothing);
  });

  testWidgets('says an end before the start under the end day', (tester) async {
    await pump(
      tester,
      const ExamFormEditing(
        failure: ApiFailure.invalid([FieldError(field: 'endDate', code: 'OUT_OF_RANGE', message: '')]),
      ),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('examForm.end')),
        matching: find.text('Pick a day inside the academic year, not before the first day.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('says a paper outside the new days above the form', (tester) async {
    await pump(tester, ExamFormEditing(failure: _failure(409, 'PAPER_OUTSIDE_EXAM')), exam: termOne);
    expect(find.byKey(const Key('examForm.error')), findsOneWidget);
    expect(find.textContaining('falls outside these days'), findsOneWidget);
    expect(find.byKey(const Key('examForm.backToList')), findsNothing);
  });

  leavingAFormTests(
    backToList: const Key('examForm.backToList'),
    setFailure: (failure) => when(() => bloc.state).thenReturn(ExamFormEditing(failure: failure)),
    form: () => BlocProvider<ExamFormBloc>.value(
      value: bloc,
      child: const ExamFormView(exam: termOne, year: currentYear),
    ),
  );

  testWidgets('closes with true and says so once saved', (tester) async {
    whenListen(bloc, Stream.value(const ExamFormSaved(termOne)), initialState: const ExamFormEditing(saving: true));
    bool? closedWith;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => closedWith = await context.push<bool>('/form'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/form',
          builder: (_, _) => BlocProvider<ExamFormBloc>.value(value: bloc, child: const ExamFormView()),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(closedWith, isTrue);
    expect(find.text('Exam saved'), findsOneWidget);
  });

  for (final exam in [null, termOne]) {
    testWidgets('reads whole at a large text scale on a small phone, ${exam == null ? 'to add' : 'to edit'}', (
      tester,
    ) async {
      await pump(
        tester,
        ExamFormEditing(failure: _failure(409, 'PAPER_OUTSIDE_EXAM')),
        exam: exam,
        textScale: 2,
        size: const Size(320, 2400),
      );
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });
  }

  group('ExamFormPage', () {
    late MockExamsRepository repository;
    setUp(() {
      repository = MockExamsRepository();
      getIt.registerSingleton<ExamsRepository>(repository);
    });
    tearDown(getIt.reset);

    Future<void> open(WidgetTester tester, ExamFormArgs args) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(onPressed: () => context.push('/form'), child: const Text('open')),
            ),
          ),
          GoRoute(
            path: '/form',
            builder: (_, _) => ExamFormPage(args: args),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('adds the exam to the year that was chosen, not the current one', (tester) async {
      when(
        () => repository.create(
          any(),
          name: any(named: 'name'),
          type: any(named: 'type'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          academicYearId: any(named: 'academicYearId'),
        ),
      ).thenAnswer((_) async => termOne);
      await open(tester, const ExamFormArgs(institutionId: 'i1', year: earlierYear));
      await tester.enterText(inputOf('examForm.name'), 'Term 2');
      await pickType(tester, 'Final');
      await pickDay(tester, 'examForm.start', '10');
      await pickDay(tester, 'examForm.end', '12');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      verify(
        () => repository.create(
          'i1',
          name: 'Term 2',
          type: ExamType.finalExam,
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          academicYearId: 'y0',
        ),
      ).called(1);
    });

    testWidgets('changes the exam it was opened on and names no year', (tester) async {
      when(
        () => repository.update(
          any(),
          name: any(named: 'name'),
          type: any(named: 'type'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
        ),
      ).thenAnswer((_) async => termOne);
      await open(tester, const ExamFormArgs(institutionId: 'i1', exam: termOne, year: currentYear));
      await tester.enterText(inputOf('examForm.name'), 'Term 1 retest');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      verify(
        () => repository.update(
          termOne,
          name: 'Term 1 retest',
          type: ExamType.midTerm,
          startDate: '2026-08-10',
          endDate: '2026-08-14',
        ),
      ).called(1);
      verifyNever(
        () => repository.create(
          any(),
          name: any(named: 'name'),
          type: any(named: 'type'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          academicYearId: any(named: 'academicYearId'),
        ),
      );
    });
  });
}
