import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notification_preferences.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/bloc/notification_settings_bloc.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notification_settings_page.dart';
import 'package:bravynix_school_erp/features/push/presentation/bloc/phone_alerts_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/phone_settings.dart';
import '../../helpers/pump_app.dart';

class _MockSettingsBloc extends MockBloc<NotificationSettingsEvent, NotificationSettingsState>
    implements NotificationSettingsBloc;

class _MockAlertsBloc extends MockBloc<PhoneAlertsEvent, PhoneAlertsState> implements PhoneAlertsBloc;

void main() {
  late _MockSettingsBloc bloc;
  late _MockAlertsBloc alerts;
  const parent = [NotificationCategory.attendance, NotificationCategory.fees, NotificationCategory.announcement];
  const feesOff = NotificationPreferences({NotificationCategory.fees: false});

  setUpAll(() => registerFallbackValue(const NotificationSettingsRequested()));
  setUp(() {
    bloc = _MockSettingsBloc();
    alerts = _MockAlertsBloc();
    when(() => alerts.state).thenReturn(const PhoneAlertsAllowed());
  });

  Future<void> pump(WidgetTester tester, NotificationSettingsState state, {double textScale = 1}) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      MultiBlocProvider(
        providers: [
          BlocProvider<NotificationSettingsBloc>.value(value: bloc),
          BlocProvider<PhoneAlertsBloc>.value(value: alerts),
        ],
        child: const NotificationSettingsView(categories: parent),
      ),
      textScale: textScale,
    );
  }

  testWidgets('asks again when the person comes back to the app', (tester) async {
    await pump(tester, const NotificationSettingsLoaded(feesOff));
    expect(find.byKey(const Key('notificationSettings.alertsOff')), findsNothing);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    verify(() => alerts.add(const PhoneAlertsChecked())).called(1);
  });

  testWidgets('shows a switch for each category of the role, with the ones switched off', (tester) async {
    await pump(tester, const NotificationSettingsLoaded(feesOff));
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('Fees'), findsOneWidget);
    expect(find.text('Announcements'), findsOneWidget);
    // A category the role never receives is not offered.
    expect(find.text('Marks sheets'), findsNothing);
    expect(find.byType(Switch), findsNWidgets(3));
    final switches = tester.widgetList<Switch>(find.byType(Switch)).map((entry) => entry.value).toList();
    expect(switches, [true, false, true]);
  });

  testWidgets('a tap on a row switches the category', (tester) async {
    await pump(tester, const NotificationSettingsLoaded(feesOff));
    await tester.tap(find.byKey(const ValueKey('notificationSettings.5')));
    verify(() => bloc.add(const NotificationSettingsToggled(NotificationCategory.fees, enabled: true))).called(1);
    await tester.tap(find.byKey(const ValueKey('notificationSettings.1')));
    verify(() => bloc.add(const NotificationSettingsToggled(NotificationCategory.attendance, enabled: false)))
        .called(1);
  });

  testWidgets('no switch can be turned while one is being saved', (tester) async {
    await pump(tester, const NotificationSettingsLoaded(feesOff, saving: NotificationCategory.fees));
    await tester.tap(find.byKey(const ValueKey('notificationSettings.1')));
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('says why a change was refused', (tester) async {
    await pump(
      tester,
      const NotificationSettingsLoaded(
        feesOff,
        actionFailure: ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'),
      ),
    );
    expect(find.byKey(const Key('notificationSettings.actionFailed')), findsOneWidget);
    expect(find.text("You don't have access to this."), findsOneWidget);
  });

  testWidgets('offers Try again when the settings cannot be read', (tester) async {
    await pump(tester, const NotificationSettingsFailed(ApiFailure.network()));
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const NotificationSettingsRequested())).called(1);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const NotificationSettingsLoading());
    expect(find.bySemanticsLabel('Loading'), findsWidgets);
  });

  testWidgets('keeps every word readable at a large text scale', (tester) async {
    await pump(tester, const NotificationSettingsLoaded(feesOff), textScale: 2);
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    expect(tester.takeException(), isNull);
  });

  // Last in the file: loadAppFont keeps the real font for every test after it.
  group('with the app font', () {
    setUpAll(loadAppFont);

    testWidgets('says when the phone holds alerts back, with the way to its settings, at a large text scale', (
      tester,
    ) async {
      final settings = FakePhoneSettings();
      getIt.registerSingleton<PhoneSettings>(settings);
      addTearDown(getIt.reset);
      when(() => alerts.state).thenReturn(const PhoneAlertsRefused());
      await pump(tester, const NotificationSettingsLoaded(feesOff), textScale: 2);
      expect(find.byKey(const Key('notificationSettings.alertsOff')), findsOneWidget);
      expect(clippedParagraphs(tester), isEmpty);
      await tester.ensureVisible(find.text('Open settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open settings'));
      expect(settings.opened, 1);
    });
  });
}
