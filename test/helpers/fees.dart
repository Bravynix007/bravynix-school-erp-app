import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';

const feeStructure = FeeStructure(
  id: 'f1',
  institutionId: 'i1',
  academicYearId: 'y1',
  classId: 'c1',
  sectionId: null,
  applyTo: FeeApplyTo.wholeClass,
  totalAmount: '38000.00',
  categories: [
    FeeCategory(id: 'k1', name: 'Tuition', amount: '30000.00', discountAmount: '2000.00'),
    FeeCategory(id: 'k2', name: 'Transport', amount: '10000.00'),
  ],
  instalments: [
    FeeInstalmentDate(instalmentNo: 1, dueDate: '2026-06-15'),
    FeeInstalmentDate(instalmentNo: 2, dueDate: '2026-11-15'),
  ],
  affectedStudentCount: 2,
  version: 3,
);

/// The same structure for one section.
const sectionFeeStructure = FeeStructure(
  id: 'f2',
  institutionId: 'i1',
  academicYearId: 'y1',
  classId: 'c1',
  sectionId: 'e1',
  applyTo: FeeApplyTo.wholeSection,
  totalAmount: '38000.00',
  categories: [FeeCategory(id: 'k3', name: 'Tuition', amount: '38000.00')],
  instalments: [FeeInstalmentDate(instalmentNo: 1, dueDate: '2026-06-15')],
  affectedStudentCount: 1,
  version: 1,
);

const feeSummary = FeeSummary(
  studentCount: 2,
  totalFeesAmount: '76000.00',
  paidAmount: '20000.00',
  pendingAmount: '56000.00',
  owingStudentCount: 2,
);

const ashaFees = FeeStudentRow(
  studentId: 'p1',
  firstName: 'Asha',
  lastName: 'Rao',
  photoFileId: 'f1',
  admissionNo: 'A-101',
  rollNumber: '7',
  sectionName: 'Section A',
  account: FeeAccountBrief(
    id: 'a1',
    totalPayableAmount: '38000.00',
    paidAmount: '20000.00',
    balanceAmount: '18000.00',
    paymentStatus: FeePaymentStatus.partiallyPaid,
  ),
);

/// A student no structure bills.
const balaFees = FeeStudentRow(
  studentId: 'p2',
  firstName: 'Bala',
  lastName: null,
  rollNumber: '8',
  sectionName: 'Section A',
);

FeeSummaryPage feePage({
  List<FeeStudentRow> students = const [ashaFees, balaFees],
  int page = 1,
  int totalPages = 1,
}) => FeeSummaryPage(
  summary: feeSummary,
  students: ItemsPage(students, page: page, totalPages: totalPages),
);

Map<String, Object?> feeStructureJson({
  String id = 'f1',
  String? sectionId,
  int applyTo = 1,
  int version = 3,
  int affectedStudentCount = 2,
}) => {
  'id': id,
  'institutionId': 'i1',
  'academicYearId': 'y1',
  'classId': 'c1',
  'sectionId': sectionId,
  'applyTo': applyTo,
  'totalAmount': '38000.00',
  'instalmentCount': 2,
  'categories': [
    {'id': 'k1', 'categoryName': 'Tuition', 'amount': '30000.00', 'discountAmount': '2000.00', 'displayOrder': 1},
    {'id': 'k2', 'categoryName': 'Transport', 'amount': '10000.00', 'discountAmount': '0.00', 'displayOrder': 2},
  ],
  'instalments': [
    {'instalmentNo': 1, 'dueDate': '2026-06-15'},
    {'instalmentNo': 2, 'dueDate': '2026-11-15'},
  ],
  'affectedStudentCount': affectedStudentCount,
  'status': 1,
  'version': version,
};

Map<String, Object?> feeSummaryJson({bool noAccount = true}) => {
  'summary': {
    'studentCount': 2,
    'totalFeesAmount': '76000.00',
    'paidAmount': '20000.00',
    'pendingAmount': '56000.00',
    'owingStudentCount': 2,
  },
  'students': [
    {
      'studentId': 'p1',
      'studentEnrolmentId': 'n1',
      'firstName': 'Asha',
      'lastName': 'Rao',
      'photoFileId': 'f1',
      'admissionNo': 'A-101',
      'rollNumber': '7',
      'sectionId': 'e1',
      'sectionName': 'Section A',
      'account': {
        'id': 'a1',
        'totalPayableAmount': '38000.00',
        'paidAmount': '20000.00',
        'balanceAmount': '18000.00',
        'paymentStatus': 2,
      },
    },
    if (noAccount)
      {
        'studentId': 'p2',
        'studentEnrolmentId': 'n2',
        'firstName': 'Bala',
        'lastName': null,
        'photoFileId': null,
        'admissionNo': null,
        'rollNumber': '8',
        'sectionId': 'e1',
        'sectionName': 'Section A',
        'account': null,
      },
  ],
};

/// Asha's account for the year: ₹38,000 payable after a ₹2,000 category discount, ₹20,000 paid by one receipt, one
/// instalment overdue and one upcoming, and a concession.
/// The years FEE-07 offers beside the account: the current one and the one before it.
const feeYears = [
  FeeYear(id: 'y1', name: '2026-2027', isCurrent: true),
  FeeYear(id: 'y0', name: '2025-2026', isCurrent: false),
];

/// What FEE-07 answers for [account] (null when no structure bills the student that year).
FeeTab tabOf(FeeAccount? account, {List<FeeYear> years = feeYears}) => FeeTab(account, years);

const feeAccount = FeeAccount(
  id: 'a1',
  version: 4,
  academicYearId: 'y1',
  summary: FeeAccountSummary(
    totalPayableAmount: '38000.00',
    paidAmount: '20000.00',
    balanceAmount: '18000.00',
    paymentStatus: FeePaymentStatus.partiallyPaid,
  ),
  breakdown: FeeBreakdown(
    lines: [
      FeeBreakdownLine(
        categoryId: 'k1',
        name: 'Tuition',
        baseAmount: '30000.00',
        structureDiscountAmount: '2000.00',
        studentDiscountAmount: '500.00',
        netAmount: '27500.00',
      ),
      FeeBreakdownLine(
        categoryId: 'k2',
        name: 'Transport',
        baseAmount: '12000.00',
        structureDiscountAmount: '0.00',
        studentDiscountAmount: '0.00',
        netAmount: '12000.00',
      ),
    ],
    baseAmount: '42000.00',
    categoryDiscountAmount: '2500.00',
    additionalConcessionAmount: '1500.00',
    concessionNote: 'Sibling concession',
  ),
  instalments: [
    FeeInstalment(
      instalmentNo: 1,
      dueDate: '2026-06-15',
      amountDue: '19000.00',
      amountPaid: '19000.00',
      status: FeeInstalmentStatus.paid,
    ),
    FeeInstalment(
      instalmentNo: 2,
      dueDate: '2026-09-15',
      amountDue: '9500.00',
      amountPaid: '1000.00',
      status: FeeInstalmentStatus.overdue,
    ),
    FeeInstalment(
      instalmentNo: 3,
      dueDate: '2026-12-15',
      amountDue: '9500.00',
      amountPaid: '0.00',
      status: FeeInstalmentStatus.upcoming,
    ),
  ],
  receipts: [
    FeeReceipt(
      id: 'r1',
      receiptNo: 'GVS/2026-27/000123',
      amount: '20000.00',
      paidDate: '2026-06-10',
      paymentMode: FeePaymentMode.upi,
      isCancelled: false,
      isPdfReady: true,
      referenceNo: 'UPI-8841',
      note: 'Paid at the office',
    ),
    FeeReceipt(
      id: 'r2',
      receiptNo: 'GVS/2026-27/000122',
      amount: '500.00',
      paidDate: '2026-06-09',
      paymentMode: FeePaymentMode.cash,
      isCancelled: true,
      isPdfReady: false,
      cancelReason: 'Entered twice',
    ),
  ],
);

/// The same account as a parent reads it: no concession note, no receipt note, no cancel reason.
final parentFeeAccount = FeeAccount(
  id: feeAccount.id,
  version: feeAccount.version,
  academicYearId: feeAccount.academicYearId,
  summary: feeAccount.summary,
  breakdown: FeeBreakdown(
    lines: feeAccount.breakdown.lines,
    baseAmount: feeAccount.breakdown.baseAmount,
    categoryDiscountAmount: feeAccount.breakdown.categoryDiscountAmount,
    additionalConcessionAmount: feeAccount.breakdown.additionalConcessionAmount,
  ),
  instalments: feeAccount.instalments,
  receipts: [
    for (final receipt in feeAccount.receipts)
      FeeReceipt(
        id: receipt.id,
        receiptNo: receipt.receiptNo,
        amount: receipt.amount,
        paidDate: receipt.paidDate,
        paymentMode: receipt.paymentMode,
        isCancelled: receipt.isCancelled,
        isPdfReady: receipt.isPdfReady,
        referenceNo: receipt.referenceNo,
      ),
  ],
);

Map<String, Object?> feeAccountJson({bool parent = false}) => {
  'id': 'a1',
  'version': 4,
  'academicYearId': 'y1',
  'summary': {
    'totalPayableAmount': '38000.00',
    'paidAmount': '20000.00',
    'balanceAmount': '18000.00',
    'paymentStatus': 2,
  },
  'breakdown': {
    'lines': [
      {
        'categoryId': 'k1',
        'categoryName': 'Tuition',
        'baseAmount': '30000.00',
        'structureDiscountAmount': '2000.00',
        'studentDiscountAmount': '500.00',
        'netAmount': '27500.00',
      },
      {
        'categoryId': 'k2',
        'categoryName': 'Transport',
        'baseAmount': '12000.00',
        'structureDiscountAmount': '0.00',
        'studentDiscountAmount': '0.00',
        'netAmount': '12000.00',
      },
    ],
    'baseAmount': '42000.00',
    'categoryDiscountAmount': '2500.00',
    'additionalConcessionAmount': '1500.00',
    if (!parent) 'concessionNote': 'Sibling concession',
  },
  'instalments': [
    {'instalmentNo': 1, 'dueDate': '2026-06-15', 'amountDue': '19000.00', 'amountPaid': '19000.00', 'status': 'paid'},
    {
      'instalmentNo': 2,
      'dueDate': '2026-09-15',
      'amountDue': '9500.00',
      'amountPaid': '1000.00',
      'status': 'overdue',
    },
    {
      'instalmentNo': 3,
      'dueDate': '2026-12-15',
      'amountDue': '9500.00',
      'amountPaid': '0.00',
      'status': 'upcoming',
    },
  ],
  'receipts': [
    {
      'id': 'r1',
      'receiptNo': 'GVS/2026-27/000123',
      'amount': '20000.00',
      'paidDate': '2026-06-10',
      'paymentMode': 3,
      'receiptStatus': 1,
      'isPdfReady': true,
      'referenceNo': 'UPI-8841',
      if (!parent) 'note': 'Paid at the office',
    },
    {
      'id': 'r2',
      'receiptNo': 'GVS/2026-27/000122',
      'amount': '500.00',
      'paidDate': '2026-06-09',
      'paymentMode': 1,
      'receiptStatus': 0,
      'isPdfReady': false,
      if (!parent) 'cancelReason': 'Entered twice',
    },
  ],
};
