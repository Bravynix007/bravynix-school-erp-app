import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';

/// A section's results of an exam, and publishing them (EXM-19 to EXM-22). Methods throw [ApiFailure].
abstract class ResultsRepository {
  /// EXM-19: the section's students with their totals as the marks stand. 404 for an exam or section out of reach.
  Future<SectionResult> results(String examId, String sectionId);

  /// EXM-20: what publishing would publish and what stands in the way; 403 for a role that does not publish.
  Future<PublishPreview> preview(String examId, String sectionId);

  /// EXM-21: freezes the section's results and tells the parents. 409 ALREADY_PUBLISHED; 422 NO_PAPERS,
  /// SHEETS_NOT_LOCKED (with the papers still open) and NO_GRADE_BANDS.
  Future<void> publish(String examId, String sectionId);

  /// EXM-22: takes the result away from the parents, saying why. 409 INVALID_STATE once it is withdrawn.
  Future<void> withdraw(String publicationId, String reason);

  /// EXM-23: a student's result cards of the year [academicYearId], or the Institution's current one (422
  /// CURRENT_YEAR_REQUIRED when it has none), the earliest exam first, with the years of their Institution to choose
  /// among. A parent reads only published results of their own child (404 for any other, 403 CHILD_ACCESS_BLOCKED);
  /// staff also read the ones not yet published.
  Future<StudentResults> studentResults(String studentId, {String? academicYearId});
}
