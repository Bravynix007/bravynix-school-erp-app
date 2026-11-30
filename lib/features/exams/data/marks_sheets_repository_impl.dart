import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/json_shape.dart';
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

  @override
  Future<List<SheetSummary>> sheets(String institutionId, {required SheetStatus status}) => _api.data(
    'marks-sheets',
    query: {'institutionId': institutionId, 'status': status.code},
    parse: (raw) => [for (final sheet in jsonList(raw)) MarksSheetModels.summary(sheet)],
  );

  @override
  Future<void> saveStudentMarks(String examId, String studentId, List<PaperMarkLine> lines) => _api.data(
    'exams/${Uri.encodeComponent(examId)}/students/${Uri.encodeComponent(studentId)}/marks',
    method: HttpMethod.put,
    body: MarksSheetModels.studentMarksBody(lines),
    parse: (_) {},
  );

  @override
  Future<SheetSummary> summary(String sheetId) =>
      _api.data('marks-sheets/${Uri.encodeComponent(sheetId)}', parse: MarksSheetModels.summary);

  Future<MarksSheet> _move(String sheetId, String step, Map<String, Object?> body) => _api.data(
    'marks-sheets/${Uri.encodeComponent(sheetId)}/$step',
    method: HttpMethod.post,
    body: body,
    parse: MarksSheetModels.sheet,
  );

  @override
  Future<MarksSheet> lock(String sheetId, int version) => _move(sheetId, 'lock', {'version': version});

  @override
  Future<MarksSheet> cancel(String sheetId, int version, String reason) =>
      _move(sheetId, 'cancel', {'version': version, 'reason': reason});

  @override
  Future<MarksSheet> unlock(String sheetId, int version, String reason) =>
      _move(sheetId, 'unlock', {'version': version, 'reason': reason});
}
