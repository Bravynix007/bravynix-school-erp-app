import 'package:equatable/equatable.dart';

/// The kind of an exam (API design 10.4, EXM-02): the codes the API sends.
enum ExamType {
  unitTest(1),
  midTerm(2),
  finalExam(3),
  quarterly(4),
  halfYearly(5),
  annual(6);

  new(this.code);

  final int code;

  /// The type the API's [code] stands for, or null for one this app does not know.
  static ExamType? of(int code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }
}

/// One exam name of an Institution's academic year (API design 10.4, EXM-01): "Term 1", with its kind and the days it
/// runs. The papers of it, by section, are the datesheet. Dates are school days, `YYYY-MM-DD`.
class Exam extends Equatable {
  const new({
    required this.id,
    required this.institutionId,
    required this.academicYearId,
    required this.name,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.version,
    this.datesheetPublishedAt,
  });

  final String id;
  final String institutionId;
  final String academicYearId;

  /// 1 to 100 characters, unique among the year's active exams whatever the letter case.
  final String name;
  final ExamType type;
  final String startDate;
  final String endDate;

  /// When the datesheet was published to parents and teachers, as the API wrote it; null until it is.
  final String? datesheetPublishedAt;

  /// What a change must send back, so one made meanwhile is told apart (409 VERSION_CONFLICT).
  final int version;

  @override
  List<Object?> get props => [
    id,
    institutionId,
    academicYearId,
    name,
    type,
    startDate,
    endDate,
    datesheetPublishedAt,
    version,
  ];
}
