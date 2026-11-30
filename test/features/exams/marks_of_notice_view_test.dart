import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_of_notice_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/marks_sheets.dart';
import '../../helpers/mocks.dart';

/// What a notice about a marks sheet opens (EXM-25, then the marks of its paper).
void main() {
  late MockMarksSheetsRepository repository;
  setUp(() {
    repository = MockMarksSheetsRepository();
    getIt.registerSingleton<MarksSheetsRepository>(repository);
  });
  tearDown(getIt.reset);

  const lockedMaths = SheetSummary(
    id: 'm1',
    paperId: 'p1',
    status: SheetStatus.locked,
    examName: 'Term 1',
    subjectName: 'Mathematics',
    examDate: '2026-08-10',
    studentCount: 30,
    absentCount: 2,
  );
  const cancelledMaths = SheetSummary(
    id: 'm1',
    paperId: 'p1',
    status: SheetStatus.cancelled,
    examName: 'Term 1',
    subjectName: 'Mathematics',
    examDate: '2026-08-10',
    studentCount: 30,
    absentCount: 2,
  );

  /// The page on a router whose marks route records what it was given, as the inbox sends a notice there.
  Future<List<Object?>> pump(WidgetTester tester, {double textScale = 1, Size size = const Size(400, 800)}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <Object?>[];
    final router = GoRouter(
      initialLocation: AppRoutes.marksOf('m1'),
      routes: [
        GoRoute(
          path: AppRoutes.marksOfNotice,
          builder: (_, state) => MarksOfNoticePage(sheetId: state.uri.queryParameters['sheetId']!),
        ),
        GoRoute(
          path: AppRoutes.marksSheet,
          builder: (_, state) {
            opened.add(state.extra);
            return const Text('marks');
          },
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
    await tester.pumpAndSettle();
    return opened;
  }

  testWidgets("opens the marks of the sheet's paper, in the notice's place, for a sheet to verify", (tester) async {
    when(() => repository.summary('m1')).thenAnswer((_) async => submittedMaths);
    final opened = await pump(tester);
    verify(() => repository.summary('m1')).called(1);
    expect(find.text('marks'), findsOneWidget);
    final args = opened.single! as MarksSheetArgs;
    expect([args.paperId, args.subject, args.examName], ['p1', 'Mathematics', 'Term 1']);
  });

  testWidgets('opens the marks of a sheet locked since, which that screen shows read-only', (tester) async {
    when(() => repository.summary('m1')).thenAnswer((_) async => lockedMaths);
    final opened = await pump(tester);
    expect(find.text('marks'), findsOneWidget);
    expect((opened.single! as MarksSheetArgs).paperId, 'p1');
  });

  testWidgets('says a sheet cancelled since was cancelled, rather than open its paper as a blank form', (tester) async {
    when(() => repository.summary('m1')).thenAnswer((_) async => cancelledMaths);
    final opened = await pump(tester);
    expect(find.byKey(const Key('marksNotice.cancelled')), findsOneWidget);
    expect(find.text('This marks sheet was cancelled'), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('says a sheet it cannot find is gone, and reads again on Try again', (tester) async {
    when(
      () => repository.summary('m1'),
    ).thenAnswer((_) async => throw const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'));
    await pump(tester);
    expect(find.byKey(const Key('marksNotice.failed')), findsOneWidget);
    expect(find.text('This paper could not be found. It may have been removed.'), findsOneWidget);
    when(() => repository.summary('m1')).thenAnswer((_) async => submittedMaths);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('marks'), findsOneWidget);
  });

  testWidgets('says an Owner or Admin only reads it when the role is refused', (tester) async {
    when(
      () => repository.summary('m1'),
    ).thenAnswer((_) async => throw const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'));
    await pump(tester);
    expect(find.byKey(const Key('marksNotice.forbidden')), findsOneWidget);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    when(() => repository.summary('m1')).thenAnswer((_) async => cancelledMaths);
    await pump(tester, textScale: 2, size: const Size(320, 640));
    expect(find.byKey(const Key('marksNotice.cancelled')), findsOneWidget);
    expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
  });
}
