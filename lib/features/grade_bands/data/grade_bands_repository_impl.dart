import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/grade_bands/data/grade_band_models.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_bands_repository.dart';

class GradeBandsRepositoryImpl implements GradeBandsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<List<GradeBand>> bands(String institutionId) =>
      _api.data(APIEndpoint.gradeBands, query: {'institutionId': institutionId}, parse: GradeBandModels.bands);

  @override
  Future<GradeBand> create(
    String institutionId, {
    required String name,
    required double minPercentage,
    required double maxPercentage,
    double? gradePoint,
    String? description,
  }) => _api.data(
    APIEndpoint.gradeBands,
    method: HttpMethod.post,
    body: GradeBandModels.createBody(
      institutionId,
      name: name,
      minPercentage: minPercentage,
      maxPercentage: maxPercentage,
      gradePoint: gradePoint,
      description: description,
    ),
    parse: GradeBandModels.band,
  );

  @override
  Future<GradeBand> update(
    GradeBand band, {
    required String name,
    required double minPercentage,
    required double maxPercentage,
    double? gradePoint,
    String? description,
  }) => _api.data(
    APIEndpoint.gradeBand(band.id),
    method: HttpMethod.patch,
    body: GradeBandModels.updateBody(
      band,
      name: name,
      minPercentage: minPercentage,
      maxPercentage: maxPercentage,
      gradePoint: gradePoint,
      description: description,
    ),
    parse: GradeBandModels.band,
  );

  @override
  Future<void> deactivate(String id) => _api.data(APIEndpoint.gradeBand(id), method: HttpMethod.delete, parse: (_) {});
}
