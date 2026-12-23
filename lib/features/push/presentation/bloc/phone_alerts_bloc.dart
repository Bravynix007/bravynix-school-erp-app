import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/features/push/domain/push_messaging.dart';
import 'package:bravynix_school_erp/features/push/domain/push_registrar.dart';
import 'package:equatable/equatable.dart';

sealed class PhoneAlertsEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the screen, and coming back to the app, perhaps from the phone's settings.
final class PhoneAlertsChecked extends PhoneAlertsEvent {
  const new();
}

sealed class PhoneAlertsState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Alerts may show, or it is not known yet: nothing to say.
final class PhoneAlertsAllowed extends PhoneAlertsState {
  const new();
}

/// The person turned alerts off for the app in the phone.
final class PhoneAlertsRefused extends PhoneAlertsState {
  const new();
}

/// Whether the phone lets the app's alerts show. Once they are turned on again, this install is registered for push at
/// once, not at the next sign-in.
class PhoneAlertsBloc extends Bloc<PhoneAlertsEvent, PhoneAlertsState> {
  new(this._messaging, this._registrar) : super(const PhoneAlertsAllowed()) {
    on<PhoneAlertsChecked>(_onChecked);
  }

  final PushMessaging _messaging;
  final PushRegistrar _registrar;

  Future<void> _onChecked(PhoneAlertsChecked event, Emitter<PhoneAlertsState> emit) async {
    final refused = await _messaging.alertsRefused();
    final turnedOn = !refused && state is PhoneAlertsRefused;
    emit(refused ? const PhoneAlertsRefused() : const PhoneAlertsAllowed());
    if (turnedOn) await _registrar.register();
  }
}
