import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/platform_dues/data/platform_due_models.dart';
import 'package:bravynix_school_erp/features/platform_dues/domain/platform_due.dart';
import 'package:bravynix_school_erp/features/platform_dues/domain/platform_dues_repository.dart';

class PlatformDuesRepositoryImpl implements PlatformDuesRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<PlatformDues> dues() => _api.data(APIEndpoint.platformDues, parse: PlatformDueModels.dues);

  @override
  Future<PlatformDue> due(String id) => _api.data(APIEndpoint.platformDue(id), parse: PlatformDueModels.due);

  @override
  Future<List<InstitutionPriceRates>> priceRates() =>
      _api.data(APIEndpoint.platformPriceRates, parse: PlatformDueModels.priceRates);

  @override
  Future<Uri> receiptLink(String id) =>
      _api.data(APIEndpoint.platformDueReceipt(id), parse: PlatformDueModels.fileLink);

  @override
  Future<Uri> paymentProofLink(String id) =>
      _api.data(APIEndpoint.platformDuePaymentProof(id), parse: PlatformDueModels.fileLink);
}
