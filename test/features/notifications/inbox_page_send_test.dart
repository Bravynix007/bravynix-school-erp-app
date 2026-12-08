import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notifications_repository.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/inbox_page.dart' as view;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/notifications.dart';
import '../../helpers/pump_app.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

/// Who is offered the Send button follows from the role the person is signed in as (PRD 7.17): the page works it out
/// from the session, so these tests give it one.
void main() {
  late MockNotificationsRepository repository;

  setUp(() {
    repository = MockNotificationsRepository();
    for (final tab in InboxTab.values) {
      when(() => repository.inbox(tab)).thenAnswer((_) async => InboxPage([inboxItem()]));
    }
    getIt.registerSingleton<NotificationsRepository>(repository);
  });
  tearDown(getIt.reset);

  Future<void> open(WidgetTester tester, RoleCode role) async {
    final context = AuthContext(role: role, societyId: 's1', societyName: 'North Trust');
    final session = _MockSessionBloc();
    when(() => session.state).thenReturn(
      SessionAuthenticated(AuthSession(person: testPerson, contexts: [context], activeContext: context)),
    );
    await tester.pumpAppScaled(
      BlocProvider<SessionBloc>.value(value: session, child: const view.InboxPage()),
    );
    await tester.pumpAndSettle();
  }

  for (final role in [RoleCode.societyOwner, RoleCode.institutionAdmin, RoleCode.teacherStaff]) {
    testWidgets('a ${role.name} is offered Send', (tester) async {
      await open(tester, role);
      expect(find.byKey(const Key('inbox.send')), findsOneWidget);
    });
  }

  testWidgets('a parent or a student only reads: no Send', (tester) async {
    await open(tester, RoleCode.studentParent);
    expect(find.byKey(const Key('inbox.send')), findsNothing);
  });
}
