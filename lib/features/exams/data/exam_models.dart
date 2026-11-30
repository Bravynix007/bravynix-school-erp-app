import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';

/// JSON → domain for EXM-01 to EXM-03. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class ExamModels {
  static Exam exam(Object? raw) {
    final json = jsonObject(raw);
    final code = (json['examType'] as num).toInt();
    return Exam(
      id: json['id'] as String,
      institutionId: json['institutionId'] as String,
      academicYearId: json['academicYearId'] as String,
      name: json['name'] as String,
      type: ExamType.of(code) ?? (throw FormatException('Unknown exam type', code)),
      startDate: json['startDate'] as String,
      endDate: json['endDate'] as String,
      datesheetPublishedAt: json['datesheetPublishedAt'] as String?,
      version: (json['version'] as num).toInt(),
    );
  }

  static List<Exam> exams(Object? raw) => [for (final item in jsonList(raw)) exam(item)];

  /// EXM-02: the year is the current one unless named.
  static Map<String, Object?> createBody(
    String institutionId, {
    required String name,
    required ExamType type,
    required String startDate,
    required String endDate,
    String? academicYearId,
  }) => {
    'institutionId': institutionId,
    'name': name,
    'examType': type.code,
    'startDate': startDate,
    'endDate': endDate,
    'academicYearId': ?academicYearId,
  };

  /// EXM-03: the four editable fields and the version that was read.
  static Map<String, Object?> updateBody(
    Exam exam, {
    required String name,
    required ExamType type,
    required String startDate,
    required String endDate,
  }) => {'version': exam.version, 'name': name, 'examType': type.code, 'startDate': startDate, 'endDate': endDate};
}
