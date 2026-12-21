import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/exams/data/marks_sheet_models.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';

class MarksSheetsRepositoryImpl implements MarksSheetsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<MarksSheet> sheet(String paperId) =>
      _api.data(APIEndpoint.examPaperMarksSheet(paperId), parse: MarksSheetModels.sheet);

  @override
  Future<MarksSheet> save(String paperId, {required List<MarkLine> lines, int? version}) => _api.data(
    APIEndpoint.examPaperMarksSheet(paperId),
    method: HttpMethod.put,
    body: MarksSheetModels.saveBody(lines, version),
    parse: MarksSheetModels.sheet,
  );

  @override
  Future<MarksSheet> submit(String sheetId, int version) => _api.data(
    APIEndpoint.marksSheetSubmit(sheetId),
    method: HttpMethod.post,
    body: {'version': version},
    parse: MarksSheetModels.sheet,
  );

  @override
  Future<List<SheetSummary>> sheets(String institutionId, {required SheetStatus status}) => _api.data(
    APIEndpoint.marksSheets,
    query: {'institutionId': institutionId, 'status': status.code},
    parse: (raw) => [for (final sheet in jsonList(raw)) MarksSheetModels.summary(sheet)],
  );

  @override
  Future<void> saveStudentMarks(String examId, String studentId, List<PaperMarkLine> lines) => _api.data(
    APIEndpoint.examStudentMarks(examId, studentId),
    method: HttpMethod.put,
    body: MarksSheetModels.studentMarksBody(lines),
    parse: (_) {},
  );

  @override
  Future<SheetSummary> summary(String sheetId) =>
      _api.data(APIEndpoint.marksSheet(sheetId), parse: MarksSheetModels.summary);

  Future<MarksSheet> _move(String path, Map<String, Object?> body) => _api.data(
    path,
    method: HttpMethod.post,
    body: body,
    parse: MarksSheetModels.sheet,
  );

  @override
  Future<MarksSheet> lock(String sheetId, int version) =>
      _move(APIEndpoint.marksSheetLock(sheetId), {'version': version});

  @override
  Future<MarksSheet> cancel(String sheetId, int version, String reason) =>
      _move(APIEndpoint.marksSheetCancel(sheetId), {'version': version, 'reason': reason});

  @override
  Future<MarksSheet> unlock(String sheetId, int version, String reason) =>
      _move(APIEndpoint.marksSheetUnlock(sheetId), {'version': version, 'reason': reason});
}
