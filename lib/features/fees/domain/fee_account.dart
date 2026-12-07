import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:equatable/equatable.dart';

/// Where an instalment stands today (API design 10.19). The server works it out from today's date in India.
enum FeeInstalmentStatus {
  paid('paid'),
  partiallyPaid('partially_paid'),
  overdue('overdue'),
  due('due'),
  upcoming('upcoming');

  new(this.code);

  final String code;

  static FeeInstalmentStatus of(String code) => values.firstWhere((value) => value.code == code);
}

/// How a payment was made (PRD 8.4). Online (5) is for the gateway that comes later.
enum FeePaymentMode {
  cash(1),
  bankTransfer(2),
  upi(3),
  cheque(4),
  online(5);

  new(this.code);

  final int code;

  static FeePaymentMode of(int code) => values.firstWhere((value) => value.code == code);
}

/// Total Payable, Paid and Balance with the status chip.
class FeeAccountSummary extends Equatable {
  const new({
    required this.totalPayableAmount,
    required this.paidAmount,
    required this.balanceAmount,
    required this.paymentStatus,
  });

  final String totalPayableAmount;
  final String paidAmount;
  final String balanceAmount;
  final FeePaymentStatus paymentStatus;

  @override
  List<Object?> get props => [
    totalPayableAmount,
    paidAmount,
    balanceAmount,
    paymentStatus,
  ];
}

/// One category of the structure with what this student is given off it.
class FeeBreakdownLine extends Equatable {
  const new({
    required this.categoryId,
    required this.name,
    required this.baseAmount,
    required this.structureDiscountAmount,
    required this.studentDiscountAmount,
    required this.netAmount,
  });

  final String categoryId;
  final String name;
  final String baseAmount;

  /// The discount the structure gives everyone.
  final String structureDiscountAmount;

  /// The discount given to this student alone.
  final String studentDiscountAmount;
  final String netAmount;

  @override
  List<Object?> get props => [
    categoryId,
    name,
    baseAmount,
    structureDiscountAmount,
    studentDiscountAmount,
    netAmount,
  ];
}

/// The full breakdown: the categories, and the discounts over them.
class FeeBreakdown extends Equatable {
  const new({
    required this.lines,
    required this.baseAmount,
    required this.categoryDiscountAmount,
    required this.additionalConcessionAmount,
    this.concessionNote,
  });

  final List<FeeBreakdownLine> lines;
  final String baseAmount;
  final String categoryDiscountAmount;
  final String additionalConcessionAmount;

  /// Why the additional discount was given. Only an admin reads it; a parent never gets it.
  final String? concessionNote;

  @override
  List<Object?> get props => [
    lines,
    baseAmount,
    categoryDiscountAmount,
    additionalConcessionAmount,
    concessionNote,
  ];
}

/// One instalment of the student's plan.
class FeeInstalment extends Equatable {
  const new({
    required this.instalmentNo,
    required this.dueDate,
    required this.amountDue,
    required this.amountPaid,
    required this.status,
  });

  final int instalmentNo;
  final String dueDate;
  final String amountDue;
  final String amountPaid;
  final FeeInstalmentStatus status;

  @override
  List<Object?> get props => [
    instalmentNo,
    dueDate,
    amountDue,
    amountPaid,
    status,
  ];
}

/// One payment with its numbered receipt. A cancelled receipt stays in the list, marked.
class FeeReceipt extends Equatable {
  const new({
    required this.id,
    required this.receiptNo,
    required this.amount,
    required this.paidDate,
    required this.paymentMode,
    required this.isCancelled,
    required this.isPdfReady,
    this.referenceNo,
    this.note,
    this.cancelReason,
  });

  final String id;
  final String receiptNo;
  final String amount;
  final String paidDate;
  final FeePaymentMode paymentMode;
  final bool isCancelled;

  /// The worker has drawn the PDF; until then the download answers 409 FILE_NOT_READY.
  final bool isPdfReady;
  final String? referenceNo;

  /// An admin's note and the reason a receipt was cancelled; a parent never gets either.
  final String? note;
  final String? cancelReason;

  @override
  List<Object?> get props => [
    id,
    receiptNo,
    amount,
    paidDate,
    paymentMode,
    isCancelled,
    isPdfReady,
    referenceNo,
    note,
    cancelReason,
  ];
}

/// A student's Fees tab for one academic year (FEE-07).
class FeeAccount extends Equatable {
  const new({
    required this.id,
    required this.version,
    required this.academicYearId,
    required this.summary,
    required this.breakdown,
    required this.instalments,
    required this.receipts,
  });

  final String id;
  final int version;
  final String academicYearId;
  final FeeAccountSummary summary;
  final FeeBreakdown breakdown;
  final List<FeeInstalment> instalments;
  final List<FeeReceipt> receipts;

  @override
  List<Object?> get props => [
    id,
    version,
    academicYearId,
    summary,
    breakdown,
    instalments,
    receipts,
  ];
}

/// An academic year to choose among on a student's Fees tab (API design 10.19, `meta.years`).
class FeeYear extends Equatable {
  const new({required this.id, required this.name, required this.isCurrent});

  final String id;
  final String name;
  final bool isCurrent;

  @override
  List<Object?> get props => [id, name, isCurrent];
}

/// What FEE-07 answers: the account of one year (null when no structure bills the student that year) and the years to
/// choose among, the latest first. The years come with the answer, as a parent cannot read the Institution's years.
class FeeTab extends Equatable {
  const new(this.account, this.years);

  final FeeAccount? account;
  final List<FeeYear> years;

  @override
  List<Object?> get props => [account, years];
}
