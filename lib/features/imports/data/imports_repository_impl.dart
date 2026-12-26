import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/imports/data/import_models.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';

class ImportsRepositoryImpl implements ImportsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<String> template(ImportKind kind) => _api.text(switch (kind) {
    ImportKind.students => APIEndpoint.importsTemplatesStudents,
    ImportKind.staff => APIEndpoint.importsTemplatesStaff,
  });

  @override
  Future<String> start({
    required ImportKind kind,
    required String institutionId,
    required String fileId,
    required bool checkOnly,
    required String idempotencyKey,
    String? academicYearId,
  }) => _api.data(
    APIEndpoint.imports,
    method: HttpMethod.post,
    idempotencyKey: idempotencyKey,
    body: {
      'institutionId': institutionId,
      'importType': kind.code,
      'fileId': fileId,
      'academicYearId': ?academicYearId,
      'checkOnly': checkOnly,
    },
    parse: ImportModels.importId,
  );

  @override
  Future<BulkImport> status(String importId) => _api.data(APIEndpoint.bulkImport(importId), parse: ImportModels.run);
}
