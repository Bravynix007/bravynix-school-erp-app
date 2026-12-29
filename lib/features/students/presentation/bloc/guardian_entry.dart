import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/model/typed_text.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/students/domain/student_draft.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';
import 'package:equatable/equatable.dart';

/// PRD 7.6: a student has one to five parents or guardians (the API refuses more).
const maxGuardians = 5;

/// The text of one guardian, as typed.
class GuardianTexts extends Equatable {
  const new({
    this.firstName = '',
    this.lastName = '',
    this.countryCode = '',
    this.number = '',
    this.alternatePhone = '',
    this.email = '',
    this.occupation = '',
  });

  final String firstName;
  final String lastName;
  final String countryCode;
  final String number;
  final String alternatePhone;
  final String email;
  final String occupation;

  @override
  List<Object?> get props => [firstName, lastName, countryCode, number, alternatePhone, email, occupation];
}

/// One guardian of a form. [id] names the row for as long as the form is open: the first row takes 0 and a row added
/// later takes the next number, so a row keeps its place on the screen when another is removed.
class GuardianEntry extends Equatable {
  const new(
    this.id,
    this.texts, {
    this.relation,
    this.isPrimary = false,
    this.isEmergencyContact = false,
  });

  /// The guardian as the record holds them, to be edited.
  factory of(Guardian guardian) => GuardianEntry(
    0,
    GuardianTexts(
      firstName: guardian.firstName,
      lastName: guardian.lastName ?? '',
      countryCode: guardian.phone.countryCode,
      number: guardian.phone.number,
      alternatePhone: guardian.alternatePhone ?? '',
      email: guardian.email ?? '',
      occupation: guardian.occupation ?? '',
    ),
    relation: guardian.relation,
    isPrimary: guardian.isPrimary,
    isEmergencyContact: guardian.isEmergencyContact,
  );

  /// The empty row a new guardian starts as.
  const new blank(int id, {bool isPrimary = false})
    : this(id, const GuardianTexts(countryCode: Phone.indiaDialCode), isPrimary: isPrimary);

  final int id;
  final GuardianTexts texts;
  final GuardianRelation? relation;
  final bool isPrimary;
  final bool isEmergencyContact;

  /// The primary guardian signs in for the child, so theirs is the email that must be given.
  bool get needsEmail => isPrimary;

  GuardianEntry copyWith({
    GuardianTexts? texts,
    GuardianRelation? Function()? relation,
    bool? isPrimary,
    bool? isEmergencyContact,
  }) => GuardianEntry(
    id,
    texts ?? this.texts,
    relation: relation == null ? this.relation : relation(),
    isPrimary: isPrimary ?? this.isPrimary,
    isEmergencyContact: isEmergencyContact ?? this.isEmergencyContact,
  );

  /// Adds what the form marks as required and has not been given; [prefix] is what the API puts before a field's name,
  /// such as `guardians[1].`.
  void require(FieldProblems problems, {String prefix = ''}) {
    problems
      ..requireText('${prefix}firstName', texts.firstName)
      ..requireChoice('${prefix}relation', relation)
      ..requireText('${prefix}phone.number', texts.number);
    if (needsEmail) problems.requireText('${prefix}email', texts.email);
  }

  GuardianDraft get draft => GuardianDraft(
    firstName: texts.firstName.trim(),
    lastName: TypedText.text(texts.lastName),
    relation: relation,
    phone: Phone.typedOrBlank(texts.countryCode, texts.number),
    alternatePhone: TypedText.digits(texts.alternatePhone),
    email: TypedText.text(texts.email),
    occupation: TypedText.text(texts.occupation),
    isPrimary: isPrimary,
    isEmergencyContact: isEmergencyContact,
  );

  @override
  List<Object?> get props => [id, texts, relation, isPrimary, isEmergencyContact];
}
