import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/classes/data/class_models.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/school_class.dart';

class ClassesRepositoryImpl implements ClassesRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<List<SchoolClass>> classes(String institutionId) =>
      _api.data(APIEndpoint.classes, query: {'institutionId': institutionId}, parse: ClassModels.classes);

  @override
  Future<SchoolClass> create(String institutionId, NewClass item, {String? displayName, String? code}) => _api.data(
    APIEndpoint.classes,
    method: HttpMethod.post,
    body: ClassModels.createBody(institutionId, item, displayName: displayName, code: code),
    parse: ClassModels.schoolClass,
  );

  @override
  Future<List<SchoolClass>> createMany(String institutionId, List<NewClass> items) => _api.data(
    APIEndpoint.classesBulk,
    method: HttpMethod.post,
    body: ClassModels.bulkBody(institutionId, items),
    parse: ClassModels.classes,
  );

  @override
  Future<SchoolClass> update(SchoolClass schoolClass, {required String displayName, String? code}) => _api.data(
    APIEndpoint.schoolClass(schoolClass.id),
    method: HttpMethod.patch,
    body: ClassModels.updateBody(schoolClass, displayName: displayName, code: code),
    parse: ClassModels.schoolClass,
  );

  @override
  Future<void> deactivate(String id) =>
      _api.data(APIEndpoint.schoolClass(id), method: HttpMethod.delete, parse: (_) {});
}
