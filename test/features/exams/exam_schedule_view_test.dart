import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_schedule_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/exam_papers.dart';
import '../../helpers/exams.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

/// "Exams" on the home of a teacher and of a parent (EXM-10, EXM-05): the page works out which from the session.
void main() {
  late MockExamPapersRepository papers;
  late MockExamsRepository exams;
  late MockInstitutionsRepository institutions;

  setUp(() {
    papers = MockExamPapersRepository();
    exams = MockExamsRepository();
    institutions = MockInstitutionsRepository();
    when(institutions.institutions).thenAnswer((_) async => [summary()]);
    getIt
      ..registerSingleton<ExamPapersRepository>(papers)
      ..registerSingleton<ExamsRepository>(exams)
      ..registerSingleton<InstitutionsRepository>(institutions)
      ..registerSingleton<InstitutionChoiceStore>(InMemoryInstitutionChoiceStore('i1'));
  });
  tearDown(getIt.reset);

  // 17 November 2026: Term 1 is over, Term 2 is next.
  Widget page({DateTime? now, String? examId}) =>
      ExamSchedulePage(clock: () => now ?? DateTime.utc(2026, 11, 17, 4), examId: examId);

  group("a teacher's papers", () {
    const teacher = AuthContext(
      role: RoleCode.teacherStaff,
      societyId: 's1',
      societyName: 'North Trust',
      homeInstitutionId: 'i1',
      staffMemberId: 'f1',
    );
    const both = MyPaper(
      paper: mathsPaper,
      examName: 'Term 1',
      duties: [PaperDuty.marks, PaperDuty.invigilate],
    );
    const watch = MyPaper(paper: scienceBPaper, examName: 'Term 1', duties: [PaperDuty.invigilate]);
    const later = MyPaper(paper: artPaper, examName: 'Term 1', duties: [PaperDuty.marks]);

    Future<void> pump(WidgetTester tester, {double textScale = 1, Size size = const Size(400, 1600)}) async {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        const SessionAuthenticated(AuthSession(person: testPerson, contexts: [teacher], activeContext: teacher)),
      );
      await tester.pumpAppScaled(
        BlocProvider<SessionBloc>.value(value: session, child: page()),
        textScale: textScale,
        size: size,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('are listed by day with their exam, section, times and what the teacher does', (tester) async {
      when(() => papers.mine('i1')).thenAnswer((_) async => [both, watch, later]);
      await pump(tester);
      expect(find.text('My papers and invigilation'), findsOneWidget);
      expect(find.byKey(const Key('myPapers.day.2026-08-10')), findsOneWidget);
      expect(find.byKey(const Key('myPapers.day.2026-08-11')), findsOneWidget);
      expect(find.text('2 papers'), findsOneWidget);
      expect(find.text('1 paper'), findsOneWidget);
      expect(find.text('Exam: Term 1'), findsNWidgets(3));
      expect(find.text('Class 1 · Section A'), findsNWidgets(2));
      expect(find.text('09:00 to 11:00'), findsOneWidget);
      expect(find.text('Room: 12A'), findsOneWidget);
      expect(find.text('Maximum 100, passing 35'), findsOneWidget);
      // Both duties on one paper, one on another.
      expect(find.byKey(const Key('myPapers.duty.p1.marks')), findsOneWidget);
      expect(find.byKey(const Key('myPapers.duty.p1.invigilate')), findsOneWidget);
      expect(find.byKey(const Key('myPapers.duty.p3.marks')), findsNothing);
      expect(find.byKey(const Key('myPapers.duty.p3.invigilate')), findsOneWidget);
      expect(find.text('You mark this paper'), findsNWidgets(2));
      expect(find.text('You invigilate'), findsNWidgets(2));
    });

    testWidgets('give Enter marks to the teacher who marks the paper, and open its marks', (tester) async {
      when(() => papers.mine('i1')).thenAnswer((_) async => [both, watch]);
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        const SessionAuthenticated(AuthSession(person: testPerson, contexts: [teacher], activeContext: teacher)),
      );
      tester.view
        ..physicalSize = const Size(400, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Object? opened;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider<SessionBloc>.value(value: session, child: page()),
          ),
          GoRoute(
            path: AppRoutes.marksSheet,
            builder: (_, state) {
              opened = state.extra;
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
      await tester.pumpAndSettle();
      // An invigilator only watches: no marks button for the paper they do not mark.
      expect(find.byKey(const Key('myPapers.marks.p3')), findsNothing);
      await tester.tap(find.byKey(const Key('myPapers.marks.p1')));
      await tester.pumpAndSettle();
      expect(find.text('marks'), findsOneWidget);
      final args = opened! as MarksSheetArgs;
      expect((args.paperId, args.subject, args.examName), ('p1', mathsPaper.subjectName, 'Term 1'));
    });

    testWidgets('say so when there are none', (tester) async {
      when(() => papers.mine('i1')).thenAnswer((_) async => []);
      await pump(tester);
      expect(find.byKey(const Key('myPapers.empty')), findsOneWidget);
      expect(find.text('No papers for you'), findsOneWidget);
    });

    testWidgets('say a missing staff record in words, and a refusal as such', (tester) async {
      when(() => papers.mine('i1')).thenThrow(const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'));
      await pump(tester);
      expect(find.text('You have no staff record at this school, so there are no papers to show.'), findsOneWidget);
      expect(find.byKey(const Key('myPapers.failed')), findsOneWidget);
    });

    testWidgets('are not shown to a caller the server refuses', (tester) async {
      when(() => papers.mine('i1')).thenThrow(const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'));
      await pump(tester);
      expect(find.byKey(const Key('myPapers.forbidden')), findsOneWidget);
    });

    testWidgets('are read again on Try again', (tester) async {
      var calls = 0;
      when(() => papers.mine('i1')).thenAnswer((_) async {
        if (calls++ == 0) throw const ApiFailure(statusCode: 500, code: 'INTERNAL_ERROR', message: 'x');
        return [both];
      });
      await pump(tester);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('myPapers.paper.p1')), findsOneWidget);
    });

    testWidgets('read whole at a large text scale on a small phone', (tester) async {
      when(() => papers.mine('i1')).thenAnswer((_) async => [both, watch, later]);
      await pump(tester, textScale: 2, size: const Size(320, 900));
      expect(clippedParagraphs(tester, unbreakable: 240), isEmpty);
    });
  });

  group("a parent's child's datesheet", () {
    const parent = AuthContext(role: RoleCode.studentParent, societyId: 's1', societyName: 'North Trust');
    const diya = LinkedChild(
      studentId: 's1',
      firstName: 'Diya',
      institutionName: 'Green Valley School',
      isBlocked: false,
    );
    const meera = LinkedChild(
      studentId: 's2',
      firstName: 'Meera',
      institutionName: 'Green Valley School',
      isBlocked: false,
    );
    final forParent = parentPaper();

    Future<void> pump(
      WidgetTester tester, {
      Stream<ActiveChildState>? changes,
      DateTime? now,
      String? examId,
      double textScale = 1,
      Size size = const Size(400, 1600),
    }) async {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        const SessionAuthenticated(AuthSession(person: testPerson, contexts: [parent], activeContext: parent)),
      );
      final children = _MockActiveChildBloc();
      const ready = ActiveChildReady(children: [diya, meera], selected: diya);
      if (changes == null) {
        when(() => children.state).thenReturn(ready);
      } else {
        whenListen(children, changes, initialState: ready);
      }
      await tester.pumpAppScaled(
        MultiBlocProvider(
          providers: [
            BlocProvider<SessionBloc>.value(value: session),
            BlocProvider<ActiveChildBloc>.value(value: children),
          ],
          child: page(now: now, examId: examId),
        ),
        textScale: textScale,
        size: size,
      );
      await tester.pumpAndSettle();
    }

    setUp(() {
      when(() => exams.examsOfChild('s1')).thenAnswer((_) async => [termOne, termTwo]);
      when(() => papers.papersOfChild('e2', 's1')).thenAnswer((_) async => [forParent]);
    });

    testWidgets('opens on the exam that is next, and reads when and where, not who or which section', (tester) async {
      await pump(tester);
      expect(find.text('Exam datesheet'), findsOneWidget);
      expect(find.text('Exam: Term 2'), findsOneWidget);
      expect(find.byKey(const Key('childDatesheet.day.2026-08-10')), findsOneWidget);
      expect(find.text('Mathematics'), findsOneWidget);
      expect(find.text('09:00 to 11:00'), findsOneWidget);
      expect(find.text('Room: 12A'), findsOneWidget);
      expect(find.text('Maximum 100, passing 35'), findsOneWidget);
      expect(find.textContaining('Subject teacher'), findsNothing);
      expect(find.textContaining('Invigilator'), findsNothing);
      verifyNever(() => papers.papersOfChild('e1', 's1'));
    });

    testWidgets('opens on an exam on its last day, not on the one after it', (tester) async {
      when(() => exams.examsOfChild('s1')).thenAnswer((_) async => [termOnePublished, termTwo]);
      when(() => papers.papersOfChild('e1', 's1')).thenAnswer((_) async => [parentPaper(id: 'p9', subject: 'History')]);
      await pump(tester, now: DateTime.utc(2026, 8, 14, 4));
      expect(find.text('Exam: Term 1'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      verifyNever(() => papers.papersOfChild('e2', 's1'));
    });

    testWidgets('opens on the exam a notice names, not on the next one', (tester) async {
      when(() => exams.examsOfChild('s1')).thenAnswer((_) async => [termOnePublished, termTwo]);
      when(() => papers.papersOfChild('e1', 's1')).thenAnswer((_) async => [parentPaper(id: 'p9', subject: 'History')]);
      await pump(tester, examId: 'e1');
      expect(find.text('Exam: Term 1'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      verifyNever(() => papers.papersOfChild('e2', 's1'));
    });

    testWidgets('opens on the next exam when the notice names an exam that is gone', (tester) async {
      await pump(tester, examId: 'gone');
      expect(find.text('Exam: Term 2'), findsOneWidget);
    });

    testWidgets('opens on the last exam of a year whose exams are all over', (tester) async {
      when(() => exams.examsOfChild('s1')).thenAnswer((_) async => [termOnePublished, termTwo]);
      await pump(tester, now: DateTime.utc(2026, 12, 20, 4));
      expect(find.text('Exam: Term 2'), findsOneWidget);
      verifyNever(() => papers.papersOfChild('e1', 's1'));
    });

    testWidgets('says an exam whose datesheet is not out, without asking for its papers', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Exam: Term 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('childExam.option.e1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('childExams.notOut')), findsOneWidget);
      expect(find.text('Datesheet not out yet'), findsOneWidget);
      verifyNever(() => papers.papersOfChild('e1', 's1'));
    });

    testWidgets("reads the papers of the exam that is picked, and not the last one's", (tester) async {
      when(() => exams.examsOfChild('s1')).thenAnswer((_) async => [termOnePublished, termTwo]);
      when(() => papers.papersOfChild('e1', 's1')).thenAnswer((_) async => [parentPaper(id: 'p9', subject: 'History')]);
      await pump(tester);
      expect(find.text('Mathematics'), findsOneWidget);
      await tester.tap(find.text('Exam: Term 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('childExam.option.e1')));
      await tester.pumpAndSettle();
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Mathematics'), findsNothing);
    });

    testWidgets('says a published datesheet with no paper for the class', (tester) async {
      when(() => papers.papersOfChild('e2', 's1')).thenAnswer((_) async => []);
      await pump(tester);
      expect(find.byKey(const Key('childDatesheet.empty')), findsOneWidget);
      expect(find.text('No papers for this class'), findsOneWidget);
    });

    testWidgets('says when the school has no exam this year', (tester) async {
      when(() => exams.examsOfChild('s1')).thenAnswer((_) async => []);
      await pump(tester);
      expect(find.byKey(const Key('childExams.empty')), findsOneWidget);
    });

    testWidgets("says a child whose data is closed, and a failed read of the child's papers", (tester) async {
      when(() => exams.examsOfChild('s1')).thenThrow(
        const ApiFailure(statusCode: 403, code: 'CHILD_ACCESS_BLOCKED', message: 'x'),
      );
      await pump(tester);
      expect(find.byKey(const Key('childExams.forbidden')), findsOneWidget);
    });

    testWidgets('says a failed read of the papers and reads them again on Try again', (tester) async {
      var calls = 0;
      when(() => papers.papersOfChild('e2', 's1')).thenAnswer((_) async {
        if (calls++ == 0) throw const ApiFailure(statusCode: 500, code: 'INTERNAL_ERROR', message: 'x');
        return [forParent];
      });
      await pump(tester);
      expect(find.byKey(const Key('childDatesheet.failed')), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Mathematics'), findsOneWidget);
    });

    testWidgets("reads the exams of the next child when the child is switched, and none of the last child's", (
      tester,
    ) async {
      when(() => exams.examsOfChild('s2')).thenAnswer((_) async => [termTwo]);
      when(() => papers.papersOfChild('e2', 's2')).thenAnswer((_) async => [parentPaper(id: 'p7', subject: 'Drawing')]);
      final changes = StreamController<ActiveChildState>();
      addTearDown(changes.close);
      await pump(tester, changes: changes.stream);
      expect(find.text('Mathematics'), findsOneWidget);
      changes.add(const ActiveChildReady(children: [diya, meera], selected: meera));
      await tester.pumpAndSettle();
      expect(find.text('Drawing'), findsOneWidget);
      expect(find.text('Mathematics'), findsNothing);
      verify(() => exams.examsOfChild('s2')).called(1);
    });

    testWidgets('read whole at a large text scale on a small phone', (tester) async {
      await pump(tester, textScale: 2, size: const Size(320, 900));
      expect(clippedParagraphs(tester, unbreakable: 240), isEmpty);
    });
  });
}
