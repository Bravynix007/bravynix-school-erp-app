import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for what ANN-01 and ANN-02 refuse with beyond the common codes (API design 10.23): 403 AUDIENCE_NOT_ALLOWED, and
/// 404 for an Institution, section, student or colleague the sender does not reach. The rest reads as everywhere else.
String sendErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'AUDIENCE_NOT_ALLOWED' => l10n.errorAudienceNotAllowed,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorSendNotFound),
};

/// What to say under [field], or null when the refusal does not name it.
String? sendFieldError(AppLocalizations l10n, ApiFailure failure, String field) {
  final error = failure.fieldError(field);
  return error == null ? null : fieldErrorText(l10n, error);
}
