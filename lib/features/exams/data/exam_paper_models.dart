import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';

/// JSON → domain for EXM-05 to EXM-07. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class ExamPaperModels {
  static PaperStaff? _staff(Object? raw) {
    if (raw == null) return null;
    final json = jsonObject(raw);
    return PaperStaff(id: json['id'] as String, name: json['displayName'] as String);
  }

  static ExamPaper paper(Object? raw) {
    final json = jsonObject(raw);
    final subject = jsonObject(json['subject']);
    return ExamPaper(
      id: json['id'] as String,
      examId: json['examId'] as String,
      sectionId: json['sectionId'] as String,
      sectionName: json['sectionName'] as String?,
      className: json['className'] as String?,
      subjectId: subject['id'] as String,
      subjectName: subject['name'] as String,
      examDate: json['examDate'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      roomName: json['roomName'] as String?,
      maxMarks: (json['maxMarks'] as num).toInt(),
      passingMarks: (json['passingMarks'] as num).toInt(),
      subjectTeacher: _staff(json['subjectTeacher']),
      invigilator: _staff(json['invigilator']),
      version: (json['version'] as num).toInt(),
    );
  }

  static List<ExamPaper> papers(Object? raw) => [for (final item in jsonList(raw)) paper(item)];

  static MyPaper myPaper(Object? raw) {
    final json = jsonObject(raw);
    return MyPaper(
      paper: paper(json),
      examName: jsonObject(json['exam'])['name'] as String,
      duties: [
        for (final duty in jsonList(json['duties']))
          switch (duty) {
            'subjectTeacher' => PaperDuty.marks,
            'invigilator' => PaperDuty.invigilate,
            _ => null,
          },
      ].nonNulls.toList(),
    );
  }

  static List<MyPaper> myPapers(Object? raw) => [for (final item in jsonList(raw)) myPaper(item)];

  /// EXM-06: what is not filled in is left out, and the API's defaults apply.
  static Map<String, Object?> addBody({
    required String sectionId,
    required String subjectId,
    required PaperDetails details,
  }) => {
    'sectionId': sectionId,
    'subjectId': subjectId,
    'examDate': details.examDate,
    'startTime': details.startTime,
    'endTime': details.endTime,
    'maxMarks': details.maxMarks,
    'passingMarks': details.passingMarks,
    'roomName': ?details.roomName,
    'subjectTeacherStaffMemberId': ?details.subjectTeacherId,
    'invigilatorStaffMemberId': ?details.invigilatorId,
  };

  /// EXM-07: the room, the teacher and the invigilator are sent as `null` to clear them.
  static Map<String, Object?> changeBody(ExamPaper paper, PaperDetails details) => {
    'version': paper.version,
    'examDate': details.examDate,
    'startTime': details.startTime,
    'endTime': details.endTime,
    'maxMarks': details.maxMarks,
    'passingMarks': details.passingMarks,
    'roomName': details.roomName,
    'subjectTeacherStaffMemberId': details.subjectTeacherId,
    'invigilatorStaffMemberId': details.invigilatorId,
  };
}
