import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/domain/notes_repository.dart';
import 'package:equatable/equatable.dart';

sealed class NoteFormEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class NoteFormSubmitted extends NoteFormEvent {
  const new({required this.title, required this.content});

  final String title;
  final String content;

  @override
  List<Object?> get props => [title, content];
}

sealed class NoteFormState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The form is open. [failure] is why the last save was refused.
class NoteFormEditing extends NoteFormState {
  const new({this.saving = false, this.failure});

  final bool saving;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [saving, failure];
}

class NoteFormSaved extends NoteFormState {
  const new(this.note);

  final Note note;

  @override
  List<Object?> get props => [note];
}

/// Adds a note (NOTE-02), or, with [existing], changes it (NOTE-03). A title left empty is no title.
class NoteFormBloc extends Bloc<NoteFormEvent, NoteFormState> {
  new(this._notes, {this.existing}) : super(const NoteFormEditing()) {
    on<NoteFormSubmitted>(_onSubmitted);
  }

  final NotesRepository _notes;
  final Note? existing;

  Future<void> _onSubmitted(NoteFormSubmitted event, Emitter<NoteFormState> emit) async {
    if (state case NoteFormEditing(saving: false)) {
      final problems = FieldProblems()..requireText('content', event.content);
      if (problems.failure case final failure?) {
        emit(NoteFormEditing(failure: failure));
        return;
      }
      emit(const NoteFormEditing(saving: true));
      try {
        final saved = existing == null
            ? await _notes.create(content: event.content, title: event.title)
            : await _notes.change(existing!.id, content: event.content, title: event.title);
        emit(NoteFormSaved(saved));
      } on ApiFailure catch (failure) {
        emit(NoteFormEditing(failure: failure));
      }
    }
  }
}
