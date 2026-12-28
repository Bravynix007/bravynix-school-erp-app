import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/bloc/login_bloc.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/view/login_page.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/language.dart';
import '../../../helpers/mocks.dart';
import '../../../helpers/pump_app.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

void main() {
  late MockAuthRepository auth;
  late _MockSessionBloc session;

  setUpAll(() => registerFallbackValue(const SessionStarted()));

  setUp(() {
    auth = MockAuthRepository();
    session = _MockSessionBloc();
    when(() => session.state).thenReturn(const SessionUnauthenticated());
  });

  Future<void> pumpLogin(WidgetTester tester) => tester.pumpApp(
    BlocProvider<SessionBloc>.value(
      value: session,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => LoginBloc(auth)),
          BlocProvider(create: (_) => languageBloc()),
        ],
        child: const LoginView(),
      ),
    ),
  );

  testWidgets('checks the email before calling the API', (tester) async {
    await pumpLogin(tester);
    await tester.enterText(find.byKey(const Key('login.email')), 'asha@');
    await tester.tap(find.byKey(const Key('login.sendCode')));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    verifyNever(() => auth.requestOtp(any()));
  });

  testWidgets('clears the required error as soon as a valid email is entered', (tester) async {
    when(() => auth.requestOtp(any())).thenAnswer(
      (_) async => const OtpRequested(resendAfter: Duration(seconds: 60), expiresIn: Duration(minutes: 10)),
    );
    await pumpLogin(tester);

    final email = find.byKey(const Key('login.email'));
    final sendCode = find.byKey(const Key('login.sendCode'));

    await tester.tap(sendCode);
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);

    await tester.enterText(email, 'asha.rao@example.com');
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsNothing);
    verifyNever(() => auth.requestOtp(any()));

    await tester.tap(sendCode);
    await tester.pumpAndSettle();
    verify(() => auth.requestOtp('asha.rao@example.com')).called(1);
    expect(find.text('Enter the code'), findsOneWidget);
  });

  testWidgets('keeps email input and focus when the keyboard opens', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 780)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpLogin(tester);

    final email = find.byKey(const Key('login.email'));
    await tester.enterText(email, 'asha.rao@example.com');
    final input = find.descendant(of: email, matching: find.byType(EditableText));

    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();

    expect(tester.widget<EditableText>(input).controller.text, 'asha.rao@example.com');
    expect(tester.widget<EditableText>(input).focusNode.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps a phone-wide column on a wide screen, and the input when the window changes', (tester) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpLogin(tester);

    final email = find.byKey(const Key('login.email'));
    final input = find.descendant(of: email, matching: find.byType(EditableText));
    expect(tester.getSize(email).width, lessThanOrEqualTo(480));
    await tester.enterText(email, 'asha.rao@example.com');

    tester.view.physicalSize = const Size(390, 780);
    await tester.pumpAndSettle();
    expect(tester.getRect(email).right, lessThanOrEqualTo(390));
    expect(tester.widget<EditableText>(input).controller.text, 'asha.rao@example.com');
    expect(tester.widget<EditableText>(input).focusNode.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the logo on the email step and a back button on the code step, which goes back to the email', (
    tester,
  ) async {
    when(() => auth.requestOtp(any())).thenAnswer(
      (_) async => const OtpRequested(resendAfter: Duration(seconds: 60), expiresIn: Duration(minutes: 10)),
    );
    await pumpLogin(tester);
    expect(find.byType(AuthLogoTile), findsOneWidget);
    expect(find.byTooltip('Use a different email'), findsNothing);

    await tester.enterText(find.byKey(const Key('login.email')), 'asha.rao@example.com');
    await tester.tap(find.byKey(const Key('login.sendCode')));
    await tester.pumpAndSettle();
    expect(find.byType(AuthLogoTile), findsNothing);
    expect(find.text('asha.rao@example.com'), findsOneWidget);

    await tester.tap(find.byTooltip('Use a different email'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login.email')), findsOneWidget);
    expect(find.byKey(const Key('login.code')), findsNothing);
  });

  group('the way back from the code step', () {
    Future<void> reachCode(WidgetTester tester) async {
      when(() => auth.requestOtp(any())).thenAnswer(
        (_) async => const OtpRequested(resendAfter: Duration(seconds: 60), expiresIn: Duration(minutes: 10)),
      );
      await pumpLogin(tester);
      await tester.enterText(find.byKey(const Key('login.email')), 'asha.rao@example.com');
      await tester.tap(find.byKey(const Key('login.sendCode')));
      await tester.pumpAndSettle();
    }

    testWidgets('is shut while a code is being checked, and the check ends on the code step', (tester) async {
      final answer = Completer<AuthSession>();
      when(
        () => auth.verifyOtp(
          email: any(named: 'email'),
          code: any(named: 'code'),
        ),
      ).thenAnswer((_) => answer.future);
      await reachCode(tester);
      await tester.enterText(find.byKey(const Key('login.code')), '111111');
      await tester.pump();

      final back = find.widgetWithIcon(IconButton, Icons.arrow_back);
      expect(tester.widget<IconButton>(back).onPressed, isNull);
      await tester.tap(back, warnIfMissed: false);
      await tester.pump();
      expect(find.byKey(const Key('login.code')), findsOneWidget);

      answer.complete(testSession);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(back).onPressed, isNotNull);
    });

    testWidgets('is the system back button too: it goes to the email and does not leave the app', (tester) async {
      await reachCode(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('login.email')), findsOneWidget);
      expect(find.byKey(const Key('login.code')), findsNothing);
    });
  });

  testWidgets('keeps Send code above the keyboard on the smallest phone', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpLogin(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.tap(find.byKey(const Key('login.email')));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const Key('login.sendCode'))).bottom, lessThanOrEqualTo(640 - 280));
  });

  testWidgets('email → code → signed in', (tester) async {
    when(() => auth.requestOtp(any())).thenAnswer(
      (_) async => const OtpRequested(resendAfter: Duration(seconds: 60), expiresIn: Duration(minutes: 10)),
    );
    when(
      () => auth.verifyOtp(
        email: any(named: 'email'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => testSession);

    await pumpLogin(tester);
    await tester.enterText(find.byKey(const Key('login.email')), 'asha.rao@example.com');
    await tester.tap(find.byKey(const Key('login.sendCode')));
    await tester.pumpAndSettle();

    expect(find.text('Enter the code'), findsOneWidget);
    expect(find.textContaining('Resend code in'), findsOneWidget);

    // Typing the sixth digit submits.
    await tester.enterText(find.byKey(const Key('login.code')), '482017');
    await tester.pump();

    verify(() => auth.verifyOtp(email: 'asha.rao@example.com', code: '482017')).called(1);
    verify(() => session.add(const SessionSignedIn(testSession))).called(1);
  });

  testWidgets('a wrong code shows the attempts left', (tester) async {
    when(() => auth.requestOtp(any())).thenAnswer(
      (_) async => const OtpRequested(resendAfter: Duration(seconds: 60), expiresIn: Duration(minutes: 10)),
    );
    when(
      () => auth.verifyOtp(
        email: any(named: 'email'),
        code: any(named: 'code'),
      ),
    ).thenThrow(
      const ApiFailure(statusCode: 401, code: 'OTP_INVALID', message: '', details: {'attemptsLeft': 3}),
    );

    await pumpLogin(tester);
    await tester.enterText(find.byKey(const Key('login.email')), 'asha.rao@example.com');
    await tester.tap(find.byKey(const Key('login.sendCode')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.code')), '111111');
    await tester.pump();

    expect(find.text('Incorrect code. 3 attempts left.'), findsOneWidget);
  });

  group('when the email is locked', () {
    Future<void> reachLock(WidgetTester tester, {ApiFailure? failure}) async {
      when(() => auth.requestOtp(any())).thenAnswer(
        (_) async => const OtpRequested(resendAfter: Duration(seconds: 60), expiresIn: Duration(minutes: 10)),
      );
      when(
        () => auth.verifyOtp(
          email: any(named: 'email'),
          code: any(named: 'code'),
        ),
      ).thenThrow(
        failure ??
            const ApiFailure(
              statusCode: 423,
              code: 'OTP_ATTEMPTS_EXCEEDED',
              message: '',
              retryAfter: Duration(minutes: 30),
            ),
      );
      await tester.enterText(find.byKey(const Key('login.email')), 'asha.rao@example.com');
      await tester.ensureVisible(find.byKey(const Key('login.sendCode')));
      await tester.tap(find.byKey(const Key('login.sendCode')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login.code')), '111111');
      await tester.pumpAndSettle();
    }

    testWidgets('the screen says for how long and offers only Start again, which has focus', (tester) async {
      await pumpLogin(tester);
      await reachLock(tester);

      expect(find.text('Too many incorrect codes. Try again in 30 minutes.'), findsOneWidget);
      expect(find.byKey(const Key('login.code')), findsNothing);
      expect(find.byKey(const Key('login.resend')), findsNothing);
      expect(find.byKey(const Key('login.verify')), findsNothing);
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(focused?.findAncestorWidgetOfExactType<AppButton>()?.key, const Key('login.startAgain'));
    });

    testWidgets('Start again returns to the email form', (tester) async {
      await pumpLogin(tester);
      await reachLock(
        tester,
        failure: const ApiFailure(
          statusCode: 423,
          code: 'AUTH_LOCKED',
          message: '',
          retryAfter: Duration(hours: 24),
        ),
      );
      expect(find.text('Too many failed sign-ins. Try again in 24 hours.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('login.startAgain')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('login.email')), findsOneWidget);
      expect(find.textContaining('Too many'), findsNothing);
    });

    testWidgets('fits a small screen at a large text scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpLogin(tester);
      await reachLock(tester);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('login.startAgain')), findsOneWidget);
    });
  });

  testWidgets('says why the app signed out', (tester) async {
    when(() => session.state).thenReturn(const SessionUnauthenticated(endReason: SessionEndReason.signedOutElsewhere));
    await pumpLogin(tester);
    expect(find.text('You were signed out from another device.'), findsOneWidget);
  });

  testWidgets('says when logging out could not finish on this phone', (tester) async {
    when(() => session.state).thenReturn(const SessionUnauthenticated(endReason: SessionEndReason.signOutIncomplete));
    await pumpLogin(tester);
    expect(
      find.text("You're signed out, but this phone couldn't forget your sign-in. Sign in and log out again to finish."),
      findsOneWidget,
    );
  });

  testWidgets('keeps the whole name of the code field at double text, however long the language makes it', (
    tester,
  ) async {
    when(() => auth.requestOtp(any())).thenAnswer(
      (_) async => const OtpRequested(resendAfter: Duration(seconds: 60), expiresIn: Duration(minutes: 10)),
    );
    tester.platformDispatcher
      ..localesTestValue = const [Locale('kn')]
      ..textScaleFactorTestValue = 2;
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    addTearDown(tester.view.reset);
    await pumpLogin(tester);
    await tester.enterText(find.byKey(const Key('login.email')), 'asha.rao@example.com');
    await tester.ensureVisible(find.byKey(const Key('login.sendCode')));
    await tester.tap(find.byKey(const Key('login.sendCode')));
    await tester.pumpAndSettle();

    final name = lookupAppLocalizations(const Locale('kn')).codeLabel;
    expect(tester.renderObject<RenderParagraph>(find.text(name)).didExceedMaxLines, isFalse);
    expect(tester.getSemantics(find.byKey(const Key('login.code'))).label, contains(name));
  });

  testWidgets('is usable with a large text scale', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpLogin(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('login.sendCode')), findsOneWidget);
  });
}
