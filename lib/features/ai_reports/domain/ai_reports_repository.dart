import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';

abstract interface class AiReportsRepository {
  /// AI-05: a page of the reports of the person's schools, newest first, narrowed to [status] when given. [cursor] is
  /// the one the page before answered, and goes with the same [status]. Throws an `ApiFailure`: 403 for a role that
  /// reads none, 400 `CURSOR_INVALID` for a cursor read with another filter.
  Future<AiReportsBatch> reports({AiReportStatus? status, String? cursor});

  /// AI-06: one report. Throws an `ApiFailure`: 404 for a report outside the person's schools.
  Future<AiReport> report(String id);
}
