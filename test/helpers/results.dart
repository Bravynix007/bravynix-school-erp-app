import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';

const asha = ResultStudent(
  studentId: 's1',
  rollNumber: '1',
  name: 'Asha Rao',
  photoFileId: 'f1',
  totalObtained: 580,
  totalMax: 620,
  marks: [ResultMark(paperId: 'p1', isAbsent: false, obtainedMarks: 580)],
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

/// The paper EXM-19 lists for the section: Mathematics, verified and locked.
const maths = ResultPaper(id: 'p1', subjectName: 'Mathematics', maxMarks: 100, sheetStatus: SheetStatus.locked);

const sectionResult = SectionResult(papers: [maths], students: [asha, ravi, meera]);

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
  String? photoFileId,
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
  'photoFileId': photoFileId,
  'totalObtained': obtained,
  'totalMax': max,
  'percentage': percentage,
  'gradeName': grade,
  'isPassed': passed,
  'marks': [
    if (percentage != null) {'examPaperId': 'p1', 'isAbsent': false, 'obtainedMarks': obtained},
  ],
};

Map<String, Object?> resultJson({List<Map<String, Object?>>? students, bool hasPaper = true}) => {
  'exam': {'id': 'e1', 'name': 'Term 1', 'examType': 2},
  'sectionId': 'sec1',
  'papers': [
    if (hasPaper)
      {
        'id': 'p1',
        'subject': {'id': 'u1', 'name': 'Mathematics'},
        'examDate': '2026-08-10',
        'maxMarks': 100,
        'passingMarks': 35,
        'sheetStatus': 3,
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
  isAbsent: false,
  obtainedMarks: 92.5,
  verifiedBy: 'R. Nair',
);
const physicsAbsent = SubjectResult(subjectName: 'Physics', maxMarks: 100, isAbsent: true);

const publishedCard = ResultCard(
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
  examName: 'Term 2',
  totalObtained: 40,
  totalMax: 100,
  percentage: 40,
  subjects: [
    SubjectResult(subjectName: 'Mathematics', maxMarks: 100, isAbsent: false, obtainedMarks: 40),
  ],
);

/// The years of the student's Institution, as EXM-23 offers them: the current one and an earlier one.
const resultYears = [
  ResultYear(id: 'y1', name: '2026-2027', isCurrent: true),
  ResultYear(id: 'y0', name: '2025-2026', isCurrent: false),
];

/// What EXM-23 answers: the [cards] of the year read, with the years to choose among.
StudentResults resultsOf(List<ResultCard> cards, {List<ResultYear> years = resultYears}) =>
    StudentResults(years: years, cards: cards);

/// The years of EXM-23's answer, as [resultYears] reads them.
const List<Map<String, Object>> resultYearsJson = [
  {'id': 'y1', 'name': '2026-2027', 'isCurrent': true},
  {'id': 'y0', 'name': '2025-2026', 'isCurrent': false},
];

/// Mathematics still with the checkers, Science with no sheet yet, and Physics verified: the papers of one exam as
/// EXM-19 lists them while a result is being put together.
const mathsSubmitted = ResultPaper(
  id: 'p1',
  subjectName: 'Mathematics',
  maxMarks: 100,
  sheetStatus: SheetStatus.submitted,
);
const scienceNoSheet = ResultPaper(id: 'p2', subjectName: 'Science', maxMarks: 50);
const physicsLocked = ResultPaper(id: 'p3', subjectName: 'Physics', maxMarks: 100, sheetStatus: SheetStatus.locked);

/// Asha has 80 in Mathematics, was Absent for Physics and has no mark in Science.
const ashaWorking = ResultStudent(
  studentId: 's1',
  rollNumber: '1',
  name: 'Asha Rao',
  totalObtained: 80,
  totalMax: 200,
  marks: [
    ResultMark(paperId: 'p1', isAbsent: false, obtainedMarks: 80),
    ResultMark(paperId: 'p3', isAbsent: true),
  ],
  percentage: 40,
  gradeName: 'D',
  isPassed: false,
);

const workingSection = SectionResult(papers: [mathsSubmitted, scienceNoSheet, physicsLocked], students: [ashaWorking]);

/// What [workingSection] gives for Asha to edit.
const ashaMathsMark = PaperMark(
  paperId: 'p1',
  subjectName: 'Mathematics',
  maxMarks: 100,
  isAbsent: false,
  status: SheetStatus.submitted,
  marks: 80,
);
const ashaScienceMark = PaperMark(paperId: 'p2', subjectName: 'Science', maxMarks: 50, isAbsent: false);
const ashaPhysicsMark = PaperMark(
  paperId: 'p3',
  subjectName: 'Physics',
  maxMarks: 100,
  isAbsent: true,
  status: SheetStatus.locked,
);
