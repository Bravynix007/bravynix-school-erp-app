import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/bloc/unread_count_bloc.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notification_bell_button.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockUnreadCountBloc extends MockBloc<UnreadCountEvent, int?> implements UnreadCountBloc;

void main() {
  late _MockUnreadCountBloc bloc;
  setUpAll(() => registerFallbackValue(const UnreadCountRequested()));
  setUp(() => bloc = _MockUnreadCountBloc());

  testWidgets('shows the unread count and names it for a screen reader', (tester) async {
    when(() => bloc.state).thenReturn(12);
    await tester.pumpApp(
      Scaffold(
        body: BlocProvider<UnreadCountBloc>.value(value: bloc, child: const NotificationBellView()),
      ),
    );
    expect(find.text('9+'), findsOneWidget);
    expect(find.bySemanticsLabel('Notifications, 12 unread'), findsOneWidget);
  });

  testWidgets('opens the inbox, and reads the count again on the way back', (tester) async {
    when(() => bloc.state).thenReturn(0);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: BlocProvider<UnreadCountBloc>.value(value: bloc, child: const NotificationBellView()),
          ),
        ),
        GoRoute(
          path: '/inbox',
          builder: (context, _) => Scaffold(
            body: TextButton(onPressed: context.pop, child: const Text('back')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.tap(find.byKey(const Key('home.bell')));
    await tester.pumpAndSettle();
    expect(find.text('back'), findsOneWidget);
    verifyNever(() => bloc.add(const UnreadCountRequested()));

    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const UnreadCountRequested())).called(1);
  });

  group('the badge pop', () {
    double scale(WidgetTester tester) =>
        tester.widget<ScaleTransition>(find.byKey(const Key('notificationBell.badge'))).scale.value;

    testWidgets('is not for the first answer, which rises from "not read yet", but is for a later higher one', (
      tester,
    ) async {
      final repository = MockNotificationsRepository();
      final answers = [Completer<int>(), Completer<int>()];
      var asked = 0;
      when(repository.unreadCount).thenAnswer((_) => answers[asked++].future);
      final real = UnreadCountBloc(repository)..add(const UnreadCountRequested());
      addTearDown(real.close);
      await tester.pumpApp(
        Scaffold(
          body: BlocProvider<UnreadCountBloc>.value(value: real, child: const NotificationBellView()),
        ),
      );
      expect(find.text('3'), findsNothing, reason: 'nothing is shown until the first answer');
      answers[0].complete(3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 96));
      expect(find.text('3'), findsOneWidget);
      expect(scale(tester), 1, reason: 'the first answer is not news');
      await tester.pumpAndSettle();
      real.add(const UnreadCountRequested());
      await tester.pump();
      answers[1].complete(4);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 96));
      expect(scale(tester), moreOrLessEquals(1.3, epsilon: 0.01), reason: 'a later read that is higher pops');
      await tester.pumpAndSettle();
    });

    testWidgets('is for the first unread notice after a read that found none', (tester) async {
      final repository = MockNotificationsRepository();
      final answers = [Completer<int>(), Completer<int>()];
      var asked = 0;
      when(repository.unreadCount).thenAnswer((_) => answers[asked++].future);
      final real = UnreadCountBloc(repository)..add(const UnreadCountRequested());
      addTearDown(real.close);
      await tester.pumpApp(
        Scaffold(
          body: BlocProvider<UnreadCountBloc>.value(value: real, child: const NotificationBellView()),
        ),
      );
      answers[0].complete(0);
      await tester.pump();
      real.add(const UnreadCountRequested());
      await tester.pump();
      answers[1].complete(1);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 96));
      expect(scale(tester), moreOrLessEquals(1.3, epsilon: 0.01));
      await tester.pumpAndSettle();
    });
  });
}
