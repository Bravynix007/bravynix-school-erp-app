import 'dart:ui';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_form.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  String text(int status, String code) =>
      feeErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));

  test("says in the app's own words what each refusal of the fee structure endpoints means", () {
    expect(
      text(409, 'FEE_STRUCTURE_EXISTS'),
      'There is already a fees structure for this class or section in this year. Edit that one instead.',
    );
    expect(text(409, 'DUPLICATE_CATEGORY'), 'Two categories have the same name.');
    expect(
      text(409, 'FEE_STRUCTURE_IN_USE'),
      'A student under this structure has an active receipt. Cancel those receipts first.',
    );
    expect(text(422, 'SECTION_NOT_IN_CLASS'), 'This section is not in the class chosen.');
    expect(text(422, 'INSTALMENT_DATE_OUTSIDE_YEAR'), 'A due date is outside the academic year.');
    expect(text(422, 'INSTALMENT_DATES_NOT_ASCENDING'), 'The due dates must go in order, each after the one before.');
    expect(
      text(422, 'WOULD_OVERPAY'),
      'A student has already paid more than the new total. Raise the fees, or cancel the receipt, first.',
    );
    expect(text(422, 'REFERENCE_INACTIVE'), 'Something you chose is no longer available. Choose again.');
    expect(text(422, 'CURRENT_YEAR_REQUIRED'), contains('no current academic year'));
    expect(text(404, 'NOT_FOUND'), 'This fees structure, class or year could not be found.');
  });

  test('the rest read as everywhere else', () {
    expect(text(409, 'VERSION_CONFLICT'), 'Someone else changed this. Your changes were not saved.');
    expect(text(403, 'FORBIDDEN'), "You don't have access to this.");
  });

  test('words each problem of a field, the required ones by the field they are on', () {
    String problem(String field, FeeFieldProblem value) => feeProblemText(l10n, field, value);
    expect(problem('academicYearId', FeeFieldProblem.required), 'Please select academic year');
    expect(problem('classId', FeeFieldProblem.required), 'Please select a class');
    expect(problem('sectionId', FeeFieldProblem.required), 'Please select a section');
    expect(problem('categories[0].categoryName', FeeFieldProblem.required), 'Please enter category name');
    expect(problem('instalments[0].dueDate', FeeFieldProblem.required), 'Please choose a due date');
    expect(problem('categories[0].amount', FeeFieldProblem.invalidAmount), 'Please enter a valid amount');
    expect(
      problem('categories[0].discountAmount', FeeFieldProblem.invalidDiscount),
      "Enter an amount, no more than the category's amount",
    );
    expect(problem('categories[1].categoryName', FeeFieldProblem.duplicateName), 'Another category has this name');
    expect(
      problem('instalments[1].dueDate', FeeFieldProblem.notAscending),
      'Each due date must be after the one before',
    );
    expect(
      problem('instalments[1].dueDate', FeeFieldProblem.outsideYear),
      'The due date must be inside the academic year',
    );
  });

  test('reads the fields a refusal names as problems of the form, and says whether the form shows them all', () {
    const named = ApiFailure(
      statusCode: 400,
      code: 'VALIDATION_FAILED',
      message: 'x',
      fieldErrors: [
        FieldError(field: 'categories[0].amount', code: 'OUT_OF_RANGE', message: ''),
        FieldError(field: 'categories[1].discountAmount', code: 'OUT_OF_RANGE', message: ''),
        FieldError(field: 'categories[2].categoryName', code: 'REQUIRED', message: ''),
        FieldError(field: 'instalments[0].dueDate', code: 'INVALID_FORMAT', message: ''),
        FieldError(field: 'classId', code: 'REQUIRED', message: ''),
      ],
    );
    expect(feeProblemsOf(named), {
      'categories[0].amount': FeeFieldProblem.invalidAmount,
      'categories[1].discountAmount': FeeFieldProblem.invalidDiscount,
      'categories[2].categoryName': FeeFieldProblem.required,
      'instalments[0].dueDate': FeeFieldProblem.required,
      'classId': FeeFieldProblem.required,
    });
    expect(feeFieldsShown(named), isTrue);
    const unknown = ApiFailure(
      statusCode: 400,
      code: 'VALIDATION_FAILED',
      message: 'x',
      fieldErrors: [
        FieldError(field: 'categories[0].amount', code: 'OUT_OF_RANGE', message: ''),
        FieldError(field: 'categories', code: 'OUT_OF_RANGE', message: ''),
      ],
    );
    expect(feeFieldsShown(unknown), isFalse);
    expect(feeFieldsShown(const ApiFailure.network()), isFalse);
  });

  test("says what each refusal of a student's Fees tab and receipt download means", () {
    String tab(int status, String code) =>
        studentFeesErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));
    expect(tab(409, 'FILE_NOT_READY'), 'The receipt is still being prepared. Try again in a few seconds.');
    expect(tab(404, 'NOT_FOUND'), "This student's fees could not be found.");
    expect(tab(403, 'FORBIDDEN'), "You don't have access to this.");
    expect(tab(403, 'CHILD_ACCESS_BLOCKED'), l10n.errorChildAccessBlocked);
    expect(tab(423, 'SECTION_BLOCKED'), l10n.errorSectionBlocked);
    expect(tab(0, 'NETWORK_ERROR'), l10n.errorNetwork);
  });

  test('says what each refusal of Modify Fees means, and the rest as the tab does', () {
    String adjust(int status, String code) =>
        feeAdjustErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));
    expect(adjust(422, 'DISCOUNT_EXCEEDS_TOTAL'), 'Discount cannot exceed total fee');
    expect(adjust(422, 'INSTALMENTS_DONT_ADD_UP'), 'The instalments must add up to the Total Payable.');
    expect(adjust(409, 'WOULD_OVERPAY'), contains('already paid more than the new Total Payable'));
    expect(adjust(409, 'REFERENCE_INACTIVE'), 'This academic year is closed, so its fees cannot be changed.');
    expect(adjust(403, 'CHILD_ACCESS_BLOCKED'), l10n.errorChildAccessBlocked);
    expect(adjust(0, 'NETWORK_ERROR'), l10n.errorNetwork);
  });

  test('says what each refusal of Record payment and Cancel receipt means, and the rest as the tab does', () {
    String pay(int status, String code) =>
        feePaymentErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));
    expect(pay(422, 'AMOUNT_EXCEEDS_BALANCE'), 'That is more than the balance still to pay.');
    expect(pay(422, 'ACCOUNT_CLOSED'), 'This account is closed, so no payment can be recorded.');
    expect(pay(422, 'DATE_IN_FUTURE'), 'The payment date cannot be in the future.');
    expect(pay(422, 'DATE_OUTSIDE_CURRENT_YEAR'), 'The payment date is before the academic year starts.');
    expect(pay(400, 'INVALID_VALUE'), 'The proof file could not be used. Remove it or choose another.');
    expect(pay(422, 'IDEMPOTENCY_KEY_REUSED'), contains('changed after it was tried'));
    expect(pay(400, 'IDEMPOTENCY_KEY_REQUIRED'), 'The payment could not be sent. Try again.');
    expect(pay(409, 'IDEMPOTENCY_IN_PROGRESS'), contains('still being recorded'));
    expect(pay(409, 'ALREADY_CANCELLED'), 'This receipt is already cancelled.');
    expect(pay(403, 'CHILD_ACCESS_BLOCKED'), l10n.errorChildAccessBlocked);
    expect(pay(0, 'NETWORK_ERROR'), l10n.errorNetwork);
  });

  test('shows the refusals that belong to a field under it, and the others above the form', () {
    ApiFailure refused(String code) => ApiFailure(statusCode: 422, code: code, message: 'x');
    expect(feePaymentProblemsOf(refused('AMOUNT_EXCEEDS_BALANCE')), {
      FeePaymentField.amount: FeePaymentProblem.exceedsBalance,
    });
    expect(feePaymentProblemsOf(refused('DATE_IN_FUTURE')), {
      FeePaymentField.paidDate: FeePaymentProblem.futureDate,
    });
    expect(feePaymentProblemsOf(refused('ACCOUNT_CLOSED')), isEmpty);
    expect(feePaymentFieldShown(refused('AMOUNT_EXCEEDS_BALANCE')), isTrue);
    expect(feePaymentFieldShown(refused('ACCOUNT_CLOSED')), isFalse);
  });
}
