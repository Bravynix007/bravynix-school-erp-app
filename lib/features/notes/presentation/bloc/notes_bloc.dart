import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/domain/notes_repository.dart';
import 'package:equatable/equatable.dart';

sealed class NotesEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the list, Try again, and coming back from a note that may have changed.
final class NotesRequested extends NotesEvent {
  const new();
}

sealed class NotesState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class NotesLoading extends NotesState {
  const new();
}

class NotesFailed extends NotesState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The person's notes, pinned first and then the one changed last, as the server lists them.
class NotesLoaded extends NotesState {
  const new(this.notes);

  final List<Note> notes;

  @override
  List<Object?> get props => [notes];
}

/// "My Notes" (PRD 7.10, NOTE-01). A read again after a change keeps the notes on screen until the new ones arrive.
class NotesBloc extends Bloc<NotesEvent, NotesState> {
  new(this._notes) : super(const NotesLoading()) {
    on<NotesRequested>(_onRequested);
  }

  final NotesRepository _notes;

  /// Counts the reads, so the answer to an earlier one can tell it is out of date.
  int _round = 0;

  Future<void> _onRequested(NotesRequested event, Emitter<NotesState> emit) async {
    final round = ++_round;
    // The notes already shown stay while they are read again, so the list does not flash.
    if (state is! NotesLoaded) emit(const NotesLoading());
    try {
      final notes = await _notes.notes();
      if (round == _round) emit(NotesLoaded(notes));
    } on ApiFailure catch (failure) {
      if (round == _round) emit(NotesFailed(failure));
    }
  }
}
