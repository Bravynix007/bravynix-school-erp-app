import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:equatable/equatable.dart';

sealed class StudentDeactivationEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The owner or Admin chose why and confirmed Deactivate on the student's profile (STU-05).
final class StudentDeactivationConfirmed extends StudentDeactivationEvent {
  const new(this.reason);

  final LeavingReason reason;

  @override
  List<Object?> get props => [reason];
}

sealed class StudentDeactivationState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class StudentDeactivationIdle extends StudentDeactivationState {
  const new();
}

class StudentDeactivationWorking extends StudentDeactivationState {
  const new();
}

/// The student is deactivated: the profile behind reads again and shows them so.
class StudentDeactivationDone extends StudentDeactivationState {
  const new();
}

/// The deactivation was refused. A 404 means they were deactivated meanwhile.
class StudentDeactivationRefused extends StudentDeactivationState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// Deactivates the one student of a profile (STU-05).
class StudentDeactivationBloc extends Bloc<StudentDeactivationEvent, StudentDeactivationState> {
  new(this._students, this.studentId) : super(const StudentDeactivationIdle()) {
    on<StudentDeactivationConfirmed>(_onConfirmed);
  }

  final StudentsRepository _students;
  final String studentId;

  Future<void> _onConfirmed(StudentDeactivationConfirmed event, Emitter<StudentDeactivationState> emit) async {
    if (state is StudentDeactivationWorking) return;
    emit(const StudentDeactivationWorking());
    try {
      await _students.deactivate(studentId, event.reason);
      emit(const StudentDeactivationDone());
    } on ApiFailure catch (failure) {
      emit(StudentDeactivationRefused(failure));
    }
  }
}
