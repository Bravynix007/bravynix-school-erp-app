import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/uploaded_file.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_upload_bloc.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:bravynix_school_erp/features/imports/presentation/bloc/import_bloc.dart';
import 'package:bravynix_school_erp/features/imports/presentation/view/import_column_guide.dart';
import 'package:bravynix_school_erp/features/imports/presentation/view/import_page.dart';
import 'package:bravynix_school_erp/features/masters/presentation/view/master_dropdown.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/files.dart';
import '../../helpers/imports.dart';
import '../../helpers/pump_app.dart';

class _MockImportBloc extends MockBloc<ImportEvent, ImportState> implements ImportBloc;

class _MockUploadBloc extends MockBloc<FileUploadEvent, FileUploadState> implements FileUploadBloc;

ApiFailure _failure(int status, String code) => ApiFailure(statusCode: status, code: code, message: 'server words');

const List<AcademicYear> _years = [currentYear, earlierYear];
const _form = ImportForm(kind: ImportKind.students, years: _years, yearId: 'y1');
const _filled = ImportForm(kind: ImportKind.students, years: _years, yearId: 'y1', fileId: 'f1');
const _checkAttempt = ImportAttempt(form: _filled, checkOnly: true);
const _addAttempt = ImportAttempt(form: _filled, checkOnly: false);

const _checked = ImportFinished(checkDone, _checkAttempt);
const _added = ImportFinished(importDone, _addAttempt);

/// A settled run with these counts and no listed rows.
BulkImport _run({
  int imported = 0,
  int skipped = 0,
  bool checkOnly = true,
  String? errorCode,
  bool overCapacity = false,
  List<ImportRowError> rowErrors = const [],
}) => BulkImport(
  id: 'm',
  status: errorCode == null ? ImportStatus.done : ImportStatus.failed,
  checkOnly: checkOnly,
  totalRows: imported + skipped,
  processedRows: imported + skipped,
  importedRows: imported,
  skippedRows: skipped,
  overCapacity: overCapacity,
  errorCode: errorCode,
  rowErrors: rowErrors,
);

final _done = FileUploadDone(csvFile, const UploadedFile(id: 'f1', contentType: 'text/csv', sizeBytes: 60));

void main() {
  late _MockImportBloc bloc;
  late _MockUploadBloc upload;
  late FakeFilePicking picking;

  setUpAll(() {
    registerFallbackValue(const ImportOpened());
    registerFallbackValue(const FileUploadCleared());
  });
  setUp(() {
    bloc = _MockImportBloc();
    upload = _MockUploadBloc();
    picking = FakeFilePicking();
    when(() => upload.state).thenReturn(const FileUploadIdle());
  });

  Widget screen([ImportKind kind = ImportKind.students]) => MultiBlocProvider(
    providers: [
      BlocProvider<ImportBloc>.value(value: bloc),
      BlocProvider<FileUploadBloc>.value(value: upload),
    ],
    child: ImportView(kind: kind, picking: picking),
  );

  Future<void> pump(
    WidgetTester tester,
    ImportState state, {
    ImportKind kind = ImportKind.students,
    double textScale = 1,
    Size size = const Size(400, 2400),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(screen(kind), textScale: textScale, size: size);
  }

  Finder bottomButton(String label) => find.descendant(
    of: find.byType(StickyBottomActions),
    matching: find.ancestor(of: find.text(label), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)),
  );

  VoidCallback? pressed(WidgetTester tester, String label) =>
      tester.widget<ButtonStyleButton>(bottomButton(label)).onPressed;

  group('before the form is ready', () {
    testWidgets('shows a placeholder while the years load', (tester) async {
      await pump(tester, const ImportLoading());
      expect(find.text('Upload students'), findsOneWidget);
      expect(find.byKey(const Key('import.failed')), findsNothing);
    });

    testWidgets('says why the years could not be read, and starts again on Try again', (tester) async {
      await pump(tester, ImportUnavailable(_failure(503, 'UNAVAILABLE')));
      expect(find.byKey(const Key('import.failed')), findsOneWidget);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const ImportOpened())).called(1);
    });

    testWidgets('says there is no access, with no retry', (tester) async {
      await pump(tester, ImportUnavailable(_failure(403, 'FORBIDDEN')));
      expect(find.byKey(const Key('import.forbidden')), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  });

  group('the form', () {
    for (final (kind, required, optional) in [
      (
        ImportKind.students,
        ['Name', 'RollNumber', 'Class', 'Section', 'GuardianName', 'GuardianPhone', 'GuardianEmail'],
        <String>[],
      ),
      (
        ImportKind.staff,
        ['Name', 'Email', 'Phone', 'Category'],
        ['Designation', 'EmployeeID', 'Gender', 'JoiningDate', 'EmploymentType'],
      ),
    ]) {
      testWidgets('says what goes in each column of the ${kind.name} file, and which may be empty', (tester) async {
        await pump(tester, ImportForm(kind: kind), kind: kind);
        final l10n = AppLocalizations.of(tester.element(find.byType(ImportColumnGuide)));
        // The order of the columns is the order of the sample file.
        expect([for (final column in importColumns(l10n, kind)) column.name], [...required, ...optional]);
        for (final (names, word) in [(required, 'Required'), (optional, 'Optional')]) {
          for (final name in names) {
            final row = find.byKey(Key('import.column.$name'));
            expect(find.descendant(of: row, matching: find.text(name)), findsOneWidget);
            expect(
              find.descendant(of: row, matching: find.text(word)),
              findsOneWidget,
              reason: name,
            );
          }
        }
      });
    }

    testWidgets('takes a CSV file and shows the current year for students', (tester) async {
      await pump(tester, _form);
      expect(find.text('A CSV file, up to 5 MB.'), findsOneWidget);
      expect(find.text('Choose CSV file'), findsOneWidget);
      // The label carries the mark of a required field.
      expect(find.textContaining('Academic year'), findsOneWidget);
      expect(find.text('2026-2027'), findsOneWidget);
      expect(find.text('Nothing is saved yet.'), findsOneWidget);
    });

    testWidgets('asks for no year for staff, under its own title', (tester) async {
      await pump(tester, const ImportForm(kind: ImportKind.staff), kind: ImportKind.staff);
      expect(find.text('Upload staff'), findsOneWidget);
      expect(find.byKey(const Key('import.year')), findsNothing);
    });

    testWidgets('cannot check until a file went up', (tester) async {
      await pump(tester, _form);
      expect(pressed(tester, 'Check file'), isNull);
    });

    testWidgets('checks the file once it went up', (tester) async {
      await pump(tester, _filled);
      await tester.tap(bottomButton('Check file'));
      verify(() => bloc.add(const ImportCheckRequested())).called(1);
    });

    testWidgets('waits while the check is being started', (tester) async {
      await pump(tester, _filled.copyWith(starting: true));
      final button = find.descendant(of: find.byType(StickyBottomActions), matching: find.byType(AppButton));
      expect(tester.widget<AppButton>(button).loading, isTrue);
    });

    testWidgets('keeps the file and the year as they are while the check is being sent', (tester) async {
      when(() => upload.state).thenReturn(_done);
      await pump(tester, _filled.copyWith(starting: true));
      for (final key in ['document.pick', 'document.remove']) {
        expect(tester.widget<AppButton>(find.byKey(Key(key))).onPressed, isNull, reason: key);
      }
      final year = tester.widget<MasterDropdown>(find.byKey(const Key('import.year')));
      expect(year.onChanged, isNull);
    });

    testWidgets('asks for the sample file', (tester) async {
      await pump(tester, _form);
      await tester.tap(find.byKey(const Key('import.sample')));
      verify(() => bloc.add(const ImportSampleRequested())).called(1);
    });

    testWidgets('says once that the sample file was saved', (tester) async {
      whenListen(
        bloc,
        Stream.fromIterable([
          _form.copyWith(sample: SampleStep.saving),
          _form.copyWith(sample: SampleStep.saved),
          _form.copyWith(sample: SampleStep.saved, yearId: () => 'y0'),
        ]),
        initialState: _form,
      );
      await tester.pumpAppScaled(screen(), size: const Size(400, 2400));
      await tester.pumpAndSettle();
      expect(find.text('Sample file saved.'), findsOneWidget);
    });

    testWidgets('says when the sample could not be read', (tester) async {
      await pump(tester, _form.copyWith(sampleFailure: () => _failure(403, 'FORBIDDEN')));
      expect(find.byKey(const Key('import.sampleError')), findsOneWidget);
      expect(find.byKey(const Key('import.sample')), findsOneWidget);
    });

    testWidgets('says when the phone would not save the sample', (tester) async {
      await pump(tester, _form.copyWith(sampleFailure: () => const FilePickFailure(null)));
      expect(find.text('The sample file could not be saved on this phone. Try again.'), findsOneWidget);
    });

    testWidgets('chooses another year', (tester) async {
      await pump(tester, _form);
      await tester.tap(find.byKey(const Key('import.year')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2025-2026').last);
      await tester.pumpAndSettle();
      verify(() => bloc.add(const ImportYearChosen('y0'))).called(1);
    });

    for (final (status, code, words) in [
      (
        409,
        'IMPORT_ALREADY_RUNNING',
        'Another upload of this school is still running. Try again when it has finished.',
      ),
      (422, 'FILE_NOT_READY', 'The file is not ready. Choose it again.'),
      (422, 'YEAR_NOT_ACTIVE', 'This academic year is not active.'),
      (404, 'NOT_FOUND', 'What you chose could not be found. Go back and start again.'),
    ]) {
      testWidgets('says why a check was refused with $code', (tester) async {
        await pump(tester, _filled.copyWith(failure: () => _failure(status, code)));
        expect(find.descendant(of: find.byKey(const Key('import.error')), matching: find.text(words)), findsOneWidget);
      });
    }

    testWidgets('hands the file that went up to the bloc, and lets it go when the file is removed', (tester) async {
      whenListen(upload, Stream.fromIterable([_done, const FileUploadIdle()]), initialState: const FileUploadIdle());
      await pump(tester, _form);
      await tester.pump();
      verifyInOrder([
        () => bloc.add(const ImportFileChosen('f1')),
        () => bloc.add(const ImportFileChosen(null)),
      ]);
    });

    testWidgets('picks a CSV file from the phone', (tester) async {
      picking.result = csvFile;
      await pump(tester, _form);
      await tester.tap(find.byKey(const Key('document.pick')));
      await tester.pumpAndSettle();
      expect([picking.csvs, picking.documents], [1, 0]);
      verify(() => upload.add(FileUploadStarted(csvFile))).called(1);
    });
  });

  group('while it goes', () {
    testWidgets('says it is waiting before the rows are counted', (tester) async {
      await pump(tester, const ImportRunning('m1', _checkAttempt));
      expect(find.text('Checking the file'), findsOneWidget);
      expect(find.text('Waiting to start.'), findsOneWidget);
      expect(find.byType(AppProgressBar), findsNothing);
    });

    testWidgets('says how many rows are checked, with a bar, and that nothing is saved', (tester) async {
      await pump(tester, ImportRunning('m1', _checkAttempt, importRunning(processed: 4, checkOnly: true)));
      expect(find.text('4 of 10 rows done'), findsOneWidget);
      expect(tester.widget<AppProgressBar>(find.byType(AppProgressBar)).value, 0.4);
      expect(find.textContaining('Nothing is saved while the file is checked'), findsOneWidget);
    });

    for (final (kind, title, leave) in [
      (ImportKind.students, 'Adding students', 'the students appear in the list'),
      (ImportKind.staff, 'Adding staff', 'the staff appear in the list'),
    ]) {
      testWidgets('says the ${kind.name} upload carries on if the screen is left', (tester) async {
        await pump(tester, const ImportRunning('m1', _addAttempt), kind: kind);
        expect(find.text(title), findsOneWidget);
        expect(find.textContaining(leave), findsOneWidget);
      });
    }

    testWidgets('offers Check again when the connection was lost, and keeps the last count', (tester) async {
      await pump(
        tester,
        ImportLost('m1', _addAttempt, const ApiFailure.network(), importRunning(processed: 4)),
      );
      expect(find.text('4 of 10 rows done'), findsOneWidget);
      expect(find.byKey(const Key('import.lost')), findsOneWidget);
      await tester.tap(find.text('Check again'));
      verify(() => bloc.add(const ImportLookedAgain())).called(1);
    });

    testWidgets('says the upload is no longer available, not that a file or year was not found', (tester) async {
      await pump(
        tester,
        const ImportLost('m1', _addAttempt, ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')),
      );
      expect(find.textContaining('This upload is no longer available'), findsOneWidget);
      expect(find.textContaining('could not be found'), findsNothing);
    });
  });

  group('what the check found', () {
    setUp(() => when(() => upload.state).thenReturn(_done));

    testWidgets('counts the ready rows and the mistakes, and that nothing is saved', (tester) async {
      await pump(tester, _checked);
      expect(find.text('8 rows are ready, 2 have mistakes'), findsOneWidget);
      expect(find.text('students.csv · Nothing is saved yet.'), findsOneWidget);
    });

    testWidgets('says where each mistake is, what the file has, what is wrong and how to fix it', (tester) async {
      await pump(tester, _checked);
      final card = find.byKey(const Key('import.row.4.RollNumber'));
      for (final words in [
        'Row 4 · RollNumber',
        'In your file: 2',
        'RollNumber is already used in this section',
        'How to fix: Give each student in a section their own roll number.',
      ]) {
        expect(
          find.descendant(of: card, matching: find.text(words)),
          findsOneWidget,
          reason: words,
        );
      }
      // A row that is wrong as a whole names no column and has no value.
      final whole = find.byKey(const Key('import.row.9.'));
      expect(find.descendant(of: whole, matching: find.text('Row 9')), findsOneWidget);
      expect(find.descendant(of: whole, matching: find.textContaining('In your file')), findsNothing);
      expect(find.descendant(of: whole, matching: find.textContaining('How to fix')), findsNothing);
    });

    testWidgets('says a value is empty in the file', (tester) async {
      await pump(
        tester,
        ImportFinished(
          _run(
            skipped: 1,
            rowErrors: const [ImportRowError(row: 2, column: 'Name', message: 'Name is missing')],
          ),
          _checkAttempt,
        ),
      );
      expect(find.text('In your file: empty'), findsOneWidget);
    });

    testWidgets('adds the correct rows when asked', (tester) async {
      await pump(tester, _checked);
      await tester.tap(bottomButton('Add the 8 correct rows'));
      verify(() => bloc.add(const ImportConfirmed())).called(1);
    });

    testWidgets('puts the file away for a corrected one', (tester) async {
      await pump(tester, _checked);
      await tester.tap(bottomButton('Choose a corrected file'));
      verify(() => bloc.add(const ImportAnotherFileRequested())).called(1);
      verify(() => upload.add(const FileUploadCleared())).called(1);
    });

    testWidgets('keeps the file while the rows are being added', (tester) async {
      await pump(tester, const ImportFinished(checkDone, _checkAttempt, starting: true));
      await tester.tap(bottomButton('Choose a corrected file'));
      verifyNever(() => bloc.add(any()));
      verifyNever(() => upload.add(any()));
    });

    testWidgets('says why adding was refused', (tester) async {
      await pump(
        tester,
        ImportFinished(checkDone, _checkAttempt, failure: _failure(409, 'IMPORT_ALREADY_RUNNING')),
      );
      expect(find.byKey(const Key('import.error')), findsOneWidget);
    });

    for (final (kind, words) in [(ImportKind.students, 'Add 3 students'), (ImportKind.staff, 'Add 3 staff')]) {
      testWidgets('offers to add all the ${kind.name} when every row is right', (tester) async {
        await pump(tester, ImportFinished(_run(imported: 3), _checkAttempt), kind: kind);
        expect(find.text('All 3 rows are ready'), findsOneWidget);
        expect(bottomButton(words), findsOneWidget);
        expect(bottomButton('Choose another file'), findsOneWidget);
      });
    }

    testWidgets('offers only a corrected file when no row is ready', (tester) async {
      await pump(tester, ImportFinished(_run(skipped: 2, rowErrors: refusedRows), _checkAttempt));
      expect(find.text('No row is ready, 2 have mistakes'), findsOneWidget);
      expect(find.textContaining('correct row'), findsNothing);
      await tester.tap(bottomButton('Choose a corrected file'));
      verify(() => bloc.add(const ImportAnotherFileRequested())).called(1);
    });

    testWidgets('says a file with a heading row only has no rows', (tester) async {
      await pump(tester, ImportFinished(_run(), _checkAttempt));
      expect(find.text('The file has no rows'), findsOneWidget);
      expect(bottomButton('Choose another file'), findsOneWidget);
    });

    testWidgets('says why the file could not be checked', (tester) async {
      await pump(tester, ImportFinished(_run(errorCode: 'CSV_HEADER_INVALID'), _checkAttempt));
      expect(find.text('The file could not be checked'), findsOneWidget);
      expect(find.textContaining('not the column names of the sample'), findsOneWidget);
      expect(bottomButton('Choose another file'), findsOneWidget);
    });

    const twice = [
      ImportRowError(row: 2, column: 'Name', message: 'Name is missing'),
      ImportRowError(row: 2, column: 'Phone', value: '12', message: 'Phone is not a valid phone number'),
    ];

    testWidgets('gives each mistake of a row its own card, and counts the row once', (tester) async {
      await pump(tester, ImportFinished(_run(skipped: 1, rowErrors: twice), _checkAttempt));
      expect(find.textContaining('1 has a mistake'), findsOneWidget);
      expect(find.text('Row 2 · Name'), findsOneWidget);
      expect(find.text('Row 2 · Phone'), findsOneWidget);
      expect(find.byKey(const Key('import.more')), findsNothing);
    });

    testWidgets('says when only the first rows with mistakes are listed, counting rows, not mistakes', (tester) async {
      await pump(tester, ImportFinished(_run(skipped: 1500, rowErrors: twice), _checkAttempt));
      expect(find.text('Showing the first 1 of 1500 rows with mistakes.'), findsOneWidget);
    });
  });

  group('when the upload is done', () {
    testWidgets('says how many students came in, how many rows were skipped, and which', (tester) async {
      await pump(tester, _added);
      expect(find.text('Upload finished'), findsOneWidget);
      expect(find.text('8 students added, 2 rows skipped'), findsOneWidget);
      expect(find.byKey(const Key('import.row.4.RollNumber')), findsOneWidget);
      expect(find.byKey(const Key('import.more')), findsNothing);
      expect(find.byKey(const Key('import.overCapacity')), findsOneWidget);
      expect(bottomButton('Choose another file'), findsNothing);
    });

    testWidgets('counts staff as staff', (tester) async {
      await pump(tester, ImportFinished(_run(imported: 1, checkOnly: false), _addAttempt), kind: ImportKind.staff);
      expect(find.text('1 staff member added, 0 rows skipped'), findsOneWidget);
      expect(find.byKey(const Key('import.overCapacity')), findsNothing);
    });

    for (final (kind, words) in [
      (ImportKind.students, '200 students were added and 100 rows were skipped'),
      (ImportKind.staff, '200 staff were added and 100 rows were skipped'),
    ]) {
      testWidgets('says how many ${kind.name} were added before it stopped, and to upload only the rest', (
        tester,
      ) async {
        await pump(
          tester,
          ImportFinished(
            _run(imported: 200, skipped: 100, checkOnly: false, errorCode: 'IMPORT_FAILED'),
            _addAttempt,
          ),
          kind: kind,
        );
        expect(find.text('The upload stopped part-way'), findsOneWidget);
        expect(find.textContaining(words), findsOneWidget);
        expect(find.textContaining('Upload only the rows of the file that were not added'), findsOneWidget);
        // Some rows are in, so the same file is not offered again.
        expect(bottomButton('Choose another file'), findsNothing);
      });
    }

    testWidgets('lets the file be chosen again when the run read no row', (tester) async {
      await pump(tester, const ImportFinished(importRefused, _addAttempt));
      expect(find.text('The upload could not run'), findsOneWidget);
      expect(find.textContaining('students added'), findsNothing);
      await tester.tap(bottomButton('Choose another file'));
      verify(() => bloc.add(const ImportAnotherFileRequested())).called(1);
      verify(() => upload.add(const FileUploadCleared())).called(1);
    });
  });

  group('closing', () {
    /// Opens the screen from a list, taps what [close] finds, and answers what the list gets back.
    Future<bool?> closedBy(WidgetTester tester, ImportState state, Finder Function() close) async {
      when(() => bloc.state).thenReturn(state);
      bool? result;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () async => result = await context.push<bool>('/import'),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(path: '/import', builder: (_, _) => screen()),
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
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(close());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ImportView), findsNothing);
      return result;
    }

    Finder back() => find.byTooltip('Back');

    for (final (name, state, started) in <(String, ImportState, bool)>[
      ('the form', _form, false),
      ('the check', const ImportRunning('m1', _checkAttempt), false),
      ('what the check found', _checked, false),
      ('rows being added', const ImportFinished(checkDone, _checkAttempt, starting: true), true),
      ('a refusal to add', const ImportFinished(checkDone, _checkAttempt, failure: ApiFailure.network()), true),
      ('the upload while it goes', const ImportRunning('m1', _addAttempt), true),
      ('the result', _added, true),
    ]) {
      testWidgets('from the back arrow of $name tells the list $started', (tester) async {
        expect(await closedBy(tester, state, back), started);
      });
    }

    testWidgets('closes with true from Done, so the list reads again', (tester) async {
      expect(await closedBy(tester, _added, () => find.text('Done')), isTrue);
    });

    testWidgets('tells the list true from the phone’s back too', (tester) async {
      when(() => bloc.state).thenReturn(_added);
      await tester.pumpAppScaled(screen());
      expect(tester.widget<PopScope<bool>>(find.byType(PopScope<bool>)).canPop, isFalse);
    });
  });

  group('at a large text scale on a small phone', () {
    setUp(() => when(() => upload.state).thenReturn(_done));

    for (final (name, state) in <(String, ImportState)>[
      ('the form', _filled.copyWith(failure: () => _failure(409, 'IMPORT_ALREADY_RUNNING'))),
      ('the staff form', const ImportForm(kind: ImportKind.staff)),
      ('the progress', ImportLost('m1', _addAttempt, const ApiFailure.network(), importRunning(processed: 4))),
      (
        'what the check found',
        ImportFinished(checkDone, _checkAttempt, failure: _failure(409, 'IMPORT_ALREADY_RUNNING')),
      ),
      ('the result', _added),
      (
        'the result of an upload that stopped part-way',
        ImportFinished(
          _run(imported: 200, skipped: 100, checkOnly: false, errorCode: 'IMPORT_FAILED', overCapacity: true),
          _addAttempt,
        ),
      ),
    ]) {
      testWidgets('$name reads whole', (tester) async {
        final kind = state is ImportForm ? state.kind : ImportKind.students;
        await pump(tester, state, kind: kind, textScale: 2, size: const Size(320, 6000));
        expect(tester.takeException(), isNull);
        // A word wider than a card's text at this size, such as a file name, has to wrap.
        expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
      });
    }
  });
}
