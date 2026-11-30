import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// What an exam's kind is called on screen.
String examTypeName(AppLocalizations l10n, ExamType type) => switch (type) {
  ExamType.unitTest => l10n.examTypeUnitTest,
  ExamType.midTerm => l10n.examTypeMidTerm,
  ExamType.finalExam => l10n.examTypeFinal,
  ExamType.quarterly => l10n.examTypeQuarterly,
  ExamType.halfYearly => l10n.examTypeHalfYearly,
  ExamType.annual => l10n.examTypeAnnual,
};

/// Copy for the codes EXM-01 to EXM-04 add (API design 10.4): 409 DUPLICATE (the name), PAPER_OUTSIDE_EXAM and
/// EXAM_IN_USE, 422 CURRENT_YEAR_REQUIRED and REFERENCE_INACTIVE (the year was deactivated), and 404 for an exam or year
/// outside the caller's scope or already deactivated; the rest reads as everywhere else.
String examErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'DUPLICATE' => l10n.errorExamDuplicate,
  'PAPER_OUTSIDE_EXAM' => l10n.errorExamPaperOutside,
  'EXAM_IN_USE' => l10n.errorExamInUse,
  'CURRENT_YEAR_REQUIRED' => l10n.errorCurrentYearRequired,
  'REFERENCE_INACTIVE' => l10n.errorExamYearInactive,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorExamNotFound),
};

/// What to say under [field] for a refusal that names it, or null when it does not. A taken name is said in the app's
/// words, and so is an end before the start; the rest (`OUT_OF_RANGE` outside the year, `INVALID_CODE` on the kind)
/// keep the words the server gave.
String? examFieldError(AppLocalizations l10n, ApiFailure failure, String field) {
  final error = failure.fieldError(field);
  if (error == null) return null;
  if (error.code == 'DUPLICATE') return l10n.errorExamDuplicate;
  // The form's own check names no reason (the server's refusal of a day outside the year does), so it is the end day.
  if (field == 'endDate' && error.code == 'OUT_OF_RANGE' && error.message.isEmpty) return l10n.errorExamEndBeforeStart;
  return fieldErrorText(l10n, error);
}
