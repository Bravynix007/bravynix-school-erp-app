import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for what ADM-01 to ADM-07 refuse with beyond the common codes: 404 for an enquiry that is gone or out of reach,
/// 409 ENQUIRY_ALREADY_CONVERTED once it became a student, 422 ENQUIRY_NOT_ADMITTED when Convert is asked of one that is
/// not, and 422 YEAR_NOT_ACTIVE when the Institution has no current
/// year to add one in; the rest reads as everywhere else.
String enquiryErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'ENQUIRY_ALREADY_CONVERTED' => l10n.errorEnquiryAlreadyConverted,
  'ENQUIRY_NOT_ADMITTED' => l10n.errorStudentEnquiryNotAdmitted,
  'YEAR_NOT_ACTIVE' => l10n.errorEnquiryYearNotActive,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorEnquiryNotFound),
};

/// What to say under [field] for a refusal that names it: a follow-up date in the past, or something chosen that is no
/// longer active; the rest keep the server's words.
String? enquiryFieldError(AppLocalizations l10n, ApiFailure failure, String field) {
  final error = failure.fieldError(field);
  if (error == null) return null;
  return switch ((field, error.code)) {
    ('followUpDate', 'OUT_OF_RANGE') => l10n.errorEnquiryFollowUpPast,
    (_, 'REFERENCE_INACTIVE') => l10n.errorReferenceInactive,
    _ => fieldErrorText(l10n, error),
  };
}
