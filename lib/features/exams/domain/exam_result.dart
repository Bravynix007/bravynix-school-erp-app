import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:equatable/equatable.dart';

/// One paper of a section as its result lists it (EXM-19). A paper with no live marks sheet has no [sheetStatus].
class ResultPaper extends Equatable {
  const new({required this.id, required this.subjectName, required this.maxMarks, this.sheetStatus});

  final String id;
  final String subjectName;
  final int maxMarks;
  final SheetStatus? sheetStatus;

  @override
  List<Object?> get props => [id, subjectName, maxMarks, sheetStatus];
}

/// A student's mark on one paper: Absent, or the marks obtained (EXM-19).
class ResultMark extends Equatable {
  const new({required this.paperId, required this.isAbsent, this.obtainedMarks});

  final String paperId;
  final bool isAbsent;
  final double? obtainedMarks;

  @override
  List<Object?> get props => [paperId, isAbsent, obtainedMarks];
}

/// One student of the section with what the marks come to as they stand (EXM-19). Everything after the totals is null
/// until the student has a mark on a paper.
class ResultStudent extends Equatable {
  const new({
    required this.studentId,
    required this.rollNumber,
    required this.name,
    required this.totalObtained,
    required this.totalMax,
    this.photoFileId,
    this.marks = const [],
    this.percentage,
    this.gradeName,
    this.isPassed,
  });

  final String studentId;
  final String rollNumber;
  final String name;

  /// The photo, shown by `UserAvatar`; null when there is none.
  final String? photoFileId;
  final double totalObtained;
  final double totalMax;

  /// The papers the student has a mark on.
  final List<ResultMark> marks;
  final double? percentage;
  final String? gradeName;
  final bool? isPassed;

  @override
  List<Object?> get props => [
    studentId,
    rollNumber,
    name,
    photoFileId,
    totalObtained,
    totalMax,
    marks,
    percentage,
    gradeName,
    isPassed,
  ];
}

/// A paper of an exam in one student's marks to edit, with the mark the student holds on it now (EXM-18).
class PaperMark extends Equatable {
  const new({
    required this.paperId,
    required this.subjectName,
    required this.maxMarks,
    required this.isAbsent,
    this.status,
    this.marks,
  });

  final String paperId;
  final String subjectName;
  final int maxMarks;

  /// Where the paper's marks stand; null when it has no live sheet yet, which a first mark starts as a Draft.
  final SheetStatus? status;
  final bool isAbsent;
  final double? marks;

  /// A Locked paper is verified and final: its mark is not edited here.
  bool get locked => status == SheetStatus.locked;

  @override
  List<Object?> get props => [paperId, subjectName, maxMarks, isAbsent, status, marks];
}

/// A section's results as the marks stand now: its papers and its students by roll number.
class SectionResult extends Equatable {
  const new({required this.papers, required this.students});

  final List<ResultPaper> papers;
  final List<ResultStudent> students;

  /// The student's mark on each paper of the exam, in the papers' order, a paper with no mark included.
  List<PaperMark> marksOf(ResultStudent student) => [
    for (final paper in papers)
      PaperMark(
        paperId: paper.id,
        subjectName: paper.subjectName,
        maxMarks: paper.maxMarks,
        status: paper.sheetStatus,
        isAbsent: student.marks.any((mark) => mark.paperId == paper.id && mark.isAbsent),
        marks: student.marks.where((mark) => mark.paperId == paper.id).firstOrNull?.obtainedMarks,
      ),
  ];

  @override
  List<Object?> get props => [papers, students];
}

/// Why a result cannot be published yet (EXM-20).
enum BlockerCode {
  /// The section has no paper of the exam.
  noPapers('NO_PAPERS'),

  /// A paper's marks are not all verified.
  sheetsNotLocked('SHEETS_NOT_LOCKED'),

  /// The Institution has no grade band, so a report card would carry no grade.
  noGradeBands('NO_GRADE_BANDS'),

  /// The section's result is out already.
  alreadyPublished('ALREADY_PUBLISHED');

  new(this.code);

  final String code;

  /// The blocker the API's [code] names, or null for one this app does not know.
  static BlockerCode? of(String code) {
    for (final blocker in values) {
      if (blocker.code == code) return blocker;
    }
    return null;
  }
}

/// A paper whose marks are not yet verified, and where they stand: no sheet yet, a Draft or a Submitted one.
class OpenPaper extends Equatable {
  const new({required this.subjectName, this.sheetStatus});

  final String subjectName;
  final SheetStatus? sheetStatus;

  @override
  List<Object?> get props => [subjectName, sheetStatus];
}

class Blocker extends Equatable {
  const new(this.code, {this.papers = const []});

  final BlockerCode code;

  /// The papers still open, for [BlockerCode.sheetsNotLocked].
  final List<OpenPaper> papers;

  @override
  List<Object?> get props => [code, papers];
}

/// A section's result that is out, as a parent reads it, until it is withdrawn.
class Publication extends Equatable {
  const new({required this.id, required this.publishedAt});

  final String id;
  final String publishedAt;

  @override
  List<Object?> get props => [id, publishedAt];
}

/// What publishing a section's result would publish, and what stands in the way (EXM-20).
class PublishPreview extends Equatable {
  const new({
    required this.totalStudents,
    required this.passedStudents,
    required this.blockers,
    this.classAveragePercentage,
    this.publication,
  });

  final int totalStudents;
  final int passedStudents;
  final double? classAveragePercentage;

  /// The section's live publication; null until the result is published or after it is withdrawn.
  final Publication? publication;
  final List<Blocker> blockers;

  /// Nothing stands in the way of publishing.
  bool get canPublish => blockers.isEmpty && publication == null;

  @override
  List<Object?> get props => [totalStudents, passedStudents, classAveragePercentage, publication, blockers];
}

/// One subject on a student's result card: the marks, or Absent, and who verified the paper's marks.
class SubjectResult extends Equatable {
  const new({
    required this.subjectName,
    required this.maxMarks,
    required this.isAbsent,
    this.obtainedMarks,
    this.verifiedBy,
  });

  final String subjectName;
  final int maxMarks;
  final bool isAbsent;
  final double? obtainedMarks;

  /// "Verified By": the admin who locked the paper's marks; null while they are not yet locked.
  final String? verifiedBy;

  @override
  List<Object?> get props => [subjectName, maxMarks, isAbsent, obtainedMarks, verifiedBy];
}

/// A student's result of one exam and section (EXM-23). A parent reads only published ones, as they were frozen; staff
/// also read one that is not published yet, as the marks stand, which has no [publishedAt].
class ResultCard extends Equatable {
  const new({
    required this.examName,
    required this.totalObtained,
    required this.totalMax,
    required this.percentage,
    required this.subjects,
    this.gradeName,
    this.isPassed,
    this.publishedAt,
  });

  final String examName;
  final double totalObtained;
  final double totalMax;
  final double percentage;
  final String? gradeName;
  final bool? isPassed;
  final String? publishedAt;
  final List<SubjectResult> subjects;

  @override
  List<Object?> get props => [
    examName,
    totalObtained,
    totalMax,
    percentage,
    gradeName,
    isPassed,
    publishedAt,
    subjects,
  ];
}

/// A year of a student's Institution to read the results of (EXM-23).
class ResultYear extends Equatable {
  const new({required this.id, required this.name, required this.isCurrent});

  final String id;
  final String name;
  final bool isCurrent;

  @override
  List<Object?> get props => [id, name, isCurrent];
}

/// A student's result cards of one year, and the years of their Institution to choose among, so a parent can go back
/// through every one (EXM-23).
class StudentResults extends Equatable {
  const new({required this.years, required this.cards});

  final List<ResultYear> years;
  final List<ResultCard> cards;

  @override
  List<Object?> get props => [years, cards];
}
