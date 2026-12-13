import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_envelope.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/features/admissions/data/enquiry_models.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/students/domain/student_prefill.dart';

class AdmissionsRepositoryImpl implements AdmissionsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<ItemsPage<Enquiry>> enquiries(
    String institutionId, {
    int page = 1,
    String query = '',
    EnquiryFilter filter = const EnquiryFilter(),
  }) async {
    final answer = await _api.request(
      'admission-enquiries',
      query: {
        'institutionId': institutionId,
        'page': page,
        'q': query.isEmpty ? null : query,
        'academicYearId': filter.academicYearId,
        if (filter.group.statuses.isNotEmpty) 'enquiryStatus': [for (final s in filter.group.statuses) s.code],
      },
      parse: EnquiryModels.enquiries,
    );
    // An answer without page numbers is the whole list.
    final meta = answer.meta;
    return ItemsPage(answer.data, page: page, totalPages: meta is NumberedPage ? meta.totalPages : page);
  }

  @override
  Future<Enquiry> enquiry(String id) =>
      _api.data('admission-enquiries/${Uri.encodeComponent(id)}', parse: EnquiryModels.enquiry);

  @override
  Future<Enquiry> create(String institutionId, EnquiryDraft draft) => _api.data(
    'admission-enquiries',
    method: HttpMethod.post,
    body: EnquiryModels.createBody(institutionId, draft),
    parse: EnquiryModels.enquiry,
  );

  @override
  Future<Enquiry> update(Enquiry enquiry, EnquiryDraft draft) => _api.data(
    'admission-enquiries/${Uri.encodeComponent(enquiry.id)}',
    method: HttpMethod.patch,
    body: EnquiryModels.changeBody(enquiry, draft),
    parse: EnquiryModels.enquiry,
  );

  @override
  Future<void> remove(String id) =>
      _api.data('admission-enquiries/${Uri.encodeComponent(id)}', method: HttpMethod.delete, parse: (_) {});

  @override
  Future<Enquiry> followUp(Enquiry enquiry, FollowUpDraft draft) => _api.data(
    'admission-enquiries/${Uri.encodeComponent(enquiry.id)}/follow-up',
    method: HttpMethod.post,
    body: EnquiryModels.followUpBody(enquiry, draft),
    parse: EnquiryModels.enquiry,
  );

  @override
  Future<StudentPrefill> studentDraft(String id) => _api.data(
    'admission-enquiries/${Uri.encodeComponent(id)}/student-draft',
    parse: EnquiryModels.studentDraft,
  );
}
