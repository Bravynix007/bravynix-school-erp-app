import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for what CHK-01 to CHK-09 refuse with: 404 for a checklist that is not the person's or is already gone; the rest
/// reads as everywhere else.
String checklistErrorText(AppLocalizations l10n, ApiFailure failure) =>
    apiErrorText(l10n, failure, notFound: l10n.errorChecklistNotFound);

/// What to say under the points of the form, or null when the refusal does not name them: none given, or too many.
String? checklistItemsError(AppLocalizations l10n, ApiFailure failure) {
  final error = failure.fieldError('items');
  if (error == null) return null;
  return error.code == 'TOO_MANY' ? l10n.checklistTooManyPoints : l10n.checklistNeedsPoint;
}

/// What to say under the title of the form, or null when the refusal does not name it.
String? checklistTitleError(AppLocalizations l10n, ApiFailure failure) => failureFieldText(l10n, failure, 'title');
