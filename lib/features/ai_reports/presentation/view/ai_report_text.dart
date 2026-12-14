import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

String aiReportStatusText(AppLocalizations l10n, AiReportStatus status) => switch (status) {
  AiReportStatus.fresh => l10n.aiReportStatusNew,
  AiReportStatus.inReview => l10n.aiReportStatusInReview,
  AiReportStatus.resolved => l10n.aiReportStatusResolved,
};

/// New is waiting for BravyNix, In review is being looked at, Resolved is closed (the colours of the console).
StatusTone aiReportStatusTone(AiReportStatus status) => switch (status) {
  AiReportStatus.fresh => StatusTone.info,
  AiReportStatus.inReview => StatusTone.warning,
  AiReportStatus.resolved => StatusTone.success,
};

String aiReportReasonText(AppLocalizations l10n, AiReportReason reason) => switch (reason) {
  AiReportReason.wrongAnswer => l10n.aiReportWrong,
  AiReportReason.unsafe => l10n.aiReportUnsafe,
  AiReportReason.other => l10n.aiReportOther,
};
