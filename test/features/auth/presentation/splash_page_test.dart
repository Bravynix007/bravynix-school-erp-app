import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/auth/presentation/splash/splash_page.dart';
import 'package:bravynix_school_erp/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/app_font.dart';
import '../../../helpers/clipped_text.dart';
import '../../../helpers/pump_app.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

void main() {
  late _MockSessionBloc session;

  setUpAll(() => registerFallbackValue(const SessionStarted()));
  setUp(() => session = _MockSessionBloc());

  Future<void> pumpSplash(WidgetTester tester, SessionState state, {double textScale = 1}) {
    when(() => session.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<SessionBloc>.value(value: session, child: const SplashPage()),
      textScale: textScale,
    );
  }

  testWidgets('shows the logo, the name and the tagline while the stored session is checked', (tester) async {
    await pumpSplash(tester, const SessionUnknown());
    expect(find.byType(AuthLogoTile), findsOneWidget);
    expect(find.text('BravyNix School'), findsOneWidget);
    expect(find.text('Everything your school needs, in one place'), findsOneWidget);
    expect(find.text('Checking your sign-in…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byKey(const Key('splash.retry')), findsNothing);
  });

  testWidgets('offers Retry when the check could not reach the server, and asks again on a tap', (tester) async {
    await pumpSplash(tester, const SessionRestoreFailed(ApiFailure.network()));
    expect(find.text("Couldn't open the app"), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await tester.tap(find.byKey(const Key('splash.retry')));
    verify(() => session.add(const SessionStarted())).called(1);
  });

  testWidgets('keeps every word whole at the largest text on the smallest phone', (tester) async {
    await loadAppFont();
    await pumpSplash(tester, const SessionUnknown(), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 2 * 24), isEmpty);
  });
}
