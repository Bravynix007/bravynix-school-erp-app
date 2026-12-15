import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_reports_repository.dart';
import 'package:equatable/equatable.dart';

sealed class AiReportEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the report, and Try again after a failure.
final class AiReportRequested extends AiReportEvent {
  const new();
}

sealed class AiReportState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class AiReportLoading extends AiReportState {
  const new();
}

class AiReportLoaded extends AiReportState {
  const new(this.report);

  final AiReport report;

  @override
  List<Object?> get props => [report];
}

class AiReportFailed extends AiReportState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// One report of the person's schools (AI-06). View only: the status is BravyNix's to change.
class AiReportBloc extends Bloc<AiReportEvent, AiReportState> {
  new(this._reports, {required this.id}) : super(const AiReportLoading()) {
    on<AiReportRequested>(_onRequested);
  }

  final AiReportsRepository _reports;
  final String id;

  Future<void> _onRequested(AiReportRequested event, Emitter<AiReportState> emit) async {
    emit(const AiReportLoading());
    try {
      emit(AiReportLoaded(await _reports.report(id)));
    } on ApiFailure catch (failure) {
      emit(AiReportFailed(failure));
    }
  }
}
