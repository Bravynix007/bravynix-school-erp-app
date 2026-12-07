import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_form.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for the codes FEE-01 to FEE-06 add (API design 10.17, 10.18): 409 FEE_STRUCTURE_EXISTS, DUPLICATE_CATEGORY and
/// FEE_STRUCTURE_IN_USE; 422 SECTION_NOT_IN_CLASS, INSTALMENT_DATE_OUTSIDE_YEAR, INSTALMENT_DATES_NOT_ASCENDING,
/// WOULD_OVERPAY, REFERENCE_INACTIVE (a closed year, a deactivated class) and CURRENT_YEAR_REQUIRED; and 404 for an
/// Institution, class, section, year or structure that is not found. CONFIRMATION_REQUIRED is not worded: the form asks
/// the person instead. The rest reads as everywhere else.
String feeErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'FEE_STRUCTURE_EXISTS' => l10n.errorFeeStructureExists,
  'DUPLICATE_CATEGORY' => l10n.errorFeeDuplicateCategory,
  'FEE_STRUCTURE_IN_USE' => l10n.errorFeeStructureInUse,
  'SECTION_NOT_IN_CLASS' => l10n.errorSectionNotInClass,
  'INSTALMENT_DATE_OUTSIDE_YEAR' => l10n.errorFeeInstalmentOutsideYear,
  'INSTALMENT_DATES_NOT_ASCENDING' => l10n.errorFeeInstalmentsNotAscending,
  'WOULD_OVERPAY' => l10n.errorFeeWouldOverpay,
  'REFERENCE_INACTIVE' => l10n.errorReferenceInactive,
  'CURRENT_YEAR_REQUIRED' => l10n.errorCurrentYearRequired,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorFeeNotFound),
};

/// What a field of the form says is wrong with it.
String feeProblemText(AppLocalizations l10n, String field, FeeFieldProblem problem) => switch (problem) {
  FeeFieldProblem.required => switch (field) {
    'academicYearId' => l10n.feesProblemYear,
    'classId' => l10n.feesProblemClass,
    'sectionId' => l10n.feesProblemSection,
    _ when field.endsWith('.categoryName') => l10n.feesProblemName,
    _ => l10n.feesProblemDate,
  },
  FeeFieldProblem.invalidAmount => l10n.feesProblemAmount,
  FeeFieldProblem.invalidDiscount => l10n.feesProblemDiscount,
  FeeFieldProblem.duplicateName => l10n.feesProblemDuplicate,
  FeeFieldProblem.notAscending => l10n.feesProblemNotAscending,
  FeeFieldProblem.outsideYear => l10n.feesProblemOutsideYear,
};

/// The fields a refusal of the form names, read as the problems the form finds itself, so each shows under its own
/// field. Fields the form does not show are left out ([ApiFailure.namesOnly] says whether any were).
FeeFormProblems feeProblemsOf(ApiFailure failure) {
  final problems = <String, FeeFieldProblem>{};
  for (final error in failure.fieldErrors) {
    final field = error.field;
    final problem = switch (field) {
      'academicYearId' || 'classId' || 'sectionId' => FeeFieldProblem.required,
      _ when field.endsWith('.categoryName') => FeeFieldProblem.required,
      _ when field.endsWith('.amount') => FeeFieldProblem.invalidAmount,
      _ when field.endsWith('.discountAmount') => FeeFieldProblem.invalidDiscount,
      _ when field.endsWith('.dueDate') => FeeFieldProblem.required,
      _ => null,
    };
    if (problem != null) problems[field] = problem;
  }
  return problems;
}

/// The fields a refusal can name that the form shows (anything else is said above the form).
bool feeFieldsShown(ApiFailure failure) =>
    failure.fieldErrors.isNotEmpty && feeProblemsOf(failure).length == failure.fieldErrors.length;

/// Copy for a student's Fees tab and its receipts (FEE-07, FEE-15): 403 for a teacher, 403 `CHILD_ACCESS_BLOCKED` and 423
/// `SECTION_BLOCKED` for a blocked child, 404 for a student, year or receipt the caller does not reach, and 409
/// `FILE_NOT_READY` while the receipt's PDF is made. The rest reads as everywhere else.
String studentFeesErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'FILE_NOT_READY' => l10n.errorFeeReceiptNotReady,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorFeeStudentNotFound),
};

/// Copy for the codes FEE-08 to FEE-11 add (API design 10.19): 422 `DISCOUNT_EXCEEDS_TOTAL`, `INSTALMENTS_DONT_ADD_UP`,
/// `WOULD_OVERPAY` and `REFERENCE_INACTIVE` (a closed year's fees are not changed); 409 `VERSION_CONFLICT` is not worded
/// here, as the sheet closes and the tab says it read the fees again. The rest reads as for the tab.
String feeAdjustErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'DISCOUNT_EXCEEDS_TOTAL' => l10n.errorFeeDiscountExceedsTotal,
  'INSTALMENTS_DONT_ADD_UP' => l10n.errorFeeInstalmentsDontAdd,
  'WOULD_OVERPAY' => l10n.errorFeeAccountWouldOverpay,
  'REFERENCE_INACTIVE' => l10n.errorFeeYearClosed,
  _ => studentFeesErrorText(l10n, failure),
};

/// Copy for the codes FEE-12 and FEE-14 add (API design 10.20, 10.21): 422 `AMOUNT_EXCEEDS_BALANCE`, `ACCOUNT_CLOSED`,
/// `DATE_IN_FUTURE`, `DATE_OUTSIDE_CURRENT_YEAR` and `IDEMPOTENCY_KEY_REUSED`; 400 `INVALID_VALUE` (the proof file) and
/// `IDEMPOTENCY_KEY_REQUIRED`; 409 `IDEMPOTENCY_IN_PROGRESS` and `ALREADY_CANCELLED`. The rest reads as for the tab.
String feePaymentErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'AMOUNT_EXCEEDS_BALANCE' => l10n.errorFeeAmountExceedsBalance,
  'ACCOUNT_CLOSED' => l10n.errorFeeAccountClosed,
  'DATE_IN_FUTURE' => l10n.errorFeeDateInFuture,
  'DATE_OUTSIDE_CURRENT_YEAR' => l10n.errorFeeDateBeforeYear,
  'INVALID_VALUE' => l10n.errorFeeProofInvalid,
  'IDEMPOTENCY_KEY_REUSED' => l10n.errorFeeKeyReused,
  'IDEMPOTENCY_KEY_REQUIRED' => l10n.errorFeeKeyRequired,
  'IDEMPOTENCY_IN_PROGRESS' => l10n.errorFeePaymentInProgress,
  'ALREADY_CANCELLED' => l10n.errorFeeAlreadyCancelled,
  _ => studentFeesErrorText(l10n, failure),
};

/// What a field of the Record payment sheet says is wrong with it.
String feePaymentProblemText(AppLocalizations l10n, FeePaymentProblem problem) => switch (problem) {
  FeePaymentProblem.invalidAmount => l10n.feesProblemAmount,
  FeePaymentProblem.exceedsBalance => l10n.feesProblemExceedsBalance,
  FeePaymentProblem.futureDate => l10n.feesProblemFutureDate,
  FeePaymentProblem.referenceRequired => l10n.feesProblemReference,
};

/// The refusals of FEE-12 that belong to a field of the sheet, so each shows under its own field; any other refusal is
/// said above the form ([feePaymentFieldShown] says whether this one was).
Map<FeePaymentField, FeePaymentProblem> feePaymentProblemsOf(ApiFailure failure) => {
  if (failure.code == 'AMOUNT_EXCEEDS_BALANCE') FeePaymentField.amount: FeePaymentProblem.exceedsBalance,
  if (failure.code == 'DATE_IN_FUTURE') FeePaymentField.paidDate: FeePaymentProblem.futureDate,
  for (final error in failure.fieldErrors)
    if (error.field == 'amount')
      FeePaymentField.amount: FeePaymentProblem.invalidAmount
    else if (error.field == 'referenceNo')
      FeePaymentField.reference: FeePaymentProblem.referenceRequired,
};

/// Whether every part of the refusal is shown under a field of the sheet.
bool feePaymentFieldShown(ApiFailure failure) =>
    feePaymentProblemsOf(failure).isNotEmpty &&
    (failure.fieldErrors.isEmpty || failure.fieldErrors.every((e) => e.field == 'amount' || e.field == 'referenceNo'));
