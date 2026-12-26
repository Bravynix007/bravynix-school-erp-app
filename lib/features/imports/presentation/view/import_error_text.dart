import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for the codes IMP-02 adds (API design 10.8): 422 FILE_NOT_READY and YEAR_NOT_ACTIVE, 409
/// IMPORT_ALREADY_RUNNING, and 404 for a file or year that is not found. The rest reads as everywhere else.
String importErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'FILE_NOT_READY' => l10n.errorImportFileNotReady,
  'IMPORT_ALREADY_RUNNING' => l10n.errorImportAlreadyRunning,
  'YEAR_NOT_ACTIVE' => l10n.errorStudentYearNotActive,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorImportNotFound),
};

/// Copy for a look at a running import (IMP-03): the same as [importErrorText], except that a 404 means the import
/// itself is gone (runs are removed 7 days after they finish), not a file or year.
String importStatusErrorText(AppLocalizations l10n, ApiFailure failure) =>
    failure.code == 'NOT_FOUND' ? l10n.errorImportRunGone : importErrorText(l10n, failure);

/// Why a run that read no row stopped (API design 10.8): the codes of a failed import.
String importFailureText(AppLocalizations l10n, String code) => switch (code) {
  'CSV_HEADER_INVALID' => l10n.errorImportHeaderInvalid,
  'CSV_TOO_LARGE' => l10n.errorImportTooLarge,
  'CSV_UNREADABLE' => l10n.errorImportUnreadable,
  _ => l10n.errorImportFailed,
};
