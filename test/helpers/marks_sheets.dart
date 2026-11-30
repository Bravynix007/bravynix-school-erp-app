import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';

const asha = RosterStudent(enrolmentId: 'n1', rollNumber: '1', name: 'Asha Rao');
const ravi = RosterStudent(enrolmentId: 'n2', rollNumber: '2', name: 'Ravi Menon');
const meera = RosterStudent(enrolmentId: 'n3', rollNumber: '10', name: 'Meera');

const paperOf100 = SheetPaper(id: 'p1', maxMarks: 100, passingMarks: 35);

/// A paper nobody has marked: no sheet, no lines.
const notStarted = MarksSheet(info: null, paper: paperOf100, roster: [asha, ravi, meera], lines: []);

MarksSheet sheetOf(
  SheetStatus status, {
  int version = 1,
  List<MarkLine> lines = const [
    MarkLine(enrolmentId: 'n1', isAbsent: false, marks: 40),
    MarkLine(enrolmentId: 'n2', isAbsent: true),
    MarkLine(enrolmentId: 'n3', isAbsent: false, marks: 87.5),
  ],
  String? lockedBy,
}) => MarksSheet(
  info: SheetInfo(id: 'm1', version: version, status: status, lockedBy: lockedBy),
  paper: paperOf100,
  roster: const [asha, ravi, meera],
  lines: lines,
);

Map<String, Object?> sheetJson({
  int? status = 1,
  int version = 1,
  String? lockedBy,
  List<Map<String, Object?>>? lines,
}) => {
  'sheet': status == null
      ? null
      : {
          'id': 'm1',
          'version': version,
          'sheetStatus': status,
          'enteredBy': null,
          'submittedAt': null,
          'submittedBy': null,
          'lockedAt': lockedBy == null ? null : '2026-08-20T10:00:00.000Z',
          'lockedBy': lockedBy == null ? null : {'id': 'p9', 'displayName': lockedBy},
          'cancelledAt': null,
          'cancelledBy': null,
          'cancelReason': null,
        },
  'paper': {
    'id': 'p1',
    'examId': 'e1',
    'sectionId': 'sec1',
    'examDate': '2026-08-10',
    'maxMarks': 100,
    'passingMarks': 35,
  },
  'roster': [
    for (final student in const [asha, ravi, meera])
      {
        'studentEnrolmentId': student.enrolmentId,
        'studentId': 's-${student.enrolmentId}',
        'rollNumber': student.rollNumber,
        'firstName': student.name.split(' ').first,
        'lastName': student.name.contains(' ') ? student.name.split(' ').last : null,
      },
  ],
  'lines':
      lines ??
      [
        {'studentEnrolmentId': 'n1', 'isAbsent': false, 'obtainedMarks': 40, 'remarks': null},
        {'studentEnrolmentId': 'n2', 'isAbsent': true, 'obtainedMarks': null, 'remarks': null},
        {'studentEnrolmentId': 'n3', 'isAbsent': false, 'obtainedMarks': 87.5, 'remarks': null},
      ],
};
