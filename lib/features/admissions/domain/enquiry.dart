import 'package:bravynix_school_erp/core/model/gender.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:equatable/equatable.dart';

/// PRD 7.13, API design 10.29: 1 New, 2 Follow up, 3 Visited, 4 Interested, 5 Admitted, 6 Not interested, 7 Closed.
enum EnquiryStatus {
  newEnquiry(1),
  followUp(2),
  visited(3),
  interested(4),
  admitted(5),
  notInterested(6),
  closed(7);

  new(this.code);

  final int code;

  /// New, Follow up, Visited and Interested: the enquiry is still being followed ("Pending" in the PRD).
  bool get isOpen => code <= 4;

  static EnquiryStatus fromCode(Object? code) => values.firstWhere((status) => status.code == code);
}

/// Where the enquiry came from (API design 10.29): 1 Walk-in to 9 Other.
enum EnquirySource {
  walkIn(1),
  phoneCall(2),
  reference(3),
  newspaper(4),
  pamphlet(5),
  hoarding(6),
  website(7),
  socialMedia(8),
  other(9);

  new(this.code);

  final int code;

  static EnquirySource? fromCode(Object? code) {
    for (final source in values) {
      if (source.code == code) return source;
    }
    return null;
  }
}

/// The groups of the list's status filter: "Pending" is any open status and "Joined" is Admitted (PRD 7.13).
enum EnquiryGroup {
  all([]),
  pending([EnquiryStatus.newEnquiry, EnquiryStatus.followUp, EnquiryStatus.visited, EnquiryStatus.interested]),
  joined([EnquiryStatus.admitted]),
  ended([EnquiryStatus.notInterested, EnquiryStatus.closed]);

  new(this.statuses);

  /// The statuses the group asks for; none for every status.
  final List<EnquiryStatus> statuses;
}

/// What the list of enquiries is narrowed to: a year (every year when null) and a group of statuses.
class EnquiryFilter extends Equatable {
  const new({this.academicYearId, this.group = EnquiryGroup.all});

  final String? academicYearId;
  final EnquiryGroup group;

  bool get isEmpty => academicYearId == null && group == EnquiryGroup.all;

  EnquiryFilter copyWith({String? Function()? academicYearId, EnquiryGroup? group}) => EnquiryFilter(
    academicYearId: academicYearId == null ? this.academicYearId : academicYearId(),
    group: group ?? this.group,
  );

  @override
  List<Object?> get props => [academicYearId, group];
}

/// A person named by an ID, as an enquiry names the staff member it is given to.
class EnquiryStaff extends Equatable {
  const new({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// One admission enquiry as ADM-01 and ADM-03 answer it (API design 10.29, PRD 7.13).
class Enquiry extends Equatable {
  const new({
    required this.id,
    required this.enquiryNo,
    required this.institutionId,
    required this.academicYearId,
    required this.firstName,
    required this.classId,
    required this.className,
    required this.phone,
    required this.email,
    required this.status,
    required this.canConvert,
    required this.version,
    this.lastName,
    this.gender,
    this.dateOfBirth,
    this.fatherName,
    this.motherName,
    this.fatherPhone,
    this.motherPhone,
    this.alternateContact,
    this.fatherOccupation,
    this.motherOccupation,
    this.address,
    this.previousSchool,
    this.source,
    this.sourceDetail,
    this.followUpDate,
    this.remarks,
    this.assignedStaff,
    this.convertedStudentId,
  });

  final String id;
  final String enquiryNo;
  final String institutionId;
  final String academicYearId;
  final String firstName;
  final String? lastName;
  final String classId;
  final String className;

  /// The number to call about the child.
  final Phone phone;
  final String email;
  final Gender? gender;

  /// `YYYY-MM-DD`.
  final String? dateOfBirth;
  final String? fatherName;
  final String? motherName;
  final String? fatherPhone;
  final String? motherPhone;
  final String? alternateContact;
  final String? fatherOccupation;
  final String? motherOccupation;
  final String? address;
  final String? previousSchool;
  final EnquirySource? source;
  final String? sourceDetail;
  final EnquiryStatus status;

  /// `YYYY-MM-DD`; none once the enquiry ended.
  final String? followUpDate;
  final String? remarks;
  final EnquiryStaff? assignedStaff;

  /// The student this enquiry became, once it did.
  final String? convertedStudentId;

  /// Convert to student is offered: Admitted and not yet a student.
  final bool canConvert;
  final int version;

  /// First name and last name, as one line.
  String get fullName => [firstName, ?lastName].join(' ');

  /// The day to follow up, while there is something to follow up: the server keeps the date of an Admitted or ended
  /// enquiry, but it no longer means anything.
  String? get nextFollowUp => status.isOpen ? followUpDate : null;

  @override
  List<Object?> get props => [
    id,
    enquiryNo,
    institutionId,
    academicYearId,
    firstName,
    lastName,
    classId,
    className,
    phone,
    email,
    gender,
    dateOfBirth,
    fatherName,
    motherName,
    fatherPhone,
    motherPhone,
    alternateContact,
    fatherOccupation,
    motherOccupation,
    address,
    previousSchool,
    source,
    sourceDetail,
    status,
    followUpDate,
    remarks,
    assignedStaff,
    convertedStudentId,
    canConvert,
    version,
  ];
}

/// What an enquiry form holds when it is sent (ADM-02, ADM-04). An optional field left empty is null: on a new enquiry
/// that leaves it out, on a change it clears it.
class EnquiryDraft extends Equatable {
  const new({
    required this.firstName,
    required this.classId,
    required this.phone,
    required this.email,
    this.lastName,
    this.gender,
    this.dateOfBirth,
    this.fatherName,
    this.motherName,
    this.fatherPhone,
    this.motherPhone,
    this.alternateContact,
    this.fatherOccupation,
    this.motherOccupation,
    this.address,
    this.previousSchool,
    this.source,
    this.sourceDetail,
    this.followUpDate,
    this.remarks,
    this.assignedStaffId,
  });

  final String firstName;
  final String? lastName;
  final String classId;
  final Phone phone;
  final String email;
  final Gender? gender;
  final String? dateOfBirth;
  final String? fatherName;
  final String? motherName;
  final String? fatherPhone;
  final String? motherPhone;
  final String? alternateContact;
  final String? fatherOccupation;
  final String? motherOccupation;
  final String? address;
  final String? previousSchool;
  final EnquirySource? source;
  final String? sourceDetail;
  final String? followUpDate;
  final String? remarks;
  final String? assignedStaffId;

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    classId,
    phone,
    email,
    gender,
    dateOfBirth,
    fatherName,
    motherName,
    fatherPhone,
    motherPhone,
    alternateContact,
    fatherOccupation,
    motherOccupation,
    address,
    previousSchool,
    source,
    sourceDetail,
    followUpDate,
    remarks,
    assignedStaffId,
  ];
}

/// What a follow-up holds when it is sent (ADM-05): the new status, and for an open one the next day to follow up. An
/// ended enquiry (6 or 7) has no follow-up date, so none is sent for it.
class FollowUpDraft extends Equatable {
  const new({
    required this.status,
    this.followUpDate,
    this.remarks,
    this.clearsFollowUpDate = false,
    this.clearsRemarks = false,
  });

  final EnquiryStatus status;

  /// `YYYY-MM-DD`, today or later; null for none.
  final String? followUpDate;
  final String? remarks;

  /// The enquiry had a date and the person took it away. A field left out of ADM-05 keeps what it holds, so clearing
  /// is sent as an explicit null.
  final bool clearsFollowUpDate;

  /// The enquiry had remarks and the person emptied them.
  final bool clearsRemarks;

  @override
  List<Object?> get props => [status, followUpDate, remarks, clearsFollowUpDate, clearsRemarks];
}
