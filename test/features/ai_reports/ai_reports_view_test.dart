import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_reports_repository.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/view/ai_report_page.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/view/ai_reports_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/ai_reports.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

void main() {
  late MockAiReportsRepository repository;

  setUpAll(() => registerFallbackValue(AiReportStatus.fresh));
  setUp(() {
    repository = MockAiReportsRepository();
    getIt.registerSingleton<AiReportsRepository>(repository);
  });
  tearDown(getIt.reset);

  void listAnswers(List<AiReport> reports, {String? nextCursor}) =>
      when(
        () => repository.reports(
          status: any(named: 'status'),
          cursor: any(named: 'cursor'),
        ),
      ).thenAnswer(
        (_) async => AiReportsBatch(reports, nextCursor: nextCursor),
      );

  group('the list', () {
    Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
      await tester.pumpAppScaled(const AiReportsPage(), textScale: textScale, size: const Size(320, 1400));
      await tester.pumpAndSettle();
    }

    testWidgets('lists each report with its school, reason, day and status', (tester) async {
      listAnswers([
        aiReport(),
        aiReport(id: 'r2', reason: AiReportReason.unsafe, status: AiReportStatus.inReview),
        aiReport(id: 'r3', reason: AiReportReason.other, status: AiReportStatus.resolved, answer: null),
      ]);
      await pump(tester);
      expect(find.text('Green Valley School'), findsNWidgets(3));
      expect(find.text('Wrong answer'), findsOneWidget);
      expect(find.text('Suspicious or unsafe'), findsOneWidget);
      expect(find.text('14-12-2026'), findsNWidgets(3));
      expect(find.text('In review'), findsNWidgets(2)); // the filter chip and the report
      expect(find.text('Resolved'), findsNWidgets(2));
      expect(find.text('New'), findsNWidgets(2));
    });

    testWidgets('a status chosen narrows the list, and All takes it away', (tester) async {
      listAnswers([aiReport()]);
      await pump(tester);
      await tester.tap(find.descendant(of: find.byKey(const Key('aiReports.status')), matching: find.text('Resolved')));
      await tester.pumpAndSettle();
      verify(() => repository.reports(status: AiReportStatus.resolved)).called(1);
      await tester.tap(find.descendant(of: find.byKey(const Key('aiReports.status')), matching: find.text('All')));
      await tester.pumpAndSettle();
      verify(() => repository.reports()).called(greaterThanOrEqualTo(1));
    });

    testWidgets('says so when there is none, and when none has the status', (tester) async {
      listAnswers([]);
      await pump(tester);
      expect(find.text('No student or parent has reported an answer.'), findsOneWidget);
      await tester.tap(find.descendant(of: find.byKey(const Key('aiReports.status')), matching: find.text('Resolved')));
      await tester.pumpAndSettle();
      expect(find.text('No report has this status.'), findsOneWidget);
    });

    testWidgets('says why the list could not be read, and reads it again on Try again', (tester) async {
      when(
        () => repository.reports(
          status: any(named: 'status'),
          cursor: any(named: 'cursor'),
        ),
      ).thenThrow(const ApiFailure.network());
      await pump(tester);
      expect(find.byKey(const Key('aiReports.failed')), findsOneWidget);
      listAnswers([aiReport()]);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aiReports.card.r1')), findsOneWidget);
    });

    testWidgets('says the list is not for this role on a 403', (tester) async {
      when(
        () => repository.reports(
          status: any(named: 'status'),
          cursor: any(named: 'cursor'),
        ),
      ).thenThrow(const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'));
      await pump(tester);
      expect(find.byKey(const Key('aiReports.forbidden')), findsOneWidget);
    });

    testWidgets('Load more adds the next page with its cursor, and goes when there is no more', (tester) async {
      when(
        () => repository.reports(status: any(named: 'status')),
      ).thenAnswer((_) async => AiReportsBatch([aiReport()], nextCursor: 'c2'));
      when(
        () => repository.reports(
          status: any(named: 'status'),
          cursor: 'c2',
        ),
      ).thenAnswer((_) async => AiReportsBatch([aiReport(id: 'r2')]));
      await pump(tester);
      await tester.tap(find.byKey(const Key('aiReports.more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aiReports.card.r1')), findsOneWidget);
      expect(find.byKey(const Key('aiReports.card.r2')), findsOneWidget);
      expect(find.byKey(const Key('aiReports.more')), findsNothing);
    });

    testWidgets('a failed Load more says why and keeps the reports', (tester) async {
      when(
        () => repository.reports(status: any(named: 'status')),
      ).thenAnswer((_) async => AiReportsBatch([aiReport()], nextCursor: 'c2'));
      when(
        () => repository.reports(
          status: any(named: 'status'),
          cursor: 'c2',
        ),
      ).thenThrow(const ApiFailure.network());
      await pump(tester);
      await tester.tap(find.byKey(const Key('aiReports.more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aiReports.moreFailed')), findsOneWidget);
      expect(find.byKey(const Key('aiReports.card.r1')), findsOneWidget);
      // The button now offers the same page again.
      expect(
        find.descendant(of: find.byKey(const Key('aiReports.more')), matching: find.text('Try again')),
        findsOneWidget,
      );
    });

    testWidgets('a tap on a report opens it', (tester) async {
      listAnswers([aiReport(id: 'rep/1')]);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const AiReportsPage()),
          GoRoute(
            path: AppRoutes.aiReportPattern,
            builder: (_, state) => Text('opened ${state.pathParameters['id']}'),
          ),
        ],
      );
      addTearDown(router.dispose);
      tester.view
        ..physicalSize = const Size(320, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('aiReports.card.rep/1')));
      await tester.pumpAndSettle();
      expect(find.text('opened rep/1'), findsOneWidget);
    });

    testWidgets('large text on a narrow phone: nothing is cut', (tester) async {
      listAnswers([aiReport(reason: AiReportReason.unsafe, status: AiReportStatus.inReview)]);
      await pump(tester, textScale: 2);
      expect(clippedParagraphs(tester, unbreakable: 150), isEmpty);
    });
  });

  group('one report', () {
    Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
      await tester.pumpAppScaled(
        const AiReportPage(id: 'r1'),
        textScale: textScale,
        size: const Size(320, 1400),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'a new report shows why, what the student or parent wrote and the answer, and that BravyNix has not looked',
      (
        tester,
      ) async {
        when(() => repository.report('r1')).thenAnswer(
          (_) async => aiReport(reason: AiReportReason.other, comment: 'It told my child something wrong'),
        );
        await pump(tester);
        expect(find.text('Green Valley School'), findsOneWidget);
        expect(find.text('Other'), findsOneWidget);
        expect(find.text('14-12-2026'), findsOneWidget);
        expect(find.byKey(const Key('aiReport.comment')), findsOneWidget);
        expect(find.text('Paris is in Germany.'), findsOneWidget);
        expect(find.text('BravyNix has not looked at this report yet.'), findsOneWidget);
      },
    );

    testWidgets('a report in review says BravyNix is looking at it', (tester) async {
      when(() => repository.report('r1')).thenAnswer((_) async => aiReport(status: AiReportStatus.inReview));
      await pump(tester);
      expect(find.text('BravyNix is looking at this report.'), findsOneWidget);
    });

    testWidgets('a resolved report shows what BravyNix did and that the answer and chat are gone', (tester) async {
      when(() => repository.report('r1')).thenAnswer(
        (_) async => aiReport(status: AiReportStatus.resolved, answer: null, note: 'Prompt fixed'),
      );
      await pump(tester);
      expect(find.text('Prompt fixed'), findsOneWidget);
      expect(find.byKey(const Key('aiReport.answer')), findsNothing);
      expect(find.byKey(const Key('aiReport.deleted')), findsOneWidget);
      expect(find.text('Resolved on'), findsOneWidget);
    });

    testWidgets('a report outside the schools says so, with no Try again', (tester) async {
      when(() => repository.report('r1')).thenThrow(const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'));
      await pump(tester);
      expect(find.text('This report could not be found. It may belong to another school.'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a network failure offers Try again, which reads the report once more', (tester) async {
      when(() => repository.report('r1')).thenThrow(const ApiFailure.network());
      await pump(tester);
      expect(find.byKey(const Key('aiReport.failed')), findsOneWidget);
      when(() => repository.report('r1')).thenAnswer((_) async => aiReport());
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Green Valley School'), findsOneWidget);
    });

    testWidgets('large text on a narrow phone: nothing is cut', (tester) async {
      when(() => repository.report('r1')).thenAnswer(
        (_) async => aiReport(reason: AiReportReason.unsafe, comment: 'Please look at this answer soon'),
      );
      await pump(tester, textScale: 2);
      expect(clippedParagraphs(tester, unbreakable: 150), isEmpty);
    });
  });
}
