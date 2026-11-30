import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';

/// A status picked to list the sheets of.
final class VerifyStatusChosen extends ListEvent {
  const new(this.status);

  final SheetStatus status;

  @override
  List<Object?> get props => [status];
}

/// One Institution's marks sheets by where they stand (EXM-17): the Submitted ones, to verify, until another status is
/// chosen. The longest-waiting come first.
class MarksToVerifyBloc extends ListBloc<SheetSummary> {
  new(this._sheets, this.institutionId) {
    on<VerifyStatusChosen>((event, emit) {
      status = event.status;
      add(const ListRequested());
    });
  }

  final MarksSheetsRepository _sheets;
  final String institutionId;

  /// The status listed.
  SheetStatus status = SheetStatus.submitted;

  @override
  Future<List<SheetSummary>> read() => _sheets.sheets(institutionId, status: status);
}
