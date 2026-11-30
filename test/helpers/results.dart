import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';

const asha = ResultStudent(
  studentId: 's1',
  rollNumber: '1',
  name: 'Asha Rao',
  totalObtained: 580,
  totalMax: 620,
  percentage: 93.55,
  gradeName: 'A1',
  isPassed: true,
);
const ravi = ResultStudent(
  studentId: 's2',
  rollNumber: '2',
  name: 'Ravi Menon',
  totalObtained: 200,
  totalMax: 620,
  percentage: 32.26,
  gradeName: 'D',
  isPassed: false,
);

/// A student with no mark on any paper yet.
const meera = ResultStudent(studentId: 's3', rollNumber: '10', name: 'Meera', totalObtained: 0, totalMax: 0);

const maths = ResultPaper(id: 'p1', subjectName: 'Mathematics', maxMarks: 100, passingMarks: 35);

const sectionResult = SectionResult(sectionId: 'sec1', papers: [maths], students: [asha, ravi, meera]);

/// A result that can be published: nothing stands in the way and nothing is out.
const readyPreview = PublishPreview(totalStudents: 2, passedStudents: 1, classAveragePercentage: 62.9, blockers: []);

const publishedPreview = PublishPreview(
  totalStudents: 2,
  passedStudents: 1,
  classAveragePercentage: 62.9,
  publication: Publication(id: 'pub1', publishedAt: '2026-10-20T08:30:00.000Z'),
  blockers: [Blocker(BlockerCode.alreadyPublished)],
);

const blockedPreview = PublishPreview(
  totalStudents: 2,
  passedStudents: 1,
  blockers: [
    Blocker(
      BlockerCode.sheetsNotLocked,
      papers: [
        OpenPaper(subjectName: 'Mathematics', sheetStatus: SheetStatus.submitted),
        OpenPaper(subjectName: 'Physics'),
      ],
    ),
    Blocker(BlockerCode.noGradeBands),
  ],
);

Map<String, Object?> resultStudentJson({
  String id = 's1',
  String roll = '1',
  String first = 'Asha',
  String? last = 'Rao',
  num obtained = 580,
  num max = 620,
  num? percentage = 93.55,
  String? grade = 'A1',
  bool? passed = true,
}) => {
  'studentEnrolmentId': 'n$id',
  'studentId': id,
  'rollNumber': roll,
  'firstName': first,
  'lastName': last,
  'totalObtained': obtained,
  'totalMax': max,
  'percentage': percentage,
  'gradeName': grade,
  'isPassed': passed,
  'marks': [
    {'examPaperId': 'p1', 'isAbsent': false, 'obtainedMarks': obtained},
  ],
};

Map<String, Object?> resultJson({List<Map<String, Object?>>? students, int? sheetStatus = 3}) => {
  'exam': {'id': 'e1', 'name': 'Term 1', 'examType': 2},
  'sectionId': 'sec1',
  'papers': [
    {
      'id': 'p1',
      'subject': {'id': 'u1', 'name': 'Mathematics'},
      'examDate': '2026-08-10',
      'maxMarks': 100,
      'passingMarks': 35,
      'sheetStatus': sheetStatus,
    },
  ],
  'students': students ?? [resultStudentJson()],
};

Map<String, Object?> previewJson({
  Map<String, Object?>? publication,
  List<Map<String, Object?>> blockers = const [],
  num? average = 62.9,
}) => {
  'examId': 'e1',
  'sectionId': 'sec1',
  'totalStudents': 2,
  'passedStudents': 1,
  'classAveragePercentage': average,
  'publication': publication,
  'blockers': blockers,
};

Map<String, Object?> cardJson({String? publishedAt = '2026-10-20T08:30:00.000Z', bool? passed = true}) => {
  'exam': {'id': 'e1', 'name': 'Term 1', 'examType': 2},
  'publishedAt': publishedAt,
  'totalObtained': 180,
  'totalMax': 200,
  'percentage': 90,
  'gradeName': 'A1',
  'isPassed': passed,
  'subjects': [
    {
      'subject': 'Mathematics',
      'maxMarks': 100,
      'passingMarks': 35,
      'obtainedMarks': 92.5,
      'isAbsent': false,
      'verifiedBy': 'R. Nair',
    },
    {
      'subject': 'Physics',
      'maxMarks': 100,
      'passingMarks': 35,
      'obtainedMarks': null,
      'isAbsent': true,
      'verifiedBy': null,
    },
  ],
};

const mathsSubject = SubjectResult(
  subjectName: 'Mathematics',
  maxMarks: 100,
  passingMarks: 35,
  isAbsent: false,
  obtainedMarks: 92.5,
  verifiedBy: 'R. Nair',
);
const physicsAbsent = SubjectResult(subjectName: 'Physics', maxMarks: 100, passingMarks: 35, isAbsent: true);

const publishedCard = ResultCard(
  examId: 'e1',
  examName: 'Term 1',
  totalObtained: 180,
  totalMax: 200,
  percentage: 90,
  gradeName: 'A1',
  isPassed: true,
  publishedAt: '2026-10-20T08:30:00.000Z',
  subjects: [mathsSubject, physicsAbsent],
);

/// What staff read for an exam whose result is not published: as the marks stand.
const liveCard = ResultCard(
  examId: 'e2',
  examName: 'Term 2',
  totalObtained: 40,
  totalMax: 100,
  percentage: 40,
  subjects: [
    SubjectResult(subjectName: 'Mathematics', maxMarks: 100, passingMarks: 35, isAbsent: false, obtainedMarks: 40),
  ],
);
