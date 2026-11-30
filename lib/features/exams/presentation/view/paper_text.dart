import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for the codes the datesheet's endpoints add (API design 10.4, 12.6): EXM-09's 422 DATESHEET_EMPTY and 409
/// DATESHEET_PUBLISHED, EXM-07 and EXM-08's 409 PAPER_HAS_MARKS, and 404 for an exam or paper out of reach; the rest reads
/// as everywhere else.
String datesheetErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'DATESHEET_EMPTY' => l10n.errorDatesheetEmpty,
  'DATESHEET_PUBLISHED' => l10n.errorDatesheetPublished,
  'PAPER_HAS_MARKS' => l10n.errorPaperHasMarks,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorPaperNotFound),
};

/// Copy for a teacher's papers (EXM-10): 404 is the caller having no staff record at the school; the rest reads as for
/// the exams (no current year, no access).
String myPapersErrorText(AppLocalizations l10n, ApiFailure failure) =>
    failure.code == 'NOT_FOUND' ? l10n.errorMyPapersNotFound : examErrorText(l10n, failure);

/// What a conflict or a missing reference says; null for any other code.
String? _paperRefusal(AppLocalizations l10n, String code) => switch (code) {
  'DUPLICATE' => l10n.errorPaperDuplicate,
  'PAPER_OVERLAP' => l10n.errorPaperOverlap,
  'INVIGILATOR_DOUBLE_BOOKED' => l10n.errorPaperInvigilatorBusy,
  'ROOM_TAKEN' => l10n.errorPaperRoomTaken,
  'SUBJECT_NOT_TAUGHT' => l10n.errorTimetableSubjectNotTaught,
  'STAFF_NOT_AT_INSTITUTION' => l10n.errorPaperStaffElsewhere,
  'STAFF_BLOCKED' => l10n.errorPaperStaffBlocked,
  'REFERENCE_INACTIVE' => l10n.errorReferenceInactive,
  _ => null,
};

/// Copy for what EXM-06 and EXM-07 refuse with beyond that (API design 10.4, 12.6): a second paper of the subject, a
/// section, invigilator or room in two places at once, a teacher the Institution cannot give the paper to, and a section,
/// subject or person deactivated meanwhile.
String paperErrorText(AppLocalizations l10n, ApiFailure failure) =>
    _paperRefusal(l10n, failure.code) ?? datesheetErrorText(l10n, failure);

/// What to say under [field] for a refusal that names it, or null when it does not. The conflicts name the field to
/// change (the section's time, the room) and, like the marks and times the form checks itself, are said in the app's
/// words; the rest keep the server's.
String? paperFieldError(AppLocalizations l10n, ApiFailure failure, String field) {
  final error = failure.fieldError(field);
  if (error == null) return null;
  return switch ((field, error.code)) {
    ('maxMarks', 'OUT_OF_RANGE') => l10n.errorPaperMaxMarks,
    ('passingMarks', 'OUT_OF_RANGE') => l10n.errorPaperPassingAboveMax,
    ('endTime', 'OUT_OF_RANGE') => l10n.errorPaperEndBeforeStart,
    ('examDate', 'OUT_OF_RANGE') => l10n.errorPaperDayOutside,
    _ => _paperRefusal(l10n, error.code) ?? fieldErrorText(l10n, error),
  };
}
