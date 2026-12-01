import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_sheet_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Whether the refusal is the whole sheet being out of date or closed: the marks on screen are not what the server
/// holds, so the person reads them again. The form checks every student on screen has marks before it submits or
/// locks, so the server's MARKS_INCOMPLETE means the roll has grown since the sheet was read: the new student shows
/// only once it is read again.
bool marksNeedReading(ApiFailure failure) =>
    failure.code == 'VERSION_CONFLICT' ||
    failure.code == 'SHEET_NOT_EDITABLE' ||
    failure.code == 'INVALID_STATE' ||
    failure.code == 'MARKS_INCOMPLETE';

/// Copy for what EXM-11 to EXM-13, EXM-15, EXM-16 and EXM-24 refuse with (API design 10.14, 10.15): a save with nothing to save, a mark above the
/// maximum, students still without marks, a sheet that is locked or cancelled, a teacher who is not the paper's, and 404
/// for a paper out of reach; the rest reads as everywhere else. A refusal that names marks (`mark.<enrolment ID>`) is
/// summed up here, and each is said under its student by [marksFieldError].
String marksErrorText(AppLocalizations l10n, ApiFailure failure) {
  final marks = failure.fieldErrors.where((error) => error.field.startsWith('mark.')).toList();
  if (marks.isNotEmpty && failure.code == ApiFailure.validationFailed) {
    return marks.every((error) => error.code == FieldError.requiredCode)
        ? l10n.errorMarksIncomplete(marks.length)
        : l10n.errorMarksCheck(marks.length);
  }
  if (marks.isNotEmpty) return l10n.errorMarksCheck(marks.length);
  return switch (failure.code) {
    MarksSheetBloc.noMarksCode => l10n.errorMarksNone,
    'MARKS_INCOMPLETE' => l10n.errorMarksIncomplete((failure.details['missing'] as num?)?.toInt() ?? 0),
    'MARKS_ABOVE_MAX' => l10n.errorMarksAboveMax,
    'SHEET_NOT_EDITABLE' => l10n.errorMarksNotEditable,
    'INVALID_STATE' => l10n.errorMarksStateChanged,
    'RESULT_PUBLISHED' => l10n.errorMarksResultPublished,
    'STUDENT_NOT_IN_SECTION' => l10n.errorMarksNotInSection,
    'NOT_ASSIGNED' => l10n.errorMarksNotAssigned,
    _ => apiErrorText(l10n, failure, notFound: l10n.errorMarksPaperNotFound),
  };
}

/// [marksErrorText] for one student's marks, where a refusal names papers and not students: a paper left blank is a mark
/// to look at, not a student still without marks.
String studentMarksErrorText(AppLocalizations l10n, ApiFailure failure) {
  final marks = failure.fieldErrors.where((error) => error.field.startsWith('mark.')).length;
  return marks > 0 ? l10n.errorMarksCheck(marks) : marksErrorText(l10n, failure);
}

/// What to say under a student for a refusal that names them, or null when it does not.
String? marksFieldError(AppLocalizations l10n, ApiFailure failure, String enrolmentId, int maxMarks) {
  final error = failure.fieldError(MarksSheetBloc.fieldOf(enrolmentId));
  if (error == null) return null;
  return switch (error.code) {
    FieldError.requiredCode => l10n.errorMarksFieldRequired,
    'MARKS_ABOVE_MAX' => l10n.errorMarksFieldAbove(maxMarks),
    'STUDENT_NOT_IN_SECTION' => l10n.errorMarksFieldNotInSection,
    _ => fieldErrorText(l10n, error),
  };
}
