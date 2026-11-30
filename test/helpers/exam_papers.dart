import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';

/// Mathematics of Class 1 · Section A on the first day, with a room, a teacher and an invigilator.
const mathsPaper = ExamPaper(
  id: 'p1',
  examId: 'e1',
  sectionId: 'e1',
  sectionName: 'Section A',
  className: 'Class 1',
  subjectId: 'u1',
  subjectName: 'Mathematics',
  examDate: '2026-08-10',
  startTime: '09:00',
  endTime: '11:00',
  roomName: '12A',
  maxMarks: 100,
  passingMarks: 35,
  subjectTeacher: PaperStaff(id: 'f1', name: 'Kavya Nair'),
  invigilator: PaperStaff(id: 'f3', name: 'Dev Menon'),
  version: 2,
);

/// Art of the same section on the next day, with no room and nobody named.
const artPaper = ExamPaper(
  id: 'p2',
  examId: 'e1',
  sectionId: 'e1',
  sectionName: 'Section A',
  className: 'Class 1',
  subjectId: 'u2',
  subjectName: 'Art',
  examDate: '2026-08-11',
  startTime: '10:00',
  endTime: '11:00',
  maxMarks: 50,
  passingMarks: 20,
  version: 1,
);

/// A second paper on the first day, of the other section.
const scienceBPaper = ExamPaper(
  id: 'p3',
  examId: 'e1',
  sectionId: 'e2',
  sectionName: 'Blue',
  className: 'Class 1',
  subjectId: 'u3',
  subjectName: 'Science',
  examDate: '2026-08-10',
  startTime: '12:00',
  endTime: '13:30',
  maxMarks: 80,
  passingMarks: 28,
  version: 1,
);

/// What EXM-10 answers for a paper the caller teaches and invigilates, and one they only invigilate.
Map<String, Object?> myPaperJson({String id = 'p1', List<String> duties = const ['subjectTeacher', 'invigilator']}) => {
  ...paperJson(id: id),
  'exam': {'id': 'e1', 'name': 'Term 1'},
  'duties': duties,
};

const mathsDetails = PaperDetails(
  examDate: '2026-08-10',
  startTime: '09:00',
  endTime: '11:00',
  maxMarks: 100,
  passingMarks: 35,
  roomName: '12A',
  subjectTeacherId: 'f1',
  invigilatorId: 'f3',
);

Map<String, Object?> paperJson({
  String id = 'p1',
  String subjectId = 'u1',
  String subjectName = 'Mathematics',
  String examDate = '2026-08-10',
  String? roomName = '12A',
  bool named = true,
  bool forParent = false,
  int version = 2,
}) => {
  'id': id,
  'examId': 'e1',
  'institutionId': 'i1',
  'sectionId': 'e1',
  'sectionName': forParent ? null : 'Section A',
  'className': forParent ? null : 'Class 1',
  'subject': {'id': subjectId, 'name': subjectName},
  'examDate': examDate,
  'startTime': '09:00',
  'endTime': '11:00',
  'roomName': roomName,
  'maxMarks': 100,
  'passingMarks': 35,
  'subjectTeacher': named && !forParent ? {'id': 'f1', 'displayName': 'Kavya Nair'} : null,
  'invigilator': named && !forParent ? {'id': 'f3', 'displayName': 'Dev Menon'} : null,
  'status': 1,
  'version': version,
  'createdBy': {'id': 'p1', 'displayName': 'A. Rao'},
};

/// A paper as a parent reads it: no section names and nobody named, with a room.
ExamPaper parentPaper({String id = 'p1', String subject = 'Mathematics', String examDate = '2026-08-10'}) => ExamPaper(
  id: id,
  examId: 'e2',
  sectionId: 'e1',
  subjectId: 'u1',
  subjectName: subject,
  examDate: examDate,
  startTime: '09:00',
  endTime: '11:00',
  roomName: '12A',
  maxMarks: 100,
  passingMarks: 35,
  version: 2,
);
