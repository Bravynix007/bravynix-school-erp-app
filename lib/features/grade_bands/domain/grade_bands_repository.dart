import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';

/// The grade bands of an Institution (GRD-01 to GRD-04). Methods throw [ApiFailure].
abstract class GradeBandsRepository {
  /// GRD-01: the active bands, the highest first.
  Future<List<GradeBand>> bands(String institutionId);

  /// GRD-02: 409 DUPLICATE on the name, 409 GRADE_BAND_OVERLAP when the range shares a percentage with another band,
  /// 400 OUT_OF_RANGE on the highest percentage when it is below the lowest.
  Future<GradeBand> create(
    String institutionId, {
    required String name,
    required double minPercentage,
    required double maxPercentage,
    double? gradePoint,
    String? description,
  });

  /// GRD-03: every field as the form holds it, with the version that was read; `null` clears the grade point and the
  /// description. 409 VERSION_CONFLICT when it changed meanwhile, and the refusals of [create].
  Future<GradeBand> update(
    GradeBand band, {
    required String name,
    required double minPercentage,
    required double maxPercentage,
    double? gradePoint,
    String? description,
  });

  /// GRD-04: deactivates the band; its name and range are free again. Results already published keep their grade.
  Future<void> deactivate(String id);
}
