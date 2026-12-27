import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// What to say under [field] of the "Fee receipt" screen for a refusal that names it (FEE-17, FEE-18), or null when it
/// does not: an address with characters a receipt cannot print, and a phone number that is not one it prints.
String? feeReceiptFieldError(AppLocalizations l10n, ApiFailure failure, String field) {
  final error = failure.fieldError(field);
  if (error == null) return null;
  return switch ((field, error.code)) {
    ('address', 'INVALID_VALUE') => l10n.errorFeeReceiptAddress,
    ('phone', 'INVALID_FORMAT') => l10n.errorFeeReceiptPhone,
    _ => fieldErrorText(l10n, error),
  };
}
