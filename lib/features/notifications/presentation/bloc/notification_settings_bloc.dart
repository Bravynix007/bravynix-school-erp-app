import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notification_preferences.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notifications_repository.dart';
import 'package:equatable/equatable.dart';

sealed class NotificationSettingsEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the screen, and Try again.
final class NotificationSettingsRequested extends NotificationSettingsEvent {
  const new();
}

/// A switch was turned: the push of [category] goes on or off.
final class NotificationSettingsToggled extends NotificationSettingsEvent {
  const new(this.category, {required this.enabled});

  final NotificationCategory category;
  final bool enabled;

  @override
  List<Object?> get props => [category, enabled];
}

sealed class NotificationSettingsState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class NotificationSettingsLoading extends NotificationSettingsState {
  const new();
}

class NotificationSettingsFailed extends NotificationSettingsState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The settings as the server last answered them. While a change is on its way [saving] names its category, and
/// [preferences] already show it switched; [actionFailure] is why the last change was refused (the switch is back to
/// what is stored).
class NotificationSettingsLoaded extends NotificationSettingsState {
  const new(this.preferences, {this.saving, this.actionFailure});

  final NotificationPreferences preferences;
  final NotificationCategory? saving;
  final ApiFailure? actionFailure;

  @override
  List<Object?> get props => [preferences, saving, actionFailure];
}

/// The push settings of the person (ME-05, ME-06). A change is saved at once, one at a time, so an answer never
/// overwrites a newer one.
class NotificationSettingsBloc extends Bloc<NotificationSettingsEvent, NotificationSettingsState> {
  new(this._notifications) : super(const NotificationSettingsLoading()) {
    on<NotificationSettingsRequested>(_onRequested);
    on<NotificationSettingsToggled>(_onToggled);
  }

  final NotificationsRepository _notifications;

  Future<void> _onRequested(NotificationSettingsRequested event, Emitter<NotificationSettingsState> emit) async {
    emit(const NotificationSettingsLoading());
    try {
      emit(NotificationSettingsLoaded(await _notifications.preferences()));
    } on ApiFailure catch (failure) {
      emit(NotificationSettingsFailed(failure));
    }
  }

  Future<void> _onToggled(NotificationSettingsToggled event, Emitter<NotificationSettingsState> emit) async {
    if (state case final NotificationSettingsLoaded loaded when loaded.saving == null) {
      emit(
        NotificationSettingsLoaded(
          loaded.preferences.withCategory(event.category, enabled: event.enabled),
          saving: event.category,
        ),
      );
      try {
        emit(NotificationSettingsLoaded(await _notifications.setPush(event.category, enabled: event.enabled)));
      } on ApiFailure catch (failure) {
        emit(NotificationSettingsLoaded(loaded.preferences, actionFailure: failure));
      }
    }
  }
}
