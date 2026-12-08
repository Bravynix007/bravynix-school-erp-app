import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklists_repository.dart';
import 'package:equatable/equatable.dart';

/// The most points a checklist holds (CHK-02).
const maxChecklistItems = 100;

sealed class ChecklistFormEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class ChecklistFormSubmitted extends ChecklistFormEvent {
  const new({required this.title, required this.items});

  final String title;

  /// The points as typed, blank ones included.
  final List<String> items;

  @override
  List<Object?> get props => [title, items];
}

sealed class ChecklistFormState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The form is open. [failure] is why the last save was refused.
class ChecklistFormEditing extends ChecklistFormState {
  const new({this.saving = false, this.failure});

  final bool saving;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [saving, failure];
}

class ChecklistFormSaved extends ChecklistFormState {
  const new(this.checklist);

  final Checklist checklist;

  @override
  List<Object?> get props => [checklist];
}

/// Adds a checklist (CHK-02): a title and 1 to 100 points. A blank point is left out. A form that has no title or no
/// point is refused before anything is sent, naming `title` or `items`.
class ChecklistFormBloc extends Bloc<ChecklistFormEvent, ChecklistFormState> {
  new(this._checklists) : super(const ChecklistFormEditing()) {
    on<ChecklistFormSubmitted>(_onSubmitted);
  }

  final ChecklistsRepository _checklists;

  Future<void> _onSubmitted(ChecklistFormSubmitted event, Emitter<ChecklistFormState> emit) async {
    if (state case ChecklistFormEditing(saving: false)) {
      final items = [
        for (final text in event.items)
          if (text.trim().isNotEmpty) text,
      ];
      final problems = FieldProblems()..requireText('title', event.title);
      if (items.isEmpty) problems.add('items', 'TOO_FEW');
      if (items.length > maxChecklistItems) problems.add('items', 'TOO_MANY');
      if (problems.failure case final failure?) {
        emit(ChecklistFormEditing(failure: failure));
        return;
      }
      emit(const ChecklistFormEditing(saving: true));
      try {
        emit(ChecklistFormSaved(await _checklists.create(title: event.title, items: items)));
      } on ApiFailure catch (failure) {
        emit(ChecklistFormEditing(failure: failure));
      }
    }
  }
}
