import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:equatable/equatable.dart';

/// The modes an admin records a payment in (FEE-12). Online is for the gateway that comes later.
const List<FeePaymentMode> recordableFeePaymentModes = [
  FeePaymentMode.cash,
  FeePaymentMode.bankTransfer,
  FeePaymentMode.upi,
  FeePaymentMode.cheque,
];

/// A bank transfer, UPI and a cheque are told apart by a reference number; cash has none (API design 10.20).
bool feePaymentNeedsReference(FeePaymentMode mode) => mode != FeePaymentMode.cash;

/// The fields of the Record payment sheet that can be wrong.
enum FeePaymentField { amount, paidDate, reference }

/// What is wrong with a field of the Record payment sheet.
enum FeePaymentProblem {
  /// Not an amount above zero.
  invalidAmount,

  /// More than the balance of the account (422 `AMOUNT_EXCEEDS_BALANCE`).
  exceedsBalance,

  /// A day that has not come (422 `DATE_IN_FUTURE`).
  futureDate,

  /// A bank transfer, UPI or cheque without its reference (400 `REQUIRED`).
  referenceRequired,
}

/// A payment as FEE-12 takes it. [amount] is the API's two-decimal string; [referenceNo], [note] and [proofFileId] are
/// null when left out.
class FeePaymentRequest extends Equatable {
  const new({
    required this.amount,
    required this.paidDate,
    required this.mode,
    this.referenceNo,
    this.note,
    this.proofFileId,
  });

  final String amount;

  /// A school day, `YYYY-MM-DD`.
  final String paidDate;
  final FeePaymentMode mode;
  final String? referenceNo;
  final String? note;
  final String? proofFileId;

  @override
  List<Object?> get props => [amount, paidDate, mode, referenceNo, note, proofFileId];
}

/// Checks what was typed in the Record payment sheet against the account; empty when it can be sent. [today] is the
/// school day in India, `YYYY-MM-DD`. A date before the academic year starts is for the server to say.
Map<FeePaymentField, FeePaymentProblem> checkPayment(
  FeeAccount account, {
  required String amount,
  required String paidDate,
  required String today,
  required FeePaymentMode mode,
  required String reference,
}) {
  final paise = paiseOf(amount);
  return {
    if (paise == null || paise <= 0)
      FeePaymentField.amount: FeePaymentProblem.invalidAmount
    else if (paise > (paiseOf(account.summary.balanceAmount) ?? 0))
      FeePaymentField.amount: FeePaymentProblem.exceedsBalance,
    // `YYYY-MM-DD` days compare as text.
    if (paidDate.compareTo(today) > 0) FeePaymentField.paidDate: FeePaymentProblem.futureDate,
    if (feePaymentNeedsReference(mode) && reference.trim().isEmpty)
      FeePaymentField.reference: FeePaymentProblem.referenceRequired,
  };
}

/// The request for what was typed, once [checkPayment] has accepted it: the amount as the API writes it, the texts
/// trimmed and left out when empty.
FeePaymentRequest paymentRequest({
  required String amount,
  required String paidDate,
  required FeePaymentMode mode,
  required String reference,
  required String note,
  String? proofFileId,
}) => FeePaymentRequest(
  amount: decimalOfPaise(paiseOf(amount)!),
  paidDate: paidDate,
  mode: mode,
  referenceNo: reference.trim().isEmpty ? null : reference.trim(),
  note: note.trim().isEmpty ? null : note.trim(),
  proofFileId: proofFileId,
);
