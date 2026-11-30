import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/features/exams/data/marks_sheet_models.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';

class MarksSheetsRepositoryImpl implements MarksSheetsRepository {
  const new({required this._api});

  final ApiClient _api;

  static String _of(String paperId) => 'exam-papers/${Uri.encodeComponent(paperId)}/marks-sheet';

  @override
  Future<MarksSheet> sheet(String paperId) => _api.data(_of(paperId), parse: MarksSheetModels.sheet);

  @override
  Future<MarksSheet> save(String paperId, {required List<MarkLine> lines, int? version}) => _api.data(
    _of(paperId),
    method: HttpMethod.put,
    body: MarksSheetModels.saveBody(lines, version),
    parse: MarksSheetModels.sheet,
  );

  @override
  Future<MarksSheet> submit(String sheetId, int version) => _api.data(
    'marks-sheets/${Uri.encodeComponent(sheetId)}/submit',
    method: HttpMethod.post,
    body: {'version': version},
    parse: MarksSheetModels.sheet,
  );
}
