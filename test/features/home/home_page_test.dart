import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/blocks/domain/blocks_repository.dart';
import 'package:bravynix_school_erp/features/blocks/domain/section_block.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/domain/home_repository.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_page.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notifications_repository.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

void main() {
  setUpAll(() => registerFallbackValue(const InstitutionHome('i1')));
  // Every home has the bell, which reads the unread count.
  late MockNotificationsRepository notifications;
  setUp(() {
    notifications = MockNotificationsRepository();
    when(notifications.unreadCount).thenAnswer((_) async => 0);
    getIt.registerSingleton<NotificationsRepository>(notifications);
    // These tests are about the tiles and the notices; the cards come from home_cards_test.dart. The home reads none
    // for an Owner or an Admin whose Society has no Institution, and an empty answer for a parent's child.
    final home = MockHomeRepository();
    when(() => home.overview(any())).thenAnswer((_) async => const HomeOverview());
    getIt.registerSingleton<HomeRepository>(home);
    final institutions = MockInstitutionsRepository();
    when(institutions.institutions).thenAnswer((_) async => []);
    getIt
      ..registerSingleton<InstitutionsRepository>(institutions)
      ..registerSingleton<InstitutionChoiceStore>(InMemoryInstitutionChoiceStore());
  });
  tearDown(getIt.reset);

  Future<void> pumpHome(WidgetTester tester, Person person) {
    final session = _MockSessionBloc();
    when(() => session.state).thenReturn(SessionAuthenticated(AuthSession(person: person, contexts: const [])));
    return tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
  }

  testWidgets('greets the person by first name', (tester) async {
    await pumpHome(tester, testPerson);
    expect(find.text('Asha'), findsOneWidget);
  });

  testWidgets('the bell shows how many notices are unread', (tester) async {
    when(notifications.unreadCount).thenAnswer((_) async => 3);
    await pumpHome(tester, testPerson);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Notifications, 3 unread'), findsOneWidget);
  });

  testWidgets('greets a person with no name yet by their email', (tester) async {
    await pumpHome(tester, const Person(id: 'p2', email: 'new.owner@two-worlds.test', preferredLanguage: 'en'));
    expect(find.text('new.owner@two-worlds.test'), findsOneWidget);
  });

  group('parent', () {
    const diya = LinkedChild(
      studentId: 's1',
      firstName: 'Diya',
      institutionName: 'Green Valley School',
      className: '7th',
      sectionName: 'A',
      isBlocked: false,
    );
    const parent = AuthContext(role: RoleCode.studentParent, children: [diya]);

    Future<void> pumpParent(WidgetTester tester, AuthContext active, ActiveChildState state) async {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
      );
      final child = _MockActiveChildBloc();
      when(() => child.state).thenReturn(state);
      await tester.pumpApp(
        MultiBlocProvider(
          providers: [
            BlocProvider<SessionBloc>.value(value: session),
            BlocProvider<ActiveChildBloc>.value(value: child),
          ],
          child: const HomePage(),
        ),
      );
      // The child's cards are read before the tiles below them are on screen.
      await tester.pumpAndSettle();
    }

    // No text contrast guideline here: the home is drawn over the shell's aurora, which this page test does not have, so
    // the guideline would read the unpainted test background. The tones are held by the glass and colour token tests.
    testWidgets("a parent's home can be reached: tap targets and labels", (tester) async {
      final handle = tester.ensureSemantics();
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets("a parent's home opens on the child they are viewing", (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.text('Diya'), findsOneWidget);
      expect(find.text('7th - A, Green Valley School'), findsOneWidget);
    });

    testWidgets("a parent's attendance tile opens the child's calendar, never the marking screen", (tester) async {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        const SessionAuthenticated(AuthSession(person: testPerson, contexts: [parent], activeContext: parent)),
      );
      final child = _MockActiveChildBloc();
      when(() => child.state).thenReturn(const ActiveChildReady(children: [diya], selected: diya));
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomePage()),
          GoRoute(path: AppRoutes.attendanceCalendar, builder: (_, _) => const Text('calendar screen')),
          GoRoute(path: AppRoutes.attendance, builder: (_, _) => const Text('marking screen')),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        noPhotos(
          MultiBlocProvider(
            providers: [
              BlocProvider<SessionBloc>.value(value: session),
              BlocProvider<ActiveChildBloc>.value(value: child),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home.quick.attendance')));
      await tester.pumpAndSettle();
      expect(find.text('calendar screen'), findsOneWidget);
      expect(find.text('marking screen'), findsNothing);
    });

    testWidgets("a parent's Fees tile opens the Fees of the child shown", (tester) async {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        const SessionAuthenticated(AuthSession(person: testPerson, contexts: [parent], activeContext: parent)),
      );
      final child = _MockActiveChildBloc();
      when(() => child.state).thenReturn(const ActiveChildReady(children: [diya], selected: diya));
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomePage()),
          GoRoute(path: AppRoutes.childFees, builder: (_, _) => const Text('fees screen')),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        noPhotos(
          MultiBlocProvider(
            providers: [
              BlocProvider<SessionBloc>.value(value: session),
              BlocProvider<ActiveChildBloc>.value(value: child),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home.quick.fees')));
      await tester.pumpAndSettle();
      expect(find.text('fees screen'), findsOneWidget);
    });

    testWidgets('when every child is blocked, says so once for all of them', (tester) async {
      const blocked = LinkedChild(studentId: 's2', firstName: 'Meera', institutionName: 'Lake View', isBlocked: true);
      await pumpParent(
        tester,
        const AuthContext(role: RoleCode.studentParent, children: [blocked], isBlocked: true),
        const ActiveChildReady(children: [blocked], selected: blocked),
      );
      expect(find.text("Access to your children's information is blocked. Contact the school."), findsOneWidget);
      expect(find.textContaining("Access to Meera's"), findsNothing);
    });

    testWidgets("a parent's home has the timetable tile", (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.byKey(const Key('home.quick.timetable')), findsOneWidget);
      // The same tile opens the child's calendar for a parent, and the register for the school's side.
      expect(find.byKey(const Key('home.quick.attendance')), findsOneWidget);
    });

    testWidgets("a parent's home has the results tile, which reads their child's results", (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.byKey(const Key('home.quick.results')), findsOneWidget);
    });

    testWidgets("a parent's home has the exams tile, which reads their child's datesheet", (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.byKey(const Key('home.quick.exams')), findsOneWidget);
    });

    testWidgets("a parent's home has neither the admissions nor the banners tile", (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.byKey(const Key('home.quick.admissions')), findsNothing);
      expect(find.byKey(const Key('home.quick.ads')), findsNothing);
    });

    testWidgets("a parent's home has no marks to verify tile", (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.byKey(const Key('home.quick.marksVerify')), findsNothing);
    });

    testWidgets("a parent's home has the Fees tile, which reads their child's fees", (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.byKey(const Key('home.quick.fees')), findsOneWidget);
      expect(find.byKey(const Key('home.quick.diary')), findsOneWidget);
    });

    testWidgets('the home of a child who has left and still owes has the Fees tile and nothing else', (tester) async {
      const left = LinkedChild(
        studentId: 's3',
        firstName: 'Arun',
        institutionName: 'Green Valley School',
        isBlocked: false,
        feesOnly: true,
      );
      await pumpParent(
        tester,
        const AuthContext(role: RoleCode.studentParent, children: [diya, left]),
        const ActiveChildReady(children: [diya, left], selected: left),
      );
      expect(find.byKey(const Key('home.quick.fees')), findsOneWidget);
      for (final other in ['timetable', 'exams', 'results', 'attendance', 'diary', 'events', 'notes', 'checklists']) {
        expect(find.byKey(Key('home.quick.$other')), findsNothing, reason: other);
      }
    });

    testWidgets("a parent's home has the Chat Buddy button, which opens the chat", (tester) async {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        const SessionAuthenticated(AuthSession(person: testPerson, contexts: [parent], activeContext: parent)),
      );
      final child = _MockActiveChildBloc();
      when(() => child.state).thenReturn(const ActiveChildReady(children: [diya], selected: diya));
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomePage()),
          GoRoute(path: AppRoutes.aiChat, builder: (_, _) => const Text('chat screen')),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        noPhotos(
          MultiBlocProvider(
            providers: [
              BlocProvider<SessionBloc>.value(value: session),
              BlocProvider<ActiveChildBloc>.value(value: child),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home.chat')));
      await tester.pumpAndSettle();
      expect(find.text('chat screen'), findsOneWidget);
    });

    testWidgets('no Chat Buddy button for a blocked child, one who left owing, or no child', (tester) async {
      const blocked = LinkedChild(studentId: 's2', firstName: 'Meera', institutionName: 'Lake View', isBlocked: true);
      const left = LinkedChild(
        studentId: 's3',
        firstName: 'Arun',
        institutionName: 'Green Valley School',
        isBlocked: false,
        feesOnly: true,
      );
      await pumpParent(
        tester,
        const AuthContext(role: RoleCode.studentParent, children: [blocked]),
        const ActiveChildReady(children: [blocked], selected: blocked),
      );
      expect(find.byKey(const Key('home.chat')), findsNothing);
      await pumpParent(
        tester,
        const AuthContext(role: RoleCode.studentParent, children: [left]),
        const ActiveChildReady(children: [left], selected: left),
      );
      expect(find.byKey(const Key('home.chat')), findsNothing);
      await pumpParent(tester, parent, const ActiveChildNone());
      expect(find.byKey(const Key('home.chat')), findsNothing);
    });

    testWidgets("a sibling's home gets every tile back once they are chosen", (tester) async {
      const left = LinkedChild(
        studentId: 's3',
        firstName: 'Arun',
        institutionName: 'Green Valley School',
        isBlocked: false,
        feesOnly: true,
      );
      await pumpParent(
        tester,
        const AuthContext(role: RoleCode.studentParent, children: [diya, left]),
        const ActiveChildReady(children: [diya, left], selected: diya),
      );
      expect(find.byKey(const Key('home.quick.diary')), findsOneWidget);
      expect(find.byKey(const Key('home.quick.events')), findsOneWidget);
    });

    testWidgets("a parent's home has the diary tile, which reads their child's diary", (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.byKey(const Key('home.quick.diary')), findsOneWidget);
    });

    testWidgets('a parent has My Notes among the tiles', (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.byKey(const Key('home.quick.notes')), findsOneWidget);
    });

    testWidgets('a parent has My Checklists among the tiles', (tester) async {
      await pumpParent(tester, parent, const ActiveChildReady(children: [diya], selected: diya));
      expect(find.byKey(const Key('home.quick.checklists')), findsOneWidget);
    });

    testWidgets('an owner sees no child panel', (tester) async {
      final blocks = MockBlocksRepository();
      when(blocks.societyBlocks).thenAnswer((_) async => []);
      getIt.registerSingleton<BlocksRepository>(blocks);
      addTearDown(getIt.reset);
      await pumpParent(tester, ownerNorth, const ActiveChildNone());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('child.switcher')), findsNothing);
      // An owner manages fees from School setup; the Fees tile is the parent's.
      expect(find.byKey(const Key('home.quick.fees')), findsNothing);
    });
  });

  group('the timetable tile', () {
    Future<void> pumpAs(WidgetTester tester, AuthContext active) {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
      );
      return tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
    }

    testWidgets('is there for a teacher, who reads their own week', (tester) async {
      await pumpAs(tester, const AuthContext(role: RoleCode.teacherStaff, societyId: 's1', societyName: 'North Trust'));
      expect(find.byKey(const Key('home.quick.timetable')), findsOneWidget);
    });

    testWidgets('is not there for an Admin, who opens a section from School setup', (tester) async {
      await pumpAs(
        tester,
        const AuthContext(role: RoleCode.institutionAdmin, societyId: 's1', societyName: 'North Trust'),
      );
      expect(find.byKey(const Key('home.quick.timetable')), findsNothing);
    });
  });

  group('the exams tile', () {
    Future<void> pumpAs(WidgetTester tester, AuthContext active) {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
      );
      return tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
    }

    testWidgets('is there for a teacher, who reads the papers they mark and invigilate', (tester) async {
      await pumpAs(tester, const AuthContext(role: RoleCode.teacherStaff, societyId: 's1', societyName: 'North Trust'));
      expect(find.byKey(const Key('home.quick.exams')), findsOneWidget);
    });

    testWidgets('is not there for an Admin, who sets exams up from School setup', (tester) async {
      await pumpAs(
        tester,
        const AuthContext(role: RoleCode.institutionAdmin, societyId: 's1', societyName: 'North Trust'),
      );
      expect(find.byKey(const Key('home.quick.exams')), findsNothing);
    });
  });

  group('the marks to verify tile', () {
    Future<void> pumpAs(WidgetTester tester, AuthContext active) {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
      );
      return tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
    }

    setUp(() {
      final blocks = MockBlocksRepository();
      when(blocks.societyBlocks).thenAnswer((_) async => []);
      getIt.registerSingleton<BlocksRepository>(blocks);
    });
    tearDown(getIt.reset);

    testWidgets('is there for an Owner and an Admin, who check and lock the marks', (tester) async {
      for (final role in [RoleCode.societyOwner, RoleCode.institutionAdmin]) {
        await pumpAs(tester, AuthContext(role: role, societyId: 's1', societyName: 'North Trust'));
        expect(find.byKey(const Key('home.quick.marksVerify')), findsOneWidget, reason: '$role');
      }
    });

    testWidgets('is not there for a teacher, who enters marks from their papers', (tester) async {
      await pumpAs(tester, const AuthContext(role: RoleCode.teacherStaff, societyId: 's1', societyName: 'North Trust'));
      expect(find.byKey(const Key('home.quick.marksVerify')), findsNothing);
    });
  });

  group('the results tile', () {
    setUp(() {
      final blocks = MockBlocksRepository();
      when(blocks.societyBlocks).thenAnswer((_) async => []);
      getIt.registerSingleton<BlocksRepository>(blocks);
    });
    tearDown(getIt.reset);

    testWidgets('is not there for the school side, who read a result from the student', (tester) async {
      for (final role in [RoleCode.societyOwner, RoleCode.institutionAdmin, RoleCode.teacherStaff]) {
        final session = _MockSessionBloc();
        final active = AuthContext(role: role, societyId: 's1', societyName: 'North Trust');
        when(() => session.state).thenReturn(
          SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
        );
        await tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
        expect(find.byKey(const Key('home.quick.results')), findsNothing, reason: '$role');
      }
    });
  });

  group('the attendance tile', () {
    Future<void> pumpAs(WidgetTester tester, AuthContext active) {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
      );
      return tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
    }

    testWidgets("a teacher's home can be reached: tap targets and labels", (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAs(tester, const AuthContext(role: RoleCode.teacherStaff, societyId: 's1', societyName: 'North Trust'));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    for (final role in [RoleCode.teacherStaff, RoleCode.institutionAdmin]) {
      testWidgets('is there for ${role.name}, who takes registers', (tester) async {
        await pumpAs(tester, AuthContext(role: role, societyId: 's1', societyName: 'North Trust'));
        expect(find.byKey(const Key('home.quick.attendance')), findsOneWidget);
      });
    }
  });

  group('the Chat Buddy button', () {
    for (final role in [RoleCode.teacherStaff, RoleCode.institutionAdmin]) {
      testWidgets('is for a parent only: not on the home of ${role.name}', (tester) async {
        final active = AuthContext(role: role, societyId: 's1', societyName: 'North Trust');
        final session = _MockSessionBloc();
        when(() => session.state).thenReturn(
          SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
        );
        await tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('home.chat')), findsNothing);
      });
    }
  });

  group('the diary tile', () {
    for (final role in [RoleCode.teacherStaff, RoleCode.institutionAdmin]) {
      testWidgets('is there for ${role.name}, who writes the diary', (tester) async {
        final session = _MockSessionBloc();
        final active = AuthContext(role: role, societyId: 's1', societyName: 'North Trust');
        when(() => session.state).thenReturn(
          SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
        );
        await tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
        expect(find.byKey(const Key('home.quick.diary')), findsOneWidget);
      });
    }
  });

  group('the admissions, banners and audit tiles', () {
    setUp(() {
      final blocks = MockBlocksRepository();
      when(blocks.societyBlocks).thenAnswer((_) async => []);
      getIt.registerSingleton<BlocksRepository>(blocks);
    });

    // A teacher is given enquiries to follow up (PRD 6.2), but manages no banners.
    for (final (role, admissions, ads) in [
      (RoleCode.societyOwner, true, true),
      (RoleCode.institutionAdmin, true, true),
      (RoleCode.teacherStaff, true, false),
    ]) {
      testWidgets('are there as they should be for ${role.name}', (tester) async {
        final session = _MockSessionBloc();
        final active = AuthContext(role: role, societyId: 's1', societyName: 'North Trust');
        when(() => session.state).thenReturn(
          SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
        );
        await tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
        expect(find.byKey(const Key('home.quick.admissions')), admissions ? findsOneWidget : findsNothing);
        expect(find.byKey(const Key('home.quick.ads')), ads ? findsOneWidget : findsNothing);
        final ownerOnly = role == RoleCode.societyOwner;
        expect(find.byKey(const Key('home.quick.audit')), ownerOnly ? findsOneWidget : findsNothing);
        // An Owner and an Admin read the AI reports of their schools; a teacher does not.
        expect(find.byKey(const Key('home.quick.aiReports')), ads ? findsOneWidget : findsNothing);
      });
    }
  });

  group('blocked access', () {
    late MockBlocksRepository blocks;
    setUp(() {
      blocks = MockBlocksRepository();
      getIt.registerSingleton<BlocksRepository>(blocks);
    });
    tearDown(getIt.reset);

    Future<void> pumpAs(WidgetTester tester, AuthContext active) {
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
      );
      return tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
    }

    SectionBlock block(BlockSection section, {String reason = 'Annual fee unpaid'}) => SectionBlock(
      id: 'b1',
      section: section,
      institutionId: section == BlockSection.owners ? null : 'i1',
      institutionName: section == BlockSection.owners ? null : 'Sri Vidya High School',
      reason: reason,
      blockedAt: DateTime.utc(2026, 10, 27, 5),
    );

    testWidgets('an Owner sees what is blocked in the Society and why, even while their own access is open', (
      tester,
    ) async {
      when(() => blocks.societyBlocks()).thenAnswer((_) async => [block(BlockSection.staff)]);
      await pumpAs(tester, ownerNorth);
      await tester.pumpAndSettle();
      expect(find.text('Blocked in North Trust'), findsOneWidget);
      expect(find.text('Staff of Sri Vidya High School'), findsOneWidget);
      expect(find.text('Reason: Annual fee unpaid'), findsOneWidget);
      expect(find.textContaining('Contact BravyNix support'), findsNothing);
    });

    testWidgets('a blocked Owner is told to contact BravyNix support, and still reads the reason', (tester) async {
      when(() => blocks.societyBlocks()).thenAnswer(
        (_) async => [block(BlockSection.owners, reason: 'Terms not accepted')],
      );
      await pumpAs(
        tester,
        const AuthContext(role: RoleCode.societyOwner, societyId: 's1', societyName: 'North Trust', isBlocked: true),
      );
      await tester.pumpAndSettle();
      expect(find.text('Access to North Trust is blocked. Contact BravyNix support.'), findsOneWidget);
      expect(find.text('Reason: Terms not accepted'), findsOneWidget);
    });

    testWidgets('blocked staff are told to contact their Society, and the app asks for no reason', (tester) async {
      await pumpAs(
        tester,
        const AuthContext(
          role: RoleCode.institutionAdmin,
          societyId: 's1',
          societyName: 'North Trust',
          isBlocked: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your access to North Trust is blocked. Contact your Society.'), findsOneWidget);
      verifyNever(() => blocks.societyBlocks());
    });

    testWidgets('an Owner with two Societies sees the blocks of the one they chose, not the first', (tester) async {
      when(() => blocks.societyBlocks()).thenAnswer((_) async => [block(BlockSection.staff, reason: 'South reason')]);
      final session = _MockSessionBloc();
      when(() => session.state).thenReturn(
        const SessionAuthenticated(
          AuthSession(person: testPerson, contexts: [ownerNorth, ownerSouth], activeContext: ownerSouth),
        ),
      );
      await tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
      await tester.pumpAndSettle();
      expect(find.text('Blocked in South Trust'), findsOneWidget);
      expect(find.text('Blocked in North Trust'), findsNothing);
    });

    testWidgets("switching Society reads the new Society's blocks and drops the old reason", (tester) async {
      var calls = 0;
      when(() => blocks.societyBlocks()).thenAnswer(
        (_) async => [block(BlockSection.staff, reason: calls++ == 0 ? 'North reason' : 'South reason')],
      );
      AuthSession as(AuthContext active) =>
          AuthSession(person: testPerson, contexts: const [ownerNorth, ownerSouth], activeContext: active);
      final session = _MockSessionBloc();
      whenListen(
        session,
        Stream<SessionState>.fromFuture(
          Future<SessionState>.delayed(const Duration(milliseconds: 10), () => SessionAuthenticated(as(ownerSouth))),
        ),
        initialState: SessionAuthenticated(as(ownerNorth)),
      );
      await tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const HomePage()));
      await tester.pumpAndSettle();
      expect(find.text('Reason: North reason'), findsNothing);
      expect(find.text('Blocked in South Trust'), findsOneWidget);
      expect(find.text('Reason: South reason'), findsOneWidget);
      verify(() => blocks.societyBlocks()).called(2);
    });

    testWidgets('an Owner of a Society with nothing blocked sees no new section', (tester) async {
      when(() => blocks.societyBlocks()).thenAnswer((_) async => []);
      await pumpAs(tester, ownerNorth);
      await tester.pumpAndSettle();
      expect(find.textContaining('Blocked in'), findsNothing);
      expect(find.text('Asha'), findsOneWidget);
    });
  });
}
