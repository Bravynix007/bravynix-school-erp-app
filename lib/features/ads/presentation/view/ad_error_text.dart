import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for what ADS-01 to ADS-04 refuse with beyond the common codes: 403 SCOPE_NOT_ALLOWED (an Admin and a banner of the
/// whole Society), 422 FILE_NOT_READY (the picture was removed before the banner was saved), and 404 for a banner that is
/// already gone; the rest reads as everywhere else.
String adErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'SCOPE_NOT_ALLOWED' => l10n.errorAdScopeNotAllowed,
  'FILE_NOT_READY' => l10n.errorFileNotArrived,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorAdNotFound),
};

/// What to say under [field] for a refusal that names it, or null when it does not: an end before the start, an address
/// that is not https, a missing or unusable picture; the rest keep the server's words.
String? adFieldError(AppLocalizations l10n, ApiFailure failure, String field) {
  final error = failure.fieldError(field);
  if (error == null) return null;
  return switch ((field, error.code)) {
    ('endDate', 'OUT_OF_RANGE') => l10n.errorAdEndBeforeStart,
    ('linkUrl' || 'url', 'INVALID_URL' || 'INVALID_FORMAT') => l10n.errorAdUrlInvalid,
    ('imageFileId', FieldError.requiredCode) => l10n.errorAdPictureRequired,
    ('imageFileId', 'INVALID_VALUE') => l10n.errorAdPictureInvalid,
    (_, 'REFERENCE_INACTIVE') => l10n.errorReferenceInactive,
    _ => fieldErrorText(l10n, error),
  };
}

/// Copy for what copying a picture from an address (FIL-04) refuses with: an address that is not allowed, or that could
/// not be read as a picture; the rest reads as for an upload.
String adImportErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'URL_NOT_ALLOWED' => l10n.errorAdUrlNotAllowed,
  'URL_FETCH_FAILED' => l10n.errorAdUrlFetchFailed,
  _ => fileErrorText(l10n, failure),
};
