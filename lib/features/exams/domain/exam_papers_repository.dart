import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';

/// The papers of an exam's datesheet (EXM-05 to EXM-08). Methods throw [ApiFailure].
abstract class ExamPapersRepository {
  /// EXM-05: the active papers in the order they are sat, every section's or, with [sectionId], one section's. 404 for
  /// an exam out of the caller's reach.
  Future<List<ExamPaper>> papers(String examId, {String? sectionId});

  /// EXM-06: a paper of [subjectId] for [sectionId]. 400 OUT_OF_RANGE on a day the exam does not run, an end that is not
  /// after the start or passing marks above the maximum; 422 REFERENCE_INACTIVE, STAFF_NOT_AT_INSTITUTION,
  /// STAFF_BLOCKED and SUBJECT_NOT_TAUGHT; 409 DUPLICATE (the section has a paper of the subject), PAPER_OVERLAP,
  /// INVIGILATOR_DOUBLE_BOOKED and ROOM_TAKEN.
  Future<ExamPaper> add(
    String examId, {
    required String sectionId,
    required String subjectId,
    required PaperDetails details,
  });

  /// EXM-07: every field of [details] with the version that was read; the room, the teacher and the invigilator are
  /// cleared when null. The section and the subject never change. The refusals of [add], and 409 VERSION_CONFLICT and
  /// PAPER_HAS_MARKS (the day and the maximum are fixed once a marks sheet is live).
  Future<ExamPaper> change(ExamPaper paper, PaperDetails details);

  /// EXM-08: removes the paper from the datesheet. 409 PAPER_HAS_MARKS once its marks sheet is Submitted or Locked.
  Future<void> remove(String id);
}
