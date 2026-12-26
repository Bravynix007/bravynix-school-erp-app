import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/platform_dues/domain/platform_due.dart';

/// What BravyNix has charged the Owner's Society (API design 10.22). Methods throw [ApiFailure].
abstract class PlatformDuesRepository {
  /// BIL-01: the total still due and every due of the Society, newest first. It answers while the Owners
  /// are blocked, so a blocked Owner can still see what is owed.
  Future<PlatformDues> dues();

  /// BIL-02: one due of the Owner's own Society; 404 for any other.
  Future<PlatformDue> due(String id);

  /// BIL-03: the rate per student of each active Institution of the Society, today and from later dates. It answers
  /// while the Owners are blocked, like the dues.
  Future<List<InstitutionPriceRates>> priceRates();

  /// BIL-04: a new five-minute link to the PDF receipt of a Paid due; 404 once BravyNix has taken it back.
  Future<Uri> receiptLink(String id);

  /// BIL-05: a new five-minute link to the proof of the payment; 404 unless BravyNix shows it to the school.
  Future<Uri> paymentProofLink(String id);
}
