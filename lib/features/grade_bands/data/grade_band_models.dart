import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';

/// JSON → domain for GRD-01 to GRD-03. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class GradeBandModels {
  static GradeBand band(Object? raw) {
    final json = jsonObject(raw);
    return GradeBand(
      id: json['id'] as String,
      institutionId: json['institutionId'] as String,
      name: json['name'] as String,
      minPercentage: (json['minPercentage'] as num).toDouble(),
      maxPercentage: (json['maxPercentage'] as num).toDouble(),
      gradePoint: (json['gradePoint'] as num?)?.toDouble(),
      description: json['description'] as String?,
      version: (json['version'] as num).toInt(),
    );
  }

  static List<GradeBand> bands(Object? raw) => [for (final item in jsonList(raw)) band(item)];

  /// GRD-02: a band without a grade point or a description sends none.
  static Map<String, Object?> createBody(
    String institutionId, {
    required String name,
    required double minPercentage,
    required double maxPercentage,
    double? gradePoint,
    String? description,
  }) => {
    'institutionId': institutionId,
    'name': name,
    'minPercentage': minPercentage,
    'maxPercentage': maxPercentage,
    'gradePoint': ?gradePoint,
    'description': ?description,
  };

  /// GRD-03: every field and the version that was read; `null` clears the grade point and the description.
  static Map<String, Object?> updateBody(
    GradeBand band, {
    required String name,
    required double minPercentage,
    required double maxPercentage,
    double? gradePoint,
    String? description,
  }) => {
    'version': band.version,
    'name': name,
    'minPercentage': minPercentage,
    'maxPercentage': maxPercentage,
    'gradePoint': gradePoint,
    'description': description,
  };
}
