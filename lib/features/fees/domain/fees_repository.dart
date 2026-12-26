import 'dart:typed_data';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';

/// The tiles and one page of the student list of a class or section (FEE-06).
class FeeSummaryPage {
  const new({required this.summary, required this.students});

  final FeeSummary summary;
  final ItemsPage<FeeStudentRow> students;
}

/// The fee structures of an Institution and the class summary over them (FEE-01 to FEE-06). Methods throw [ApiFailure].
abstract class FeesRepository {
  /// FEE-01: the structure that applies to the class, or to its section (its own, else the class's), in the year (the
  /// current one when [academicYearId] is null). Null when none applies (200 `NO_FEE_STRUCTURE`).
  Future<FeeStructure?> structure({
    required String institutionId,
    required String classId,
    String? sectionId,
    String? academicYearId,
  });

  /// FEE-06: the tiles of the class or section, and page [page] of its students, only those whose account has
  /// [paymentStatus] when it is given (the tiles stay over the whole class). 422 `CURRENT_YEAR_REQUIRED` when no year
  /// is chosen and the Institution has no current one.
  Future<FeeSummaryPage> summary({
    required String institutionId,
    required String classId,
    String? sectionId,
    String? academicYearId,
    FeePaymentStatus? paymentStatus,
    int page = 1,
  });

  /// FEE-02: adds a structure. 409 `FEE_STRUCTURE_EXISTS`, 409 `DUPLICATE_CATEGORY`, 422 `SECTION_NOT_IN_CLASS`,
  /// `INSTALMENT_DATE_OUTSIDE_YEAR`, `INSTALMENT_DATES_NOT_ASCENDING`, `WOULD_OVERPAY` and `REFERENCE_INACTIVE`.
  Future<FeeStructure> add(FeeStructureDraft draft);

  /// FEE-04: replaces the categories and the instalment plan, with the version that was read. A structure that
  /// students have paid on needs [confirmAffectsPaidAccounts]; without it, 409 `CONFIRMATION_REQUIRED` carries
  /// `paidAccountCount` in its details. 422 `WOULD_OVERPAY`, 409 `VERSION_CONFLICT` and the refusals of [add].
  Future<FeeStructure> edit(
    FeeStructure structure, {
    required List<FeeCategory> categories,
    required List<String> instalmentDates,
    bool confirmAffectsPaidAccounts = false,
  });

  /// FEE-05: deactivates the structure. 409 `FEE_STRUCTURE_IN_USE` while a student under it has an active receipt.
  Future<void> deactivate(String id);

  /// FEE-07: a student's Fees tab for the year (the Institution's current one when [academicYearId] is null), with the
  /// years to choose among. The account is null when no structure bills the student that year (200
  /// `NO_FEE_STRUCTURE`). 403 for a teacher, 403 `CHILD_ACCESS_BLOCKED` for a
  /// blocked child, 404 for a student the caller does not reach, 422 `CURRENT_YEAR_REQUIRED`.
  Future<FeeTab> tab(String studentId, {String? academicYearId});

  /// FEE-15: the five-minute link to the receipt's PDF. 409 `FILE_NOT_READY` (with `retryAfter`) while it is made.
  Future<Uri> receiptLink(String receiptId);

  /// FEE-08: sets the additional discount ("Modify Fees"), with the version that was read; `0.00` takes it and its
  /// note off. Answers the account as the admin reads it. 422 `DISCOUNT_EXCEEDS_TOTAL`, 422 `WOULD_OVERPAY`, 422
  /// `REFERENCE_INACTIVE` (a closed year), 409 `VERSION_CONFLICT`.
  Future<FeeAccount> setConcession(FeeAccount account, {required String amount, String? note});

  /// FEE-09: takes the additional discount and its note off. 409 `VERSION_CONFLICT`, 422 `REFERENCE_INACTIVE`.
  Future<FeeAccount> revertConcession(FeeAccount account);

  /// FEE-10: what this student is given off one category, over the structure's own discount; `0.00` removes it. 422
  /// `DISCOUNT_EXCEEDS_TOTAL`, `WOULD_OVERPAY` and `REFERENCE_INACTIVE`, 409 `VERSION_CONFLICT`, 404 for a category the
  /// account has no line for.
  Future<FeeAccount> setLineDiscount(FeeAccount account, String categoryId, String amount);

  /// FEE-11: the amount of every instalment of the account, in order. 422 `INSTALMENTS_DONT_ADD_UP` unless they add up
  /// to the total payable, 422 `REFERENCE_INACTIVE`, 409 `VERSION_CONFLICT`.
  Future<FeeAccount> setInstalments(FeeAccount account, List<String> amounts);

  /// FEE-12: records a payment on the account and answers its numbered receipt. [idempotencyKey] makes a repeat of the
  /// same attempt (after an answer was lost) give the receipt again instead of taking the payment twice. 400 on a
  /// field of the body, 422 `AMOUNT_EXCEEDS_BALANCE`, `ACCOUNT_CLOSED`, `DATE_IN_FUTURE` and
  /// `DATE_OUTSIDE_CURRENT_YEAR`, 400 `INVALID_VALUE` for a proof the server does not take, 422
  /// `IDEMPOTENCY_KEY_REUSED` for the key of another body, 409 `IDEMPOTENCY_IN_PROGRESS` while the first try is still
  /// going.
  Future<FeeReceipt> recordPayment(
    FeeAccount account,
    FeePaymentRequest request, {
    required String idempotencyKey,
  });

  /// FEE-14: cancels a receipt for [reason] (5 to 500 characters); the receipt stays in the history and the balance
  /// goes back up. Answers the receipt as it now is. 409 `ALREADY_CANCELLED`.
  Future<FeeReceipt> cancelReceipt(FeeReceipt receipt, {required String reason});

  /// FEE-16: what the Institution's receipts show under its name, and what its profile holds to choose from.
  Future<FeeReceiptSettings> receiptSettings(String institutionId);

  /// FEE-17: saves [choice] over the settings read as [version]. 409 `VERSION_CONFLICT`; 400 on `address` (text a
  /// receipt cannot print) and `phone`.
  Future<FeeReceiptSettings> saveReceiptSettings(
    String institutionId,
    FeeReceiptChoice choice, {
    required int version,
  });

  /// FEE-18: the PDF of a sample payment with [choice], saved or not. Writes nothing.
  Future<Uint8List> previewReceipt(String institutionId, FeeReceiptChoice choice);
}
