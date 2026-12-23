import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_years_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exams_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_form_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exams_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/exams.dart';
import '../../helpers/pump_app.dart';

class _MockExamsBloc extends MockBloc<ListEvent, ListState<Exam>> implements ExamsBloc;

class _MockYearsBloc extends MockBloc<ListEvent, ListState<AcademicYear>> implements ExamYearsBloc;

void main() {
  late _MockExamsBloc bloc;
  late _MockYearsBloc years;
  setUpAll(() {
    registerFallbackValue(const ListRequested());
    registerFallbackValue(const ExamDeactivated(termOne));
    registerFallbackValue(const ExamYearChosen('y0'));
  });
  setUp(() {
    bloc = _MockExamsBloc();
    years = _MockYearsBloc();
    when(() => bloc.institutionId).thenReturn('i1');
    when(() => bloc.academicYearId).thenReturn(null);
    when(() => years.state).thenReturn(const ListLoaded<AcademicYear>([currentYear, earlierYear]));
  });

  Widget view() => Scaffold(
    body: MultiBlocProvider(
      providers: [
        BlocProvider<ExamsBloc>.value(value: bloc),
        BlocProvider<ExamYearsBloc>.value(value: years),
      ],
      child: const ExamsView(),
    ),
  );

  Future<void> pump(WidgetTester tester, ListState<Exam> state, {double textScale = 1}) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(view(), textScale: textScale, size: const Size(400, 1200));
  }

  /// The list on a router, with the form route answering [saved] when it closes, and recording what it was given.
  Future<List<Object?>> pumpWithForm(WidgetTester tester, ListState<Exam> state, {required bool saved}) async {
    when(() => bloc.state).thenReturn(state);
    final opened = <Object?>[];
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => view()),
        GoRoute(
          path: AppRoutes.examForm,
          builder: (context, routeState) {
            opened.add(routeState.extra);
            return TextButton(onPressed: () => context.pop(saved), child: const Text('form'));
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

  testWidgets('a person can reach and read every control: tap targets, labels and text contrast', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const ListLoaded<Exam>([termOne, termTwo]));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('lists each exam with its kind and days, and says when its datesheet is published', (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne, termTwo]));
    expect(find.text('Term 1'), findsOneWidget);
    expect(find.text('Mid term'), findsOneWidget);
    expect(find.text('10-08-2026 to 14-08-2026'), findsOneWidget);
    expect(find.text('Term 2'), findsOneWidget);
    expect(find.text('Final'), findsOneWidget);
    expect(find.text('Datesheet published'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const ValueKey('exam.e2')), matching: find.text('Datesheet published')),
      findsOneWidget,
    );
  });

  testWidgets('shows the current year on the year pill, and opens a sheet of the years', (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne]));
    expect(find.text('Academic year: 2026-2027'), findsOneWidget);
    await tester.tap(find.text('Academic year: 2026-2027'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('examYear.option.y0')), findsOneWidget);
    expect(find.byKey(const ValueKey('examYear.option.y1')), findsOneWidget);
    expect(find.byKey(const Key('examYear.any')), findsNothing);
  });

  testWidgets('choosing another year reads that year, and choosing the one shown does nothing', (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne]));
    await tester.tap(find.text('Academic year: 2026-2027'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('examYear.option.y1')));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any(that: isA<ExamYearChosen>())));
    await tester.tap(find.text('Academic year: 2026-2027'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('examYear.option.y0')));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const ExamYearChosen('y0'))).called(1);
  });

  testWidgets('shows the year that was chosen on the pill', (tester) async {
    when(() => bloc.academicYearId).thenReturn('y0');
    await pump(tester, const ListLoaded<Exam>([termOne]));
    expect(find.text('Academic year: 2025-2026'), findsOneWidget);
  });

  testWidgets('keeps the year pill’s place while the years are read, and has none when there are none', (tester) async {
    when(() => years.state).thenReturn(const ListLoading<AcademicYear>());
    await pump(tester, const ListLoaded<Exam>([termOne]));
    expect(find.textContaining('Academic year'), findsNothing);
    expect(tester.widget<AppFilterBarSkeleton>(find.byType(AppFilterBarSkeleton)).pills, 1);
    await tester.pumpWidget(const SizedBox());
    when(() => years.state).thenReturn(const ListLoaded<AcademicYear>([]));
    await pump(tester, const ListLoaded<Exam>([termOne]));
    expect(find.textContaining('Academic year'), findsNothing);
    expect(find.byType(AppFilterBarSkeleton), findsNothing);
  });

  testWidgets('shows the exam being deactivated at work, and no other', (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne, termTwo], busyId: 'e2'));
    Finder spinnerIn(String key) =>
        find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(CircularProgressIndicator));
    expect(spinnerIn('exam.deactivate.e2'), findsOneWidget);
    expect(spinnerIn('exam.deactivate.e1'), findsNothing);
  });

  testWidgets('Deactivate asks first, and does nothing when cancelled', (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne, termTwo]));
    await tester.tap(find.byKey(const ValueKey('exam.deactivate.e2')));
    await tester.pumpAndSettle();
    expect(find.text('Deactivate Term 2?'), findsOneWidget);
    expect(find.textContaining('An exam with papers cannot be deactivated'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any(that: isA<ExamDeactivated>())));
  });

  testWidgets('Deactivate goes ahead once confirmed', (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne, termTwo]));
    await tester.tap(find.byKey(const ValueKey('exam.deactivate.e1')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Deactivate')));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const ExamDeactivated(termOne))).called(1);
  });

  testWidgets('while a change is on its way, no exam can be changed again', (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne, termTwo], busyId: 'e2'));
    OutlinedButton buttonOf(String key) => tester.widget<OutlinedButton>(
      find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(OutlinedButton)),
    );
    expect(buttonOf('exam.edit.e2').onPressed, isNull);
    expect(buttonOf('exam.edit.e1').onPressed, isNull);
  });

  testWidgets('says why a change was refused, above the list', (tester) async {
    await pump(
      tester,
      const ListLoaded<Exam>(
        [termOne, termTwo],
        actionFailure: ApiFailure(statusCode: 409, code: 'EXAM_IN_USE', message: 'x'),
      ),
    );
    expect(find.byKey(const Key('exams.actionFailed')), findsOneWidget);
    expect(find.text('This exam has papers. Remove them first.'), findsOneWidget);
  });

  testWidgets('says an exam was deactivated', (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable([
        const ListLoaded<Exam>([termOne], changed: termTwo),
      ]),
      initialState: const ListLoaded<Exam>([termOne, termTwo]),
    );
    await tester.pumpAppScaled(view(), size: const Size(400, 1200));
    await tester.pump();
    expect(find.text('Exam deactivated'), findsOneWidget);
  });

  testWidgets('invites the first exam when there is none', (tester) async {
    await pump(tester, const ListLoaded<Exam>([]));
    expect(find.text('No exams yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add exam'), findsOneWidget);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const ListLoading<Exam>());
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('says why it failed, and loads again on Try again', (tester) async {
    await pump(tester, const ListFailed<Exam>(ApiFailure.network()));
    expect(find.byKey(const Key('exams.failed')), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const ListRequested())).called(1);
  });

  testWidgets('says an Institution with no current year needs one', (tester) async {
    await pump(
      tester,
      const ListFailed<Exam>(ApiFailure(statusCode: 422, code: 'CURRENT_YEAR_REQUIRED', message: 'x')),
    );
    expect(find.textContaining('has no current academic year'), findsOneWidget);
  });

  testWidgets('says a role that may not see exams has no access', (tester) async {
    await pump(tester, const ListFailed<Exam>(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')));
    expect(find.byKey(const Key('exams.forbidden')), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  group('the form', () {
    testWidgets('Add opens it for the year shown, and reads the list again once saved', (tester) async {
      final opened = await pumpWithForm(tester, const ListLoaded<Exam>([termOne]), saved: true);
      await tester.tap(find.byKey(const Key('exams.add')));
      await tester.pumpAndSettle();
      final args = opened.single! as ExamFormArgs;
      expect(args.institutionId, 'i1');
      expect(args.exam, isNull);
      expect(args.year, currentYear);
      verifyNever(() => bloc.add(const ListRequested()));
      await tester.tap(find.text('form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const ListRequested())).called(1);
    });

    testWidgets('Add names the year that was chosen', (tester) async {
      when(() => bloc.academicYearId).thenReturn('y0');
      final opened = await pumpWithForm(tester, const ListLoaded<Exam>([termOne]), saved: false);
      await tester.tap(find.byKey(const Key('exams.add')));
      await tester.pumpAndSettle();
      expect((opened.single! as ExamFormArgs).year, earlierYear);
    });

    testWidgets('the empty list opens it too', (tester) async {
      final opened = await pumpWithForm(tester, const ListLoaded<Exam>([]), saved: false);
      await tester.tap(find.widgetWithText(FilledButton, 'Add exam'));
      await tester.pumpAndSettle();
      expect((opened.single! as ExamFormArgs).exam, isNull);
    });

    testWidgets('Edit hands over the exam and its own year, and leaves the list alone when cancelled', (tester) async {
      final opened = await pumpWithForm(tester, const ListLoaded<Exam>([termOne, termTwo]), saved: false);
      await tester.tap(find.byKey(const ValueKey('exam.edit.e2')));
      await tester.pumpAndSettle();
      final args = opened.single! as ExamFormArgs;
      expect(args.exam, termTwo);
      expect(args.year, currentYear);
      await tester.tap(find.text('form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(const ListRequested()));
    });

    testWidgets('an exam whose year is not among the years opens with no year', (tester) async {
      when(() => years.state).thenReturn(const ListLoaded<AcademicYear>([earlierYear]));
      final opened = await pumpWithForm(tester, const ListLoaded<Exam>([termOne]), saved: false);
      await tester.tap(find.byKey(const ValueKey('exam.edit.e1')));
      await tester.pumpAndSettle();
      expect((opened.single! as ExamFormArgs).year, isNull);
    });
  });

  testWidgets("Datesheet opens the exam's datesheet, and reads the exams again on the way back", (tester) async {
    final opened = <Object?>[];
    when(() => bloc.state).thenReturn(const ListLoaded<Exam>([termOne, termTwo]));
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => view()),
        GoRoute(
          path: AppRoutes.datesheet,
          builder: (context, routeState) {
            opened.add(routeState.extra);
            return TextButton(onPressed: () => context.pop(), child: const Text('datesheet'));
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
    await tester.tap(find.byKey(const ValueKey('exam.datesheet.e2')));
    await tester.pumpAndSettle();
    expect(opened.single, termTwo);
    verifyNever(() => bloc.add(const ListRequested()));
    await tester.tap(find.text('datesheet'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const ListRequested())).called(1);
  });

  testWidgets("Results opens that exam's results", (tester) async {
    final opened = <Object?>[];
    when(() => bloc.state).thenReturn(const ListLoaded<Exam>([termOne, termTwo]));
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => view()),
        GoRoute(
          path: AppRoutes.examResults,
          builder: (_, routeState) {
            opened.add(routeState.extra);
            return const Text('results');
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
    await tester.tap(find.byKey(const ValueKey('exam.results.e2')));
    await tester.pumpAndSettle();
    expect(opened.single, termTwo);
  });

  testWidgets("while a change is on its way, no exam's results open", (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne], busyId: 'e1'));
    final button = tester.widget<OutlinedButton>(
      find.descendant(of: find.byKey(const ValueKey('exam.results.e1')), matching: find.byType(OutlinedButton)),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets("while a change is on its way, no exam's datesheet opens", (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne], busyId: 'e1'));
    final button = tester.widget<OutlinedButton>(
      find.descendant(of: find.byKey(const ValueKey('exam.datesheet.e1')), matching: find.byType(OutlinedButton)),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(tester, const ListLoaded<Exam>([termOne, termTwo]), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 400 - 4 * 16), isEmpty);
  });
}
