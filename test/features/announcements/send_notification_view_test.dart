import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcement.dart';
import 'package:bravynix_school_erp/features/announcements/presentation/bloc/send_notification_bloc.dart';
import 'package:bravynix_school_erp/features/announcements/presentation/view/send_error_text.dart';
import 'package:bravynix_school_erp/features/announcements/presentation/view/send_notification_page.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/institutions.dart';
import '../../helpers/pump_app.dart';

class _MockSendBloc extends MockBloc<SendNotificationEvent, SendNotificationState> implements SendNotificationBloc;

void main() {
  late _MockSendBloc bloc;
  final first = summary();
  final second = summary(id: 'i2', name: 'Green Valley');
  const everyone = [AudienceType.all, AudienceType.teachers, AudienceType.students];
  const sectionChoice = SectionChoice(id: 'e1', name: 'Class 1 · Section A', classId: 'k1');

  setUpAll(() => registerFallbackValue(const SendNotificationStarted()));
  setUp(() => bloc = _MockSendBloc());

  Future<void> pump(
    WidgetTester tester,
    SendNotificationState state, {
    NotifyTarget? target,
    double textScale = 1,
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<SendNotificationBloc>.value(
        value: bloc,
        child: SendNotificationView(target: target),
      ),
      textScale: textScale,
      size: const Size(320, 900),
    );
  }

  Future<void> write(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('send.title')), 'Holiday');
    await tester.enterText(find.byKey(const Key('send.body')), 'Closed on Friday.');
  }

  testWidgets('an Owner with two Institutions picks the audience and the Institution, every one first', (tester) async {
    await pump(
      tester,
      SendNotificationEditing(SendOptions(audiences: everyone, allInstitutions: true, institutions: [first, second])),
    );
    expect(find.text('Everyone'), findsOneWidget);
    expect(find.text('All my institutions'), findsOneWidget);
    await write(tester);
    await tester.tap(find.text('Send'));
    final captured = verify(() => bloc.add(captureAny())).captured.single as SendNotificationSubmitted;
    expect(
      captured.draft,
      const AnnouncementDraft(audience: AudienceType.all, title: 'Holiday', body: 'Closed on Friday.'),
    );
  });

  testWidgets('an Owner can name one Institution, and one audience of the three', (tester) async {
    await pump(
      tester,
      SendNotificationEditing(SendOptions(audiences: everyone, allInstitutions: true, institutions: [first, second])),
    );
    await tester.tap(find.byKey(const Key('send.audience')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Only teachers').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('send.institution')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Green Valley').last);
    await tester.pumpAndSettle();
    await write(tester);
    await tester.tap(find.text('Send'));
    final captured = verify(() => bloc.add(captureAny())).captured.single as SendNotificationSubmitted;
    expect(captured.draft.audience, AudienceType.teachers);
    expect(captured.draft.institutionId, 'i2');
  });

  testWidgets('an Admin of one Institution is not asked which, and the Institution goes with the message', (
    tester,
  ) async {
    await pump(tester, SendNotificationEditing(SendOptions(audiences: everyone, institutions: [first])));
    expect(find.byKey(const Key('send.institution')), findsNothing);
    await write(tester);
    await tester.tap(find.text('Send'));
    final captured = verify(() => bloc.add(captureAny())).captured.single as SendNotificationSubmitted;
    expect(captured.draft.institutionId, 'i1');
  });

  testWidgets('an Admin of two Institutions has no "all" and starts on the first', (tester) async {
    await pump(tester, SendNotificationEditing(SendOptions(audiences: everyone, institutions: [first, second])));
    expect(find.text('All my institutions'), findsNothing);
    expect(find.text('Sri Vidya High School'), findsOneWidget);
    await write(tester);
    await tester.tap(find.text('Send'));
    final captured = verify(() => bloc.add(captureAny())).captured.single as SendNotificationSubmitted;
    expect(captured.draft.institutionId, 'i1');
  });

  testWidgets('a teacher sends to Everyone of their Institution, or to a section of their own', (tester) async {
    await pump(
      tester,
      const SendNotificationEditing(
        SendOptions(audiences: [AudienceType.all, AudienceType.section], sections: [sectionChoice]),
      ),
    );
    expect(find.byKey(const Key('send.institution')), findsNothing);
    expect(find.byKey(const Key('send.section')), findsNothing);
    await tester.tap(find.byKey(const Key('send.audience')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Students of one section').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('send.section')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Class 1 · Section A').last);
    await tester.pumpAndSettle();
    await write(tester);
    await tester.tap(find.text('Send'));
    final captured = verify(() => bloc.add(captureAny())).captured.single as SendNotificationSubmitted;
    expect(captured.draft.audience, AudienceType.section);
    expect(captured.draft.sectionId, 'e1');
    expect(captured.draft.institutionId, isNull);
  });

  testWidgets('a teacher with no section is told so', (tester) async {
    await pump(tester, const SendNotificationEditing(SendOptions(audiences: [AudienceType.section])));
    expect(find.byKey(const Key('send.noSections')), findsOneWidget);
    expect(find.text('You have no section to send to.'), findsOneWidget);
  });

  for (final (name, target, expected) in [
    (
      'a student',
      const NotifyTarget.student(id: 's1', name: 'Asha Rao'),
      const AnnouncementDraft(
        audience: AudienceType.student,
        studentId: 's1',
        title: 'Holiday',
        body: 'Closed on Friday.',
      ),
    ),
    (
      'a teacher',
      const NotifyTarget.staffMember(id: 'f1', name: 'Kavya Nair'),
      const AnnouncementDraft(
        audience: AudienceType.staffMember,
        staffMemberId: 'f1',
        title: 'Holiday',
        body: 'Closed on Friday.',
      ),
    ),
  ]) {
    testWidgets('a message to $name has no audience to choose, and names the person', (tester) async {
      await pump(tester, const SendNotificationEditing(SendOptions()), target: target);
      expect(find.text('Notify ${target.name}'), findsOneWidget);
      expect(find.byKey(const Key('send.audience')), findsNothing);
      expect(find.text(target.name), findsOneWidget);
      await write(tester);
      await tester.tap(find.text('Send'));
      final captured = verify(() => bloc.add(captureAny())).captured.single as SendNotificationSubmitted;
      expect(captured.draft, expected);
    });
  }

  testWidgets('the title and the text take no more than the server does', (tester) async {
    await pump(tester, SendNotificationEditing(SendOptions(audiences: everyone, institutions: [first])));
    await tester.enterText(find.byKey(const Key('send.title')), 'a' * 150);
    await tester.enterText(find.byKey(const Key('send.body')), 'b' * 1200);
    await tester.tap(find.text('Send'));
    final captured = verify(() => bloc.add(captureAny())).captured.single as SendNotificationSubmitted;
    expect(captured.draft.title.length, maxAnnouncementTitle);
    expect(captured.draft.body.length, maxAnnouncementBody);
  });

  testWidgets('shows what a refusal says under the field it names', (tester) async {
    await pump(
      tester,
      SendNotificationEditing(
        SendOptions(audiences: everyone, institutions: [first]),
        failure: const ApiFailure.invalid([FieldError.required('title'), FieldError.required('body')]),
      ),
    );
    expect(find.text('This field is required.'), findsNWidgets(2));
    expect(find.byKey(const Key('send.error')), findsNothing);
  });

  testWidgets('says above the form that the audience is not allowed', (tester) async {
    await pump(
      tester,
      SendNotificationEditing(
        SendOptions(audiences: everyone, institutions: [first]),
        failure: const ApiFailure(statusCode: 403, code: 'AUDIENCE_NOT_ALLOWED', message: 'x'),
      ),
    );
    expect(find.byKey(const Key('send.error')), findsOneWidget);
    expect(find.text("You can't send to this audience."), findsOneWidget);
  });

  testWidgets('once sent, says to how many people and goes back', (tester) async {
    whenListen(
      bloc,
      Stream.value(const SendNotificationSent(SentAnnouncement(id: 'a1', recipientCount: 12))),
      initialState: SendNotificationEditing(SendOptions(audiences: everyone, institutions: [first])),
    );
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(onPressed: () => unawaited(context.push('/send')), child: const Text('open')),
          ),
        ),
        GoRoute(
          path: '/send',
          builder: (_, _) => BlocProvider<SendNotificationBloc>.value(value: bloc, child: const SendNotificationView()),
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
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Sent to 12 people.'), findsOneWidget);
    expect(find.text('open'), findsOneWidget);
    expect(find.byKey(const Key('send.title')), findsNothing);
  });

  testWidgets('the Send button shows it is working, and cannot be pressed again, while the message is on its way', (
    tester,
  ) async {
    await pump(tester, SendNotificationEditing(SendOptions(audiences: everyone, institutions: [first]), sending: true));
    final working = find.byWidgetPredicate((widget) => widget is AppButton && widget.loading);
    expect(working, findsOneWidget);
    expect(tester.widget<AppButton>(working).onPressed, isNull);
  });

  testWidgets('says who the sender cannot write to when nothing is offered', (tester) async {
    await pump(tester, const SendNotificationEditing(SendOptions()));
    expect(find.byKey(const Key('send.noAudiences')), findsOneWidget);
    expect(find.text('Send'), findsNothing);
  });

  testWidgets('offers Try again when what it offers could not be read', (tester) async {
    await pump(tester, const SendNotificationLoadFailed(ApiFailure.network()));
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const SendNotificationStarted())).called(1);
  });

  testWidgets('says plainly that a student cannot send', (tester) async {
    await pump(
      tester,
      const SendNotificationLoadFailed(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
    );
    expect(find.byKey(const Key('send.forbidden')), findsOneWidget);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const SendNotificationLoading());
    expect(find.bySemanticsLabel('Loading'), findsWidgets);
  });

  testWidgets('keeps every word readable at a large text scale', (tester) async {
    await pump(
      tester,
      SendNotificationEditing(SendOptions(audiences: everyone, allInstitutions: true, institutions: [first, second])),
      textScale: 2,
    );
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
  });

  test('the words for what a send can be refused with', () {
    final l10n = AppLocalizationsEn();
    expect(
      sendErrorText(l10n, const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')),
      'That section or person is no longer available.',
    );
    expect(
      sendErrorText(l10n, const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
      l10n.errorForbidden,
    );
  });
}
