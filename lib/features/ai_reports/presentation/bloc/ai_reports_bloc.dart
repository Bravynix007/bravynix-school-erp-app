import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_reports_repository.dart';
import 'package:equatable/equatable.dart';

sealed class AiReportsEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the list, changing the status filter and Try again: the first page for [status] (null: every status).
final class AiReportsRequested extends AiReportsEvent {
  const new({this.status});

  final AiReportStatus? status;

  @override
  List<Object?> get props => [status];
}

/// Load more, at the end of the list.
final class AiReportsMoreRequested extends AiReportsEvent {
  const new();
}

sealed class AiReportsState extends Equatable {
  const new(this.status);

  final AiReportStatus? status;

  @override
  List<Object?> get props => [status];
}

class AiReportsLoading extends AiReportsState {
  const new(super.status);
}

class AiReportsFailed extends AiReportsState {
  const new(super.status, this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [status, failure];
}

/// The pages read so far. [moreFailure] is why the last Load more failed.
class AiReportsLoaded extends AiReportsState {
  const new(super.status, this.reports, {this.nextCursor, this.loadingMore = false, this.moreFailure});

  final List<AiReport> reports;
  final String? nextCursor;
  final bool loadingMore;
  final ApiFailure? moreFailure;

  bool get hasMore => nextCursor != null;

  @override
  List<Object?> get props => [status, reports, nextCursor, loadingMore, moreFailure];
}

/// The reports of the person's schools (AI-05), newest first, read by cursor under the status chosen.
class AiReportsBloc extends Bloc<AiReportsEvent, AiReportsState> {
  new(this._reports) : super(const AiReportsLoading(null)) {
    on<AiReportsRequested>(_onRequested);
    on<AiReportsMoreRequested>(_onMore);
  }

  final AiReportsRepository _reports;

  /// Counts the times the first page was asked for, so the answer to an earlier ask can tell it is out of date.
  int _round = 0;

  Future<void> _onRequested(AiReportsRequested event, Emitter<AiReportsState> emit) async {
    final round = ++_round;
    emit(AiReportsLoading(event.status));
    try {
      final page = await _reports.reports(status: event.status);
      if (round == _round) emit(AiReportsLoaded(event.status, page.items, nextCursor: page.nextCursor));
    } on ApiFailure catch (failure) {
      if (round == _round) emit(AiReportsFailed(event.status, failure));
    }
  }

  Future<void> _onMore(AiReportsMoreRequested event, Emitter<AiReportsState> emit) async {
    if (state case final AiReportsLoaded loaded when loaded.hasMore && !loaded.loadingMore) {
      final round = _round;
      emit(AiReportsLoaded(loaded.status, loaded.reports, nextCursor: loaded.nextCursor, loadingMore: true));
      try {
        // The cursor goes with the status it was read under.
        final page = await _reports.reports(status: loaded.status, cursor: loaded.nextCursor);
        if (round == _round) {
          emit(AiReportsLoaded(loaded.status, [...loaded.reports, ...page.items], nextCursor: page.nextCursor));
        }
      } on ApiFailure catch (failure) {
        if (round == _round) {
          emit(
            AiReportsLoaded(loaded.status, loaded.reports, nextCursor: loaded.nextCursor, moreFailure: failure),
          );
        }
      }
    }
  }
}
