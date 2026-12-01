import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';

/// The marks of a paper (EXM-11 to EXM-13, EXM-15 to EXM-17, EXM-18, EXM-24 and EXM-25). Methods throw [ApiFailure].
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

  /// EXM-17: an Institution's sheets in [status] (Draft, Submitted or Locked), the longest-waiting first. 400 REQUIRED
  /// and 404 are not expected from the app; 403 for a role that does not verify.
  Future<List<SheetSummary>> sheets(String institutionId, {required SheetStatus status});

  /// EXM-25: one sheet by its ID, in any state, as the list shows it; a notice names its sheet this way. 404 for a sheet
  /// out of reach or whose paper was removed; 403 for a role that does not verify.
  Future<SheetSummary> summary(String sheetId);

  /// EXM-18: one student's marks on some papers of the exam, each saved as that student's line on the paper's live sheet
  /// (a paper with no sheet gets a Draft), all or none. 409 SHEET_NOT_EDITABLE (a Locked sheet); 422 MARKS_ABOVE_MAX and
  /// STUDENT_NOT_IN_SECTION with an error per paper named `marks[i].obtainedMarks` or `marks[i].examPaperId`; 403
  /// NOT_ASSIGNED for a teacher on a paper that is not theirs.
  Future<void> saveStudentMarks(String examId, String studentId, List<PaperMarkLine> lines);

  /// EXM-15: Submitted to Locked, the admin who does it being "Verified By". 422 MARKS_INCOMPLETE and MARKS_ABOVE_MAX
  /// when the lines are not what a submit asks for; 409 VERSION_CONFLICT and INVALID_STATE.
  Future<MarksSheet> lock(String sheetId, int version);

  /// EXM-16: Draft or Submitted to Cancelled, with [reason]; the paper is free for a new Draft. 409 VERSION_CONFLICT
  /// and INVALID_STATE (a Locked sheet is final).
  Future<MarksSheet> cancel(String sheetId, int version, String reason);

  /// EXM-24: a Society Owner takes a Locked sheet back to Submitted, with [reason]. 409 VERSION_CONFLICT,
  /// INVALID_STATE and RESULT_PUBLISHED (while the section's result of the exam is published); 403 for anyone else.
  Future<MarksSheet> unlock(String sheetId, int version, String reason);
}
