import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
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
import '../../helpers/opened_routes.dart';
import '../../helpers/photo_links.dart';
import '../../helpers/pump_app.dart';

/// A paper's marks screen (EXM-11 to EXM-13), on a real bloc over a fake repository.
void main() {
  late MockMarksSheetsRepository repository;
  const args = MarksSheetArgs(paperId: 'p1', subject: 'Mathematics', examName: 'Term 1');

  setUpAll(() => registerFallbackValue(<MarkLine>[]));
  setUp(() => repository = MockMarksSheetsRepository());

  Future<void> pump(
    WidgetTester tester, {
    RoleCode role = RoleCode.teacherStaff,
    double textScale = 1,
    Size size = const Size(400, 1800),
  }) async {
    await tester.pumpAppScaled(
      BlocProvider(
        create: (_) => MarksSheetBloc(repository, 'p1')..add(const MarksSheetRequested()),
        child: MarksSheetView(args: args, role: role),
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
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.text('Meera'), findsOneWidget);
      expect(avatarOf('Asha Rao', photoFileId: 'f1'), findsOneWidget);
      expect(avatarOf('Meera'), findsOneWidget);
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
      expect(find.text('Asha Rao'), findsOneWidget);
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

  group('verifying, for an Owner or an Admin', () {
    Future<void> pumpAdmin(WidgetTester tester, {RoleCode role = RoleCode.institutionAdmin}) =>
        pump(tester, role: role);

    testWidgets('a Submitted sheet is locked, not submitted again, and Save changes is the second button', (
      tester,
    ) async {
      reads(sheetOf(SheetStatus.submitted, version: 3));
      await pumpAdmin(tester);
      expect(find.text('Verify and lock'), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);
      expect(find.text('Submit'), findsNothing);
      expect(find.byKey(const Key('marks.cancel')), findsOneWidget);
    });

    testWidgets('a teacher sees no lock and no cancel on a Submitted sheet', (tester) async {
      reads(sheetOf(SheetStatus.submitted));
      await pump(tester);
      expect(find.text('Verify and lock'), findsNothing);
      expect(find.byKey(const Key('marks.cancel')), findsNothing);
      expect(find.text('Save changes'), findsOneWidget);
    });

    testWidgets('Verify and lock asks first, then locks and shows who verified it', (tester) async {
      reads(sheetOf(SheetStatus.submitted, version: 3));
      when(
        () => repository.lock('m1', 3),
      ).thenAnswer((_) async => sheetOf(SheetStatus.locked, version: 4, lockedBy: 'Priya Nair'));
      await pumpAdmin(tester);
      await tester.tap(find.text('Verify and lock'));
      await tester.pumpAndSettle();
      expect(find.text('Lock this sheet?'), findsOneWidget);
      verifyNever(() => repository.lock(any(), any()));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => repository.lock(any(), any()));
      await tester.tap(find.text('Verify and lock'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Verify and lock')));
      await tester.pumpAndSettle();
      verify(() => repository.lock('m1', 3)).called(1);
      expect(find.text('Sheet locked'), findsOneWidget);
      expect(find.text('Verified by Priya Nair'), findsOneWidget);
      expect(find.text('Verify and lock'), findsNothing);
    });

    testWidgets('a change not saved yet must be saved before the sheet is locked', (tester) async {
      reads(sheetOf(SheetStatus.submitted, version: 3));
      await pumpAdmin(tester);
      expect(find.byKey(const Key('marks.saveFirst')), findsNothing);
      await tester.enterText(field('n1'), '41');
      await tester.pump();
      expect(find.byKey(const Key('marks.saveFirst')), findsOneWidget);
      expect(find.text('Save your changes before you lock the sheet.'), findsOneWidget);
      await tester.tap(find.text('Verify and lock'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Lock this sheet?'), findsNothing);
      // Typing the saved marks back, or an Absent switch put back, is no change.
      await tester.enterText(field('n1'), '40');
      await tester.pump();
      expect(find.byKey(const Key('marks.saveFirst')), findsNothing);
      await tester.tap(absent('n1'));
      await tester.pump();
      expect(find.byKey(const Key('marks.saveFirst')), findsOneWidget);
    });

    testWidgets('the saved 40 typed as 40.0, 040 or 40.00 is no change, and 40.5 is', (tester) async {
      reads(sheetOf(SheetStatus.submitted, version: 3));
      await pumpAdmin(tester);
      for (final same in ['40.0', '040', '40.00', ' 40 ']) {
        await tester.enterText(field('n1'), same);
        await tester.pump();
        expect(find.byKey(const Key('marks.saveFirst')), findsNothing, reason: same);
      }
      await tester.enterText(field('n1'), '40.5');
      await tester.pump();
      expect(find.byKey(const Key('marks.saveFirst')), findsOneWidget);
      await tester.enterText(field('n1'), '');
      await tester.pump();
      expect(find.byKey(const Key('marks.saveFirst')), findsOneWidget);
    });

    testWidgets('says why a lock was refused, with a reload when the sheet moved on', (tester) async {
      reads(sheetOf(SheetStatus.submitted, version: 3));
      when(
        () => repository.lock('m1', 3),
      ).thenThrow(const ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'x'));
      await pumpAdmin(tester);
      await tester.tap(find.text('Verify and lock'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Verify and lock')));
      await tester.pumpAndSettle();
      expect(find.text('Someone else changed this. Your changes were not saved.'), findsOneWidget);
      expect(find.byKey(const Key('marks.reload')), findsOneWidget);
    });

    testWidgets('Cancel sheet asks for a reason, sends it, and starts the paper over with a blank sheet', (
      tester,
    ) async {
      var cancelled = false;
      when(() => repository.sheet('p1')).thenAnswer((_) async => cancelled ? notStarted : sheetOf(SheetStatus.draft));
      when(() => repository.cancel('m1', 1, 'Entered on the wrong paper')).thenAnswer((_) async {
        cancelled = true;
        return sheetOf(SheetStatus.cancelled);
      });
      await pumpAdmin(tester);
      await tester.tap(find.byKey(const Key('marks.cancel')));
      await tester.pumpAndSettle();
      expect(find.text('Cancel this sheet?'), findsOneWidget);
      // An empty reason is not sent.
      await tester.tap(find.byKey(const Key('marksCancel.confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Say why the sheet is cancelled.'), findsOneWidget);
      verifyNever(() => repository.cancel(any(), any(), any()));
      await tester.enterText(
        find.descendant(of: find.byKey(const Key('marksCancel.reason')), matching: find.byType(TextField)),
        '  Entered on the wrong paper  ',
      );
      await tester.tap(find.byKey(const Key('marksCancel.confirm')));
      await tester.pumpAndSettle();
      verify(() => repository.cancel('m1', 1, 'Entered on the wrong paper')).called(1);
      expect(find.text('Sheet cancelled'), findsOneWidget);
      expect(find.text('Not started'), findsOneWidget);
      expect(typedIn(tester, 'n1'), '');
      expect(find.byKey(const Key('marks.cancel')), findsNothing);
    });

    testWidgets('Keep sheet closes the reason and cancels nothing', (tester) async {
      reads(sheetOf(SheetStatus.draft));
      await pumpAdmin(tester);
      await tester.tap(find.byKey(const Key('marks.cancel')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('marksCancel.cancel')));
      await tester.pumpAndSettle();
      expect(find.text('Cancel this sheet?'), findsNothing);
      verifyNever(() => repository.cancel(any(), any(), any()));
    });

    testWidgets('a sheet not started has nothing to cancel', (tester) async {
      reads(notStarted);
      await pumpAdmin(tester);
      expect(find.byKey(const Key('marks.cancel')), findsNothing);
    });

    testWidgets('a Locked sheet gives an Admin nothing to press, and the Owner Unlock', (tester) async {
      reads(sheetOf(SheetStatus.locked, version: 4, lockedBy: 'Priya Nair'));
      await pumpAdmin(tester);
      expect(find.text('Unlock sheet'), findsNothing);
      expect(find.byKey(const Key('marks.cancel')), findsNothing);
      await pumpAdmin(tester, role: RoleCode.societyOwner);
      expect(find.text('Unlock sheet'), findsOneWidget);
      expect(find.byKey(const Key('marks.cancel')), findsNothing);
    });

    testWidgets('the Owner unlocks with a reason, and the sheet is Submitted for the teacher to correct', (
      tester,
    ) async {
      reads(sheetOf(SheetStatus.locked, version: 4, lockedBy: 'Priya Nair'));
      when(
        () => repository.unlock('m1', 4, 'A mark was wrong'),
      ).thenAnswer((_) async => sheetOf(SheetStatus.submitted, version: 5));
      await pumpAdmin(tester, role: RoleCode.societyOwner);
      await tester.tap(find.text('Unlock sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Unlock this sheet?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('marksUnlock.confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Say why the sheet is unlocked.'), findsOneWidget);
      await tester.enterText(
        find.descendant(of: find.byKey(const Key('marksUnlock.reason')), matching: find.byType(TextField)),
        'A mark was wrong',
      );
      await tester.tap(find.byKey(const Key('marksUnlock.confirm')));
      await tester.pumpAndSettle();
      verify(() => repository.unlock('m1', 4, 'A mark was wrong')).called(1);
      expect(find.text('Sheet unlocked'), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(const Key('marks.status')), matching: find.text('Submitted')),
        findsOneWidget,
      );
      // The Owner is an admin too: Verify and lock is there to lock it again.
      expect(find.text('Verify and lock'), findsOneWidget);
    });

    testWidgets('says the result is published when the unlock is refused, and the sheet stays Locked', (tester) async {
      reads(sheetOf(SheetStatus.locked, version: 4));
      when(
        () => repository.unlock('m1', 4, 'A mark was wrong'),
      ).thenThrow(const ApiFailure(statusCode: 409, code: 'RESULT_PUBLISHED', message: 'x'));
      await pumpAdmin(tester, role: RoleCode.societyOwner);
      await tester.tap(find.text('Unlock sheet'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(of: find.byKey(const Key('marksUnlock.reason')), matching: find.byType(TextField)),
        'A mark was wrong',
      );
      await tester.tap(find.byKey(const Key('marksUnlock.confirm')));
      await tester.pumpAndSettle();
      expect(find.textContaining('The result of this section is published'), findsOneWidget);
      expect(find.byKey(const Key('marks.reload')), findsNothing);
      expect(find.text('Unlock sheet'), findsOneWidget);
    });

    testWidgets('a Cancelled sheet is read only for everyone', (tester) async {
      reads(sheetOf(SheetStatus.cancelled));
      await pumpAdmin(tester, role: RoleCode.societyOwner);
      expect(find.text('Unlock sheet'), findsNothing);
      expect(find.text('Verify and lock'), findsNothing);
      expect(find.byKey(const Key('marks.cancel')), findsNothing);
    });

    testWidgets('reads whole at a large text scale on a small phone', (tester) async {
      reads(sheetOf(SheetStatus.submitted, version: 3));
      await pump(tester, role: RoleCode.societyOwner, textScale: 2, size: const Size(320, 1800));
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
      await tester.tap(find.byKey(const Key('marks.cancel')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
    });
  });

  testWidgets('opens the profile of a student whose row is tapped, and keeps what was typed', (tester) async {
    reads(sheetOf(SheetStatus.draft));
    final opened = await pumpWithRoutes(
      tester,
      home: BlocProvider(
        create: (_) => MarksSheetBloc(repository, 'p1')..add(const MarksSheetRequested()),
        child: const MarksSheetView(args: args, role: RoleCode.teacherStaff),
      ),
      patterns: [AppRoutes.studentPattern],
    );
    await tester.pumpAndSettle();
    await tester.enterText(field('n1'), '55');
    await tester.tap(find.text('Ravi Menon'));
    await tester.pumpAndSettle();
    expect(opened, [AppRoutes.student('s-n2')]);
    Navigator.of(tester.element(find.text('opened'))).pop();
    await tester.pumpAndSettle();
    expect(typedIn(tester, 'n1'), '55');
  });
}
