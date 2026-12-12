import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';

/// The admission enquiries of an Institution (ADM-01 to ADM-06). Methods throw [ApiFailure].
abstract class AdmissionsRepository {
  /// ADM-01: [page] (from 1) of the enquiries of the Institution, newest first, for the year and status group of
  /// [filter] (every year and status for the default); [query] searches the name, the phone number and the enquiry
  /// number and is empty for no search, else at least two letters.
  Future<ItemsPage<Enquiry>> enquiries(
    String institutionId, {
    int page = 1,
    String query = '',
    EnquiryFilter filter = const EnquiryFilter(),
  });

  /// ADM-02: adds an enquiry to [institutionId], always New. The answer is the enquiry as ADM-03 reads it. 400
  /// `VALIDATION_FAILED` (a follow-up date in the past is `OUT_OF_RANGE`); 422 `YEAR_NOT_ACTIVE` when the Institution
  /// has no current year; 422 `REFERENCE_INACTIVE` for a class or staff member no longer active.
  Future<Enquiry> create(String institutionId, EnquiryDraft draft);

  /// ADM-04: changes the enquiry to what [draft] holds, from the version of [enquiry]; what [draft] leaves empty is
  /// cleared. The answer is the enquiry as ADM-03 reads it. 404 for an enquiry already removed; 409 `VERSION_CONFLICT`
  /// and `ENQUIRY_ALREADY_CONVERTED`.
  Future<Enquiry> update(Enquiry enquiry, EnquiryDraft draft);

  /// ADM-06: removes the enquiry from the list; nothing is deleted. 404 when already removed; 409
  /// `ENQUIRY_ALREADY_CONVERTED` once it became a student.
  Future<void> remove(String id);
}
