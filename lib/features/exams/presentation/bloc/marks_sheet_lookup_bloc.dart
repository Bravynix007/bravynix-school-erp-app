import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';

/// The one sheet a notice names (EXM-25), read as a list of one so the screen shares the list's loading and failure.
class MarksSheetLookupBloc extends ListBloc<SheetSummary> {
  new(this._sheets, this.sheetId);

  final MarksSheetsRepository _sheets;
  final String sheetId;

  @override
  Future<List<SheetSummary>> read() async => [await _sheets.summary(sheetId)];
}
