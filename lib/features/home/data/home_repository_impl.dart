import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/home/data/home_models.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/domain/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<HomeOverview> overview(HomeScope scope) async {
    final answer = await _api.request(
      APIEndpoint.home,
      query: switch (scope) {
        InstitutionHome(:final institutionId) => {'institutionId': institutionId},
        ChildHome(:final studentId) => {'studentId': studentId},
      },
      parse: jsonObject,
    );
    // The names of the failed cards come with `meta`, which is read after `data`, so the cards are read here; an answer
    // that does not match its model is a failure like any other, not a crash.
    try {
      return HomeModels.overview(answer.data, failedCards: HomeModels.failedCards(answer.metaFields['failedCards']));
    } on Object {
      throw ApiFailure.unexpected(answer.statusCode, requestId: answer.requestId);
    }
  }
}
