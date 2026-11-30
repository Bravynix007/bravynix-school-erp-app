import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';

/// The marks of a paper (EXM-11 to EXM-13). Methods throw [ApiFailure].
abstract class MarksSheetsRepository {
  /// EXM-11: the live sheet of the paper with its roll, the students placed in the section on the paper's day; its
  /// `info` is null before the first save. 403 NOT_ASSIGNED for a teacher who is not the paper's; 404 for a removed paper.
  Future<MarksSheet> sheet(String paperId);

  /// EXM-12: replaces the lines. The first save has no [version] and creates the Draft; a later one sends the version it
  /// read. 409 VERSION_CONFLICT and SHEET_NOT_EDITABLE; 422 MARKS_ABOVE_MAX and STUDENT_NOT_IN_SECTION, with an error per
  /// line named `lines[i].obtainedMarks` or `lines[i].studentEnrolmentId`; 403 NOT_ASSIGNED.
  Future<MarksSheet> save(String paperId, {required List<MarkLine> lines, int? version});

  /// EXM-13: Draft to Submitted. 422 MARKS_INCOMPLETE (with `missing`) and MARKS_ABOVE_MAX; 409 VERSION_CONFLICT and
  /// INVALID_STATE.
  Future<MarksSheet> submit(String sheetId, int version);
}
