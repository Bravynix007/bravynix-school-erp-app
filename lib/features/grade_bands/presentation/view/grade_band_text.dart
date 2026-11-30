import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// A percentage or a grade point as a person writes it: "90", "90.5", "90.99".
String gradeNumberText(double value) => value == value.truncateToDouble() ? value.toInt().toString() : '$value';

/// Copy for the codes GRD-01 to GRD-04 add (API design 9.4): 409 DUPLICATE (the name), GRADE_BAND_OVERLAP, and 404 for a
/// band outside the caller's scope or already deactivated; the rest reads as everywhere else.
String gradeBandErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'DUPLICATE' => l10n.errorGradeBandDuplicate,
  'GRADE_BAND_OVERLAP' => l10n.errorGradeBandOverlap,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorGradeBandNotFound),
};

/// What to say under [field] for a refusal that names it, or null when it does not. The name taken and the overlap are
/// said in the app's words, and so is `OUT_OF_RANGE` on a percentage or the grade point, which the form also finds for
/// itself; the rest (`INVALID_FORMAT`) keep the words the server gave.
String? gradeBandFieldError(AppLocalizations l10n, ApiFailure failure, String field) {
  final error = failure.fieldError(field);
  if (error == null) return null;
  return switch ((field, error.code)) {
    (_, 'DUPLICATE') => l10n.errorGradeBandDuplicate,
    (_, 'GRADE_BAND_OVERLAP') => l10n.errorGradeBandOverlap,
    ('minPercentage', 'OUT_OF_RANGE') => l10n.errorGradeBandMinRange,
    ('maxPercentage', 'OUT_OF_RANGE') => l10n.errorGradeBandMaxRange,
    ('gradePoint', 'OUT_OF_RANGE') => l10n.errorGradeBandPointRange,
    _ => fieldErrorText(l10n, error),
  };
}
