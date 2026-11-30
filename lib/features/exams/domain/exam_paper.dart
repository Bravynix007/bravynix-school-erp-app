import 'package:equatable/equatable.dart';

/// A staff member named on a paper: the subject teacher, or the one who invigilates.
class PaperStaff extends Equatable {
  const new({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// One paper of an exam's datesheet (API design 9.8, EXM-05): a subject of one section on one day, from a time to a time,
/// with its marks, and who marks and who watches it. Days are `YYYY-MM-DD` and times `HH:MM`.
class ExamPaper extends Equatable {
  const new({
    required this.id,
    required this.examId,
    required this.sectionId,
    required this.subjectId,
    required this.subjectName,
    required this.examDate,
    required this.startTime,
    required this.endTime,
    required this.maxMarks,
    required this.passingMarks,
    required this.version,
    this.sectionName,
    this.className,
    this.roomName,
    this.subjectTeacher,
    this.invigilator,
  });

  final String id;
  final String examId;
  final String sectionId;
  final String subjectId;
  final String subjectName;
  final String examDate;
  final String startTime;
  final String endTime;
  final int maxMarks;
  final int passingMarks;

  /// What a change must send back, so one made meanwhile is told apart (409 VERSION_CONFLICT).
  final int version;

  /// The section and its class; null where the reader has no such names (a parent).
  final String? sectionName;
  final String? className;
  final String? roomName;

  /// Null for a parent, who reads when and where, not who; and null when none is named.
  final PaperStaff? subjectTeacher;
  final PaperStaff? invigilator;

  /// "Class 5 · A", or null when the reader is not told the section.
  String? get sectionLabel => sectionName == null ? null : [?className, sectionName].join(' · ');

  @override
  List<Object?> get props => [
    id,
    examId,
    sectionId,
    subjectId,
    subjectName,
    examDate,
    startTime,
    endTime,
    maxMarks,
    passingMarks,
    version,
    sectionName,
    className,
    roomName,
    subjectTeacher,
    invigilator,
  ];
}

/// What a staff member does on a paper: marks it as its subject teacher, or invigilates it.
enum PaperDuty { marks, invigilate }

/// One paper of a staff member's duties (EXM-10): the paper, the exam it belongs to and what the person does on it.
class MyPaper extends Equatable {
  const new({required this.paper, required this.examName, required this.duties});

  final ExamPaper paper;
  final String examName;

  /// One or both, in the order the API gives them.
  final List<PaperDuty> duties;

  @override
  List<Object?> get props => [paper, examName, duties];
}

/// What a person fills in for a paper (EXM-06, EXM-07): [examDate], the two times, the marks, and, left empty (null),
/// no room, teacher or invigilator.
class PaperDetails extends Equatable {
  const new({
    required this.examDate,
    required this.startTime,
    required this.endTime,
    required this.maxMarks,
    required this.passingMarks,
    this.roomName,
    this.subjectTeacherId,
    this.invigilatorId,
  });

  final String examDate;
  final String startTime;
  final String endTime;
  final int maxMarks;
  final int passingMarks;
  final String? roomName;
  final String? subjectTeacherId;
  final String? invigilatorId;

  @override
  List<Object?> get props => [
    examDate,
    startTime,
    endTime,
    maxMarks,
    passingMarks,
    roomName,
    subjectTeacherId,
    invigilatorId,
  ];
}
