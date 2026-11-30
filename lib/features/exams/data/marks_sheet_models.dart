import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';

/// JSON → domain for EXM-11 to EXM-13. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class MarksSheetModels {
  static SheetInfo? _info(Object? raw) {
    if (raw == null) return null;
    final json = jsonObject(raw);
    final lockedBy = json['lockedBy'];
    return SheetInfo(
      id: json['id'] as String,
      version: (json['version'] as num).toInt(),
      status: SheetStatus.fromCode((json['sheetStatus'] as num).toInt()),
      lockedBy: lockedBy == null ? null : jsonObject(lockedBy)['displayName'] as String,
    );
  }

  static RosterStudent _student(Object? raw) {
    final json = jsonObject(raw);
    return RosterStudent(
      enrolmentId: json['studentEnrolmentId'] as String,
      rollNumber: json['rollNumber'] as String,
      name: [json['firstName'] as String, json['lastName'] as String?].nonNulls.join(' '),
    );
  }

  static MarkLine _line(Object? raw) {
    final json = jsonObject(raw);
    return MarkLine(
      enrolmentId: json['studentEnrolmentId'] as String,
      isAbsent: json['isAbsent'] as bool,
      marks: (json['obtainedMarks'] as num?)?.toDouble(),
      remarks: json['remarks'] as String?,
    );
  }

  static MarksSheet sheet(Object? raw) {
    final json = jsonObject(raw);
    final paper = jsonObject(json['paper']);
    return MarksSheet(
      info: _info(json['sheet']),
      paper: SheetPaper(
        id: paper['id'] as String,
        maxMarks: (paper['maxMarks'] as num).toInt(),
        passingMarks: (paper['passingMarks'] as num).toInt(),
      ),
      roster: [for (final student in jsonList(json['roster'])) _student(student)],
      lines: [for (final line in jsonList(json['lines'])) _line(line)],
    );
  }

  /// EXM-12: every line is sent whole, and the version only after the first save.
  static Map<String, Object?> saveBody(List<MarkLine> lines, int? version) => {
    'version': ?version,
    'lines': [
      for (final line in lines)
        {
          'studentEnrolmentId': line.enrolmentId,
          'isAbsent': line.isAbsent,
          'obtainedMarks': line.marks,
          'remarks': line.remarks,
        },
    ],
  };
}
