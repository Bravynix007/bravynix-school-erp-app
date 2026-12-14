import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/bloc/inbox_bloc.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/inbox_page.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notice_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/notifications.dart';
import '../../helpers/pump_app.dart';

class _MockInboxBloc extends MockBloc<InboxEvent, InboxState> implements InboxBloc;

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

void main() {
  late _MockInboxBloc bloc;
  final unread = inboxItem();
  final read = inboxItem(id: 'n2', title: 'New diary entry', body: '', isRead: true, sender: null);
  const parentTabs = [InboxTab.onlyForYou, InboxTab.all, InboxTab.allStudents];

  setUpAll(() => registerFallbackValue(const InboxMoreRequested()));
  setUp(() => bloc = _MockInboxBloc());

  Future<void> pump(WidgetTester tester, InboxState state, {double textScale = 1, List<InboxTab> tabs = parentTabs}) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<InboxBloc>.value(
        value: bloc,
        child: InboxView(tabs: tabs),
      ),
      textScale: textScale,
    );
  }

  testWidgets('lists the notices with who sent them and when, and marks the unread ones', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.onlyForYou, [unread, read]));
    expect(find.text('Diya is absent today'), findsOneWidget);
    expect(find.text('From: Green Valley School · 17-11-2026 10:15'), findsOneWidget);
    expect(find.text('17-11-2026 10:15'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Unread')), findsOneWidget);
  });

  testWidgets('a tap on a notice opens it', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.onlyForYou, [unread]));
    await tester.tap(find.byKey(const ValueKey('inbox.item.n1')));
    verify(() => bloc.add(const InboxItemOpened('n1'))).called(1);
  });

  testWidgets('a notice that marks were submitted opens that marks sheet, and one for an exam the exam schedule', (
    tester,
  ) async {
    final marks = inboxItem(
      id: 'n7',
      title: 'Marks submitted',
      category: NotificationCategory.exam,
      target: const NotificationTarget(type: NotificationTargetType.marksSheet, id: 'm1'),
    );
    final exam = inboxItem(
      id: 'n8',
      title: 'Exam datesheet published',
      category: NotificationCategory.exam,
      target: const NotificationTarget(type: NotificationTargetType.exam, id: 'e1'),
    );
    String? opened;
    String? sheetOpened;
    when(() => bloc.state).thenReturn(InboxLoaded(InboxTab.onlyForYou, [marks, exam]));
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider<InboxBloc>.value(
            value: bloc,
            child: const Scaffold(body: InboxView(tabs: parentTabs)),
          ),
        ),
        GoRoute(
          path: AppRoutes.marksOfNotice,
          builder: (context, state) {
            sheetOpened = state.uri.queryParameters['sheetId'];
            return TextButton(onPressed: () => context.pop(), child: const Text('verify'));
          },
        ),
        GoRoute(
          path: AppRoutes.examSchedule,
          builder: (context, state) {
            opened = state.uri.queryParameters['examId'];
            return TextButton(onPressed: () => context.pop(), child: const Text('schedule'));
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
    await tester.tap(find.byKey(const ValueKey('inbox.item.n7')));
    await tester.pumpAndSettle();
    expect(find.text('verify'), findsOneWidget);
    // The marks open on the sheet the notice names, not on the list.
    expect(sheetOpened, 'm1');
    await tester.tap(find.text('verify'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('inbox.item.n8')));
    await tester.pumpAndSettle();
    expect(find.text('schedule'), findsOneWidget);
    // The exam datesheet opens on the exam the notice is about.
    expect(opened, 'e1');
  });

  testWidgets("a notice that a result was published opens the child's results", (tester) async {
    final result = inboxItem(
      id: 'n9',
      title: 'Exam result published',
      category: NotificationCategory.exam,
      target: const NotificationTarget(type: NotificationTargetType.result, id: 'pub1'),
    );
    when(() => bloc.state).thenReturn(InboxLoaded(InboxTab.onlyForYou, [result]));
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider<InboxBloc>.value(
            value: bloc,
            child: const Scaffold(body: InboxView(tabs: parentTabs)),
          ),
        ),
        GoRoute(path: AppRoutes.childResults, builder: (_, _) => const Text('results')),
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
    await tester.tap(find.byKey(const ValueKey('inbox.item.n9')));
    await tester.pumpAndSettle();
    expect(find.text('results'), findsOneWidget);
  });

  group('a notice of Phase 8', () {
    final store = InMemoryInstitutionChoiceStore();
    final due = inboxItem(
      id: 'p1',
      title: 'New platform due',
      category: NotificationCategory.platformDue,
      target: const NotificationTarget(type: NotificationTargetType.platformDue, id: 'due1'),
    );
    final overdue = inboxItem(
      id: 'p2',
      title: 'Fees overdue',
      category: NotificationCategory.fees,
      target: const NotificationTarget(type: NotificationTargetType.institutionFees, id: 'ins9'),
    );
    final announcement = inboxItem(
      id: 'p3',
      title: 'School closed on Friday',
      body: 'The school stays closed on Friday for the holiday.',
      category: NotificationCategory.announcement,
      target: const NotificationTarget(type: NotificationTargetType.announcement, id: 'ann1'),
    );

    final followUp = inboxItem(
      id: 'p4',
      title: 'Admission follow-up today',
      category: NotificationCategory.admission,
      target: const NotificationTarget(type: NotificationTargetType.enquiry, id: 'enq/1'),
    );

    final aiReport = inboxItem(
      id: 'p5',
      title: 'New AI report',
      category: NotificationCategory.aiReport,
      target: const NotificationTarget(type: NotificationTargetType.aiReport, id: 'rep/1'),
    );

    setUp(() => getIt.registerSingleton<InstitutionChoiceStore>(store));
    tearDown(getIt.reset);

    Future<void> pumpRouter(WidgetTester tester) async {
      when(() => bloc.state)
          .thenReturn(InboxLoaded(InboxTab.onlyForYou, [due, overdue, announcement, followUp, aiReport]));
      tester.view
        ..physicalSize = const Size(400, 1100)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider<InboxBloc>.value(
              value: bloc,
              child: const Scaffold(body: InboxView(tabs: parentTabs)),
            ),
          ),
          GoRoute(path: AppRoutes.platformDuePattern, builder: (_, state) => Text('due ${state.pathParameters['id']}')),
          GoRoute(path: AppRoutes.aiReportPattern, builder: (_, state) => Text('report ${state.pathParameters['id']}')),
          GoRoute(path: AppRoutes.fees, builder: (_, _) => const Text('manage fees')),
          GoRoute(path: AppRoutes.enquiryPattern, builder: (_, state) => Text('enquiry ${state.pathParameters['id']}')),
          GoRoute(
            path: AppRoutes.notice,
            builder: (_, state) => NoticePage(item: state.extra! as InboxItem),
          ),
          GoRoute(path: AppRoutes.notificationSettings, builder: (_, _) => const Text('settings')),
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
    }

    testWidgets('a platform due opens that due', (tester) async {
      await pumpRouter(tester);
      await tester.tap(find.byKey(const ValueKey('inbox.item.p1')));
      await tester.pumpAndSettle();
      expect(find.text('due due1'), findsOneWidget);
    });

    testWidgets('an AI report opens that report', (tester) async {
      await pumpRouter(tester);
      await tester.tap(find.byKey(const ValueKey('inbox.item.p5')));
      await tester.pumpAndSettle();
      expect(find.text('report rep/1'), findsOneWidget);
    });

    testWidgets('the weekly overdue list opens Manage Fees of the Institution it names', (tester) async {
      await pumpRouter(tester);
      await tester.tap(find.byKey(const ValueKey('inbox.item.p2')));
      await tester.pumpAndSettle();
      expect(find.text('manage fees'), findsOneWidget);
      // Manage Fees opens on the Institution last worked in, which the notice has just made this one.
      expect(await store.read(), 'ins9');
    });

    testWidgets('an announcement opens the notice in full', (tester) async {
      await pumpRouter(tester);
      await tester.tap(find.byKey(const ValueKey('inbox.item.p3')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notice.title')), findsOneWidget);
      expect(find.text('The school stays closed on Friday for the holiday.'), findsOneWidget);
      expect(find.text('From: Green Valley School · 17-11-2026 10:15'), findsOneWidget);
    });

    testWidgets('a follow-up that is due opens that enquiry', (tester) async {
      await pumpRouter(tester);
      await tester.tap(find.byKey(const ValueKey('inbox.item.p4')));
      await tester.pumpAndSettle();
      expect(find.text('enquiry enq/1'), findsOneWidget);
    });

    testWidgets('the gear opens the notification settings', (tester) async {
      await pumpRouter(tester);
      await tester.tap(find.byKey(const Key('inbox.settings')));
      await tester.pumpAndSettle();
      expect(find.text('settings'), findsOneWidget);
    });
  });

  for (final (name, type, id) in [
    ('a fee reminder', NotificationTargetType.feeAccount, 'fa1'),
    ('a payment recorded', NotificationTargetType.receipt, 'fr1'),
  ]) {
    testWidgets('$name opens the Fees tab of the child it is about, and makes that child the one shown', (
      tester,
    ) async {
      final notice = inboxItem(
        id: 'n10',
        title: 'Fee due soon',
        category: NotificationCategory.fees,
        studentId: 's1',
        target: NotificationTarget(type: type, id: id),
      );
      final children = _MockActiveChildBloc();
      when(() => children.state).thenReturn(const ActiveChildNone());
      when(() => bloc.state).thenReturn(InboxLoaded(InboxTab.onlyForYou, [notice]));
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider<InboxBloc>.value(value: bloc),
                BlocProvider<ActiveChildBloc>.value(value: children),
              ],
              child: const Scaffold(body: InboxView(tabs: parentTabs)),
            ),
          ),
          GoRoute(path: AppRoutes.childFees, builder: (_, _) => const Text('fees')),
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
      expect(find.byIcon(Icons.receipt_long_outlined), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('inbox.item.n10')));
      await tester.pumpAndSettle();
      expect(find.text('fees'), findsOneWidget);
      verify(() => children.add(const ActiveChildChosen('s1'))).called(1);
    });
  }

  testWidgets('the Send button is for everyone but a student or a parent, and opens Send Notification', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.onlyForYou, [unread]));
    expect(find.byKey(const Key('inbox.send')), findsNothing);

    when(() => bloc.state).thenReturn(InboxLoaded(InboxTab.onlyForYou, [unread]));
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider<InboxBloc>.value(
            value: bloc,
            child: const Scaffold(body: InboxView(tabs: parentTabs, canSend: true)),
          ),
        ),
        GoRoute(path: AppRoutes.sendNotification, builder: (_, _) => const Text('send')),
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
    await tester.tap(find.byKey(const Key('inbox.send')));
    await tester.pumpAndSettle();
    expect(find.text('send'), findsOneWidget);
  });

  testWidgets('shows the tabs of the role and asks for the one chosen', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.onlyForYou, [unread]));
    expect(find.text('All students'), findsOneWidget);
    expect(find.text('All teachers'), findsNothing);
    await tester.ensureVisible(find.text('All students'));
    await tester.tap(find.text('All students'));
    verify(() => bloc.add(const InboxRequested(InboxTab.allStudents))).called(1);
  });

  testWidgets('Mark all read marks the tab', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.onlyForYou, [unread]));
    await tester.tap(find.byKey(const Key('inbox.markAllRead')));
    verify(() => bloc.add(const InboxMarkedAllRead())).called(1);
  });

  testWidgets('Mark all read is not offered when everything is read', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.onlyForYou, [read]));
    expect(tester.widget<IconButton>(find.byKey(const Key('inbox.markAllRead'))).onPressed, isNull);
  });

  testWidgets('Clear all asks first, and clears only once confirmed', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.all, [unread]));
    await tester.tap(find.byKey(const Key('inbox.clear')));
    await tester.pumpAndSettle();
    expect(find.text('Every notification in "All" is deleted for good.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(const InboxCleared()));

    await tester.tap(find.byKey(const Key('inbox.clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const InboxCleared())).called(1);
  });

  testWidgets('both change buttons wait while a change is on its way', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.all, [unread], working: true));
    expect(tester.widget<IconButton>(find.byKey(const Key('inbox.markAllRead'))).onPressed, isNull);
    expect(tester.widget<IconButton>(find.byKey(const Key('inbox.clear'))).onPressed, isNull);
  });

  testWidgets('there is nothing to clear in an empty tab', (tester) async {
    await pump(tester, const InboxLoaded(InboxTab.all, []));
    expect(tester.widget<IconButton>(find.byKey(const Key('inbox.clear'))).onPressed, isNull);
  });

  testWidgets('Load more asks for the next page', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.all, [unread], nextCursor: 'c2'));
    await tester.tap(find.byKey(const Key('inbox.more')));
    verify(() => bloc.add(const InboxMoreRequested())).called(1);
  });

  testWidgets('says why Load more failed and offers Try again', (tester) async {
    await pump(
      tester,
      InboxLoaded(InboxTab.all, [unread], nextCursor: 'c2', moreFailure: const ApiFailure.network()),
    );
    expect(find.byKey(const Key('inbox.moreFailed')), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('says why a change was refused above the list', (tester) async {
    await pump(tester, InboxLoaded(InboxTab.all, [unread], actionFailure: const ApiFailure.network()));
    expect(find.byKey(const Key('inbox.actionFailed')), findsOneWidget);
  });

  testWidgets('an empty tab says so', (tester) async {
    await pump(tester, const InboxLoaded(InboxTab.all, []));
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const InboxLoading(InboxTab.all));
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('says why it failed, and reads the tab again on Try again', (tester) async {
    await pump(tester, const InboxFailed(InboxTab.all, ApiFailure.network()));
    expect(find.byKey(const Key('inbox.failed')), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const InboxRequested(InboxTab.all))).called(1);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    final long = inboxItem(
      id: 'n3',
      title: 'Lakshmi Priyadarshini Venkataramanaswamy is absent today',
      body: 'Lakshmi Priyadarshini was marked Absent in 10th - B on 17-11-2026, at Sri Vidya Senior Secondary School.',
      sender: 'Sri Vidya Educational Society Senior Secondary School',
    );
    await pump(tester, InboxLoaded(InboxTab.onlyForYou, [long, read], nextCursor: 'c2'), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
  });
}
