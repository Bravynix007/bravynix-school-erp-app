import 'package:equatable/equatable.dart';

/// One grade of an Institution (API design 9.4): a range of percentages, both ends included, and the grade it gives.
/// Bands belong to the Institution and not to an academic year.
class GradeBand extends Equatable {
  const new({
    required this.id,
    required this.institutionId,
    required this.name,
    required this.minPercentage,
    required this.maxPercentage,
    required this.version,
    this.gradePoint,
    this.description,
  });

  final String id;
  final String institutionId;

  /// 1 to 20 characters, unique among the Institution's active bands whatever the letter case.
  final String name;

  /// 0 to 100 with two decimals at most; a percentage at either end is in the band.
  final double minPercentage;
  final double maxPercentage;

  /// 0 to 10, when the school gives one.
  final double? gradePoint;

  /// What the grade says in words ("Outstanding"), 1 to 100 characters, when the school gives one.
  final String? description;

  /// What a change must send back, so one made meanwhile is told apart (409 VERSION_CONFLICT).
  final int version;

  @override
  List<Object?> get props => [id, institutionId, name, minPercentage, maxPercentage, gradePoint, description, version];
}
