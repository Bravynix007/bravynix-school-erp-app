import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';

/// JSON → domain for FEE-01 to FEE-06. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class FeeModels {
  /// FEE-16 and FEE-17.
  static FeeReceiptSettings receiptSettings(Object? raw) {
    final json = jsonObject(raw);
    final profile = jsonObject(json['profile']);
    return FeeReceiptSettings(
      version: (json['version'] as num).toInt(),
      choice: FeeReceiptChoice(
        showLogo: json['showLogo'] as bool,
        showAddress: json['showAddress'] as bool,
        address: json['address'] as String?,
        showPhone: json['showPhone'] as bool,
        phone: json['phone'] as String?,
      ),
      profile: FeeReceiptProfile(
        address: profile['address'] as String?,
        phone: profile['phone'] as String?,
        logoUrl: profile['logoUrl'] as String?,
        logoPrintable: profile['logoPrintable'] as bool,
      ),
    );
  }

  /// The body of FEE-18, and of FEE-17 with the version added. A null address or phone number is sent as null, which
  /// follows the school profile.
  static Map<String, Object?> receiptChoiceBody(FeeReceiptChoice choice) => {
    'showLogo': choice.showLogo,
    'showAddress': choice.showAddress,
    'address': choice.address,
    'showPhone': choice.showPhone,
    'phone': choice.phone,
  };

  static FeeCategory category(Object? raw) {
    final json = jsonObject(raw);
    return FeeCategory(
      id: json['id'] as String?,
      name: json['categoryName'] as String,
      amount: json['amount'] as String,
      discountAmount: json['discountAmount'] as String,
    );
  }

  static FeeStructure structure(Object? raw) {
    final json = jsonObject(raw);
    return FeeStructure(
      id: json['id'] as String,
      institutionId: json['institutionId'] as String,
      academicYearId: json['academicYearId'] as String,
      classId: json['classId'] as String,
      sectionId: json['sectionId'] as String?,
      applyTo: FeeApplyTo.of((json['applyTo'] as num).toInt()),
      totalAmount: json['totalAmount'] as String,
      categories: [
        for (final item in jsonList(json['categories'])) category(item),
      ],
      instalments: [
        for (final item in jsonList(json['instalments']))
          FeeInstalmentDate(
            instalmentNo: (jsonObject(item)['instalmentNo'] as num).toInt(),
            dueDate: jsonObject(item)['dueDate'] as String,
          ),
      ],
      affectedStudentCount: (json['affectedStudentCount'] as num?)?.toInt() ?? 0,
      version: (json['version'] as num).toInt(),
    );
  }

  static FeeSummary summary(Object? raw) {
    final json = jsonObject(raw);
    return FeeSummary(
      studentCount: (json['studentCount'] as num).toInt(),
      totalFeesAmount: json['totalFeesAmount'] as String,
      paidAmount: json['paidAmount'] as String,
      pendingAmount: json['pendingAmount'] as String,
      owingStudentCount: (json['owingStudentCount'] as num).toInt(),
    );
  }

  static FeeStudentRow student(Object? raw) {
    final json = jsonObject(raw);
    final account = json['account'];
    return FeeStudentRow(
      studentId: json['studentId'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      admissionNo: json['admissionNo'] as String?,
      rollNumber: json['rollNumber'] as String,
      sectionName: json['sectionName'] as String?,
      photoFileId: json['photoFileId'] as String?,
      account: account == null
          ? null
          : FeeAccountBrief(
              id: jsonObject(account)['id'] as String,
              totalPayableAmount: jsonObject(account)['totalPayableAmount'] as String,
              paidAmount: jsonObject(account)['paidAmount'] as String,
              balanceAmount: jsonObject(account)['balanceAmount'] as String,
              paymentStatus: FeePaymentStatus.of(
                (jsonObject(account)['paymentStatus'] as num).toInt(),
              ),
            ),
    );
  }

  /// FEE-06's `data`: the tiles and the page of students.
  static ({FeeSummary summary, List<FeeStudentRow> students}) summaryPage(
    Object? raw,
  ) {
    final json = jsonObject(raw);
    return (
      summary: summary(json['summary']),
      students: [for (final item in jsonList(json['students'])) student(item)],
    );
  }

  static List<Map<String, Object?>> _categories(List<FeeCategory> categories) => [
    for (final (index, category) in categories.indexed)
      {
        'id': ?category.id,
        'categoryName': category.name,
        'amount': category.amount,
        'discountAmount': category.discountAmount,
        'displayOrder': index + 1,
      },
  ];

  static List<Map<String, Object?>> _instalments(List<String> dates) => [
    for (final (index, date) in dates.indexed) {'instalmentNo': index + 1, 'dueDate': date},
  ];

  /// FEE-02: a whole-class structure sends no section.
  static Map<String, Object?> addBody(FeeStructureDraft draft) => {
    'institutionId': draft.institutionId,
    'academicYearId': draft.academicYearId,
    'classId': draft.classId,
    'applyTo': draft.applyTo.code,
    if (draft.applyTo == FeeApplyTo.wholeSection) 'sectionId': draft.sectionId,
    'categories': _categories(draft.categories),
    'instalments': _instalments(draft.instalmentDates),
  };

  /// FEE-04: both lists as the form holds them, and the version that was read. The confirmation is sent only when it
  /// was given.
  static Map<String, Object?> editBody(
    FeeStructure structure,
    List<FeeCategory> categories,
    List<String> instalmentDates, {
    required bool confirmAffectsPaidAccounts,
  }) => {
    'version': structure.version,
    'categories': _categories(categories),
    'instalments': _instalments(instalmentDates),
    if (confirmAffectsPaidAccounts) 'confirmAffectsPaidAccounts': true,
  };

  /// `meta.years` of FEE-07; a build of the server that does not send it leaves the tab with no year to choose.
  static List<FeeYear> years(Object? raw) => [
    if (raw is List<dynamic>)
      for (final item in raw)
        FeeYear(
          id: jsonObject(item)['id'] as String,
          name: jsonObject(item)['name'] as String,
          isCurrent: jsonObject(item)['isCurrent'] as bool,
        ),
  ];

  static FeeAccount account(Object? raw) {
    final json = jsonObject(raw);
    final summary = jsonObject(json['summary']);
    final breakdown = jsonObject(json['breakdown']);
    return FeeAccount(
      id: json['id'] as String,
      version: (json['version'] as num).toInt(),
      academicYearId: json['academicYearId'] as String,
      summary: FeeAccountSummary(
        totalPayableAmount: summary['totalPayableAmount'] as String,
        paidAmount: summary['paidAmount'] as String,
        balanceAmount: summary['balanceAmount'] as String,
        paymentStatus: FeePaymentStatus.of(
          (summary['paymentStatus'] as num).toInt(),
        ),
      ),
      breakdown: FeeBreakdown(
        lines: [
          for (final item in jsonList(breakdown['lines']))
            FeeBreakdownLine(
              categoryId: jsonObject(item)['categoryId'] as String,
              name: jsonObject(item)['categoryName'] as String,
              baseAmount: jsonObject(item)['baseAmount'] as String,
              structureDiscountAmount: jsonObject(item)['structureDiscountAmount'] as String,
              studentDiscountAmount: jsonObject(item)['studentDiscountAmount'] as String,
              netAmount: jsonObject(item)['netAmount'] as String,
            ),
        ],
        baseAmount: breakdown['baseAmount'] as String,
        categoryDiscountAmount: breakdown['categoryDiscountAmount'] as String,
        additionalConcessionAmount: breakdown['additionalConcessionAmount'] as String,
        concessionNote: breakdown['concessionNote'] as String?,
      ),
      instalments: [
        for (final item in jsonList(json['instalments']))
          FeeInstalment(
            instalmentNo: (jsonObject(item)['instalmentNo'] as num).toInt(),
            dueDate: jsonObject(item)['dueDate'] as String,
            amountDue: jsonObject(item)['amountDue'] as String,
            amountPaid: jsonObject(item)['amountPaid'] as String,
            status: FeeInstalmentStatus.of(
              jsonObject(item)['status'] as String,
            ),
          ),
      ],
      receipts: [for (final item in jsonList(json['receipts'])) receipt(item)],
    );
  }

  static FeeReceipt receipt(Object? raw) {
    final json = jsonObject(raw);
    return FeeReceipt(
      id: json['id'] as String,
      receiptNo: json['receiptNo'] as String,
      amount: json['amount'] as String,
      paidDate: json['paidDate'] as String,
      paymentMode: FeePaymentMode.of((json['paymentMode'] as num).toInt()),
      isCancelled: json['receiptStatus'] == 0,
      isPdfReady: json['isPdfReady'] as bool? ?? false,
      referenceNo: json['referenceNo'] as String?,
      note: json['note'] as String?,
      cancelReason: json['cancelReason'] as String?,
    );
  }

  /// FEE-12's body: what is left out stays out.
  static Map<String, Object?> paymentBody(FeePaymentRequest request) => {
    'amount': request.amount,
    'paidDate': request.paidDate,
    'paymentMode': request.mode.code,
    'referenceNo': ?request.referenceNo,
    'note': ?request.note,
    'proofFileId': ?request.proofFileId,
  };

  /// FEE-12's answer holds the receipt beside the account's new summary, which the tab reads again.
  static FeeReceipt paymentReceipt(Object? raw) => receipt(jsonObject(raw)['receipt']);

  /// FEE-08's body: a note left out clears the old one, so a blank note is not sent.
  static Map<String, Object?> concessionBody(int version, String amount, String? note) => {
    'version': version,
    'additionalConcessionAmount': amount,
    if (note != null && note.trim().isNotEmpty) 'concessionNote': note.trim(),
  };

  /// FEE-11's body: each instalment of the account once, with its new amount.
  static Map<String, Object?> instalmentsBody(FeeAccount account, List<String> amounts) => {
    'version': account.version,
    'instalments': [
      for (final (index, instalment) in account.instalments.indexed)
        {'instalmentNo': instalment.instalmentNo, 'amountDue': amounts[index]},
    ],
  };
}
