import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/language/domain/language_repository.dart';

class LanguageRepositoryImpl implements LanguageRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<void> save(String language) => _api.data<void>(
    APIEndpoint.me,
    method: HttpMethod.patch,
    body: {'preferredLanguage': language},
    parse: (_) {},
  );
}
