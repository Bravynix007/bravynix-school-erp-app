import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/model/gender.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/admissions/data/admissions_repository_impl.dart';
import 'package:bravynix_school_erp/features/admissions/data/enquiry_models.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/students/domain/student_draft.dart';
import 'package:bravynix_school_erp/features/students/domain/student_prefill.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/admissions.dart';
import '../../helpers/fake_http.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({AdmissionsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: AdmissionsRepositoryImpl(api: api), adapter: adapter);
  }

  Map<String, Object?> meta({int page = 1, int totalPages = 3}) => {
    'page': page,
    'limit': 20,
    'totalItems': 41,
    'totalPages': totalPages,
  };

  group('models', () {
    test('read an enquiry with only what the quick add holds, and one with every field', () {
      expect(EnquiryModels.enquiry(enquiryJson()), enquiry());
      final full = EnquiryModels.enquiry({
        ...enquiryJson(
          id: 'q2',
          firstName: 'Bala',
          lastName: 'Kumar',
          status: 5,
          followUpDate: '2026-12-22',
          assignedStaff: {'id': 'f1', 'name': 'Kavya Nair'},
          canConvert: true,
        ),
        'enquiryNo': 'ENQ/2026-27/0002',
        'studentPhone': {'countryCode': '91', 'number': '9000000001'},
        'email': 'bala@example.com',
        'gender': 1,
        'dateOfBirth': '2021-03-09',
        'fatherName': 'Kumar S',
        'motherName': 'Lata K',
        'fatherPhone': '9000000002',
        'motherPhone': '9000000003',
        'alternateContactNumber': '9000000004',
        'fatherOccupation': 'Engineer',
        'motherOccupation': 'Teacher',
        'residentialAddress': '12 Park Road',
        'previousSchoolName': 'Little Stars',
        'enquirySource': 3,
        'enquirySourceDetail': 'Mr Rao',
        'remarks': 'Wants the morning bus',
        'version': 5,
      });
      expect(full, fullEnquiry);
    });

    test('name the full name from the first and the last name', () {
      expect(enquiry().fullName, 'Asha Rao');
      expect(enquiry(lastName: null).fullName, 'Asha');
    });

    test('tell the open statuses from the ended ones, and group them as the list does', () {
      expect([for (final s in EnquiryStatus.values) s.isOpen], [true, true, true, true, false, false, false]);
      expect(EnquiryGroup.pending.statuses.every((status) => status.isOpen), isTrue);
      expect(EnquiryGroup.joined.statuses, [EnquiryStatus.admitted]);
      expect(EnquiryGroup.all.statuses, isEmpty);
    });
  });

  group('reading the list', () {
    test('asks for the Institution, the page and every status when no filter is set', () async {
      final (:repository, :adapter) = build(() => okReply([enquiryJson()], meta: meta(page: 2)));
      final page = await repository.enquiries('i1', page: 2);
      expect(adapter.requests.single.uri.path, '/v1/admission-enquiries');
      expect(adapter.requests.single.uri.queryParameters, {'institutionId': 'i1', 'page': '2'});
      expect(
        [page.items, page.page, page.totalPages, page.hasMore],
        [
          [enquiry()],
          2,
          3,
          true,
        ],
      );
    });

    test('narrows by search, year and the statuses of a group, which are repeated', () async {
      final (:repository, :adapter) = build(() => okReply(<Object?>[], meta: meta(totalPages: 1)));
      await repository.enquiries(
        'i1',
        query: 'asha',
        filter: const EnquiryFilter(academicYearId: 'y0', group: EnquiryGroup.pending),
      );
      final uri = adapter.requests.single.uri;
      expect(uri.queryParametersAll['q'], ['asha']);
      expect(uri.queryParametersAll['academicYearId'], ['y0']);
      expect(uri.queryParametersAll['enquiryStatus'], ['1', '2', '3', '4']);
    });

    test('takes an answer without page numbers as the whole list', () async {
      final (:repository, adapter: _) = build(() => okReply([enquiryJson()]));
      final page = await repository.enquiries('i1');
      expect([page.page, page.totalPages, page.hasMore], [1, 1, false]);
    });
  });

  group('adding', () {
    test('sends the four fields of the quick add and nothing else', () async {
      final (:repository, :adapter) = build(() => okReply(enquiryJson(), status: 201));
      expect(await repository.create('i1', quickDraft), enquiry());
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.data, {
        'institutionId': 'i1',
        'studentFirstName': 'Asha',
        'classId': 'k1',
        'studentPhone': {'countryCode': '91', 'number': '9876543210'},
        'email': 'parent@example.com',
      });
    });

    test('sends every field of the full enquiry, with the codes of the choices', () async {
      final (:repository, :adapter) = build(() => okReply(enquiryJson(), status: 201));
      await repository.create(
        'i1',
        const EnquiryDraft(
          firstName: 'Bala',
          lastName: 'Kumar',
          classId: 'k1',
          phone: Phone(countryCode: '91', number: '9000000001'),
          email: 'bala@example.com',
          gender: Gender.female,
          dateOfBirth: '2021-03-09',
          fatherName: 'Kumar S',
          motherName: 'Lata K',
          fatherPhone: '9000000002',
          motherPhone: '9000000003',
          alternateContact: '9000000004',
          fatherOccupation: 'Engineer',
          motherOccupation: 'Teacher',
          address: '12 Park Road',
          previousSchool: 'Little Stars',
          source: EnquirySource.website,
          sourceDetail: 'Ad',
          followUpDate: '2026-12-22',
          remarks: 'Morning bus',
          assignedStaffId: 'f1',
        ),
      );
      expect(adapter.requests.single.data, {
        'institutionId': 'i1',
        'studentFirstName': 'Bala',
        'classId': 'k1',
        'studentPhone': {'countryCode': '91', 'number': '9000000001'},
        'email': 'bala@example.com',
        'studentLastName': 'Kumar',
        'gender': 2,
        'dateOfBirth': '2021-03-09',
        'fatherName': 'Kumar S',
        'motherName': 'Lata K',
        'fatherPhone': '9000000002',
        'motherPhone': '9000000003',
        'alternateContactNumber': '9000000004',
        'fatherOccupation': 'Engineer',
        'motherOccupation': 'Teacher',
        'residentialAddress': '12 Park Road',
        'previousSchoolName': 'Little Stars',
        'enquirySource': 7,
        'enquirySourceDetail': 'Ad',
        'followUpDate': '2026-12-22',
        'remarks': 'Morning bus',
        'assignedStaffMemberId': 'f1',
      });
    });
  });

  group('changing', () {
    test('sends the version read and only what differs, so an old follow-up date is not sent to be refused', () async {
      final (:repository, :adapter) = build(() => okReply(enquiryJson()));
      final held = enquiry(followUpDate: '2026-12-01');
      await repository.update(
        held,
        const EnquiryDraft(
          firstName: 'Asha',
          lastName: 'Rao',
          classId: 'k1',
          phone: Phone(countryCode: '91', number: '9876543210'),
          email: 'parent@example.com',
          followUpDate: '2026-12-01',
          remarks: 'Called twice',
        ),
      );
      final request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.uri.path, '/v1/admission-enquiries/q1');
      expect(request.data, {'version': 3, 'remarks': 'Called twice'});
    });

    test('clears what was emptied with null, and sends a changed phone, gender, source and person', () async {
      final (:repository, :adapter) = build(() => okReply(enquiryJson()));
      await repository.update(
        fullEnquiry,
        const EnquiryDraft(
          firstName: 'Bala',
          classId: 'k2',
          phone: Phone(countryCode: '91', number: '9000000009'),
          email: 'bala@example.com',
          gender: Gender.other,
          dateOfBirth: '2021-03-09',
          fatherName: 'Kumar S',
          motherName: 'Lata K',
          fatherPhone: '9000000002',
          motherPhone: '9000000003',
          alternateContact: '9000000004',
          fatherOccupation: 'Engineer',
          motherOccupation: 'Teacher',
          address: '12 Park Road',
          previousSchool: 'Little Stars',
          source: EnquirySource.other,
          sourceDetail: 'Mr Rao',
          followUpDate: '2026-12-22',
          remarks: 'Wants the morning bus',
        ),
      );
      expect(adapter.requests.single.data, {
        'version': 5,
        'studentLastName': null,
        'classId': 'k2',
        'studentPhone': {'countryCode': '91', 'number': '9000000009'},
        'gender': 3,
        'enquirySource': 9,
        'assignedStaffMemberId': null,
      });
    });
  });

  test('removes an enquiry by its ID', () async {
    final (:repository, :adapter) = build(() => okReply({'id': 'q/1', 'status': 0}));
    await repository.remove('q/1');
    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.requests.single.uri.path, '/v1/admission-enquiries/q%2F1');
  });

  test('reads one enquiry by its ID', () async {
    final (:repository, :adapter) = build(() => okReply(enquiryJson()));
    expect(await repository.enquiry('q/1'), enquiry());
    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.uri.path, '/v1/admission-enquiries/q%2F1');
  });

  group('following up', () {
    test('sends the version read, the new status, and the date and remark when there are any', () async {
      final (:repository, :adapter) = build(() => okReply(enquiryJson()));
      final saved = await repository.followUp(
        enquiry(),
        const FollowUpDraft(status: EnquiryStatus.interested, followUpDate: '2026-12-30', remarks: 'Visit Friday'),
      );
      expect(saved.status, EnquiryStatus.interested);
      final request = adapter.requests.single;
      expect([request.method, request.uri.path], ['POST', '/v1/admission-enquiries/q1/follow-up']);
      expect(request.data, {
        'version': 3,
        'enquiryStatus': 4,
        'followUpDate': '2026-12-30',
        'remarks': 'Visit Friday',
      });
    });

    test('sends a date and a remark the person cleared as null, because a field left out is kept', () async {
      final (:repository, :adapter) = build(() => okReply(enquiryJson()));
      await repository.followUp(
        enquiry(),
        const FollowUpDraft(status: EnquiryStatus.interested, clearsFollowUpDate: true, clearsRemarks: true),
      );
      expect(adapter.requests.single.data, {'version': 3, 'enquiryStatus': 4, 'followUpDate': null, 'remarks': null});
    });

    test('leaves out a date and a remark that were not given', () async {
      final (:repository, :adapter) = build(() => okReply(enquiryJson(status: 6)));
      await repository.followUp(enquiry(), const FollowUpDraft(status: EnquiryStatus.notInterested));
      expect(adapter.requests.single.data, {'version': 3, 'enquiryStatus': 6});
    });
  });

  group('the student draft', () {
    Map<String, Object?> draftJson({Object? motherPhone, Object? address = const {'line1': 'Kochi'}}) => {
      'fromEnquiryId': 'q1',
      'institutionId': 'i1',
      'firstName': 'Aarav',
      'lastName': null,
      'gender': 1,
      'dateOfBirth': '2018-04-02',
      'mobile': {'countryCode': '91', 'number': '9876500100'},
      'contactEmail': 'parent@example.com',
      'address': address,
      'enrolment': {'academicYearId': 'y1', 'classId': 'k1', 'sectionId': null, 'rollNumber': null},
      'guardians': [
        {
          'firstName': 'Ravi Menon',
          'lastName': null,
          'relation': 1,
          'phone': {'countryCode': '91', 'number': '9876500101'},
          'email': 'parent@example.com',
          'occupation': 'Engineer',
          'isPrimary': true,
          'isEmergencyContact': true,
        },
        {
          'firstName': 'Sita Menon',
          'lastName': null,
          'relation': 2,
          'phone': motherPhone,
          'email': null,
          'occupation': null,
          'isPrimary': false,
          'isEmergencyContact': false,
        },
      ],
    };

    test('is read with the father first and a parent without a number kept as none', () async {
      final (:repository, :adapter) = build(() => okReply(draftJson()));
      final draft = await repository.studentDraft('q1');
      expect(adapter.requests.single.uri.path, '/v1/admission-enquiries/q1/student-draft');
      expect(draft.fromEnquiryId, 'q1');
      expect(
        [draft.firstName, draft.lastName, draft.gender, draft.dateOfBirth],
        ['Aarav', null, Gender.male, '2018-04-02'],
      );
      expect(draft.mobile, const Phone(countryCode: '91', number: '9876500100'));
      expect([draft.addressLine1, draft.academicYearId, draft.classId], ['Kochi', 'y1', 'k1']);
      expect(draft.guardians, const [
        GuardianPrefill(
          firstName: 'Ravi Menon',
          relation: GuardianRelation.father,
          phone: Phone(countryCode: '91', number: '9876500101'),
          email: 'parent@example.com',
          occupation: 'Engineer',
          isPrimary: true,
          isEmergencyContact: true,
        ),
        GuardianPrefill(
          firstName: 'Sita Menon',
          relation: GuardianRelation.mother,
          isPrimary: false,
          isEmergencyContact: false,
        ),
      ]);
    });

    test('has no address when the enquiry gave none', () async {
      final (:repository, adapter: _) = build(() => okReply(draftJson(address: null)));
      expect((await repository.studentDraft('q1')).addressLine1, isNull);
    });
  });
}
