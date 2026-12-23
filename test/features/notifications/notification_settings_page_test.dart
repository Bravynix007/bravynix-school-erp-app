import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notification_preferences.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notifications_repository.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notification_settings_page.dart';
import 'package:bravynix_school_erp/features/push/domain/push_messaging.dart';
import 'package:bravynix_school_erp/features/push/domain/push_registrar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

class _MockMessaging extends Mock implements PushMessaging;

class _MockRegistrar extends Mock implements PushRegistrar;

void main() {
  tearDown(getIt.reset);

  testWidgets('opening the screen asks the phone whether it holds alerts back', (tester) async {
    final repository = MockNotificationsRepository();
    when(repository.preferences).thenAnswer((_) async => const NotificationPreferences({}));
    final messaging = _MockMessaging();
    when(messaging.alertsRefused).thenAnswer((_) async => true);
    getIt
      ..registerSingleton<NotificationsRepository>(repository)
      ..registerSingleton<PushMessaging>(messaging)
      ..registerSingleton<PushRegistrar>(_MockRegistrar());
    const context = AuthContext(role: RoleCode.teacherStaff, societyId: 's1', societyName: 'North Trust');
    final session = _MockSessionBloc();
    when(() => session.state).thenReturn(
      const SessionAuthenticated(AuthSession(person: testPerson, contexts: [context], activeContext: context)),
    );
    await tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const NotificationSettingsPage()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notificationSettings.alertsOff')), findsOneWidget);
    expect(find.byType(Switch), findsWidgets);
  });
}
