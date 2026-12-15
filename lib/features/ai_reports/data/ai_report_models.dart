import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';

/// JSON → domain for AI-05 and AI-06. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class AiReportModels {
  static AiReport report(Object? raw) {
    final json = jsonObject(raw);
    final institution = jsonObject(json['institution']);
    final reason = json['reason'];
    return AiReport(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      institutionName: institution['name'] as String,
      // A reason the app does not know reads as Other, which says the least.
      reason: AiReportReason.values.firstWhere((r) => r.code == reason, orElse: () => AiReportReason.other),
      // A status the app does not know reads as New, so the report is not taken for closed.
      status: AiReportStatus.fromCode(json['reportStatus']) ?? AiReportStatus.fresh,
      comment: json['comment'] as String?,
      reportedAnswer: json['reportedAnswer'] as String?,
      resolutionNote: json['resolutionNote'] as String?,
      statusChangedAt: _instant(json['statusChangedAt']),
      chatPurgedAt: _instant(json['chatPurgedAt']),
    );
  }

  static List<AiReport> reports(Object? raw) => [for (final item in jsonList(raw)) report(item)];

  static DateTime? _instant(Object? raw) => raw is String ? DateTime.parse(raw) : null;
}
