import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/model/gender.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/model/typed_text.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/school_class.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_repository.dart';
import 'package:equatable/equatable.dart';

/// What the form holds, as typed and chosen. An empty text is not set.
class EnquiryFields extends Equatable {
  const new({
    required this.firstName,
    required this.phoneCode,
    required this.phoneNumber,
    required this.email,
    this.classId,
    this.lastName = '',
    this.gender,
    this.dateOfBirth,
    this.fatherName = '',
    this.motherName = '',
    this.fatherPhone = '',
    this.motherPhone = '',
    this.alternateContact = '',
    this.fatherOccupation = '',
    this.motherOccupation = '',
    this.address = '',
    this.previousSchool = '',
    this.source,
    this.sourceDetail = '',
    this.followUpDate,
    this.remarks = '',
    this.assignedStaffId,
  });

  final String firstName;
  final String lastName;
  final String? classId;
  final String phoneCode;
  final String phoneNumber;
  final String email;
  final Gender? gender;
  final String? dateOfBirth;
  final String fatherName;
  final String motherName;
  final String fatherPhone;
  final String motherPhone;
  final String alternateContact;
  final String fatherOccupation;
  final String motherOccupation;
  final String address;
  final String previousSchool;
  final EnquirySource? source;
  final String sourceDetail;
  final String? followUpDate;
  final String remarks;
  final String? assignedStaffId;

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    classId,
    phoneCode,
    phoneNumber,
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

/// What the form chooses from: the classes of the Institution and the staff an enquiry can be given to.
class EnquiryOptions extends Equatable {
  const new({required this.classes, required this.staff});

  final List<SchoolClass> classes;
  final List<EnquiryStaff> staff;

  @override
  List<Object?> get props => [classes, staff];
}

sealed class EnquiryFormEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Reads what the form chooses from; sent again on Try again.
final class EnquiryFormStarted extends EnquiryFormEvent {
  const new();
}

final class EnquiryFormSubmitted extends EnquiryFormEvent {
  const new(this.fields);

  final EnquiryFields fields;

  @override
  List<Object?> get props => [fields];
}

sealed class EnquiryFormState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class EnquiryFormLoading extends EnquiryFormState {
  const new();
}

class EnquiryFormLoadFailed extends EnquiryFormState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The form is open with what it chooses from; [failure] is why the last save was refused.
class EnquiryFormEditing extends EnquiryFormState {
  const new(this.options, {this.saving = false, this.failure});

  final EnquiryOptions options;
  final bool saving;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [options, saving, failure];
}

class EnquiryFormSaved extends EnquiryFormState {
  const new(this.enquiry);

  final Enquiry enquiry;

  @override
  List<Object?> get props => [enquiry];
}

/// Adds an enquiry to an Institution (ADM-02), or, with [existing], changes that enquiry (ADM-04). The quick add is this
/// form with its first fields only.
class EnquiryFormBloc extends Bloc<EnquiryFormEvent, EnquiryFormState> {
  new(this._admissions, this._classes, this._staff, {required this.institutionId, this.existing})
    : super(const EnquiryFormLoading()) {
    on<EnquiryFormStarted>(_onStarted);
    on<EnquiryFormSubmitted>(_onSubmitted);
  }

  final AdmissionsRepository _admissions;
  final ClassesRepository _classes;
  final StaffRepository _staff;
  final String institutionId;
  final Enquiry? existing;

  Future<void> _onStarted(EnquiryFormStarted event, Emitter<EnquiryFormState> emit) async {
    emit(const EnquiryFormLoading());
    try {
      final classes = await _classes.classes(institutionId);
      // One staff member who is blocked cannot be given an enquiry.
      final staff = [
        for (final member in await allPages((page) => _staff.staff(institutionId, page: page)))
          if (!member.isBlocked) EnquiryStaff(id: member.id, name: member.fullName),
      ];
      emit(EnquiryFormEditing(EnquiryOptions(classes: classes, staff: staff)));
    } on ApiFailure catch (failure) {
      emit(EnquiryFormLoadFailed(failure));
    }
  }

  Future<void> _onSubmitted(EnquiryFormSubmitted event, Emitter<EnquiryFormState> emit) async {
    if (state case final EnquiryFormEditing editing when !editing.saving) {
      final fields = event.fields;
      final problems = FieldProblems()
        ..requireText('studentFirstName', fields.firstName)
        ..requireChoice('classId', fields.classId)
        ..requireText('studentPhone.number', fields.phoneNumber)
        ..requireText('email', fields.email);
      if (problems.failure case final failure?) {
        emit(EnquiryFormEditing(editing.options, failure: failure));
        return;
      }
      emit(EnquiryFormEditing(editing.options, saving: true));
      try {
        final draft = _draft(fields);
        final enquiry = existing;
        emit(
          EnquiryFormSaved(
            enquiry == null ? await _admissions.create(institutionId, draft) : await _admissions.update(enquiry, draft),
          ),
        );
      } on ApiFailure catch (failure) {
        emit(EnquiryFormEditing(editing.options, failure: failure));
      }
    }
  }

  static EnquiryDraft _draft(EnquiryFields fields) => EnquiryDraft(
    firstName: fields.firstName.trim(),
    lastName: TypedText.text(fields.lastName),
    classId: fields.classId!,
    phone: Phone.typedOrBlank(fields.phoneCode, fields.phoneNumber),
    email: fields.email.trim(),
    gender: fields.gender,
    dateOfBirth: fields.dateOfBirth,
    fatherName: TypedText.text(fields.fatherName),
    motherName: TypedText.text(fields.motherName),
    fatherPhone: TypedText.digits(fields.fatherPhone),
    motherPhone: TypedText.digits(fields.motherPhone),
    alternateContact: TypedText.digits(fields.alternateContact),
    fatherOccupation: TypedText.text(fields.fatherOccupation),
    motherOccupation: TypedText.text(fields.motherOccupation),
    address: TypedText.text(fields.address),
    previousSchool: TypedText.text(fields.previousSchool),
    source: fields.source,
    sourceDetail: TypedText.text(fields.sourceDetail),
    followUpDate: fields.followUpDate,
    remarks: TypedText.text(fields.remarks),
    assignedStaffId: fields.assignedStaffId,
  );
}
