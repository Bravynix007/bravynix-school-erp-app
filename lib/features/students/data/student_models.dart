import 'package:bravynix_school_erp/core/model/address.dart';
import 'package:bravynix_school_erp/core/model/gender.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/students/domain/promotion.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/features/students/domain/student_draft.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';

/// JSON → domain for STU-01 to STU-03, and the bodies of STU-02 and STU-04. Unknown fields are ignored, as /v1 only
/// ever adds fields (API design 5.2).
abstract final class StudentModels {
  static StudentPlacement _placement(Object? raw) {
    final json = jsonObject(raw);
    return StudentPlacement(
      academicYearId: json['academicYearId'] as String,
      classId: json['classId'] as String,
      sectionId: json['sectionId'] as String,
      rollNumber: json['rollNumber'] as String,
      startDate: json['startDate'] as String,
    );
  }

  static StudentSummary summary(Object? raw) {
    final json = jsonObject(raw);
    return StudentSummary(
      id: json['id'] as String,
      institutionId: json['institutionId'] as String,
      admissionNo: json['admissionNo'] as String?,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      photoFileId: json['photoFileId'] as String?,
      placement: _placement(json['placement']),
      isBlocked: json['isBlocked'] as bool,
      version: (json['version'] as num).toInt(),
    );
  }

  static List<StudentSummary> summaries(Object? raw) => [for (final item in jsonList(raw)) summary(item)];

  /// A student as STU-02 answers: who it is; the rest is read when a screen needs it.
  static Student student(Object? raw) {
    final json = jsonObject(raw);
    return Student(
      id: json['id'] as String,
      institutionId: json['institutionId'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
    );
  }

  static Guardian _readGuardian(Object? raw) {
    final json = jsonObject(raw);
    return Guardian(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      relation: GuardianRelation.fromCode(json['relation']),
      phone: Phone.fromJson(json['phone']),
      alternatePhone: json['alternatePhone'] as String?,
      email: json['email'] as String?,
      occupation: json['occupation'] as String?,
      isPrimary: json['isPrimary'] as bool,
      isEmergencyContact: json['isEmergencyContact'] as bool,
      version: (json['version'] as num).toInt(),
    );
  }

  /// The `identity` of STU-03, and the answer of STU-10.
  static StudentIdentity identity(Object? raw) {
    final json = jsonObject(raw);
    return StudentIdentity(
      aadhaarMasked: json['aadhaarMasked'] as String?,
      birthCertificateNumber: json['birthCertificateNumber'] as String?,
    );
  }

  /// A student as STU-03 answers an Owner or Admin. `status` 1 is active.
  static StudentRecord record(Object? raw) {
    final json = jsonObject(raw);
    return StudentRecord(
      id: json['id'] as String,
      institutionId: json['institutionId'] as String,
      admissionNo: json['admissionNo'] as String?,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      gender: Gender.fromCode(json['gender']),
      dateOfBirth: json['dateOfBirth'] as String?,
      bloodGroup: json['bloodGroup'] as String?,
      nationality: json['nationality'] as String?,
      photoFileId: json['photoFileId'] as String?,
      admissionDate: json['admissionDate'] as String?,
      contactEmail: json['contactEmail'] as String?,
      mobile: json['mobile'] == null ? null : Phone.fromJson(json['mobile']),
      alternateNumber: json['alternateNumber'] as String?,
      address: Address.fromJson(json['address']),
      placement: json['placement'] == null ? null : _placement(json['placement']),
      guardians: [for (final item in jsonList(json['guardians'])) _readGuardian(item)],
      identity: identity(json['identity']),
      isBlocked: json['isBlocked'] as bool,
      isActive: json['status'] == 1,
      version: (json['version'] as num).toInt(),
    );
  }

  /// STU-02: what is set is sent; what is empty is left out. The numbers go in `identity` only when one is given.
  static Map<String, Object?> createBody(
    String institutionId,
    StudentDraft draft,
    EnrolmentDraft enrolment,
    List<GuardianDraft> guardians,
    IdentityDraft identity, {
    String? fromEnquiryId,
  }) => {
    'institutionId': institutionId,
    'fromEnquiryId': ?fromEnquiryId,
    ..._details(draft),
    if (draft.admissionDate != null) 'admissionDate': draft.admissionDate,
    'enrolment': {
      'academicYearId': enrolment.academicYearId,
      'classId': enrolment.classId,
      'sectionId': enrolment.sectionId,
      'rollNumber': enrolment.rollNumber,
    },
    'guardians': [for (final guardian in guardians) guardianBody(guardian)],
    if (!identity.isEmpty)
      'identity': {
        if (identity.aadhaarNumber != null) 'aadhaarNumber': identity.aadhaarNumber,
        if (identity.birthCertificateNumber != null) 'birthCertificateNumber': identity.birthCertificateNumber,
      },
  };

  /// The target of STU-09 and PRM-01: all three parts, or all three `null` to complete the final class (a part left out
  /// is 400).
  static Map<String, Object?> promotionTarget(PromotionTarget? target) => {
    'toAcademicYearId': target?.academicYearId,
    'toClassId': target?.classId,
    'toSectionId': target?.sectionId,
  };

  /// What PRM-01 answers: the count, and why each student left behind was. A reason this version does not know is left
  /// out of the list, not of the count.
  static ({int promotedCount, List<SkipReason> skipped}) promotionResult(Object? raw) {
    final json = jsonObject(raw);
    return (
      promotedCount: (json['promotedCount'] as num).toInt(),
      skipped: [
        for (final item in jsonList(json['skipped'])) ?SkipReason.fromCode(jsonObject(item)['reason']),
      ],
    );
  }

  /// STU-04: every personal and contact field, with `null` for what the form left empty, so clearing a field clears it
  /// (an omitted one stays). The photo is sent only when a new one was uploaded, and the placement, guardians and
  /// identity have their own endpoints.
  static Map<String, Object?> updateBody(StudentDraft draft, int version) => {
    'version': version,
    ..._details(draft, clearing: true),
    'admissionDate': draft.admissionDate,
  };

  static Map<String, Object?> _details(StudentDraft draft, {bool clearing = false}) {
    final address = draft.address;
    return {
      'firstName': draft.firstName,
      'mobile': draft.mobile.toJson(),
      for (final entry in {
        'lastName': draft.lastName,
        'gender': draft.gender?.code,
        'dateOfBirth': draft.dateOfBirth,
        'bloodGroup': draft.bloodGroup,
        'nationality': draft.nationality,
        'admissionNo': draft.admissionNo,
        'contactEmail': draft.contactEmail,
        'alternateNumber': draft.alternateNumber,
      }.entries)
        if (clearing || entry.value != null) entry.key: entry.value,
      // A photo is never cleared here: no photo chosen leaves the one the record has.
      if (draft.photoFileId != null) 'photoFileId': draft.photoFileId,
      if (clearing || !address.isEmpty) 'address': address.toJson(clearing: clearing),
    };
  }

  /// One guardian: a row of STU-02 and the body of GDN-02, where what is empty is left out; or, with [version], the
  /// changes of GDN-03, where a field left empty is cleared and the primary mark is sent only to give it (another
  /// guardian takes it away).
  static Map<String, Object?> guardianBody(GuardianDraft guardian, {int? version}) {
    final edit = version != null;
    return {
      'version': ?version,
      'firstName': guardian.firstName,
      'phone': guardian.phone.toJson(),
      if (!edit || guardian.isPrimary) 'isPrimary': guardian.isPrimary,
      'isEmergencyContact': guardian.isEmergencyContact,
      'relation': ?guardian.relation?.code,
      for (final entry in {
        'lastName': guardian.lastName,
        'alternatePhone': guardian.alternatePhone,
        'email': guardian.email,
        'occupation': guardian.occupation,
      }.entries)
        if (edit || entry.value != null) entry.key: entry.value,
    };
  }
}
