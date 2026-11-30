import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';
import 'package:equatable/equatable.dart';

/// What the screen is doing for the person: nothing, publishing the section's result, or withdrawing it.
enum ResultsWork { none, publishing, withdrawing }

/// What went through, so the screen says so once.
enum ResultsNotice { published, withdrawn }

sealed class ExamResultsEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Reads the section's results and what publishing them would do; sent again on Try again.
final class ResultsRequested extends ExamResultsEvent {
  const new();
}

final class ResultsPublishRequested extends ExamResultsEvent {
  const new();
}

final class ResultsWithdrawRequested extends ExamResultsEvent {
  const new(this.reason);

  final String reason;

  @override
  List<Object?> get props => [reason];
}

sealed class ExamResultsState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class ExamResultsLoading extends ExamResultsState {
  const new();
}

class ExamResultsFailed extends ExamResultsState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The results as the marks stand and what publishing them would do. [failure] is why the last publish or withdrawal was
/// refused, and [notice] what went through.
class ExamResultsReady extends ExamResultsState {
  const new(this.result, this.preview, {this.work = ResultsWork.none, this.failure, this.notice});

  final SectionResult result;
  final PublishPreview preview;
  final ResultsWork work;
  final ApiFailure? failure;
  final ResultsNotice? notice;

  @override
  List<Object?> get props => [result, preview, work, failure, notice];
}

/// One section's results of one exam (EXM-19, EXM-20), published to the parents once every paper is verified (EXM-21),
/// and withdrawn again when a mistake is found (EXM-22).
class ExamResultsBloc extends Bloc<ExamResultsEvent, ExamResultsState> {
  new(this._results, this.examId, this.sectionId) : super(const ExamResultsLoading()) {
    on<ResultsRequested>(_onRequested);
    on<ResultsPublishRequested>(
      (event, emit) => _step(emit, ResultsWork.publishing, ResultsNotice.published, (preview) {
        // The button is not offered while something stands in the way, but a result is published once.
        if (!preview.canPublish) return null;
        return () => _results.publish(examId, sectionId);
      }),
    );
    on<ResultsWithdrawRequested>(
      (event, emit) => _step(emit, ResultsWork.withdrawing, ResultsNotice.withdrawn, (preview) {
        final publication = preview.publication;
        return publication == null ? null : () => _results.withdraw(publication.id, event.reason);
      }),
    );
  }

  final ResultsRepository _results;
  final String examId;
  final String sectionId;

  Future<(SectionResult, PublishPreview)> _read() async {
    // One after the other: a record's `wait` would wrap a refusal in a ParallelWaitError, and the first refusal is what
    // the screen says.
    final result = await _results.results(examId, sectionId);
    return (result, await _results.preview(examId, sectionId));
  }

  Future<void> _onRequested(ResultsRequested event, Emitter<ExamResultsState> emit) async {
    emit(const ExamResultsLoading());
    try {
      final (result, preview) = await _read();
      emit(ExamResultsReady(result, preview));
    } on ApiFailure catch (failure) {
      emit(ExamResultsFailed(failure));
    }
  }

  /// Does [step] on the results shown, and reads them again, since a refusal says the section moved on: a sheet unlocked
  /// meanwhile, or the result already published. A [step] that gives no action has nothing to do.
  Future<void> _step(
    Emitter<ExamResultsState> emit,
    ResultsWork work,
    ResultsNotice notice,
    Future<void> Function()? Function(PublishPreview preview) step,
  ) async {
    if (state case final ExamResultsReady ready when ready.work == ResultsWork.none) {
      final action = step(ready.preview);
      if (action == null) return;
      emit(ExamResultsReady(ready.result, ready.preview, work: work));
      ApiFailure? failure;
      try {
        await action();
      } on ApiFailure catch (refused) {
        failure = refused;
      }
      try {
        final (result, preview) = await _read();
        emit(ExamResultsReady(result, preview, failure: failure, notice: failure == null ? notice : null));
      } on ApiFailure catch (unread) {
        // What was done went through or was refused; the screen shows the reason, or that it cannot be read again.
        emit(
          failure == null ? ExamResultsFailed(unread) : ExamResultsReady(ready.result, ready.preview, failure: failure),
        );
      }
    }
  }
}
