import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_results_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/results.dart';

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

/// A student's result cards (EXM-23): a parent's for the child shown, and the school's from the student's profile.
void main() {
  late MockResultsRepository repository;
  setUp(() {
    repository = MockResultsRepository();
    getIt.registerSingleton<ResultsRepository>(repository);
  });
  tearDown(getIt.reset);

  const args = StudentResultsArgs(studentId: 's1', name: 'Asha Rao');

  Future<void> pumpStaff(WidgetTester tester, {double textScale = 1, Size size = const Size(400, 1800)}) async {
    await tester.pumpAppScaled(
      const StudentResultsPage(args: args),
      textScale: textScale,
      size: size,
    );
    await tester.pumpAndSettle();
  }

  group('the cards', () {
    testWidgets('show the exam, the totals, the grade, the pass, when it was published and each subject', (
      tester,
    ) async {
      when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([publishedCard]));
      await pumpStaff(tester);
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.text('Term 1'), findsOneWidget);
      expect(find.text('Marks: 180/200, Percentage: 90%'), findsOneWidget);
      expect(find.text('Grade A1'), findsOneWidget);
      expect(find.text('Passed'), findsOneWidget);
      expect(find.text('Published on 20-10-2026 14:00'), findsOneWidget);
      expect(find.text('Mathematics'), findsOneWidget);
      expect(find.text('92.5/100'), findsOneWidget);
      expect(find.text('Verified by R. Nair'), findsOneWidget);
      // A subject the student missed says so, and has nobody who verified it here.
      expect(find.text('Physics'), findsOneWidget);
      expect(find.text('Absent'), findsOneWidget);
      expect(find.text('Not published yet'), findsNothing);
    });

    testWidgets('say Failed, and not Passed, for a result the student did not pass', (tester) async {
      const failedCard = ResultCard(
        examName: 'Term 3',
        totalObtained: 30,
        totalMax: 100,
        percentage: 30,
        isPassed: false,
        publishedAt: '2026-10-20T08:30:00.000Z',
        subjects: [],
      );
      when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([failedCard]));
      await pumpStaff(tester);
      expect(find.text('Failed'), findsOneWidget);
      expect(find.text('Passed'), findsNothing);
    });

    testWidgets('say when a result is not published yet, as the school sees the marks stand', (tester) async {
      when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([liveCard]));
      await pumpStaff(tester);
      expect(find.text('Term 2'), findsOneWidget);
      expect(find.text('Not published yet'), findsOneWidget);
      expect(find.text('Passed'), findsNothing);
      expect(find.text('Failed'), findsNothing);
      expect(find.textContaining('Verified by'), findsNothing);
    });

    testWidgets('say when there is no result yet', (tester) async {
      when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([]));
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentResults.empty')), findsOneWidget);
      expect(find.text('No results yet'), findsOneWidget);
    });

    testWidgets('keep the refusal and try again', (tester) async {
      var attempts = 0;
      when(() => repository.studentResults('s1')).thenAnswer((_) async {
        attempts++;
        if (attempts == 1) throw const ApiFailure(statusCode: 422, code: 'CURRENT_YEAR_REQUIRED', message: 'x');
        return resultsOf([publishedCard]);
      });
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentResults.failed')), findsOneWidget);
      expect(
        find.text('The school has not set a current academic year yet, so there are no results to show.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Term 1'), findsOneWidget);
    });

    testWidgets('say a teacher outside the sections has no access', (tester) async {
      when(() => repository.studentResults('s1')).thenAnswer(
        (_) async => throw const ApiFailure(statusCode: 403, code: 'NOT_ASSIGNED', message: 'x'),
      );
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentResults.forbidden')), findsOneWidget);
      expect(find.text('You can read the results only of students in your sections.'), findsOneWidget);
    });
  });

  group("the school's year pill", () {
    testWidgets('shows the current year, and reads the year chosen, then another', (tester) async {
      when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([publishedCard]));
      when(() => repository.studentResults('s1', academicYearId: 'y0')).thenAnswer((_) async => resultsOf([]));
      when(() => repository.studentResults('s1', academicYearId: 'y1')).thenAnswer((_) async => resultsOf([liveCard]));
      await pumpStaff(tester);
      expect(find.text('Academic year: 2026-2027'), findsOneWidget);
      await tester.tap(find.text('Academic year: 2026-2027'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('resultYear.option.y0')));
      await tester.pumpAndSettle();
      expect(find.text('Academic year: 2025-2026'), findsOneWidget);
      expect(find.byKey(const Key('studentResults.empty')), findsOneWidget);
      verify(() => repository.studentResults('s1', academicYearId: 'y0')).called(1);
      await tester.tap(find.text('Academic year: 2025-2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('resultYear.option.y1')));
      await tester.pumpAndSettle();
      expect(find.text('Term 2'), findsOneWidget);
      verify(() => repository.studentResults('s1', academicYearId: 'y1')).called(1);
    });

    testWidgets('is left out when the Institution has no year to offer', (tester) async {
      when(
        () => repository.studentResults('s1'),
      ).thenAnswer((_) async => resultsOf([publishedCard], years: const []));
      await pumpStaff(tester);
      expect(find.textContaining('Academic year'), findsNothing);
      expect(find.text('Term 1'), findsOneWidget);
    });
  });

  group("a parent's results", () {
    const diyaChild = LinkedChild(
      studentId: 's1',
      firstName: 'Diya',
      institutionName: 'Green Valley School',
      isBlocked: false,
    );
    const meeraChild = LinkedChild(
      studentId: 's2',
      firstName: 'Meera',
      institutionName: 'Green Valley School',
      isBlocked: false,
    );

    Future<void> pumpParent(WidgetTester tester, {Stream<ActiveChildState>? changes}) async {
      final children = _MockActiveChildBloc();
      const ready = ActiveChildReady(children: [diyaChild, meeraChild], selected: diyaChild);
      if (changes == null) {
        when(() => children.state).thenReturn(ready);
      } else {
        whenListen(children, changes, initialState: ready);
      }
      await tester.pumpAppScaled(
        BlocProvider<ActiveChildBloc>.value(value: children, child: const ChildResultsPage()),
        size: const Size(400, 1800),
      );
      await tester.pumpAndSettle();
    }

    testWidgets("read the shown child's results of the current year", (tester) async {
      when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([publishedCard]));
      await pumpParent(tester);
      expect(find.text('Exam results'), findsOneWidget);
      expect(find.text('Term 1'), findsOneWidget);
      expect(find.text('Academic year: 2026-2027'), findsOneWidget);
    });

    testWidgets("can go back to every year of their child's Institution", (tester) async {
      when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([publishedCard]));
      when(() => repository.studentResults('s1', academicYearId: 'y0')).thenAnswer((_) async => resultsOf([liveCard]));
      await pumpParent(tester);
      await tester.tap(find.text('Academic year: 2026-2027'));
      await tester.pumpAndSettle();
      // Each year the Institution offers is there to choose.
      for (final year in resultYears) {
        expect(find.byKey(ValueKey('resultYear.option.${year.id}')), findsOneWidget);
      }
      await tester.tap(find.byKey(const ValueKey('resultYear.option.y0')));
      await tester.pumpAndSettle();
      expect(find.text('Academic year: 2025-2026'), findsOneWidget);
      expect(find.text('Term 2'), findsOneWidget);
      verify(() => repository.studentResults('s1', academicYearId: 'y0')).called(1);
    });

    testWidgets("read the other child's when the child changes, and none of the last child's", (tester) async {
      when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([publishedCard]));
      when(() => repository.studentResults('s2')).thenAnswer((_) async => resultsOf([liveCard]));
      await pumpParent(
        tester,
        changes: Stream.value(const ActiveChildReady(children: [diyaChild, meeraChild], selected: meeraChild)),
      );
      expect(find.text('Term 2'), findsOneWidget);
      expect(find.text('Term 1'), findsNothing);
      verify(() => repository.studentResults('s2')).called(1);
    });
  });

  group('on a small phone with large text', () {
    for (final (name, cards) in [
      ('a published result', [publishedCard]),
      ('one not published', [liveCard]),
    ]) {
      testWidgets('$name is not clipped', (tester) async {
        when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf(cards));
        await pumpStaff(tester, textScale: 2, size: const Size(320, 2400));
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
      });
    }
  });
}
