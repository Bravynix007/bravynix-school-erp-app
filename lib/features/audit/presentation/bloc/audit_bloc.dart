import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_repository.dart';
import 'package:equatable/equatable.dart';

sealed class AuditEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the log, changing a filter and Try again: the first page for [filter].
final class AuditRequested extends AuditEvent {
  const new(this.filter);

  final AuditFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Load more, at the end of the list.
final class AuditMoreRequested extends AuditEvent {
  const new();
}

sealed class AuditState extends Equatable {
  const new(this.filter);

  final AuditFilter filter;

  @override
  List<Object?> get props => [filter];
}

class AuditLoading extends AuditState {
  const new(super.filter);
}

class AuditFailed extends AuditState {
  const new(super.filter, this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [filter, failure];
}

/// The pages read so far. [moreFailure] is why the last Load more failed.
class AuditLoaded extends AuditState {
  const new(super.filter, this.entries, {this.nextCursor, this.loadingMore = false, this.moreFailure});

  final List<AuditEntry> entries;
  final String? nextCursor;
  final bool loadingMore;
  final ApiFailure? moreFailure;

  bool get hasMore => nextCursor != null;

  @override
  List<Object?> get props => [filter, entries, nextCursor, loadingMore, moreFailure];
}

/// The Society's audit log (AUD-01) for the Owner, newest first, read by cursor under the filter chosen.
class AuditBloc extends Bloc<AuditEvent, AuditState> {
  new(this._audit) : super(const AuditLoading(AuditFilter())) {
    on<AuditRequested>(_onRequested);
    on<AuditMoreRequested>(_onMore);
  }

  final AuditRepository _audit;

  /// Counts the times the first page was asked for, so the answer to an earlier ask can tell it is out of date.
  int _round = 0;

  Future<void> _onRequested(AuditRequested event, Emitter<AuditState> emit) async {
    final round = ++_round;
    emit(AuditLoading(event.filter));
    try {
      final page = await _audit.entries(event.filter);
      if (round == _round) emit(AuditLoaded(event.filter, page.items, nextCursor: page.nextCursor));
    } on ApiFailure catch (failure) {
      if (round == _round) emit(AuditFailed(event.filter, failure));
    }
  }

  Future<void> _onMore(AuditMoreRequested event, Emitter<AuditState> emit) async {
    if (state case final AuditLoaded loaded when loaded.hasMore && !loaded.loadingMore) {
      final round = _round;
      emit(AuditLoaded(loaded.filter, loaded.entries, nextCursor: loaded.nextCursor, loadingMore: true));
      try {
        // The cursor goes with the filter it was read under.
        final page = await _audit.entries(loaded.filter, cursor: loaded.nextCursor);
        if (round == _round) {
          emit(AuditLoaded(loaded.filter, [...loaded.entries, ...page.items], nextCursor: page.nextCursor));
        }
      } on ApiFailure catch (failure) {
        if (round == _round) {
          emit(AuditLoaded(loaded.filter, loaded.entries, nextCursor: loaded.nextCursor, moreFailure: failure));
        }
      }
    }
  }
}
