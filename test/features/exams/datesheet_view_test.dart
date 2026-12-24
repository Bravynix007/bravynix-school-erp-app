import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_publish_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_sections_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/datesheet_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_form_page.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/exam_papers.dart';
import '../../helpers/exams.dart';
import '../../helpers/pump_app.dart';

class _MockPapersBloc extends MockBloc<ListEvent, ListState<ExamPaper>> implements DatesheetBloc;

class _MockSectionsBloc extends MockBloc<ListEvent, ListState<SectionChoice>> implements DatesheetSectionsBloc;

class _MockPublishBloc extends MockBloc<DatesheetPublishRequested, DatesheetPublishState>
    implements DatesheetPublishBloc;

const _sections = [
  SectionChoice(id: 'e1', name: 'Class 1 · Section A', classId: 'k1'),
  SectionChoice(id: 'e2', name: 'Class 1 · Blue', classId: 'k1'),
];

void main() {
  late _MockPapersBloc papers;
  late _MockSectionsBloc sections;
  late _MockPublishBloc publish;
  setUpAll(() {
    registerFallbackValue(const ListRequested());
    registerFallbackValue(const PaperRemoved(mathsPaper));
    registerFallbackValue(const DatesheetSectionChosen(null));
    registerFallbackValue(const DatesheetPublishRequested());
  });
  setUp(() {
    papers = _MockPapersBloc();
    sections = _MockSectionsBloc();
    publish = _MockPublishBloc();
    when(() => papers.sectionId).thenReturn(null);
    when(() => sections.state).thenReturn(const ListLoaded<SectionChoice>(_sections));
    when(() => publish.state).thenReturn(const DatesheetUnpublished(termOne));
  });

  Widget view() => Scaffold(
    body: MultiBlocProvider(
      providers: [
        BlocProvider<DatesheetBloc>.value(value: papers),
        BlocProvider<DatesheetSectionsBloc>.value(value: sections),
        BlocProvider<DatesheetPublishBloc>.value(value: publish),
      ],
      child: const DatesheetView(exam: termOne),
    ),
  );

  Future<void> pump(WidgetTester tester, ListState<ExamPaper> state, {double textScale = 1}) {
    when(() => papers.state).thenReturn(state);
    return tester.pumpAppScaled(view(), textScale: textScale, size: const Size(400, 1600));
  }

  /// The view on a router, with the paper form answering [saved] when it closes, and recording what it was given.
  Future<List<Object?>> pumpWithForm(WidgetTester tester, ListState<ExamPaper> state, {required bool saved}) async {
    when(() => papers.state).thenReturn(state);
    tester.view
      ..physicalSize = const Size(400, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <Object?>[];
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => view()),
        GoRoute(
          path: AppRoutes.examPaperForm,
          builder: (context, routeState) {
            opened.add(routeState.extra);
            return TextButton(onPressed: () => context.pop(saved), child: const Text('form'));
          },
        ),
        GoRoute(
          path: AppRoutes.marksSheet,
          builder: (context, routeState) {
            opened.add(routeState.extra);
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
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    return opened;
  }

  testWidgets('names the exam and its days, and lists the papers by day with how many each has', (tester) async {
    await pump(tester, const ListLoaded<ExamPaper>([mathsPaper, scienceBPaper, artPaper]));
    expect(find.text('Term 1: 10-08-2026 to 14-08-2026'), findsOneWidget);
    expect(find.text('Monday, 10-08-2026'), findsOneWidget);
    expect(find.text('Tuesday, 11-08-2026'), findsOneWidget);
    expect(find.text('2 papers'), findsOneWidget);
    expect(find.text('1 paper'), findsOneWidget);
    expect(find.byKey(const ValueKey('datesheet.paper.p1')), findsOneWidget);
    expect(find.byKey(const ValueKey('datesheet.paper.p3')), findsOneWidget);
    expect(find.byKey(const ValueKey('datesheet.paper.p2')), findsOneWidget);
  });

  testWidgets('shows a paper with its section, time, room, marks and the people on it', (tester) async {
    await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
    final card = find.byKey(const ValueKey('datesheet.paper.p1'));
    for (final line in [
      'Mathematics',
      'Class 1 · Section A',
      '09:00 to 11:00',
      'Room: 12A',
      'Maximum 100, passing 35',
      'Subject teacher: Kavya Nair',
      'Invigilator: Dev Menon',
    ]) {
      expect(
        find.descendant(of: card, matching: find.text(line)),
        findsOneWidget,
        reason: line,
      );
    }
  });

  testWidgets('leaves out the room and the people a paper does not have', (tester) async {
    await pump(tester, const ListLoaded<ExamPaper>([artPaper]));
    expect(find.textContaining('Room'), findsNothing);
    expect(find.textContaining('Subject teacher'), findsNothing);
    expect(find.textContaining('Invigilator'), findsNothing);
  });

  group('publishing', () {
    testWidgets('offers Publish datesheet, and asks first', (tester) async {
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      await tester.tap(find.byKey(const Key('datesheet.publish')));
      await tester.pumpAndSettle();
      expect(find.text('Publish the datesheet?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => publish.add(any()));
    });

    testWidgets('publishes once confirmed', (tester) async {
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      await tester.tap(find.byKey(const Key('datesheet.publish')));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Publish datesheet')));
      await tester.pumpAndSettle();
      verify(() => publish.add(const DatesheetPublishRequested())).called(1);
    });

    testWidgets('says the datesheet is out, and offers no second publishing', (tester) async {
      when(() => publish.state).thenReturn(const DatesheetPublished(termOneOut));
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      expect(find.byKey(const Key('datesheet.published')), findsOneWidget);
      expect(find.byKey(const Key('datesheet.publish')), findsNothing);
    });

    testWidgets('shows the publishing at work and cannot be started again', (tester) async {
      when(() => publish.state).thenReturn(const DatesheetUnpublished(termOne, publishing: true));
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      final button = tester.widget<FilledButton>(
        find.descendant(of: find.byKey(const Key('datesheet.publish')), matching: find.byType(FilledButton)),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('says why it was refused', (tester) async {
      when(() => publish.state).thenReturn(
        const DatesheetUnpublished(
          termOne,
          failure: ApiFailure(statusCode: 422, code: 'DATESHEET_EMPTY', message: 'x'),
        ),
      );
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      expect(find.byKey(const Key('datesheet.publishFailed')), findsOneWidget);
      expect(find.text('Add at least one paper before publishing the datesheet.'), findsOneWidget);
    });

    testWidgets('says the datesheet was published', (tester) async {
      whenListen(
        publish,
        Stream.fromIterable([const DatesheetPublished(termOneOut)]),
        initialState: const DatesheetUnpublished(termOne),
      );
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      await tester.pump();
      expect(find.text('Datesheet published'), findsWidgets);
    });
  });

  group('removing', () {
    testWidgets('asks first, and does nothing when cancelled', (tester) async {
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      await tester.tap(find.byKey(const ValueKey('datesheet.remove.p1')));
      await tester.pumpAndSettle();
      expect(find.text('Remove the Mathematics paper?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => papers.add(any(that: isA<PaperRemoved>())));
    });

    testWidgets('goes ahead once confirmed', (tester) async {
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      await tester.tap(find.byKey(const ValueKey('datesheet.remove.p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Remove')));
      await tester.pumpAndSettle();
      verify(() => papers.add(const PaperRemoved(mathsPaper))).called(1);
    });

    testWidgets('shows the paper being removed at work, and lets no paper be changed meanwhile', (tester) async {
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper, artPaper], busyId: 'p2'));
      Finder spinnerIn(String key) =>
          find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(CircularProgressIndicator));
      expect(spinnerIn('datesheet.remove.p2'), findsOneWidget);
      expect(spinnerIn('datesheet.remove.p1'), findsNothing);
      OutlinedButton edit(String id) => tester.widget<OutlinedButton>(
        find.descendant(of: find.byKey(ValueKey('datesheet.edit.$id')), matching: find.byType(OutlinedButton)),
      );
      expect(edit('p1').onPressed, isNull);
      expect(edit('p2').onPressed, isNull);
    });

    testWidgets('says why a removal was refused, above the papers', (tester) async {
      await pump(
        tester,
        const ListLoaded<ExamPaper>(
          [mathsPaper],
          actionFailure: ApiFailure(statusCode: 409, code: 'PAPER_HAS_MARKS', message: 'x'),
        ),
      );
      expect(find.byKey(const Key('datesheet.actionFailed')), findsOneWidget);
      expect(find.textContaining('Marks are entered for this paper'), findsOneWidget);
    });

    testWidgets('says a paper was removed', (tester) async {
      whenListen(
        papers,
        Stream.fromIterable([
          const ListLoaded<ExamPaper>([mathsPaper], changed: artPaper),
        ]),
        initialState: const ListLoaded<ExamPaper>([mathsPaper, artPaper]),
      );
      await tester.pumpAppScaled(view(), size: const Size(400, 1600));
      await tester.pump();
      expect(find.text('Paper removed'), findsOneWidget);
    });
  });

  group('the paper form', () {
    testWidgets('Add paper opens it for the exam, and reads the papers again once saved', (tester) async {
      final opened = await pumpWithForm(tester, const ListLoaded<ExamPaper>([mathsPaper]), saved: true);
      await tester.tap(find.byKey(const Key('datesheet.add')));
      await tester.pumpAndSettle();
      final args = opened.single! as PaperFormArgs;
      expect(args.exam, termOne);
      expect(args.paper, isNull);
      expect(args.sectionId, isNull);
      verifyNever(() => papers.add(const ListRequested()));
      await tester.tap(find.text('form'));
      await tester.pumpAndSettle();
      verify(() => papers.add(const ListRequested())).called(1);
    });

    testWidgets('a new paper starts in the section the papers are narrowed to', (tester) async {
      when(() => papers.sectionId).thenReturn('e2');
      final opened = await pumpWithForm(tester, const ListLoaded<ExamPaper>([scienceBPaper]), saved: false);
      await tester.tap(find.byKey(const Key('datesheet.add')));
      await tester.pumpAndSettle();
      expect((opened.single! as PaperFormArgs).sectionId, 'e2');
    });

    testWidgets('the empty datesheet opens it too', (tester) async {
      final opened = await pumpWithForm(tester, const ListLoaded<ExamPaper>([]), saved: false);
      await tester.tap(find.widgetWithText(FilledButton, 'Add paper'));
      await tester.pumpAndSettle();
      expect((opened.single! as PaperFormArgs).paper, isNull);
    });

    testWidgets('Marks opens the marks of that paper, named with its exam', (tester) async {
      final opened = await pumpWithForm(tester, const ListLoaded<ExamPaper>([mathsPaper, artPaper]), saved: false);
      await tester.tap(find.byKey(const ValueKey('datesheet.marks.p2')));
      await tester.pumpAndSettle();
      expect(find.text('marks'), findsOneWidget);
      final args = opened.single! as MarksSheetArgs;
      expect((args.paperId, args.subject, args.examName), ('p2', artPaper.subjectName, 'Term 1'));
    });

    testWidgets('Edit hands over the paper, and leaves the papers alone when cancelled', (tester) async {
      final opened = await pumpWithForm(tester, const ListLoaded<ExamPaper>([mathsPaper, artPaper]), saved: false);
      await tester.tap(find.byKey(const ValueKey('datesheet.edit.p2')));
      await tester.pumpAndSettle();
      expect((opened.single! as PaperFormArgs).paper, artPaper);
      await tester.tap(find.text('form'));
      await tester.pumpAndSettle();
      verifyNever(() => papers.add(const ListRequested()));
    });
  });

  group('the section pill', () {
    testWidgets('opens a sheet of the sections with Any, and narrows the papers to the one chosen', (tester) async {
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      await tester.tap(find.text('Section'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('datesheetSection.any')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('datesheetSection.option.e2')));
      await tester.pumpAndSettle();
      verify(() => papers.add(const DatesheetSectionChosen('e2'))).called(1);
    });

    testWidgets('shows the section that is chosen, and Clear brings every section back', (tester) async {
      when(() => papers.sectionId).thenReturn('e2');
      await pump(tester, const ListLoaded<ExamPaper>([scienceBPaper]));
      expect(find.text('Section: Class 1 · Blue'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      verify(() => papers.add(const DatesheetSectionChosen(null))).called(1);
    });

    testWidgets('choosing Any when a section is chosen clears it, and choosing the same one does nothing', (
      tester,
    ) async {
      when(() => papers.sectionId).thenReturn('e2');
      await pump(tester, const ListLoaded<ExamPaper>([scienceBPaper]));
      await tester.tap(find.text('Section: Class 1 · Blue'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('datesheetSection.option.e2')));
      await tester.pumpAndSettle();
      verifyNever(() => papers.add(any(that: isA<DatesheetSectionChosen>())));
      await tester.tap(find.text('Section: Class 1 · Blue'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('datesheetSection.any')));
      await tester.pumpAndSettle();
      verify(() => papers.add(const DatesheetSectionChosen(null))).called(1);
    });

    testWidgets('keeps its place while the sections are read, and is left out when there are none', (tester) async {
      when(() => sections.state).thenReturn(const ListLoading<SectionChoice>());
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      expect(find.text('Section'), findsNothing);
      expect(tester.widget<AppFilterBarSkeleton>(find.byType(AppFilterBarSkeleton)).pills, 1);
      await tester.pumpWidget(const SizedBox());
      when(() => sections.state).thenReturn(const ListLoaded<SectionChoice>([]));
      await pump(tester, const ListLoaded<ExamPaper>([mathsPaper]));
      expect(find.text('Section'), findsNothing);
      expect(find.byType(AppFilterBarSkeleton), findsNothing);
    });
  });

  testWidgets('invites the first paper when there is none', (tester) async {
    await pump(tester, const ListLoaded<ExamPaper>([]));
    expect(find.text('No papers yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add paper'), findsOneWidget);
    expect(find.byKey(const Key('datesheet.publish')), findsNothing);
  });

  testWidgets('says a section with no papers has none, rather than that the datesheet is empty', (tester) async {
    when(() => papers.sectionId).thenReturn('e2');
    await pump(tester, const ListLoaded<ExamPaper>([]));
    expect(find.byKey(const Key('datesheet.noMatch')), findsOneWidget);
    expect(find.text('No papers for this section'), findsOneWidget);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const ListLoading<ExamPaper>());
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('says why it failed, and loads again on Try again', (tester) async {
    await pump(tester, const ListFailed<ExamPaper>(ApiFailure.network()));
    expect(find.byKey(const Key('datesheet.failed')), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => papers.add(const ListRequested())).called(1);
  });

  testWidgets('says a role that may not see the datesheet has no access', (tester) async {
    await pump(tester, const ListFailed<ExamPaper>(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')));
    expect(find.byKey(const Key('datesheet.forbidden')), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(tester, const ListLoaded<ExamPaper>([mathsPaper, scienceBPaper, artPaper]), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 400 - 4 * 16), isEmpty);
  });
}
