import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/domain/notes_repository.dart';
import 'package:equatable/equatable.dart';

sealed class NoteEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The pin at the top: pinned goes to unpinned and back.
final class NotePinToggled extends NoteEvent {
  const new();
}

/// The note was changed in the form: it is shown as the form saved it.
final class NoteReplaced extends NoteEvent {
  const new(this.note);

  final Note note;

  @override
  List<Object?> get props => [note];
}

/// The bin, once confirmed.
final class NoteDeleteConfirmed extends NoteEvent {
  const new();
}

sealed class NoteState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The note on screen. [busy]: a change is on its way. [failure] is why the last change was refused.
class NoteShown extends NoteState {
  const new(this.note, {this.busy = false, this.failure});

  final Note note;
  final bool busy;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [note, busy, failure];
}

class NoteDeleted extends NoteState {
  const new();
}

/// One note read in full (PRD 7.10): pinned or unpinned (NOTE-03) and deleted (NOTE-04). The list hands the note over,
/// because no endpoint reads one.
class NoteBloc extends Bloc<NoteEvent, NoteState> {
  new(this._notes, Note note) : super(NoteShown(note)) {
    on<NotePinToggled>(_onPinToggled);
    on<NoteReplaced>((event, emit) => emit(NoteShown(event.note)));
    on<NoteDeleteConfirmed>(_onDeleteConfirmed);
  }

  final NotesRepository _notes;

  Future<void> _onPinToggled(NotePinToggled event, Emitter<NoteState> emit) async {
    if (state case final NoteShown shown when !shown.busy) {
      emit(NoteShown(shown.note, busy: true));
      try {
        emit(NoteShown(await _notes.pin(shown.note.id, pinned: !shown.note.isPinned)));
      } on ApiFailure catch (failure) {
        emit(NoteShown(shown.note, failure: failure));
      }
    }
  }

  Future<void> _onDeleteConfirmed(NoteDeleteConfirmed event, Emitter<NoteState> emit) async {
    if (state case final NoteShown shown when !shown.busy) {
      emit(NoteShown(shown.note, busy: true));
      try {
        await _notes.delete(shown.note.id);
        emit(const NoteDeleted());
      } on ApiFailure catch (failure) {
        // A note that is already gone is what the person wanted.
        emit(failure.code == 'NOT_FOUND' ? const NoteDeleted() : NoteShown(shown.note, failure: failure));
      }
    }
  }
}
