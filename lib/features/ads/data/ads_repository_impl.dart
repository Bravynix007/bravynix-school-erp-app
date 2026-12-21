import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/ads/data/ad_models.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/ads/domain/ads_repository.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';

class AdsRepositoryImpl implements AdsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<List<AdBanner>> banners({String? institutionId}) =>
      _api.data(APIEndpoint.adBanners, query: {'institutionId': institutionId}, parse: AdModels.banners);

  @override
  Future<AdBanner> create(AdBannerInput input, {required EventScope scope, String? institutionId}) => _api.data(
    APIEndpoint.adBanners,
    method: HttpMethod.post,
    body: AdModels.createBody(input, scope: scope, institutionId: institutionId),
    parse: AdModels.banner,
  );

  @override
  Future<AdBanner> change(AdBanner banner, AdBannerInput input) => _api.data(
    APIEndpoint.adBanner(banner.id),
    method: HttpMethod.patch,
    body: AdModels.changeBody(banner, input),
    parse: AdModels.banner,
  );

  @override
  Future<void> remove(String id) => _api.data(APIEndpoint.adBanner(id), method: HttpMethod.delete, parse: (_) {});
}
