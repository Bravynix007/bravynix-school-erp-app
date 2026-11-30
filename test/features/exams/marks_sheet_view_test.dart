import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_sheet_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/marks_sheets.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

/// A paper's marks screen (EXM-11 to EXM-13), on a real bloc over a fake repository.
void main() {
  late MockMarksSheetsRepository repository;
  const args = MarksSheetArgs(paperId: 'p1', subject: 'Mathematics', examName: 'Term 1');

  setUpAll(() => registerFallbackValue(<MarkLine>[]));
  setUp(() => repository = MockMarksSheetsRepository());

  Future<void> pump(WidgetTester tester, {double textScale = 1, Size size = const Size(400, 1800)}) async {
    await tester.pumpAppScaled(
      BlocProvider(
        create: (_) => MarksSheetBloc(repository, 'p1')..add(const MarksSheetRequested()),
        child: const MarksSheetView(args: args),
      ),
      textScale: textScale,
      size: size,
    );
    await tester.pumpAndSettle();
  }

  Finder field(String id) => find.descendant(of: find.byKey(Key('marks.field.$id')), matching: find.byType(TextField));
  String typedIn(WidgetTester tester, String id) => tester.widget<TextField>(field(id)).controller!.text;
  Finder absent(String id) => find.byKey(Key('marks.absent.$id'));
  Finder switchOf(String id) => find.descendant(of: absent(id), matching: find.byType(Switch));
  bool isAbsent(WidgetTester tester, String id) => tester.widget<Switch>(switchOf(id)).value;
  bool enabled(WidgetTester tester, String id) => tester.widget<TextField>(field(id)).enabled ?? true;

  void reads(MarksSheet sheet) => when(() => repository.sheet('p1')).thenAnswer((_) async => sheet);

  group('reading the sheet', () {
    testWidgets('shows the paper, its status and each student with the marks and Absent as saved', (tester) async {
      reads(sheetOf(SheetStatus.draft));
      await pump(tester);
      expect(find.text('Mathematics, Term 1'), findsOneWidget);
      expect(find.text('Maximum 100, passing 35'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('marks.status')), matching: find.text('Draft')), findsOneWidget);
      expect(find.text('1. Asha Rao'), findsOneWidget);
      expect(find.text('10. Meera'), findsOneWidget);
      expect(typedIn(tester, 'n1'), '40');
      expect(typedIn(tester, 'n3'), '87.5');
      expect(typedIn(tester, 'n2'), '');
      expect(isAbsent(tester, 'n2'), isTrue);
      expect(isAbsent(tester, 'n1'), isFalse);
      expect(enabled(tester, 'n2'), isFalse);
      expect(find.text('Save draft'), findsOneWidget);
      expect(find.text('Submit'), findsOneWidget);
    });

    testWidgets('shows a paper nobody has marked as not started, with an empty roll to fill', (tester) async {
      reads(notStarted);
      await pump(tester);
      expect(find.text('Not started'), findsOneWidget);
      expect(typedIn(tester, 'n1'), '');
      expect(find.text('Save draft'), findsOneWidget);
    });

    testWidgets('says when no student is on the roll', (tester) async {
      reads(
        const MarksSheet(info: null, paper: paperOf100, roster: [], lines: []),
      );
      await pump(tester);
      expect(find.byKey(const Key('marks.empty')), findsOneWidget);
      expect(find.text('No students on the roll'), findsOneWidget);
      expect(find.text('Submit'), findsNothing);
    });

    testWidgets('keeps the refusal and tries again', (tester) async {
      var attempts = 0;
      when(() => repository.sheet('p1')).thenAnswer((_) async {
        attempts++;
        if (attempts == 1) throw const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x');
        return notStarted;
      });
      await pump(tester);
      expect(find.byKey(const Key('marks.failed')), findsOneWidget);
      expect(find.text('This paper could not be found. It may have been removed.'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('marks.empty')), findsNothing);
      expect(find.text('1. Asha Rao'), findsOneWidget);
    });

    testWidgets("does not show a sheet to a teacher who is not the paper's", (tester) async {
      when(() => repository.sheet('p1')).thenThrow(
        const ApiFailure(statusCode: 403, code: 'NOT_ASSIGNED', message: 'x'),
      );
      await pump(tester);
      expect(find.byKey(const Key('marks.forbidden')), findsOneWidget);
      expect(find.text('Only the subject teacher of this paper can enter its marks.'), findsOneWidget);
    });
  });

  group('typing', () {
    testWidgets('marking a student Absent clears the marks and closes the field, and undoing opens it again', (
      tester,
    ) async {
      reads(sheetOf(SheetStatus.draft));
      await pump(tester);
      await tester.tap(absent('n1'));
      await tester.pumpAndSettle();
      expect(isAbsent(tester, 'n1'), isTrue);
      expect(typedIn(tester, 'n1'), '');
      expect(enabled(tester, 'n1'), isFalse);
      await tester.tap(absent('n1'));
      await tester.pumpAndSettle();
      expect(isAbsent(tester, 'n1'), isFalse);
      expect(enabled(tester, 'n1'), isTrue);
    });

    testWidgets('takes only a number with at most two decimals', (tester) async {
      reads(notStarted);
      await pump(tester);
      await tester.enterText(field('n1'), '42.55');
      await tester.enterText(field('n1'), '42.555');
      expect(typedIn(tester, 'n1'), '42.55');
      await tester.enterText(field('n1'), '42.5a');
      expect(typedIn(tester, 'n1'), '42.55');
    });
  });

  group('saving and submitting', () {
    testWidgets('Save draft sends what is typed and says so', (tester) async {
      reads(notStarted);
      when(
        () => repository.save(
          'p1',
          lines: any(named: 'lines'),
          version: any(named: 'version'),
        ),
      ).thenAnswer((_) async => sheetOf(SheetStatus.draft));
      await pump(tester);
      await tester.enterText(field('n1'), '40');
      await tester.tap(absent('n2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      verify(
        () => repository.save(
          'p1',
          lines: const [
            MarkLine(enrolmentId: 'n1', isAbsent: false, marks: 40),
            MarkLine(enrolmentId: 'n2', isAbsent: true),
          ],
        ),
      ).called(1);
      expect(find.text('Marks saved'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('marks.status')), matching: find.text('Draft')), findsOneWidget);
    });

    testWidgets('Submit saves and then submits, and the sheet shows as Submitted', (tester) async {
      reads(sheetOf(SheetStatus.draft));
      when(
        () => repository.save(
          'p1',
          lines: any(named: 'lines'),
          version: any(named: 'version'),
        ),
      ).thenAnswer((_) async => sheetOf(SheetStatus.draft, version: 2));
      when(() => repository.submit('m1', 2)).thenAnswer((_) async => sheetOf(SheetStatus.submitted, version: 3));
      await pump(tester);
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      verify(() => repository.submit('m1', 2)).called(1);
      expect(find.text('Marks submitted for checking'), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(const Key('marks.status')), matching: find.text('Submitted')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('marks.note')), findsOneWidget);
      // A submitted sheet is corrected, not submitted again.
      expect(find.text('Save changes'), findsOneWidget);
      expect(find.text('Submit'), findsNothing);
      expect(find.text('Save draft'), findsNothing);
    });

    testWidgets("a teacher's Save changes on a Submitted sheet saves it, and does not submit it again", (tester) async {
      reads(sheetOf(SheetStatus.submitted, version: 3));
      when(
        () => repository.save('p1', lines: any(named: 'lines'), version: 3),
      ).thenAnswer((_) async => sheetOf(SheetStatus.submitted, version: 4));
      await pump(tester);
      await tester.enterText(field('n1'), '41');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      verify(
        () => repository.save(
          'p1',
          lines: const [
            MarkLine(enrolmentId: 'n1', isAbsent: false, marks: 41),
            MarkLine(enrolmentId: 'n2', isAbsent: true),
            MarkLine(enrolmentId: 'n3', isAbsent: false, marks: 87.5),
          ],
          version: 3,
        ),
      ).called(1);
      verifyNever(() => repository.submit(any(), any()));
      expect(find.text('Marks saved'), findsOneWidget);
      expect(find.byKey(const Key('marks.error')), findsNothing);
    });

    testWidgets('a student left empty stops the submit and is said under the student', (tester) async {
      reads(notStarted);
      await pump(tester);
      await tester.enterText(field('n1'), '40');
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('marks.error')), findsOneWidget);
      expect(find.text('Please enter marks for all students. 2 students are still without marks.'), findsOneWidget);
      expect(find.text('Enter marks, or mark the student Absent.'), findsNWidgets(2));
      expect(typedIn(tester, 'n1'), '40');
      verifyNever(() => repository.submit(any(), any()));
    });

    testWidgets('a mark above the maximum is said under its student and nothing is sent', (tester) async {
      reads(notStarted);
      await pump(tester);
      await tester.enterText(field('n1'), '101');
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(find.text('Above the most this paper is marked out of (100).'), findsOneWidget);
      verifyNever(
        () => repository.save(
          any(),
          lines: any(named: 'lines'),
          version: any(named: 'version'),
        ),
      );
    });

    testWidgets('a save with nothing to save says so', (tester) async {
      reads(notStarted);
      await pump(tester);
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(find.text('Enter marks for at least one student, or mark a student Absent.'), findsOneWidget);
    });

    testWidgets('a sheet someone else changed offers to be read again, and reading it shows theirs', (tester) async {
      var reads = 0;
      when(() => repository.sheet('p1')).thenAnswer((_) async {
        reads++;
        return reads == 1 ? sheetOf(SheetStatus.draft) : sheetOf(SheetStatus.draft, version: 5);
      });
      when(
        () => repository.save(
          'p1',
          lines: any(named: 'lines'),
          version: any(named: 'version'),
        ),
      ).thenThrow(const ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'x'));
      await pump(tester);
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(find.text('Someone else changed this. Your changes were not saved.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('marks.reload')));
      await tester.pumpAndSettle();
      expect(reads, 2);
      expect(find.byKey(const Key('marks.error')), findsNothing);
    });

    testWidgets('a mark that needs correcting is shown without a reload offer', (tester) async {
      reads(sheetOf(SheetStatus.draft));
      when(
        () => repository.save(
          'p1',
          lines: any(named: 'lines'),
          version: any(named: 'version'),
        ),
      ).thenThrow(
        const ApiFailure(
          statusCode: 400,
          code: ApiFailure.validationFailed,
          message: 'x',
          fieldErrors: [FieldError(field: 'lines[0].obtainedMarks', code: 'MARKS_ABOVE_MAX', message: 'm')],
        ),
      );
      await pump(tester);
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(find.text('1 mark needs a look. They are shown below.'), findsOneWidget);
      expect(find.text('Above the most this paper is marked out of (100).'), findsOneWidget);
      expect(find.byKey(const Key('marks.reload')), findsNothing);
    });
  });

  group('a sheet that cannot be changed', () {
    testWidgets('Locked is read only, with who verified it and no buttons', (tester) async {
      reads(sheetOf(SheetStatus.locked, lockedBy: 'Priya Nair'));
      await pump(tester);
      expect(find.text('Locked'), findsOneWidget);
      expect(find.text('Verified by Priya Nair'), findsOneWidget);
      expect(find.byKey(const Key('marks.note')), findsOneWidget);
      expect(enabled(tester, 'n1'), isFalse);
      expect(tester.widget<Switch>(switchOf('n1')).onChanged, isNull);
      expect(find.text('Save draft'), findsNothing);
      expect(find.text('Submit'), findsNothing);
      expect(find.text('Save changes'), findsNothing);
      expect(typedIn(tester, 'n1'), '40');
    });

    testWidgets('Cancelled is read only too', (tester) async {
      reads(sheetOf(SheetStatus.cancelled));
      await pump(tester);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(enabled(tester, 'n1'), isFalse);
      expect(find.text('Save changes'), findsNothing);
    });
  });

  group('on a small phone with large text', () {
    for (final status in [SheetStatus.draft, SheetStatus.submitted, SheetStatus.locked]) {
      testWidgets('${status.name} is not clipped', (tester) async {
        reads(sheetOf(status, lockedBy: status == SheetStatus.locked ? 'Priya Venkataraghavan Nair' : null));
        await pump(tester, textScale: 2, size: const Size(320, 1800));
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
      });
    }

    testWidgets('a refusal above the buttons is not clipped', (tester) async {
      reads(notStarted);
      await pump(tester, textScale: 2, size: const Size(320, 1800));
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('marks.error')), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
    });
  });
}
