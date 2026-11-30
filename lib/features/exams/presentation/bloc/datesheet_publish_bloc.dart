import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:equatable/equatable.dart';

/// Publish datesheet.
final class DatesheetPublishRequested extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

sealed class DatesheetPublishState extends Equatable {
  const new(this.exam);

  final Exam exam;

  @override
  List<Object?> get props => [exam];
}

/// The datesheet is not out. [failure] is why the last publishing was refused.
final class DatesheetUnpublished extends DatesheetPublishState {
  const new(super.exam, {this.publishing = false, this.failure});

  final bool publishing;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [exam, publishing, failure];
}

/// The datesheet is out: parents and teachers read it, and later paper changes tell them by themselves.
final class DatesheetPublished extends DatesheetPublishState {
  const new(super.exam);
}

/// Publishes the datesheet of an exam (EXM-09), once.
class DatesheetPublishBloc extends Bloc<DatesheetPublishRequested, DatesheetPublishState> {
  new(this._exams, Exam exam)
    : super(exam.datesheetPublishedAt == null ? DatesheetUnpublished(exam) : DatesheetPublished(exam)) {
    on<DatesheetPublishRequested>(_onRequested);
  }

  final ExamsRepository _exams;

  Future<void> _onRequested(DatesheetPublishRequested event, Emitter<DatesheetPublishState> emit) async {
    if (state case final DatesheetUnpublished unpublished when !unpublished.publishing) {
      emit(DatesheetUnpublished(unpublished.exam, publishing: true));
      try {
        emit(DatesheetPublished(await _exams.publishDatesheet(unpublished.exam.id)));
      } on ApiFailure catch (failure) {
        emit(DatesheetUnpublished(unpublished.exam, failure: failure));
      }
    }
  }
}
