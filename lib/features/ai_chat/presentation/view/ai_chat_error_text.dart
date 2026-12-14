import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/voice/speech_recognizer.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// Copy for the codes the chat adds (API design 10.24): 403 AI_DISABLED when the school has the assistant off, 429
/// AI_DAILY_LIMIT and AI_MONTHLY_LIMIT, 503 AI_PAUSED when BravyNix has paused it, and AI_UNAVAILABLE when the model
/// could not answer. The rest reads as everywhere else, a blocked child among it.
String aiChatErrorText(AppLocalizations l10n, ApiFailure failure) => switch (failure.code) {
  'AI_DISABLED' => l10n.errorAiDisabled,
  'AI_DAILY_LIMIT' => l10n.errorAiDailyLimit,
  'AI_MONTHLY_LIMIT' => l10n.errorAiMonthlyLimit,
  'AI_PAUSED' => l10n.errorAiPaused,
  'AI_UNAVAILABLE' => l10n.errorAiUnavailable,
  _ => apiErrorText(l10n, failure, notFound: l10n.errorGeneric),
};

/// Whether sending the question again may work: not after a refusal that stands until tomorrow or until someone
/// changes a setting or resumes the assistant.
bool aiChatCanRetry(ApiFailure failure) => !const {
  'AI_DISABLED',
  'AI_DAILY_LIMIT',
  'AI_MONTHLY_LIMIT',
  'AI_PAUSED',
  'CHILD_ACCESS_BLOCKED',
  'SECTION_BLOCKED',
  'FORBIDDEN',
  'NOT_FOUND',
}.contains(failure.code);

/// Copy for what can go wrong with the mic (PRD 7.15, "Voice errors").
String aiVoiceErrorText(AppLocalizations l10n, VoiceInputProblem problem) => switch (problem) {
  VoiceInputProblem.permissionDenied => l10n.errorVoicePermission,
  VoiceInputProblem.unavailable => l10n.errorVoiceUnavailable,
  VoiceInputProblem.noSpeech => l10n.errorVoiceNoSpeech,
};

/// Copy for the report of an answer (API design 10.25): 404 when the answer is no longer in today's chat. A report of an
/// answer that was reported before is not an error; the sheet says so as a result.
String aiReportErrorText(AppLocalizations l10n, ApiFailure failure) =>
    apiErrorText(l10n, failure, notFound: l10n.errorAiReportNotFound);
