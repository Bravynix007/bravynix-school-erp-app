import 'package:equatable/equatable.dart';

/// Who an announcement goes to (API design 10.23, PRD 7.17).
enum AudienceType {
  all(1),
  teachers(2),
  students(3),

  /// The students of one section: a teacher's, for a section they lead or teach.
  section(4),

  /// "Notify Diya", from a student's profile.
  student(5),

  /// "Notify Mr Rao", from a teacher's profile.
  staffMember(6);

  new(this.code);

  final int code;

  static AudienceType? fromCode(Object? code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }

  /// The four a person chooses from on the Notifications screen; the other two are opened from a profile.
  bool get isChosen => this != student && this != staffMember;
}

/// What ANN-02 says the caller may send to.
class AnnouncementAudiences extends Equatable {
  const new({
    required this.audienceTypes,
    required this.allInstitutions,
    required this.institutionIds,
    required this.sectionIds,
  });

  final List<AudienceType> audienceTypes;

  /// An Owner may send to every Institution of the Society at once.
  final bool allInstitutions;
  final List<String> institutionIds;

  /// The sections a teacher leads or teaches, for [AudienceType.section].
  final List<String> sectionIds;

  @override
  List<Object?> get props => [audienceTypes, allInstitutions, institutionIds, sectionIds];
}

/// An announcement as written, with the one target its audience needs.
class AnnouncementDraft extends Equatable {
  const new({
    required this.audience,
    required this.title,
    required this.body,
    this.institutionId,
    this.sectionId,
    this.studentId,
    this.staffMemberId,
  });

  final AudienceType audience;

  /// The Institution of the first three audiences, null for an Owner's message to every Institution; the others work it
  /// out from their target.
  final String? institutionId;
  final String? sectionId;
  final String? studentId;
  final String? staffMemberId;
  final String title;
  final String body;

  /// The same message with the spaces around the title and text taken off, which is how it is sent: two drafts that
  /// differ only in such spaces are one message.
  AnnouncementDraft get trimmed => AnnouncementDraft(
    audience: audience,
    institutionId: institutionId,
    sectionId: sectionId,
    studentId: studentId,
    staffMemberId: staffMemberId,
    title: title.trim(),
    body: body.trim(),
  );

  @override
  List<Object?> get props => [audience, institutionId, sectionId, studentId, staffMemberId, title, body];
}

/// What ANN-01 answers: the announcement is on its way to [recipientCount] people.
class SentAnnouncement extends Equatable {
  const new({required this.id, required this.recipientCount});

  final String id;
  final int recipientCount;

  @override
  List<Object?> get props => [id, recipientCount];
}
