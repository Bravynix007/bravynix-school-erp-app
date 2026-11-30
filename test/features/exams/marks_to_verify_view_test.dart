import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_to_verify_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_to_verify_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/marks_sheets.dart';
import '../../helpers/pump_app.dart';

class _MockBloc extends MockBloc<ListEvent, ListState<SheetSummary>> implements MarksToVerifyBloc;

/// Home → Marks to verify (EXM-17).
void main() {
  late _MockBloc bloc;
  setUpAll(() {
    registerFallbackValue(const ListRequested());
    registerFallbackValue(const VerifyStatusChosen(SheetStatus.draft));
  });
  setUp(() {
    bloc = _MockBloc();
    when(() => bloc.status).thenReturn(SheetStatus.submitted);
  });

  Widget view() => Scaffold(
    body: BlocProvider<MarksToVerifyBloc>.value(value: bloc, child: const MarksToVerifyView()),
  );

  Future<void> pump(
    WidgetTester tester,
    ListState<SheetSummary> state, {
    double textScale = 1,
    Size size = const Size(400, 1200),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(view(), textScale: textScale, size: size);
  }

  /// The list on a router, with the marks route recording what it was given.
  Future<List<Object?>> pumpWithMarks(WidgetTester tester, ListState<SheetSummary> state) async {
    when(() => bloc.state).thenReturn(state);
    final opened = <Object?>[];
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => view()),
        GoRoute(
          path: AppRoutes.marksSheet,
          builder: (context, routeState) {
            opened.add(routeState.extra);
            return TextButton(onPressed: () => context.pop(), child: const Text('marks'));
          },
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
    return opened;
  }

  testWidgets('lists each sheet with its paper, exam, section, counts and who entered and submitted it', (
    tester,
  ) async {
    await pump(tester, const ListLoaded<SheetSummary>([submittedMaths]));
    final card = find.byKey(const ValueKey('marksVerify.sheet.m1'));
    expect(card, findsOneWidget);
    for (final text in [
      'Mathematics',
      'To verify',
      'Exam: Term 1',
      'Class 1 · Section A',
      'Paper on 10-08-2026',
      '30 students, 2 absent',
      'Entered by Anna Rao',
      'Submitted by Priya Nair on 12-08-2026 10:30',
    ]) {
      expect(
        find.descendant(of: card, matching: find.text(text)),
        findsOneWidget,
        reason: text,
      );
    }
  });

  testWidgets('says "To verify" in the pill, and the empty list in words', (tester) async {
    await pump(tester, const ListLoaded<SheetSummary>([]));
    expect(find.text('Show: To verify'), findsOneWidget);
    expect(find.byKey(const Key('marksVerify.empty')), findsOneWidget);
    expect(find.text('No sheets here'), findsOneWidget);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const ListLoading<SheetSummary>());
    expect(find.byType(SkeletonCards), findsOneWidget);
    expect(find.byKey(const Key('marksVerify.empty')), findsNothing);
  });

  testWidgets('says why it failed, and reads again on Try again', (tester) async {
    await pump(tester, const ListFailed<SheetSummary>(ApiFailure.network()));
    expect(find.byKey(const Key('marksVerify.failed')), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const ListRequested())).called(1);
  });

  testWidgets('says plainly that a role that does not verify has no access', (tester) async {
    await pump(
      tester,
      const ListFailed<SheetSummary>(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
    );
    expect(find.byKey(const Key('marksVerify.forbidden')), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('the status pill offers To verify, Draft and Locked, and lists the one chosen', (tester) async {
    await pump(tester, const ListLoaded<SheetSummary>([]));
    await tester.tap(find.text('Show: To verify'));
    await tester.pumpAndSettle();
    for (final status in [SheetStatus.submitted, SheetStatus.draft, SheetStatus.locked]) {
      expect(find.byKey(ValueKey('marksVerifyStatus.option.${status.code}')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('marksVerifyStatus.option.0')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('marksVerifyStatus.option.3')));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const VerifyStatusChosen(SheetStatus.locked))).called(1);
  });

  testWidgets('choosing the status already shown asks for nothing', (tester) async {
    await pump(tester, const ListLoaded<SheetSummary>([]));
    await tester.tap(find.text('Show: To verify'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('marksVerifyStatus.option.2')));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('opens the marks of the paper, and reads the list again on the way back', (tester) async {
    final opened = await pumpWithMarks(tester, const ListLoaded<SheetSummary>([submittedMaths]));
    await tester.tap(find.byKey(const ValueKey('marksVerify.sheet.m1')));
    await tester.pumpAndSettle();
    final args = opened.single! as MarksSheetArgs;
    expect((args.paperId, args.subject, args.examName), ('p1', 'Mathematics', 'Term 1'));
    verifyNever(() => bloc.add(const ListRequested()));
    await tester.tap(find.text('marks'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const ListRequested())).called(1);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(
      tester,
      const ListLoaded<SheetSummary>([submittedMaths, submittedMaths]),
      textScale: 2,
      size: const Size(320, 1800),
    );
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
  });
}
