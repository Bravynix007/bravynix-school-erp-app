import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/features/push/domain/push_messaging.dart';
import 'package:bravynix_school_erp/features/push/domain/push_registrar.dart';
import 'package:bravynix_school_erp/features/push/presentation/bloc/phone_alerts_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockMessaging extends Mock implements PushMessaging;

class _MockRegistrar extends Mock implements PushRegistrar;

void main() {
  late _MockMessaging messaging;
  late _MockRegistrar registrar;

  setUp(() {
    messaging = _MockMessaging();
    registrar = _MockRegistrar();
    when(registrar.register).thenAnswer((_) async => true);
  });

  PhoneAlertsBloc build() => PhoneAlertsBloc(messaging, registrar);

  blocTest<PhoneAlertsBloc, PhoneAlertsState>(
    'says the phone holds alerts back',
    setUp: () => when(messaging.alertsRefused).thenAnswer((_) async => true),
    build: build,
    act: (bloc) => bloc.add(const PhoneAlertsChecked()),
    expect: () => [const PhoneAlertsRefused()],
    verify: (_) => verifyNever(registrar.register),
  );

  blocTest<PhoneAlertsBloc, PhoneAlertsState>(
    'registers for push at once when alerts are turned on again',
    setUp: () => when(messaging.alertsRefused).thenAnswer((_) async => false),
    build: build,
    seed: () => const PhoneAlertsRefused(),
    act: (bloc) => bloc.add(const PhoneAlertsChecked()),
    expect: () => [const PhoneAlertsAllowed()],
    verify: (_) => verify(registrar.register).called(1),
  );

  blocTest<PhoneAlertsBloc, PhoneAlertsState>(
    'does not register again when nothing changed',
    setUp: () => when(messaging.alertsRefused).thenAnswer((_) async => false),
    build: build,
    act: (bloc) => bloc.add(const PhoneAlertsChecked()),
    expect: () => [const PhoneAlertsAllowed()],
    verify: (_) => verifyNever(registrar.register),
  );
}
