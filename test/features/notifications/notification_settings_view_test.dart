import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notification_preferences.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/bloc/notification_settings_bloc.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notification_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

class _MockSettingsBloc extends MockBloc<NotificationSettingsEvent, NotificationSettingsState>
    implements NotificationSettingsBloc;

void main() {
  late _MockSettingsBloc bloc;
  const parent = [NotificationCategory.attendance, NotificationCategory.fees, NotificationCategory.announcement];
  const feesOff = NotificationPreferences({NotificationCategory.fees: false});

  setUpAll(() => registerFallbackValue(const NotificationSettingsRequested()));
  setUp(() => bloc = _MockSettingsBloc());

  Future<void> pump(WidgetTester tester, NotificationSettingsState state, {double textScale = 1}) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<NotificationSettingsBloc>.value(
        value: bloc,
        child: const NotificationSettingsView(categories: parent),
      ),
      textScale: textScale,
    );
  }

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
}
