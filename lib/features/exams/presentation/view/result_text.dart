import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Marks and percentages as people write them: 580, 87.5 and 92.34, never 580.0.
String plainNumber(double value) {
  final text = value.toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Copy for what EXM-19 to EXM-22 refuse with (API design 10.16): 409 ALREADY_PUBLISHED and INVALID_STATE (withdrawn
/// already), 422 NO_PAPERS, SHEETS_NOT_LOCKED and NO_GRADE_BANDS, and 404 for an exam or a section out of reach; the rest
/// reads as everywhere else.
String resultsErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'ALREADY_PUBLISHED' => l10n.errorResultsAlreadyPublished,
  'NO_PAPERS' => l10n.errorResultsNoPapers,
  'SHEETS_NOT_LOCKED' => l10n.errorResultsSheetsNotLocked,
  'NO_GRADE_BANDS' => l10n.errorResultsNoGradeBands,
  'INVALID_STATE' => l10n.errorResultsWithdrawn,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorResultsNotFound),
};

/// Where a paper's marks stand, for a paper that keeps the result from being published.
String openPaperStatus(AppLocalizations l10n, SheetStatus? status) => switch (status) {
  null || SheetStatus.cancelled => l10n.marksStatusNotStarted,
  SheetStatus.draft => l10n.marksStatusDraft,
  SheetStatus.submitted => l10n.marksStatusSubmitted,
  SheetStatus.locked => l10n.marksStatusLocked,
};

/// What stands in the way of publishing, in words; null for a blocker the page says by its own panel.
String? blockerText(AppLocalizations l10n, Blocker blocker) => switch (blocker.code) {
  BlockerCode.noPapers => l10n.resultsBlockerNoPapers,
  BlockerCode.noGradeBands => l10n.resultsBlockerNoGradeBands,
  BlockerCode.sheetsNotLocked => l10n.resultsBlockerSheets,
  BlockerCode.alreadyPublished => null,
};
