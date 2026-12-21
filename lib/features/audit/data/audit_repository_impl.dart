import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_envelope.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/audit/data/audit_models.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_repository.dart';

class AuditRepositoryImpl implements AuditRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<AuditEntriesPage> entries(AuditFilter filter, {String? cursor}) async {
    final answer = await _api.request(
      APIEndpoint.auditLogs,
      query: {
        'institutionId': filter.institutionId,
        'from': filter.from,
        'to': filter.to,
        'cursor': cursor,
      },
      parse: AuditModels.entries,
    );
    final meta = answer.meta;
    return AuditEntriesPage(answer.data, nextCursor: meta is CursorPage && meta.hasMore ? meta.nextCursor : null);
  }
}
