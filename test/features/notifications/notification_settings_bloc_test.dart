import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notification_preferences.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/bloc/notification_settings_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockNotificationsRepository repository;
  const allOn = NotificationPreferences({});
  const feesOff = NotificationPreferences({NotificationCategory.fees: false});
  const refused = ApiFailure(statusCode: 400, code: 'INVALID_CODE', message: 'x');

  setUpAll(() => registerFallbackValue(NotificationCategory.fees));
  setUp(() => repository = MockNotificationsRepository());

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'reads the settings',
    build: () {
      when(() => repository.preferences()).thenAnswer((_) async => feesOff);
      return NotificationSettingsBloc(repository);
    },
    act: (bloc) => bloc.add(const NotificationSettingsRequested()),
    expect: () => [const NotificationSettingsLoading(), const NotificationSettingsLoaded(feesOff)],
  );

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'says why they could not be read',
    build: () {
      when(() => repository.preferences()).thenThrow(const ApiFailure.network());
      return NotificationSettingsBloc(repository);
    },
    act: (bloc) => bloc.add(const NotificationSettingsRequested()),
    expect: () => [const NotificationSettingsLoading(), const NotificationSettingsFailed(ApiFailure.network())],
  );

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'a switch shows its new position while it is saved, then what the server answers',
    build: () {
      when(() => repository.setPush(NotificationCategory.fees, enabled: false)).thenAnswer((_) async => feesOff);
      return NotificationSettingsBloc(repository);
    },
    seed: () => const NotificationSettingsLoaded(allOn),
    act: (bloc) => bloc.add(const NotificationSettingsToggled(NotificationCategory.fees, enabled: false)),
    expect: () => [
      const NotificationSettingsLoaded(feesOff, saving: NotificationCategory.fees),
      const NotificationSettingsLoaded(feesOff),
    ],
  );

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'a refused change puts the switch back and says why',
    build: () {
      when(() => repository.setPush(any(), enabled: any(named: 'enabled'))).thenThrow(refused);
      return NotificationSettingsBloc(repository);
    },
    seed: () => const NotificationSettingsLoaded(allOn),
    act: (bloc) => bloc.add(const NotificationSettingsToggled(NotificationCategory.fees, enabled: false)),
    expect: () => [
      const NotificationSettingsLoaded(feesOff, saving: NotificationCategory.fees),
      const NotificationSettingsLoaded(allOn, actionFailure: refused),
    ],
  );

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'a second switch while one is saved is ignored',
    build: () => NotificationSettingsBloc(repository),
    seed: () => const NotificationSettingsLoaded(feesOff, saving: NotificationCategory.fees),
    act: (bloc) => bloc.add(const NotificationSettingsToggled(NotificationCategory.diary, enabled: false)),
    expect: () => <NotificationSettingsState>[],
    verify: (_) => verifyNever(() => repository.setPush(any(), enabled: any(named: 'enabled'))),
  );
}
