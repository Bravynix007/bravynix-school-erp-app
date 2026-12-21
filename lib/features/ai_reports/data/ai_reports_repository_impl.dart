import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_envelope.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/ai_reports/data/ai_report_models.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_reports_repository.dart';

class AiReportsRepositoryImpl implements AiReportsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<AiReportsBatch> reports({AiReportStatus? status, String? cursor}) async {
    final answer = await _api.request(
      APIEndpoint.aiReports,
      query: {'reportStatus': status?.code, 'cursor': cursor},
      parse: AiReportModels.reports,
    );
    final meta = answer.meta;
    return AiReportsBatch(answer.data, nextCursor: meta is CursorPage && meta.hasMore ? meta.nextCursor : null);
  }

  @override
  Future<AiReport> report(String id) => _api.data(APIEndpoint.aiReport(id), parse: AiReportModels.report);
}
