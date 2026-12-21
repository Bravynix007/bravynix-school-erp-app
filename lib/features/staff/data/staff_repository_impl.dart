import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_envelope.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/features/staff/data/staff_models.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_draft.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_member.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_repository.dart';

class StaffRepositoryImpl implements StaffRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<ItemsPage<StaffSummary>> staff(String institutionId, {int page = 1, String query = ''}) async {
    final answer = await _api.request(
      APIEndpoint.staff,
      query: {'institutionId': institutionId, 'page': page, 'q': query.isEmpty ? null : query},
      parse: StaffModels.summaries,
    );
    // An answer without page numbers is the whole list.
    final meta = answer.meta;
    return ItemsPage(answer.data, page: page, totalPages: meta is NumberedPage ? meta.totalPages : page);
  }

  @override
  Future<StaffMember> member(String id) => _api.data(APIEndpoint.staffMember(id), parse: StaffModels.member);

  @override
  Future<StaffMember> create(String institutionId, StaffDraft draft) => _api.data(
    APIEndpoint.staff,
    method: HttpMethod.post,
    body: StaffModels.createBody(institutionId, draft),
    parse: StaffModels.member,
  );

  @override
  Future<StaffMember> update(String id, int version, StaffDraft draft) => _api.data(
    APIEndpoint.staffMember(id),
    method: HttpMethod.patch,
    body: StaffModels.updateBody(draft, version),
    parse: StaffModels.member,
  );

  @override
  Future<void> deactivate(String id) =>
      _api.data(APIEndpoint.staffMember(id), method: HttpMethod.delete, parse: (_) {});

  @override
  Future<StaffMember> block(String id) =>
      _api.data(APIEndpoint.staffMemberBlock(id), method: HttpMethod.post, parse: StaffModels.member);

  @override
  Future<StaffMember> unblock(String id) =>
      _api.data(APIEndpoint.staffMemberUnblock(id), method: HttpMethod.post, parse: StaffModels.member);

  @override
  Future<StaffMember> setPhoto(String id, String? photoFileId) => _api.data(
    APIEndpoint.staffMemberPhoto(id),
    method: HttpMethod.put,
    body: {'photoFileId': photoFileId},
    parse: StaffModels.member,
  );

  @override
  Future<StaffMember> setSubjects(String id, List<String> subjectIds) => _api.data(
    APIEndpoint.staffMemberSubjects(id),
    method: HttpMethod.put,
    body: {'subjectIds': subjectIds},
    parse: StaffModels.member,
  );

  @override
  Future<StaffMember> setInstitutions(String id, List<String> institutionIds) => _api.data(
    APIEndpoint.staffMemberInstitutions(id),
    method: HttpMethod.put,
    body: {'institutionIds': institutionIds},
    parse: StaffModels.member,
  );

  @override
  Future<ClassTeacherAssignment?> setClassTeacher(String id, {required String academicYearId, String? sectionId}) =>
      _api.data(
        APIEndpoint.staffMemberClassTeacher(id),
        method: HttpMethod.put,
        body: {'academicYearId': academicYearId, 'sectionId': sectionId},
        parse: (raw) => raw == null ? null : StaffModels.classTeacher(raw),
      );

  @override
  Future<String?> setAadhaar(String id, String? aadhaar) => _api.data(
    APIEndpoint.staffMemberIdentity(id),
    method: HttpMethod.put,
    body: {'aadhaar': aadhaar},
    parse: (raw) => jsonObject(raw)['aadhaarMasked'] as String?,
  );

  @override
  Future<String> revealAadhaar(String id, {required String reason}) => _api.data(
    APIEndpoint.staffMemberIdentityReveal(id),
    method: HttpMethod.post,
    body: {'field': 'aadhaar', 'reason': reason},
    parse: (raw) => jsonObject(raw)['value'] as String,
  );
}
