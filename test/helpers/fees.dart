import 'package:bravynix_school_erp/core/paging/items_page.dart';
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
);

const ashaFees = FeeStudentRow(
  studentId: 'p1',
  firstName: 'Asha',
  lastName: 'Rao',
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
  },
  'students': [
    {
      'studentId': 'p1',
      'studentEnrolmentId': 'n1',
      'firstName': 'Asha',
      'lastName': 'Rao',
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
        'admissionNo': null,
        'rollNumber': '8',
        'sectionId': 'e1',
        'sectionName': 'Section A',
        'account': null,
      },
  ],
};
