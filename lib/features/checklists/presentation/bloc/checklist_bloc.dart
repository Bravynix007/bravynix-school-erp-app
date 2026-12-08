import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklists_repository.dart';
import 'package:equatable/equatable.dart';

sealed class ChecklistEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the checklist, and Try again.
final class ChecklistRequested extends ChecklistEvent {
  const new();
}

/// A point was ticked or unticked.
final class ChecklistItemToggled extends ChecklistEvent {
  const new(this.itemId, {required this.done});

  final String itemId;
  final bool done;

  @override
  List<Object?> get props => [itemId, done];
}

final class ChecklistItemAdded extends ChecklistEvent {
  const new(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class ChecklistItemRemoved extends ChecklistEvent {
  const new(this.itemId);

  final String itemId;

  @override
  List<Object?> get props => [itemId];
}

/// Mark All Done.
final class ChecklistAllMarkedDone extends ChecklistEvent {
  const new();
}

final class ChecklistRenamed extends ChecklistEvent {
  const new(this.title);

  final String title;

  @override
  List<Object?> get props => [title];
}

/// The bin, once confirmed.
final class ChecklistDeleteConfirmed extends ChecklistEvent {
  const new();
}

sealed class ChecklistState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class ChecklistLoading extends ChecklistState {
  const new();
}

class ChecklistFailed extends ChecklistState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The checklist on screen. [busy]: a change is on its way. [failure] is why the last change was refused.
class ChecklistShown extends ChecklistState {
  const new(this.checklist, {this.busy = false, this.failure});

  final Checklist checklist;
  final bool busy;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [checklist, busy, failure];
}

class ChecklistDeleted extends ChecklistState {
  const new();
}

/// One checklist (CHK-03) with its points ticked, added and removed, Mark All Done, a new title and its deletion
/// (CHK-04 to CHK-09). One change at a time; each answer is the checklist as it now is.
class ChecklistBloc extends Bloc<ChecklistEvent, ChecklistState> {
  new(this._checklists, this.id) : super(const ChecklistLoading()) {
    on<ChecklistRequested>(_onRequested);
    on<ChecklistItemToggled>(
      (event, emit) => _change(emit, (id) => _checklists.setDone(id, event.itemId, done: event.done)),
    );
    on<ChecklistItemAdded>((event, emit) => _change(emit, (id) => _checklists.addItem(id, event.text)));
    on<ChecklistItemRemoved>((event, emit) => _change(emit, (id) => _checklists.removeItem(id, event.itemId)));
    on<ChecklistAllMarkedDone>((event, emit) => _change(emit, _checklists.markAllDone));
    on<ChecklistRenamed>((event, emit) => _change(emit, (id) => _checklists.rename(id, event.title)));
    on<ChecklistDeleteConfirmed>(_onDeleteConfirmed);
  }

  final ChecklistsRepository _checklists;
  final String id;

  Future<void> _onRequested(ChecklistRequested event, Emitter<ChecklistState> emit) async {
    emit(const ChecklistLoading());
    try {
      emit(ChecklistShown(await _checklists.checklist(id)));
    } on ApiFailure catch (failure) {
      emit(ChecklistFailed(failure));
    }
  }

  Future<void> _change(Emitter<ChecklistState> emit, Future<Checklist> Function(String id) run) async {
    if (state case final ChecklistShown shown when !shown.busy) {
      emit(ChecklistShown(shown.checklist, busy: true));
      try {
        emit(ChecklistShown(await run(id)));
      } on ApiFailure catch (failure) {
        emit(ChecklistShown(shown.checklist, failure: failure));
      }
    }
  }

  Future<void> _onDeleteConfirmed(ChecklistDeleteConfirmed event, Emitter<ChecklistState> emit) async {
    if (state case final ChecklistShown shown when !shown.busy) {
      emit(ChecklistShown(shown.checklist, busy: true));
      try {
        await _checklists.delete(id);
        emit(const ChecklistDeleted());
      } on ApiFailure catch (failure) {
        // A checklist that is already gone is what the person wanted.
        emit(
          failure.code == 'NOT_FOUND' ? const ChecklistDeleted() : ChecklistShown(shown.checklist, failure: failure),
        );
      }
    }
  }
}
