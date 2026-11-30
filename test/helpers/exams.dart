import 'package:bravynix_school_erp/features/exams/domain/exam.dart';

const termOne = Exam(
  id: 'e1',
  institutionId: 'i1',
  academicYearId: 'y1',
  name: 'Term 1',
  type: ExamType.midTerm,
  startDate: '2026-08-10',
  endDate: '2026-08-14',
  version: 2,
);

const termTwo = Exam(
  id: 'e2',
  institutionId: 'i1',
  academicYearId: 'y1',
  name: 'Term 2',
  type: ExamType.finalExam,
  startDate: '2026-12-01',
  endDate: '2026-12-10',
  datesheetPublishedAt: '2026-11-20T09:00:00.000Z',
  version: 1,
);

/// Term 1 once its datesheet is out, as the server answers the publishing.
const termOneOut = Exam(
  id: 'e1',
  institutionId: 'i1',
  academicYearId: 'y1',
  name: 'Term 1',
  type: ExamType.midTerm,
  startDate: '2026-08-10',
  endDate: '2026-08-14',
  datesheetPublishedAt: '2026-08-01T09:00:00.000Z',
  version: 3,
);

/// Term 1 once its datesheet is out.
const termOnePublished = Exam(
  id: 'e1',
  institutionId: 'i1',
  academicYearId: 'y1',
  name: 'Term 1',
  type: ExamType.midTerm,
  startDate: '2026-08-10',
  endDate: '2026-08-14',
  datesheetPublishedAt: '2026-08-01T09:00:00.000Z',
  version: 3,
);

Map<String, Object?> examJson({
  String id = 'e1',
  String name = 'Term 1',
  int examType = 2,
  String startDate = '2026-08-10',
  String endDate = '2026-08-14',
  String? datesheetPublishedAt,
  int version = 2,
}) => {
  'id': id,
  'institutionId': 'i1',
  'academicYearId': 'y1',
  'name': name,
  'examType': examType,
  'startDate': startDate,
  'endDate': endDate,
  'datesheetPublishedAt': datesheetPublishedAt,
  'status': 1,
  'version': version,
  'createdBy': {'id': 'p1', 'displayName': 'A. Rao'},
};
