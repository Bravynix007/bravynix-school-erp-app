import 'dart:typed_data';

import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_envelope.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/features/fees/data/fee_models.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';

class FeesRepositoryImpl implements FeesRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<FeeStructure?> structure({
    required String institutionId,
    required String classId,
    String? sectionId,
    String? academicYearId,
  }) => _api.data(
    APIEndpoint.feeStructures,
    query: {
      'institutionId': institutionId,
      'classId': classId,
      'sectionId': sectionId,
      'academicYearId': academicYearId,
    },
    parse: (raw) => raw == null ? null : FeeModels.structure(raw),
  );

  @override
  Future<FeeSummaryPage> summary({
    required String institutionId,
    required String classId,
    String? sectionId,
    String? academicYearId,
    FeePaymentStatus? paymentStatus,
    int page = 1,
  }) async {
    final answer = await _api.request(
      APIEndpoint.feesSummary,
      query: {
        'institutionId': institutionId,
        'classId': classId,
        'sectionId': sectionId,
        'academicYearId': academicYearId,
        'paymentStatus': paymentStatus?.code,
        'page': page,
      },
      parse: FeeModels.summaryPage,
    );
    final meta = answer.meta;
    return FeeSummaryPage(
      summary: answer.data.summary,
      students: ItemsPage(
        answer.data.students,
        page: page,
        totalPages: meta is NumberedPage ? meta.totalPages : page,
      ),
    );
  }

  @override
  Future<FeeStructure> add(FeeStructureDraft draft) => _api.data(
    APIEndpoint.feeStructures,
    method: HttpMethod.post,
    body: FeeModels.addBody(draft),
    parse: FeeModels.structure,
  );

  @override
  Future<FeeStructure> edit(
    FeeStructure structure, {
    required List<FeeCategory> categories,
    required List<String> instalmentDates,
    bool confirmAffectsPaidAccounts = false,
  }) => _api.data(
    APIEndpoint.feeStructure(structure.id),
    method: HttpMethod.patch,
    body: FeeModels.editBody(
      structure,
      categories,
      instalmentDates,
      confirmAffectsPaidAccounts: confirmAffectsPaidAccounts,
    ),
    parse: FeeModels.structure,
  );

  @override
  Future<void> deactivate(String id) => _api.data(
    APIEndpoint.feeStructure(id),
    method: HttpMethod.delete,
    parse: (_) {},
  );

  @override
  Future<FeeTab> tab(String studentId, {String? academicYearId}) async {
    final answer = await _api.request(
      APIEndpoint.studentFeeAccount(studentId),
      query: {'academicYearId': academicYearId},
      parse: (raw) => raw == null ? null : FeeModels.account(raw),
    );
    return FeeTab(answer.data, FeeModels.years(answer.metaFields['years']));
  }

  @override
  Future<Uri> receiptLink(String receiptId) => _api.data(
    APIEndpoint.feeReceiptDownload(receiptId),
    parse: (raw) => Uri.parse(jsonObject(raw)['url'] as String),
  );

  @override
  Future<FeeAccount> setConcession(FeeAccount account, {required String amount, String? note}) => _api.data(
    APIEndpoint.feeAccountConcession(account.id),
    method: HttpMethod.put,
    body: FeeModels.concessionBody(account.version, amount, note),
    parse: FeeModels.account,
  );

  @override
  Future<FeeAccount> revertConcession(FeeAccount account) => _api.data(
    APIEndpoint.feeAccountConcession(account.id),
    method: HttpMethod.delete,
    query: {'version': account.version},
    parse: FeeModels.account,
  );

  @override
  Future<FeeAccount> setLineDiscount(FeeAccount account, String categoryId, String amount) => _api.data(
    APIEndpoint.feeAccountLineDiscount(account.id, categoryId),
    method: HttpMethod.put,
    body: {'version': account.version, 'discountAmount': amount},
    parse: FeeModels.account,
  );

  @override
  Future<FeeAccount> setInstalments(FeeAccount account, List<String> amounts) => _api.data(
    APIEndpoint.feeAccountInstalments(account.id),
    method: HttpMethod.put,
    body: FeeModels.instalmentsBody(account, amounts),
    parse: FeeModels.account,
  );

  @override
  Future<FeeReceipt> recordPayment(
    FeeAccount account,
    FeePaymentRequest request, {
    required String idempotencyKey,
  }) => _api.data(
    APIEndpoint.feeAccountPayments(account.id),
    method: HttpMethod.post,
    body: FeeModels.paymentBody(request),
    idempotencyKey: idempotencyKey,
    parse: FeeModels.paymentReceipt,
  );

  @override
  Future<FeeReceipt> cancelReceipt(FeeReceipt receipt, {required String reason}) => _api.data(
    APIEndpoint.feeReceiptCancel(receipt.id),
    method: HttpMethod.post,
    body: {'reason': reason.trim()},
    parse: FeeModels.paymentReceipt,
  );

  @override
  Future<FeeReceiptSettings> receiptSettings(String institutionId) =>
      _api.data(APIEndpoint.institutionFeeReceipt(institutionId), parse: FeeModels.receiptSettings);

  @override
  Future<FeeReceiptSettings> saveReceiptSettings(
    String institutionId,
    FeeReceiptChoice choice, {
    required int version,
  }) => _api.data(
    APIEndpoint.institutionFeeReceipt(institutionId),
    method: HttpMethod.put,
    body: {...FeeModels.receiptChoiceBody(choice), 'version': version},
    parse: FeeModels.receiptSettings,
  );

  @override
  Future<Uint8List> previewReceipt(String institutionId, FeeReceiptChoice choice) => _api.bytes(
    APIEndpoint.institutionFeeReceiptPreview(institutionId),
    body: FeeModels.receiptChoiceBody(choice),
  );
}
