import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_sections_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_results_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_results_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_marks_page.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/exams.dart';
import '../../helpers/mocks.dart';
import '../../helpers/opened_routes.dart';
import '../../helpers/photo_links.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/results.dart';

class _MockSectionsBloc extends MockBloc<ListEvent, ListState<SectionChoice>> implements DatesheetSectionsBloc;

const _sections = [
  SectionChoice(id: 'sec1', name: 'Class 1 · Section A', classId: 'k1'),
  SectionChoice(id: 'sec2', name: 'Class 1 · Blue', classId: 'k1'),
];

/// One section's results of an exam (EXM-19 to EXM-22), on a real bloc over a fake repository.
void main() {
  late MockResultsRepository repository;
  setUp(() => repository = MockResultsRepository());

  Future<void> pump(
    WidgetTester tester,
    PublishPreview preview, {
    double textScale = 1,
    Size size = const Size(400, 1800),
  }) async {
    when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => sectionResult);
    when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => preview);
    await tester.pumpAppScaled(
      BlocProvider(
        create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
        child: const Scaffold(body: SectionResultsView()),
      ),
      textScale: textScale,
      size: size,
    );
    await tester.pumpAndSettle();
  }

  Finder bar(String label) => find.descendant(of: find.byKey(const Key('results.bar')), matching: find.text(label));

  group('the results of a section', () {
    testWidgets('show how many passed, the class average and each student by roll number', (tester) async {
      await pump(tester, readyPreview);
      expect(find.text('1 of 2 students passed'), findsOneWidget);
      expect(find.text('Class average: 62.9%'), findsOneWidget);
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.text('Marks: 580/620, Percentage: 93.55%'), findsOneWidget);
      expect(find.text('Grade A1'), findsOneWidget);
      expect(find.text('Marks: 200/620, Percentage: 32.26%'), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
      expect(find.text('Passed'), findsOneWidget);
      // A student with no mark has no result.
      expect(find.text('Meera'), findsOneWidget);
      expect(avatarOf('Asha Rao', photoFileId: 'f1'), findsOneWidget);
      expect(avatarOf('Meera'), findsOneWidget);
      expect(find.text('No marks yet'), findsOneWidget);
      expect(find.byKey(const Key('results.published')), findsNothing);
      expect(find.byKey(const Key('results.blocker.SHEETS_NOT_LOCKED')), findsNothing);
    });

    testWidgets('say when no student is placed in the section', (tester) async {
      when(() => repository.results('e1', 'sec1')).thenAnswer(
        (_) async => const SectionResult(papers: [maths], students: []),
      );
      when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => readyPreview);
      await tester.pumpAppScaled(
        BlocProvider(
          create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
          child: const Scaffold(body: SectionResultsView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('results.empty')), findsOneWidget);
      expect(find.text('No students to show'), findsOneWidget);
    });

    testWidgets('say when the section has no paper in the exam, not that it has no students', (tester) async {
      when(() => repository.results('e1', 'sec1')).thenAnswer(
        (_) async => const SectionResult(papers: [], students: []),
      );
      when(() => repository.preview('e1', 'sec1')).thenAnswer(
        (_) async => const PublishPreview(
          totalStudents: 0,
          passedStudents: 0,
          blockers: [Blocker(BlockerCode.noPapers)],
        ),
      );
      await tester.pumpAppScaled(
        BlocProvider(
          create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
          child: const Scaffold(body: SectionResultsView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('results.noPapers')), findsOneWidget);
      expect(find.text('This section has no paper in this exam.'), findsOneWidget);
      expect(find.text('No students to show'), findsNothing);
    });

    testWidgets('keep the refusal and try again', (tester) async {
      var attempts = 0;
      when(() => repository.results('e1', 'sec1')).thenAnswer((_) async {
        attempts++;
        if (attempts == 1) throw const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x');
        return sectionResult;
      });
      when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => readyPreview);
      await tester.pumpAppScaled(
        BlocProvider(
          create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
          child: const Scaffold(body: SectionResultsView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('results.failed')), findsOneWidget);
      expect(find.text('This exam or section could not be found. It may have been removed.'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Asha Rao'), findsOneWidget);
    });

    testWidgets('say a role that may not read them has no access', (tester) async {
      when(() => repository.results('e1', 'sec1')).thenThrow(
        const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'),
      );
      when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => readyPreview);
      await tester.pumpAppScaled(
        BlocProvider(
          create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
          child: const Scaffold(body: SectionResultsView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('results.forbidden')), findsOneWidget);
    });
  });

  group('publishing', () {
    testWidgets('asks first, then publishes, and the section shows as published with Withdraw', (tester) async {
      var out = false;
      when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => sectionResult);
      when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => out ? publishedPreview : readyPreview);
      when(() => repository.publish('e1', 'sec1')).thenAnswer((_) async => out = true);
      await tester.pumpAppScaled(
        BlocProvider(
          create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
          child: const Scaffold(body: SectionResultsView()),
        ),
        size: const Size(400, 1800),
      );
      await tester.pumpAndSettle();
      await tester.tap(bar('Publish result'));
      await tester.pumpAndSettle();
      expect(find.text('Publish this result?'), findsOneWidget);
      verifyNever(() => repository.publish(any(), any()));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => repository.publish(any(), any()));
      await tester.tap(bar('Publish result'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Publish result')));
      await tester.pumpAndSettle();
      verify(() => repository.publish('e1', 'sec1')).called(1);
      expect(find.text('Result published'), findsOneWidget);
      expect(find.text('Published on 20-10-2026 14:00'), findsOneWidget);
      expect(bar('Withdraw result'), findsOneWidget);
      expect(bar('Publish result'), findsNothing);
    });

    testWidgets('is not offered while a paper is not verified, and says which papers and where they stand', (
      tester,
    ) async {
      await pump(tester, blockedPreview);
      expect(find.text('These papers are not verified yet:'), findsOneWidget);
      expect(find.text('Mathematics: Submitted'), findsOneWidget);
      expect(find.text('Physics: Not started'), findsOneWidget);
      expect(find.byKey(const Key('results.blocker.NO_GRADE_BANDS')), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.ancestor(of: bar('Publish result'), matching: find.byType(FilledButton)))
            .onPressed,
        isNull,
      );
      await tester.tap(bar('Publish result'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Publish this result?'), findsNothing);
    });

    testWidgets('says why a publishing was refused, and shows the section as it now stands', (tester) async {
      var moved = false;
      when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => sectionResult);
      when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => moved ? publishedPreview : readyPreview);
      when(() => repository.publish('e1', 'sec1')).thenAnswer((_) async {
        moved = true;
        throw const ApiFailure(statusCode: 409, code: 'ALREADY_PUBLISHED', message: 'x');
      });
      await tester.pumpAppScaled(
        BlocProvider(
          create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
          child: const Scaffold(body: SectionResultsView()),
        ),
        size: const Size(400, 1800),
      );
      await tester.pumpAndSettle();
      await tester.tap(bar('Publish result'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Publish result')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('results.refused')), findsOneWidget);
      expect(find.text("This section's result is already published."), findsOneWidget);
      expect(bar('Withdraw result'), findsOneWidget);
    });
  });

  group('withdrawing', () {
    testWidgets('asks for a reason, sends it trimmed, and offers Publish again', (tester) async {
      var out = true;
      when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => sectionResult);
      when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => out ? publishedPreview : readyPreview);
      when(() => repository.withdraw('pub1', 'Wrong marks')).thenAnswer((_) async => out = false);
      await tester.pumpAppScaled(
        BlocProvider(
          create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
          child: const Scaffold(body: SectionResultsView()),
        ),
        size: const Size(400, 1800),
      );
      await tester.pumpAndSettle();
      expect(find.text("Parents of this section can see their child's result."), findsOneWidget);
      await tester.tap(bar('Withdraw result'));
      await tester.pumpAndSettle();
      expect(find.text('Withdraw this result?'), findsOneWidget);
      // An empty reason is not sent.
      await tester.tap(find.byKey(const Key('resultsWithdraw.confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Say why the result is withdrawn.'), findsOneWidget);
      verifyNever(() => repository.withdraw(any(), any()));
      await tester.enterText(
        find.descendant(of: find.byKey(const Key('resultsWithdraw.reason')), matching: find.byType(TextField)),
        '  Wrong marks  ',
      );
      await tester.tap(find.byKey(const Key('resultsWithdraw.confirm')));
      await tester.pumpAndSettle();
      verify(() => repository.withdraw('pub1', 'Wrong marks')).called(1);
      expect(find.text('Result withdrawn'), findsOneWidget);
      expect(bar('Publish result'), findsOneWidget);
      expect(find.byKey(const Key('results.published')), findsNothing);
    });

    testWidgets('Cancel closes the reason and withdraws nothing', (tester) async {
      await pump(tester, publishedPreview);
      await tester.tap(bar('Withdraw result'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('resultsWithdraw.cancel')));
      await tester.pumpAndSettle();
      verifyNever(() => repository.withdraw(any(), any()));
    });
  });

  group('the section pill', () {
    late _MockSectionsBloc sections;
    setUp(() {
      sections = _MockSectionsBloc();
      when(() => sections.state).thenReturn(const ListLoaded<SectionChoice>(_sections));
      getIt.registerSingleton<ResultsRepository>(repository);
    });
    tearDown(getIt.reset);

    Future<void> pumpView(WidgetTester tester) => tester.pumpAppScaled(
      Scaffold(
        body: BlocProvider<DatesheetSectionsBloc>.value(
          value: sections,
          child: const ExamResultsView(exam: termOne),
        ),
      ),
      size: const Size(400, 1800),
    );

    testWidgets('reads nothing until a section is chosen, then reads that section, and another when it is changed', (
      tester,
    ) async {
      when(() => repository.results(any(), any())).thenAnswer((_) async => sectionResult);
      when(() => repository.preview(any(), any())).thenAnswer((_) async => readyPreview);
      await pumpView(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('results.choose')), findsOneWidget);
      expect(find.text('Term 1: 10-08-2026 to 14-08-2026'), findsOneWidget);
      verifyNever(() => repository.results(any(), any()));
      await tester.tap(find.text('Section'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('resultsSection.option.sec1')));
      await tester.pumpAndSettle();
      expect(find.text('Section: Class 1 · Section A'), findsOneWidget);
      expect(find.text('Asha Rao'), findsOneWidget);
      verify(() => repository.results('e1', 'sec1')).called(1);
      await tester.tap(find.text('Section: Class 1 · Section A'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('resultsSection.option.sec2')));
      await tester.pumpAndSettle();
      verify(() => repository.results('e1', 'sec2')).called(1);
      verify(() => repository.preview('e1', 'sec2')).called(1);
    });

    testWidgets('keeps the pill’s place until the sections are read', (tester) async {
      when(() => sections.state).thenReturn(const ListLoading<SectionChoice>());
      await pumpView(tester);
      expect(find.text('Section'), findsNothing);
      expect(tester.widget<AppFilterBarSkeleton>(find.byType(AppFilterBarSkeleton)).pills, 1);
      expect(find.byKey(const Key('results.choose')), findsOneWidget);
    });
  });

  group("correcting a student's marks", () {
    /// The section on a router whose marks route records what it was given and goes back with [saved].
    Future<List<Object?>> pumpRouted(WidgetTester tester, SectionResult result, {bool saved = true}) async {
      when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => result);
      when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => blockedPreview);
      tester.view
        ..physicalSize = const Size(400, 1800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final opened = <Object?>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider(
              create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
              child: const Scaffold(body: SectionResultsView()),
            ),
          ),
          GoRoute(
            path: AppRoutes.studentMarks,
            builder: (context, state) {
              opened.add(state.extra);
              return TextButton(onPressed: () => context.pop(saved), child: const Text('back'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        noPhotos(
          MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('is offered on a student while a paper is not Locked, and opens their marks on every paper', (
      tester,
    ) async {
      final opened = await pumpRouted(tester, workingSection);
      await tester.tap(find.byKey(const ValueKey('results.edit.s1')));
      await tester.pumpAndSettle();
      final args = opened.single! as StudentMarksArgs;
      expect([args.examId, args.studentId, args.name], ['e1', 's1', 'Asha Rao']);
      expect(args.papers, [ashaMathsMark, ashaScienceMark, ashaPhysicsMark]);
    });

    testWidgets('reads the section again, and says so, once the marks are saved', (tester) async {
      await pumpRouted(tester, workingSection);
      await tester.tap(find.byKey(const ValueKey('results.edit.s1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('back'));
      await tester.pumpAndSettle();
      verify(() => repository.results('e1', 'sec1')).called(2);
      expect(find.text('Marks saved'), findsOneWidget);
    });

    testWidgets('leaves the section as it was when nothing was saved', (tester) async {
      await pumpRouted(tester, workingSection, saved: false);
      await tester.tap(find.byKey(const ValueKey('results.edit.s1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('back'));
      await tester.pumpAndSettle();
      verify(() => repository.results('e1', 'sec1')).called(1);
      expect(find.text('Marks saved'), findsNothing);
    });

    testWidgets('is not offered when every paper is Locked, the marks being final', (tester) async {
      await pumpRouted(tester, sectionResult);
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.byKey(const ValueKey('results.edit.s1')), findsNothing);
    });
  });

  group('on a small phone with large text', () {
    for (final (name, preview) in [
      ('ready to publish', readyPreview),
      ('blocked', blockedPreview),
      ('published', publishedPreview),
    ]) {
      testWidgets('$name is not clipped', (tester) async {
        await pump(tester, preview, textScale: 2, size: const Size(320, 2400));
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
      });
    }

    testWidgets('a refusal above the button is not clipped', (tester) async {
      var moved = false;
      when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => sectionResult);
      when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => moved ? publishedPreview : readyPreview);
      when(() => repository.publish('e1', 'sec1')).thenAnswer((_) async {
        moved = true;
        throw const ApiFailure(statusCode: 422, code: 'SHEETS_NOT_LOCKED', message: 'x');
      });
      await tester.pumpAppScaled(
        BlocProvider(
          create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
          child: const Scaffold(body: SectionResultsView()),
        ),
        textScale: 2,
        size: const Size(320, 2400),
      );
      await tester.pumpAndSettle();
      await tester.tap(bar('Publish result'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Publish result')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('results.refused')), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
    });
  });

  testWidgets('opens the profile of a student whose row is tapped', (tester) async {
    when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => sectionResult);
    when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => readyPreview);
    final opened = await pumpWithRoutes(
      tester,
      home: BlocProvider(
        create: (_) => ExamResultsBloc(repository, 'e1', 'sec1')..add(const ResultsRequested()),
        child: const Scaffold(body: SectionResultsView()),
      ),
      patterns: [AppRoutes.studentPattern],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ravi Menon'));
    await tester.pumpAndSettle();
    expect(opened, [AppRoutes.student('s2')]);
  });
}
