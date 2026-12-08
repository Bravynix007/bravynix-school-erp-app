import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for what NOTE-01 to NOTE-04 refuse with: 404 for a note that is not the person's or is already gone; the rest
/// reads as everywhere else.
String noteErrorText(AppLocalizations l10n, ApiFailure failure) =>
    apiErrorText(l10n, failure, notFound: l10n.errorNoteNotFound);

/// What to say under [field], or null when the refusal does not name it.
String? noteFieldError(AppLocalizations l10n, ApiFailure failure, String field) {
  final error = failure.fieldError(field);
  return error == null ? null : fieldErrorText(l10n, error);
}
