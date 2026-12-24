import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/app/shell/app_shell.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/glass_dock_nav.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

const _diya = LinkedChild(studentId: 's1', firstName: 'Diya', institutionName: 'Green Valley School', isBlocked: false);
const _parent = AuthContext(role: RoleCode.studentParent, children: [_diya]);

void main() {
  Future<void> pumpShell(WidgetTester tester, AuthContext active, ActiveChildState child) async {
    final session = _MockSessionBloc();
    when(() => session.state).thenReturn(
      SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
    );
    final children = _MockActiveChildBloc();
    when(() => children.state).thenReturn(child);
    final router = GoRouter(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => AppShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const Center(child: Text('home tab')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/me',
                  builder: (_, _) => const Center(child: Text('profile tab')),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.aiChat,
          builder: (_, _) => const Scaffold(body: Text('chat screen')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SessionBloc>.value(value: session),
          BlocProvider<ActiveChildBloc>.value(value: children),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("Profile is the person's own avatar, with their initial", (tester) async {
    await pumpShell(tester, ownerNorth, const ActiveChildNone());
    final avatar = tester.widget<AppAvatar>(
      find.descendant(of: find.byType(GlassDockNav), matching: find.byType(AppAvatar)),
    );
    expect(avatar.name, testPerson.displayName);
    expect(find.text('A'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('profile tab'), findsOneWidget);
  });

  testWidgets("a parent's dock has Chat Buddy in its middle, which opens the chat", (tester) async {
    await pumpShell(tester, _parent, const ActiveChildReady(children: [_diya], selected: _diya));
    final nav = tester.widget<GlassDockNav>(find.byType(GlassDockNav));
    expect(nav.action?.label, 'Chat Buddy');
    final chat = tester.getCenter(find.text('Chat Buddy'));
    expect(chat.dx, greaterThan(tester.getCenter(find.text('Home')).dx));
    expect(chat.dx, lessThan(tester.getCenter(find.text('Profile')).dx));

    await tester.tap(find.byIcon(Icons.auto_awesome));
    await tester.pumpAndSettle();
    expect(find.text('chat screen'), findsOneWidget);
  });

  testWidgets('Chat Buddy stays in the dock on the Profile tab', (tester) async {
    await pumpShell(tester, _parent, const ActiveChildReady(children: [_diya], selected: _diya));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Chat Buddy'), findsOneWidget);
  });

  group('no Chat Buddy', () {
    const blocked = LinkedChild(studentId: 's2', firstName: 'Meera', institutionName: 'Lake View', isBlocked: true);
    const left = LinkedChild(
      studentId: 's3',
      firstName: 'Arun',
      institutionName: 'Green Valley School',
      isBlocked: false,
      feesOnly: true,
    );

    testWidgets('for a blocked child, one who left owing, or no child', (tester) async {
      for (final child in <ActiveChildState>[
        const ActiveChildReady(children: [blocked], selected: blocked),
        const ActiveChildReady(children: [left], selected: left),
        const ActiveChildNone(),
      ]) {
        await pumpShell(tester, _parent, child);
        expect(tester.widget<GlassDockNav>(find.byType(GlassDockNav)).action, isNull, reason: '$child');
        expect(find.text('Chat Buddy'), findsNothing);
      }
    });

    for (final role in [RoleCode.teacherStaff, RoleCode.institutionAdmin, RoleCode.societyOwner]) {
      testWidgets('for ${role.name}, even with a child chosen before', (tester) async {
        await pumpShell(
          tester,
          AuthContext(role: role, societyId: 's1', societyName: 'North Trust'),
          const ActiveChildReady(children: [_diya], selected: _diya),
        );
        expect(find.text('Chat Buddy'), findsNothing);
      });
    }
  });
}
