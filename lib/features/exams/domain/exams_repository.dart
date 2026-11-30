import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';

/// The exam names of an Institution's academic year (EXM-01 to EXM-04). Methods throw [ApiFailure].
abstract class ExamsRepository {
  /// EXM-01: the active exams of the year, the earliest start first. Without [academicYearId] it is the Institution's
  /// current year (422 CURRENT_YEAR_REQUIRED when it has none); 404 for a year of another Institution.
  Future<List<Exam>> exams(String institutionId, {String? academicYearId});

  /// EXM-01 for a parent: the active exams of the current year of their child [studentId]'s Institution. 404 for any
  /// other child, 403 CHILD_ACCESS_BLOCKED.
  Future<List<Exam>> examsOfChild(String studentId);

  /// EXM-02: in the year [academicYearId], or the current one. 409 DUPLICATE on the name, 400 OUT_OF_RANGE on the date
  /// that falls outside the year or an end before the start, 422 REFERENCE_INACTIVE for a deactivated year.
  Future<Exam> create(
    String institutionId, {
    required String name,
    required ExamType type,
    required String startDate,
    required String endDate,
    String? academicYearId,
  });

  /// EXM-03: all four fields with the version that was read. 409 VERSION_CONFLICT when it changed meanwhile, 409
  /// PAPER_OUTSIDE_EXAM when a paper would fall outside the new dates, and the refusals of [create].
  Future<Exam> update(
    Exam exam, {
    required String name,
    required ExamType type,
    required String startDate,
    required String endDate,
  });

  /// EXM-04: deactivates the exam; its name is free again. 409 EXAM_IN_USE while it has an active paper.
  Future<void> deactivate(String id);

  /// EXM-09: publishes the datesheet of the exam [id], to the parents and the teachers named on it; answers with the exam as it
  /// is now. A datesheet is published once: 409 DATESHEET_PUBLISHED after, 422 DATESHEET_EMPTY without a paper.
  Future<Exam> publishDatesheet(String id);
}
