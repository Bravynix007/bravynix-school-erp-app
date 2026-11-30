import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for what EXM-23 refuses with (API design 10.16): 422 CURRENT_YEAR_REQUIRED when the Institution has no current
/// year, 403 NOT_ASSIGNED for a teacher outside the student's sections, 403 CHILD_ACCESS_BLOCKED for a blocked child,
/// and 404 for a student or year out of reach; the rest reads as everywhere else.
String studentResultsErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'CURRENT_YEAR_REQUIRED' => l10n.errorStudentResultsNoYear,
  'NOT_ASSIGNED' => l10n.errorStudentResultsNotAssigned,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorStudentResultsNotFound),
};
