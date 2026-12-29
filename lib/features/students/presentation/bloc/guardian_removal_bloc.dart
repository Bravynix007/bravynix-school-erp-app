import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:equatable/equatable.dart';

sealed class GuardianRemovalEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The Owner or Admin confirmed Remove on a guardian of the student's profile (GDN-04).
final class GuardianRemovalConfirmed extends GuardianRemovalEvent {
  const new(this.guardianId, this.name);

  final String guardianId;

  /// Their name, for the message.
  final String name;

  @override
  List<Object?> get props => [guardianId, name];
}

sealed class GuardianRemovalState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class GuardianRemovalIdle extends GuardianRemovalState {
  const new();
}

class GuardianRemovalWorking extends GuardianRemovalState {
  const new(this.guardianId);

  final String guardianId;

  @override
  List<Object?> get props => [guardianId];
}

/// The guardian is removed: the profile behind reads again.
class GuardianRemovalDone extends GuardianRemovalState {
  const new(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// The removal was refused. A 404 means they were removed meanwhile.
class GuardianRemovalRefused extends GuardianRemovalState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// Removes guardians of the one student of a profile (GDN-04), one at a time.
class GuardianRemovalBloc extends Bloc<GuardianRemovalEvent, GuardianRemovalState> {
  new(this._students) : super(const GuardianRemovalIdle()) {
    on<GuardianRemovalConfirmed>(_onConfirmed);
  }

  final StudentsRepository _students;

  Future<void> _onConfirmed(GuardianRemovalConfirmed event, Emitter<GuardianRemovalState> emit) async {
    if (state is GuardianRemovalWorking) return;
    emit(GuardianRemovalWorking(event.guardianId));
    try {
      await _students.removeGuardian(event.guardianId);
      emit(GuardianRemovalDone(event.name));
    } on ApiFailure catch (failure) {
      emit(GuardianRemovalRefused(failure));
    }
  }
}
