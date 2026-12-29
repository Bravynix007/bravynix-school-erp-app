import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/students/domain/student_draft.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_entry.dart';
import 'package:equatable/equatable.dart';

sealed class GuardianFormEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the form, Try again after the guardian could not be read, and Reload after another save came first (409
/// VERSION_CONFLICT).
final class GuardianFormStarted extends GuardianFormEvent {
  const new();
}

final class GuardianFormEdited extends GuardianFormEvent {
  const new(this.texts);

  final GuardianTexts texts;

  @override
  List<Object?> get props => [texts];
}

final class GuardianFormRelationChosen extends GuardianFormEvent {
  const new(this.relation);

  final GuardianRelation? relation;

  @override
  List<Object?> get props => [relation];
}

final class GuardianFormPrimaryChosen extends GuardianFormEvent {
  const new({required this.isPrimary});

  final bool isPrimary;

  @override
  List<Object?> get props => [isPrimary];
}

final class GuardianFormEmergencyChosen extends GuardianFormEvent {
  const new({required this.isEmergencyContact});

  final bool isEmergencyContact;

  @override
  List<Object?> get props => [isEmergencyContact];
}

final class GuardianFormSubmitted extends GuardianFormEvent {
  const new();
}

sealed class GuardianFormState extends Equatable {
  const new({this.outdated = false});

  /// The record may no longer be as the screen behind shows it: the guardian was read again because it had changed, or a
  /// save was sent, which the form can be left before the answer to. It stays so until the form closes.
  final bool outdated;

  /// The screen behind holds an old copy, so it reads again when the form closes.
  bool get stale => outdated;

  @override
  List<Object?> get props => [outdated];
}

class GuardianFormLoading extends GuardianFormState {
  const new({super.outdated});
}

/// The guardian to be edited could not be read; a 404 is one removed, or a student deactivated, meanwhile.
class GuardianFormFailed extends GuardianFormState {
  const new(this.failure, {super.outdated});

  final ApiFailure failure;

  /// Not found: removed, or the student deactivated, since the screen behind read them.
  @override
  bool get stale => outdated || failure.code == 'NOT_FOUND';

  @override
  List<Object?> get props => [failure, outdated];
}

class GuardianFormReady extends GuardianFormState {
  const new(this.entry, {this.existing, this.saving = false, this.failure, super.outdated});

  /// What the form holds.
  final GuardianEntry entry;

  /// The guardian being edited, as last read; null when adding one.
  final Guardian? existing;
  final bool saving;

  /// The last save.
  final ApiFailure? failure;

  /// What the form marks as required and has not been given; null when it can be saved.
  ApiFailure? get problems {
    final problems = FieldProblems();
    entry.require(problems);
    return problems.failure;
  }

  /// A save would change the login this guardian has now, or take it away: it signs that person out, so the screen asks
  /// first.
  bool get changesLogin {
    final now = existing?.email;
    return now != null && entry.texts.email.trim().toLowerCase() != now.toLowerCase();
  }

  GuardianFormReady copyWith({GuardianEntry? entry, bool? saving, bool? outdated, ApiFailure? Function()? failure}) =>
      GuardianFormReady(
        entry ?? this.entry,
        existing: existing,
        saving: saving ?? this.saving,
        outdated: outdated ?? this.outdated,
        failure: failure == null ? this.failure : failure(),
      );

  @override
  List<Object?> get props => [entry, existing, saving, outdated, failure];
}

class GuardianFormSaved extends GuardianFormState {
  const new(this.name);

  /// The guardian's first and last name, for the message.
  final String name;

  @override
  List<Object?> get props => [name];
}

/// Adds a guardian to a student (GDN-02), or, given a [guardianId], edits that guardian (GDN-03) from the record as it is
/// read now.
class GuardianFormBloc extends Bloc<GuardianFormEvent, GuardianFormState> {
  new(this._students, {required this.studentId, this.guardianId}) : super(const GuardianFormLoading()) {
    on<GuardianFormStarted>(_onStarted);
    on<GuardianFormEdited>((event, emit) => _change(emit, (entry) => entry.copyWith(texts: event.texts)));
    on<GuardianFormRelationChosen>(
      (event, emit) => _change(emit, (entry) => entry.copyWith(relation: () => event.relation)),
    );
    on<GuardianFormPrimaryChosen>(
      (event, emit) => _change(emit, (entry) => entry.copyWith(isPrimary: event.isPrimary)),
    );
    on<GuardianFormEmergencyChosen>(
      (event, emit) => _change(emit, (entry) => entry.copyWith(isEmergencyContact: event.isEmergencyContact)),
    );
    on<GuardianFormSubmitted>(_onSubmitted);
  }

  final StudentsRepository _students;
  final String studentId;

  /// The guardian being edited; null when adding one.
  final String? guardianId;

  void _change(Emitter<GuardianFormState> emit, GuardianEntry Function(GuardianEntry entry) change) {
    if (state case final GuardianFormReady ready) emit(ready.copyWith(entry: change(ready.entry)));
  }

  Future<void> _onStarted(GuardianFormStarted event, Emitter<GuardianFormState> emit) async {
    final id = guardianId;
    if (id == null) {
      emit(const GuardianFormReady(GuardianEntry.blank(0)));
      return;
    }
    // Started on a form already read is Reload.
    final outdated = state.outdated || state is GuardianFormReady;
    emit(GuardianFormLoading(outdated: outdated));
    try {
      final student = await _students.student(studentId);
      // A deactivated student's guardians are not edited (GDN-03 is 404).
      final guardian = student.isActive ? student.guardians.where((guardian) => guardian.id == id).firstOrNull : null;
      emit(
        guardian == null
            ? GuardianFormFailed(
                const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: ''),
                outdated: outdated,
              )
            : GuardianFormReady(GuardianEntry.of(guardian), existing: guardian, outdated: outdated),
      );
    } on ApiFailure catch (failure) {
      emit(GuardianFormFailed(failure, outdated: outdated));
    }
  }

  Future<void> _onSubmitted(GuardianFormSubmitted event, Emitter<GuardianFormState> emit) async {
    final ready = state;
    if (ready is! GuardianFormReady || ready.saving) return;
    final problems = ready.problems;
    if (problems != null) {
      emit(ready.copyWith(failure: () => problems));
      return;
    }
    // From the send on: the save can go through whether or not its answer comes, or is still awaited when the form is
    // left, and a refusal can mean that someone else changed the guardians.
    emit(ready.copyWith(saving: true, outdated: true, failure: () => null));
    final draft = ready.entry.draft;
    try {
      final existing = ready.existing;
      if (existing == null) {
        await _students.addGuardian(studentId, draft);
      } else {
        await _students.updateGuardian(existing.id, existing.version, draft);
      }
      emit(GuardianFormSaved([draft.firstName, ?draft.lastName].join(' ')));
    } on ApiFailure catch (failure) {
      // The fields can be changed while the save is out; keep what the form holds now.
      if (state case final GuardianFormReady now) emit(now.copyWith(saving: false, failure: () => failure));
    }
  }
}
