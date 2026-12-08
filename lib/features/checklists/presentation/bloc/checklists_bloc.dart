import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklists_repository.dart';
import 'package:equatable/equatable.dart';

sealed class ChecklistsEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the list, Try again, and coming back from a checklist that may have changed.
final class ChecklistsRequested extends ChecklistsEvent {
  const new();
}

sealed class ChecklistsState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class ChecklistsLoading extends ChecklistsState {
  const new();
}

class ChecklistsFailed extends ChecklistsState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The person's checklists as cards, the one changed last first.
class ChecklistsLoaded extends ChecklistsState {
  const new(this.checklists);

  final List<Checklist> checklists;

  @override
  List<Object?> get props => [checklists];
}

/// "My Checklists" (PRD 7.10, CHK-01). A read again keeps the cards on screen until the new ones arrive.
class ChecklistsBloc extends Bloc<ChecklistsEvent, ChecklistsState> {
  new(this._checklists) : super(const ChecklistsLoading()) {
    on<ChecklistsRequested>(_onRequested);
  }

  final ChecklistsRepository _checklists;

  /// Counts the reads, so the answer to an earlier one can tell it is out of date.
  int _round = 0;

  Future<void> _onRequested(ChecklistsRequested event, Emitter<ChecklistsState> emit) async {
    final round = ++_round;
    if (state is! ChecklistsLoaded) emit(const ChecklistsLoading());
    try {
      final checklists = await _checklists.checklists();
      if (round == _round) emit(ChecklistsLoaded(checklists));
    } on ApiFailure catch (failure) {
      if (round == _round) emit(ChecklistsFailed(failure));
    }
  }
}
