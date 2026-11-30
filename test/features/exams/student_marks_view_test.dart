import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_router.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_marks_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/mocks.dart';
import '../../helpers/results.dart';

/// One student's marks across the papers of an exam (EXM-18), on a real bloc over a fake repository.
void main() {
  late MockMarksSheetsRepository repository;
  setUp(() {
    repository = MockMarksSheetsRepository();
    getIt.registerSingleton<MarksSheetsRepository>(repository);
    when(() => repository.saveStudentMarks(any(), any(), any())).thenAnswer((_) async {});
  });
  tearDown(getIt.reset);

  const args = StudentMarksArgs(
    examId: 'e1',
    studentId: 's1',
    name: 'Asha Rao',
    papers: [ashaMathsMark, ashaScienceMark, ashaPhysicsMark],
  );

  /// The page opened from a screen that records what it goes back with.
  Future<List<bool?>> pump(
    WidgetTester tester, {
    StudentMarksArgs open = args,
    double textScale = 1,
    Size size = const Size(400, 1800),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final back = <bool?>[];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => TextButton(
            onPressed: () async => back.add(await context.push<bool>(AppRoutes.studentMarks, extra: open)),
            child: const Text('open'),
          ),
        ),
        GoRoute(
          path: AppRoutes.studentMarks,
          builder: (_, state) => StudentMarksPage(args: state.extra! as StudentMarksArgs),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return back;
  }

  Finder field(String paperId) => find.descendant(
    of: find.byKey(ValueKey('studentMarks.field.$paperId')),
    matching: find.byType(EditableText),
  );

  Finder save() => find.widgetWithText(FilledButton, 'Save marks');

  testWidgets('shows each paper with where its marks stand and the mark held, a Locked paper not to be changed', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Asha Rao'), findsOneWidget);
    for (final subject in ['Mathematics', 'Science', 'Physics']) {
      expect(find.text(subject), findsOneWidget);
    }
    expect(tester.widget<EditableText>(field('p1')).controller.text, '80');
    expect(tester.widget<EditableText>(field('p2')).controller.text, '');
    // Physics is verified: Absent as it was held, and not to be changed.
    expect(
      tester
          .widget<Switch>(
            find.descendant(of: find.byKey(const ValueKey('studentMarks.absent.p3')), matching: find.byType(Switch)),
          )
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<Switch>(
            find.descendant(of: find.byKey(const ValueKey('studentMarks.absent.p3')), matching: find.byType(Switch)),
          )
          .onChanged,
      isNull,
    );
    expect(find.text('Verified and locked, so its marks are not changed here.'), findsOneWidget);
    expect(find.text('Not started'), findsOneWidget);
  });

  testWidgets('does not let the mark of a Locked paper be typed over, though it is not Absent', (tester) async {
    const lockedWithMark = PaperMark(
      paperId: 'p3',
      subjectName: 'Physics',
      maxMarks: 100,
      isAbsent: false,
      status: SheetStatus.locked,
      marks: 60,
    );
    await pump(
      tester,
      open: const StudentMarksArgs(
        examId: 'e1',
        studentId: 's1',
        name: 'Asha Rao',
        papers: [ashaMathsMark, lockedWithMark],
      ),
    );
    expect(tester.widget<EditableText>(field('p3')).controller.text, '60');
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: find.byKey(const ValueKey('studentMarks.field.p3')), matching: find.byType(TextField)),
          )
          .enabled,
      isFalse,
    );
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: find.byKey(const ValueKey('studentMarks.field.p1')), matching: find.byType(TextField)),
          )
          .enabled,
      isTrue,
    );
  });

  testWidgets('offers Save only once something is changed, and sends only the papers changed, then goes back', (
    tester,
  ) async {
    final back = await pump(tester);
    expect(tester.widget<FilledButton>(save()).onPressed, isNull);
    await tester.enterText(field('p1'), '90.5');
    await tester.pump();
    await tester.tap(save());
    await tester.pumpAndSettle();
    verify(
      () => repository.saveStudentMarks('e1', 's1', const [PaperMarkLine(paperId: 'p1', isAbsent: false, marks: 90.5)]),
    ).called(1);
    expect(back, [true]);
  });

  testWidgets('starts a paper with no sheet by saving a mark for it, and makes a paper Absent by its switch', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(field('p2'), '30');
    await tester.tap(find.byKey(const ValueKey('studentMarks.absent.p1')));
    await tester.pump();
    // Absent clears the marks held on the paper.
    expect(tester.widget<EditableText>(field('p1')).controller.text, '');
    await tester.tap(save());
    await tester.pumpAndSettle();
    verify(
      () => repository.saveStudentMarks('e1', 's1', const [
        PaperMarkLine(paperId: 'p1', isAbsent: true),
        PaperMarkLine(paperId: 'p2', isAbsent: false, marks: 30),
      ]),
    ).called(1);
  });

  testWidgets('treats "80.0" as the 80 held: nothing to save', (tester) async {
    await pump(tester);
    await tester.enterText(field('p1'), '80.0');
    await tester.pump();
    expect(tester.widget<FilledButton>(save()).onPressed, isNull);
  });

  testWidgets('says under its paper a mark above the maximum, and sends nothing', (tester) async {
    final back = await pump(tester);
    await tester.enterText(field('p2'), '51');
    await tester.pump();
    await tester.tap(save());
    await tester.pumpAndSettle();
    expect(find.text('Above the most this paper is marked out of (50).'), findsOneWidget);
    verifyNever(() => repository.saveStudentMarks(any(), any(), any()));
    expect(back, isEmpty);
  });

  testWidgets('says a cleared mark under its paper and above the button as a mark, not as a student without marks', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(field('p1'), '');
    await tester.pump();
    await tester.tap(save());
    await tester.pumpAndSettle();
    expect(find.text('Enter marks, or mark the student Absent.'), findsOneWidget);
    expect(find.text('1 mark needs a look. They are shown below.'), findsOneWidget);
    expect(find.textContaining('students'), findsNothing);
    verifyNever(() => repository.saveStudentMarks(any(), any(), any()));
  });

  testWidgets('says why a save was refused above the button, keeps what was typed and stays', (tester) async {
    when(() => repository.saveStudentMarks(any(), any(), any())).thenAnswer(
      (_) async => throw const ApiFailure(statusCode: 409, code: 'SHEET_NOT_EDITABLE', message: 'x'),
    );
    final back = await pump(tester);
    await tester.enterText(field('p1'), '95');
    await tester.pump();
    await tester.tap(save());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('studentMarks.error')), findsOneWidget);
    expect(find.text('This sheet is locked or cancelled and can no longer be changed.'), findsOneWidget);
    expect(tester.widget<EditableText>(field('p1')).controller.text, '95');
    expect(back, isEmpty);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(tester, textScale: 2, size: const Size(320, 2400));
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
  });

  test("one student's marks need the exam, the student and the papers the results pass, or go home", () {
    expect(studentMarksRedirect(args), isNull);
    expect(studentMarksRedirect(null), AppRoutes.home);
    expect(studentMarksRedirect('s1'), AppRoutes.home);
  });
}
