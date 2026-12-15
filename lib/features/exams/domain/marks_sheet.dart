import 'package:equatable/equatable.dart';

/// Where a marks sheet stands (API design 10.15). A paper with no sheet yet has no status.
enum SheetStatus {
  cancelled(0),
  draft(1),
  submitted(2),
  locked(3);

  new(this.code);

  final int code;

  static SheetStatus fromCode(int code) => values.firstWhere((status) => status.code == code);

  /// The marks can be changed while the sheet is a Draft or Submitted; Locked and Cancelled never change.
  bool get editable => this == draft || this == submitted;
}

/// The sheet itself: what to send back to change it, where it stands and who verified it.
class SheetInfo extends Equatable {
  const new({required this.id, required this.version, required this.status, this.lockedBy});

  final String id;
  final int version;
  final SheetStatus status;

  /// "Verified By": the admin who locked the sheet.
  final String? lockedBy;

  @override
  List<Object?> get props => [id, version, status, lockedBy];
}

/// The scale a sheet is marked on.
class SheetPaper extends Equatable {
  const new({required this.id, required this.maxMarks, required this.passingMarks});

  final String id;
  final int maxMarks;
  final int passingMarks;

  @override
  List<Object?> get props => [id, maxMarks, passingMarks];
}

/// A student on the paper's roll, by the enrolment the marks are kept against.
class RosterStudent extends Equatable {
  const new({
    required this.enrolmentId,
    required this.studentId,
    required this.rollNumber,
    required this.name,
    this.photoFileId,
  });

  final String enrolmentId;

  /// The student, whose profile a tap on the row opens.
  final String studentId;
  final String rollNumber;
  final String name;

  /// The photo, shown by `UserAvatar`; null when there is none.
  final String? photoFileId;

  @override
  List<Object?> get props => [enrolmentId, studentId, rollNumber, name, photoFileId];
}

/// One student's mark: Absent with no marks, or marks.
class MarkLine extends Equatable {
  const new({required this.enrolmentId, required this.isAbsent, this.marks, this.remarks});

  final String enrolmentId;
  final bool isAbsent;

  /// Two decimals at most; null exactly when [isAbsent].
  final double? marks;

  /// A remark someone put on the line. The screen does not edit it, but a save replaces the line whole, so it is sent
  /// back as it was or it would be wiped (EXM-12).
  final String? remarks;

  @override
  List<Object?> get props => [enrolmentId, isAbsent, marks, remarks];
}

/// A paper's marks sheet with its roll (EXM-11): [info] is null until the first save, when no student has a line yet.
class MarksSheet extends Equatable {
  const new({required this.info, required this.paper, required this.roster, required this.lines});

  final SheetInfo? info;
  final SheetPaper paper;
  final List<RosterStudent> roster;
  final List<MarkLine> lines;

  /// Whether the marks can be entered or changed: a sheet not started yet can, as can a Draft and a Submitted one.
  bool get editable => info?.status.editable ?? true;

  @override
  List<Object?> get props => [info, paper, roster, lines];
}

/// What a person typed for one student: [marks] as typed, empty when none, and whether the student is Absent.
class MarkEntry extends Equatable {
  const new({required this.enrolmentId, required this.marks, required this.isAbsent});

  final String enrolmentId;
  final String marks;
  final bool isAbsent;

  /// Marked, one way or the other: Absent, or with marks typed.
  bool get isMarked => isAbsent || marks.trim().isNotEmpty;

  @override
  List<Object?> get props => [enrolmentId, marks, isAbsent];
}

/// A sheet as the admin's list shows it (EXM-17): which paper and exam, who entered and submitted it, and how many
/// students it holds.
class SheetSummary extends Equatable {
  const new({
    required this.id,
    required this.paperId,
    required this.status,
    required this.examName,
    required this.subjectName,
    required this.examDate,
    required this.studentCount,
    required this.absentCount,
    this.sectionLabel,
    this.enteredBy,
    this.submittedAt,
    this.submittedBy,
  });

  final String id;
  final String paperId;
  final SheetStatus status;
  final String examName;
  final String subjectName;
  final String examDate;

  /// The sheet's lines, and those that are Absent.
  final int studentCount;
  final int absentCount;

  /// "Class 5 · A".
  final String? sectionLabel;
  final String? enteredBy;
  final String? submittedAt;
  final String? submittedBy;

  @override
  List<Object?> get props => [
    id,
    paperId,
    status,
    examName,
    subjectName,
    examDate,
    studentCount,
    absentCount,
    sectionLabel,
    enteredBy,
    submittedAt,
    submittedBy,
  ];
}

/// One student's mark on one paper of an exam (EXM-18): Absent with no marks, or marks.
class PaperMarkLine extends Equatable {
  const new({required this.paperId, required this.isAbsent, this.marks});

  final String paperId;
  final bool isAbsent;

  /// Two decimals at most; null exactly when [isAbsent].
  final double? marks;

  @override
  List<Object?> get props => [paperId, isAbsent, marks];
}

/// What a person typed for one paper in a student's marks: [marks] as typed, empty when none, and whether Absent.
class PaperEntry extends Equatable {
  const new({required this.paperId, required this.marks, required this.isAbsent});

  final String paperId;
  final String marks;
  final bool isAbsent;

  @override
  List<Object?> get props => [paperId, marks, isAbsent];
}
