import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';

/// One report as AI-05 and AI-06 send it.
Map<String, Object?> aiReportJson({
  String id = 'r1',
  int reason = 1,
  int status = 1,
  String? comment,
  String? answer = 'Paris is in Germany.',
  String? note,
}) => {
  'id': id,
  'createdAt': '2026-12-14T06:30:00.000Z',
  'version': 1,
  'institution': {'id': 'i1', 'name': 'Green Valley School'},
  'reason': reason,
  'comment': comment,
  'reportedAnswer': answer,
  'reportStatus': status,
  'resolutionNote': note,
  'statusChangedAt': status == 1 ? null : '2026-12-14T08:00:00.000Z',
  'chatPurgedAt': status == 3 ? '2026-12-14T08:00:00.000Z' : null,
};

AiReport aiReport({
  String id = 'r1',
  AiReportReason reason = AiReportReason.wrongAnswer,
  AiReportStatus status = AiReportStatus.fresh,
  String? comment,
  String? answer = 'Paris is in Germany.',
  String? note,
}) => AiReport(
  id: id,
  createdAt: DateTime.utc(2026, 12, 14, 6, 30),
  institutionName: 'Green Valley School',
  reason: reason,
  status: status,
  comment: comment,
  reportedAnswer: answer,
  resolutionNote: note,
  statusChangedAt: status == AiReportStatus.fresh ? null : DateTime.utc(2026, 12, 14, 8),
  chatPurgedAt: status == AiReportStatus.resolved ? DateTime.utc(2026, 12, 14, 8) : null,
);
