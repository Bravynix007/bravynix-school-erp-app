import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';

/// JSON → domain for EXM-19 and EXM-20. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class ResultModels {
  static SheetStatus? _status(Object? code) => code == null ? null : SheetStatus.fromCode((code as num).toInt());

  static ResultPaper _paper(Object? raw) {
    final json = jsonObject(raw);
    return ResultPaper(
      id: json['id'] as String,
      subjectName: jsonObject(json['subject'])['name'] as String,
      maxMarks: (json['maxMarks'] as num).toInt(),
      passingMarks: (json['passingMarks'] as num).toInt(),
      sheetStatus: _status(json['sheetStatus']),
    );
  }

  static ResultStudent _student(Object? raw) {
    final json = jsonObject(raw);
    return ResultStudent(
      studentId: json['studentId'] as String,
      rollNumber: json['rollNumber'] as String,
      name: [json['firstName'] as String, json['lastName'] as String?].nonNulls.join(' '),
      totalObtained: (json['totalObtained'] as num).toDouble(),
      totalMax: (json['totalMax'] as num).toDouble(),
      percentage: (json['percentage'] as num?)?.toDouble(),
      gradeName: json['gradeName'] as String?,
      isPassed: json['isPassed'] as bool?,
    );
  }

  static SectionResult result(Object? raw) {
    final json = jsonObject(raw);
    return SectionResult(
      sectionId: json['sectionId'] as String,
      papers: [for (final paper in jsonList(json['papers'])) _paper(paper)],
      students: [for (final student in jsonList(json['students'])) _student(student)],
    );
  }

  static Blocker? _blocker(Object? raw) {
    final json = jsonObject(raw);
    final code = BlockerCode.of(json['code'] as String);
    // A blocker this app does not know still stops a publish, so it is not dropped silently: the server's refusal speaks.
    if (code == null) return null;
    return Blocker(
      code,
      papers: [
        for (final paper in jsonList(json['papers'] ?? const <Object?>[]))
          OpenPaper(
            subjectName: jsonObject(jsonObject(paper)['subject'])['name'] as String,
            sheetStatus: _status(jsonObject(paper)['sheetStatus']),
          ),
      ],
    );
  }

  static PublishPreview preview(Object? raw) {
    final json = jsonObject(raw);
    final publication = json['publication'];
    return PublishPreview(
      totalStudents: (json['totalStudents'] as num).toInt(),
      passedStudents: (json['passedStudents'] as num).toInt(),
      classAveragePercentage: (json['classAveragePercentage'] as num?)?.toDouble(),
      publication: publication == null
          ? null
          : Publication(
              id: jsonObject(publication)['id'] as String,
              publishedAt: jsonObject(publication)['publishedAt'] as String,
            ),
      blockers: [for (final blocker in jsonList(json['blockers'])) ?_blocker(blocker)],
    );
  }
}
