import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:equatable/equatable.dart';

/// Who a fee structure bills: every student of a class, or the students of one section (API design 10.17, PRD 8.2).
enum FeeApplyTo {
  wholeClass(1),
  wholeSection(2);

  new(this.code);

  final int code;

  static FeeApplyTo of(int code) => values.firstWhere((value) => value.code == code);
}

/// One category of a structure ("Tuition"). Amounts are the API's decimal strings. [id] is null for a category that is
/// not saved yet.
class FeeCategory extends Equatable {
  const new({required this.name, required this.amount, this.discountAmount = '0.00', this.id});

  final String? id;
  final String name;
  final String amount;

  /// What the structure takes off this category for every student.
  final String discountAmount;

  @override
  List<Object?> get props => [id, name, amount, discountAmount];
}

/// One due date of the instalment plan; the instalments are numbered 1, 2, 3 in order.
class FeeInstalmentDate extends Equatable {
  const new({required this.instalmentNo, required this.dueDate});

  final int instalmentNo;

  /// A school day, `YYYY-MM-DD`.
  final String dueDate;

  @override
  List<Object?> get props => [instalmentNo, dueDate];
}

/// The fees of a class or of a section in one academic year (FEE-01 to FEE-04).
class FeeStructure extends Equatable {
  const new({
    required this.id,
    required this.institutionId,
    required this.academicYearId,
    required this.classId,
    required this.sectionId,
    required this.applyTo,
    required this.totalAmount,
    required this.categories,
    required this.instalments,
    required this.affectedStudentCount,
    required this.version,
  });

  final String id;
  final String institutionId;
  final String academicYearId;
  final String classId;

  /// Set when the structure is for one section.
  final String? sectionId;
  final FeeApplyTo applyTo;

  /// The categories less their discounts.
  final String totalAmount;
  final List<FeeCategory> categories;
  final List<FeeInstalmentDate> instalments;

  /// How many students it bills.
  final int affectedStudentCount;

  /// What an edit must send back, so one made meanwhile is told apart (409 VERSION_CONFLICT).
  final int version;

  @override
  List<Object?> get props => [
    id,
    institutionId,
    academicYearId,
    classId,
    sectionId,
    applyTo,
    totalAmount,
    categories,
    instalments,
    affectedStudentCount,
    version,
  ];
}

/// What FEE-02 is sent: the structure to add.
class FeeStructureDraft extends Equatable {
  const new({
    required this.institutionId,
    required this.academicYearId,
    required this.classId,
    required this.applyTo,
    required this.categories,
    required this.instalmentDates,
    this.sectionId,
  });

  final String institutionId;
  final String academicYearId;
  final String classId;
  final FeeApplyTo applyTo;

  /// Required for [FeeApplyTo.wholeSection], and not sent for a whole class.
  final String? sectionId;
  final List<FeeCategory> categories;

  /// The due dates, `YYYY-MM-DD`, in order; instalment 1 is the first.
  final List<String> instalmentDates;

  @override
  List<Object?> get props => [
    institutionId,
    academicYearId,
    classId,
    applyTo,
    sectionId,
    categories,
    instalmentDates,
  ];
}

/// The tiles over a class or section (FEE-06): what every open account of it holds.
class FeeSummary extends Equatable {
  const new({
    required this.studentCount,
    required this.totalFeesAmount,
    required this.paidAmount,
    required this.pendingAmount,
    required this.owingStudentCount,
  });

  final int studentCount;
  final String totalFeesAmount;
  final String paidAmount;
  final String pendingAmount;

  /// How many students still owe something (a student who left and still owes included, as in [pendingAmount]).
  final int owingStudentCount;

  /// How much of the fees is paid, 0 to 100; null while nothing is billed.
  double? get collectedPercent {
    final total = paiseOf(totalFeesAmount) ?? 0;
    return total <= 0 ? null : (paiseOf(paidAmount) ?? 0) * 100 / total;
  }

  /// [collectedPercent] as a whole number to say and show, see [shownPercentOf].
  int? get shownPercent => shownPercentOf(collected: paidAmount, pending: pendingAmount, percent: collectedPercent);

  @override
  List<Object?> get props => [studentCount, totalFeesAmount, paidAmount, pendingAmount, owingStudentCount];
}

/// How much of an account is paid (PRD 8.3).
enum FeePaymentStatus {
  notPaid(1),
  partiallyPaid(2),
  fullyPaid(3);

  new(this.code);

  final int code;

  static FeePaymentStatus of(int code) => values.firstWhere((value) => value.code == code);
}

/// A student's account as the list shows it.
class FeeAccountBrief extends Equatable {
  const new({
    required this.id,
    required this.totalPayableAmount,
    required this.paidAmount,
    required this.balanceAmount,
    required this.paymentStatus,
  });

  final String id;
  final String totalPayableAmount;
  final String paidAmount;
  final String balanceAmount;
  final FeePaymentStatus paymentStatus;

  @override
  List<Object?> get props => [id, totalPayableAmount, paidAmount, balanceAmount, paymentStatus];
}

/// One student of the list under the tiles. [account] is null when no structure bills the student.
class FeeStudentRow extends Equatable {
  const new({
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.rollNumber,
    this.sectionName,
    this.admissionNo,
    this.photoFileId,
    this.account,
  });

  final String studentId;
  final String firstName;
  final String? lastName;
  final String? admissionNo;
  final String rollNumber;
  final String? sectionName;

  /// The photo, shown by `UserAvatar`; null when there is none.
  final String? photoFileId;
  final FeeAccountBrief? account;

  String get fullName => [firstName, ?lastName].join(' ');

  @override
  List<Object?> get props => [
    studentId,
    firstName,
    lastName,
    admissionNo,
    rollNumber,
    sectionName,
    photoFileId,
    account,
  ];
}
