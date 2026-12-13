import 'package:bravynix_school_erp/core/model/gender.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/features/students/domain/student_draft.dart';
import 'package:equatable/equatable.dart';

/// One parent an admitted enquiry gives the new student (API design 10.29). [phone] is null when the enquiry holds no
/// number for the parent: the form asks for it before it saves.
class GuardianPrefill extends Equatable {
  const new({
    required this.firstName,
    required this.relation,
    required this.isPrimary,
    required this.isEmergencyContact,
    this.phone,
    this.email,
    this.occupation,
  });

  final String firstName;
  final GuardianRelation? relation;
  final Phone? phone;
  final String? email;
  final String? occupation;
  final bool isPrimary;
  final bool isEmergencyContact;

  @override
  List<Object?> get props => [firstName, relation, phone, email, occupation, isPrimary, isEmergencyContact];
}

/// What an Admitted enquiry fills in on the Add Student form (ADM-07): the child, the year and class they were admitted
/// to, and the parents. The section and the roll number are left for the person to choose. [fromEnquiryId] goes back
/// with the new student (STU-02), which links the two.
class StudentPrefill extends Equatable {
  const new({
    required this.fromEnquiryId,
    required this.firstName,
    required this.mobile,
    required this.academicYearId,
    required this.classId,
    this.lastName,
    this.gender,
    this.dateOfBirth,
    this.contactEmail,
    this.addressLine1,
    this.guardians = const [],
  });

  final String fromEnquiryId;
  final String firstName;
  final String? lastName;
  final Gender? gender;

  /// `YYYY-MM-DD`.
  final String? dateOfBirth;
  final Phone mobile;
  final String? contactEmail;
  final String? addressLine1;
  final String academicYearId;
  final String classId;
  final List<GuardianPrefill> guardians;

  @override
  List<Object?> get props => [
    fromEnquiryId,
    firstName,
    lastName,
    gender,
    dateOfBirth,
    mobile,
    contactEmail,
    addressLine1,
    academicYearId,
    classId,
    guardians,
  ];
}
