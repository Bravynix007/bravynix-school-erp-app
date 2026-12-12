import 'package:bravynix_school_erp/core/model/gender.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';

/// JSON → domain for ADM-01 to ADM-04, and the bodies of ADM-02 and ADM-04. Unknown fields are ignored, as /v1 only ever
/// adds fields (API design 5.2).
abstract final class EnquiryModels {
  static Enquiry enquiry(Object? raw) {
    final json = jsonObject(raw);
    final schoolClass = jsonObject(json['class']);
    final staff = json['assignedStaff'];
    return Enquiry(
      id: json['id'] as String,
      enquiryNo: json['enquiryNo'] as String,
      institutionId: json['institutionId'] as String,
      academicYearId: json['academicYearId'] as String,
      firstName: json['studentFirstName'] as String,
      lastName: json['studentLastName'] as String?,
      classId: schoolClass['id'] as String,
      className: schoolClass['name'] as String,
      phone: Phone.fromJson(json['studentPhone']),
      email: json['email'] as String,
      gender: Gender.fromCode(json['gender']),
      dateOfBirth: json['dateOfBirth'] as String?,
      fatherName: json['fatherName'] as String?,
      motherName: json['motherName'] as String?,
      fatherPhone: json['fatherPhone'] as String?,
      motherPhone: json['motherPhone'] as String?,
      alternateContact: json['alternateContactNumber'] as String?,
      fatherOccupation: json['fatherOccupation'] as String?,
      motherOccupation: json['motherOccupation'] as String?,
      address: json['residentialAddress'] as String?,
      previousSchool: json['previousSchoolName'] as String?,
      source: EnquirySource.fromCode(json['enquirySource']),
      sourceDetail: json['enquirySourceDetail'] as String?,
      status: EnquiryStatus.fromCode(json['enquiryStatus']),
      followUpDate: json['followUpDate'] as String?,
      remarks: json['remarks'] as String?,
      assignedStaff: staff == null
          ? null
          : EnquiryStaff(id: jsonObject(staff)['id'] as String, name: jsonObject(staff)['name'] as String),
      convertedStudentId: json['convertedStudentId'] as String?,
      canConvert: json['canConvert'] as bool,
      version: (json['version'] as num).toInt(),
    );
  }

  static List<Enquiry> enquiries(Object? raw) => [for (final item in jsonList(raw)) enquiry(item)];

  /// ADM-02: what the draft holds; an optional field left empty is left out.
  static Map<String, Object?> createBody(String institutionId, EnquiryDraft draft) => {
    'institutionId': institutionId,
    'studentFirstName': draft.firstName,
    'classId': draft.classId,
    'studentPhone': draft.phone.toJson(),
    'email': draft.email,
    'studentLastName': ?draft.lastName,
    if (draft.gender != null) 'gender': draft.gender!.code,
    'dateOfBirth': ?draft.dateOfBirth,
    'fatherName': ?draft.fatherName,
    'motherName': ?draft.motherName,
    'fatherPhone': ?draft.fatherPhone,
    'motherPhone': ?draft.motherPhone,
    'alternateContactNumber': ?draft.alternateContact,
    'fatherOccupation': ?draft.fatherOccupation,
    'motherOccupation': ?draft.motherOccupation,
    'residentialAddress': ?draft.address,
    'previousSchoolName': ?draft.previousSchool,
    if (draft.source != null) 'enquirySource': draft.source!.code,
    'enquirySourceDetail': ?draft.sourceDetail,
    'followUpDate': ?draft.followUpDate,
    'remarks': ?draft.remarks,
    'assignedStaffMemberId': ?draft.assignedStaffId,
  };

  /// ADM-04: the version read, and only what differs from the enquiry, so an old follow-up date that was not touched is not
  /// sent to be refused as past; a field cleared is sent as null.
  static Map<String, Object?> changeBody(Enquiry enquiry, EnquiryDraft draft) {
    final body = <String, Object?>{'version': enquiry.version};
    void change(String field, Object? before, Object? after, [Object? Function(Object?)? send]) {
      if (before != after) body[field] = after == null || send == null ? after : send(after);
    }

    change('studentFirstName', enquiry.firstName, draft.firstName);
    change('studentLastName', enquiry.lastName, draft.lastName);
    change('classId', enquiry.classId, draft.classId);
    change('studentPhone', enquiry.phone, draft.phone, (phone) => (phone! as Phone).toJson());
    change('email', enquiry.email, draft.email);
    change('gender', enquiry.gender, draft.gender, (gender) => (gender! as Gender).code);
    change('dateOfBirth', enquiry.dateOfBirth, draft.dateOfBirth);
    change('fatherName', enquiry.fatherName, draft.fatherName);
    change('motherName', enquiry.motherName, draft.motherName);
    change('fatherPhone', enquiry.fatherPhone, draft.fatherPhone);
    change('motherPhone', enquiry.motherPhone, draft.motherPhone);
    change('alternateContactNumber', enquiry.alternateContact, draft.alternateContact);
    change('fatherOccupation', enquiry.fatherOccupation, draft.fatherOccupation);
    change('motherOccupation', enquiry.motherOccupation, draft.motherOccupation);
    change('residentialAddress', enquiry.address, draft.address);
    change('previousSchoolName', enquiry.previousSchool, draft.previousSchool);
    change('enquirySource', enquiry.source, draft.source, (source) => (source! as EnquirySource).code);
    change('enquirySourceDetail', enquiry.sourceDetail, draft.sourceDetail);
    change('followUpDate', enquiry.followUpDate, draft.followUpDate);
    change('remarks', enquiry.remarks, draft.remarks);
    change('assignedStaffMemberId', enquiry.assignedStaff?.id, draft.assignedStaffId);
    return body;
  }
}
