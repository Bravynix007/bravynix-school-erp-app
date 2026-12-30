// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get appName => 'Bravynix ERP';

  @override
  String get languageName => 'ಕನ್ನಡ';

  @override
  String get languageTitle => 'ಭಾಷೆ';

  @override
  String get authSplashTitle => 'Bravynix ERP';

  @override
  String get authTagline => 'ನಿಮ್ಮ ಶಾಲೆಗೆ ಬೇಕಾದ ಎಲ್ಲವೂ ಒಂದೇ ಕಡೆ';

  @override
  String get authEmailExample => 'you@example.com';

  @override
  String get authSignInHelp => 'ಸಹಾಯ ಬೇಕೇ? ನಿಮ್ಮ ಶಾಲೆಯ ಕಚೇರಿಯನ್ನು ಸಂಪರ್ಕಿಸಿ.';

  @override
  String get authCheckingSession => 'ನಿಮ್ಮ ಸೈನ್ ಇನ್ ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get authRestoreTitle => 'ಆ್ಯಪ್ ತೆರೆಯಲಾಗಲಿಲ್ಲ';

  @override
  String get loginTitle => 'ಮತ್ತೆ ಸ್ವಾಗತ';

  @override
  String get loginSubtitle => 'ನಿಮ್ಮ ಇಮೇಲ್ ನಮೂದಿಸಿ. ನಾವು 6 ಅಂಕಿಯ ಕೋಡ್ ಕಳುಹಿಸುತ್ತೇವೆ.';

  @override
  String get emailLabel => 'ಇಮೇಲ್ ವಿಳಾಸ';

  @override
  String get emailRequired => 'ನಿಮ್ಮ ಇಮೇಲ್ ವಿಳಾಸ ನಮೂದಿಸಿ.';

  @override
  String get emailInvalid => 'ಸರಿಯಾದ ಇಮೇಲ್ ವಿಳಾಸ ನಮೂದಿಸಿ.';

  @override
  String get sendCode => 'ಕೋಡ್ ಕಳುಹಿಸಿ';

  @override
  String get codeTitle => 'ಕೋಡ್ ನಮೂದಿಸಿ';

  @override
  String get codeSubtitle => 'ಈ ಇಮೇಲ್ ನೋಂದಾಯಿತವಾಗಿದ್ದರೆ, ಕೋಡ್ ಕಳುಹಿಸಲಾಗಿದೆ.';

  @override
  String get codeLabel => '6 ಅಂಕಿಯ ಕೋಡ್';

  @override
  String get codeRequired => 'ಎಲ್ಲಾ ಆರು ಅಂಕಿಗಳನ್ನು ನಮೂದಿಸಿ.';

  @override
  String get verify => 'ಪರಿಶೀಲಿಸಿ';

  @override
  String resendIn(String time) {
    return '$time ನಂತರ ಕೋಡ್ ಮತ್ತೆ ಕಳುಹಿಸಿ';
  }

  @override
  String get resendCode => 'ಕೋಡ್ ಮತ್ತೆ ಕಳುಹಿಸಿ';

  @override
  String get useDifferentEmail => 'ಬೇರೆ ಇಮೇಲ್ ಬಳಸಿ';

  @override
  String errorOtpInvalid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಪ್ರಯತ್ನಗಳು',
      one: '$count ಪ್ರಯತ್ನ',
    );
    return 'ತಪ್ಪಾದ ಕೋಡ್. $_temp0 ಉಳಿದಿವೆ.';
  }

  @override
  String get errorOtpInvalidNoCount => 'ತಪ್ಪಾದ ಕೋಡ್.';

  @override
  String get errorOtpExpired => 'ಈ ಕೋಡ್‌ನ ಅವಧಿ ಮುಗಿದಿದೆ. ಹೊಸದನ್ನು ಕೇಳಿ.';

  @override
  String get errorOtpAttemptsExceeded => 'ಹಲವು ಬಾರಿ ತಪ್ಪಾದ ಕೋಡ್ ನಮೂದಿಸಲಾಗಿದೆ. ಹೊಸದನ್ನು ಕೇಳಿ.';

  @override
  String errorOtpAttemptsLocked(String duration) {
    return 'ಹಲವು ಬಾರಿ ತಪ್ಪಾದ ಕೋಡ್ ನಮೂದಿಸಲಾಗಿದೆ. $duration ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';
  }

  @override
  String get errorOtpResendTooSoon => 'ಇನ್ನೊಂದು ಕೋಡ್ ಕೇಳುವ ಮೊದಲು ಒಂದು ನಿಮಿಷ ಕಾಯಿರಿ.';

  @override
  String get errorOtpRequestLimit => 'ಹೆಚ್ಚು ಕೋಡ್‌ಗಳನ್ನು ಕೇಳಲಾಗಿದೆ. ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorAuthLocked => 'ಹಲವು ಬಾರಿ ಸೈನ್ ಇನ್ ವಿಫಲವಾಗಿದೆ. ಈ ಇಮೇಲ್ 30 ನಿಮಿಷಗಳವರೆಗೆ ಲಾಕ್ ಆಗಿದೆ.';

  @override
  String errorAuthLockedFor(String duration) {
    return 'ಹಲವು ಬಾರಿ ಸೈನ್ ಇನ್ ವಿಫಲವಾಗಿದೆ. $duration ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ನಿಮಿಷಗಳು',
      one: '$count ನಿಮಿಷ',
    );
    return '$_temp0';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಗಂಟೆಗಳು',
      one: '$count ಗಂಟೆ',
    );
    return '$_temp0';
  }

  @override
  String get startAgain => 'ಮತ್ತೆ ಆರಂಭಿಸಿ';

  @override
  String get errorRateLimited => 'ಹಲವು ಪ್ರಯತ್ನಗಳಾಗಿವೆ. ಸ್ವಲ್ಪ ಸಮಯದ ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorAccountBlocked => 'ಈ ಖಾತೆಯನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಆ್ಯಪ್ ಬಳಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get errorNetwork => 'ಸರ್ವರ್ ತಲುಪಲಾಗುತ್ತಿಲ್ಲ. ನಿಮ್ಮ ಸಂಪರ್ಕ ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorOffline => 'ಇಂಟರ್ನೆಟ್ ಇಲ್ಲ. ವೈ-ಫೈ ಅಥವಾ ಮೊಬೈಲ್ ಡೇಟಾ ಆನ್ ಮಾಡಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get dismiss => 'ಮುಚ್ಚಿ';

  @override
  String get errorGeneric => 'ಏನೋ ತಪ್ಪಾಗಿದೆ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorDeviceStorage => 'ಈ ಫೋನ್‌ನಲ್ಲಿ ನಿಮ್ಮ ಸೈನ್ ಇನ್ ಓದಲು ಅಥವಾ ಉಳಿಸಲು ಆಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String errorWithRequestId(String requestId) {
    return 'ಏನೋ ತಪ್ಪಾಗಿದೆ. ಉಲ್ಲೇಖ: $requestId';
  }

  @override
  String get sessionEndedExpired => 'ನಿಮ್ಮ ಸೆಷನ್ ಅವಧಿ ಮುಗಿದಿದೆ. ಮತ್ತೆ ಸೈನ್ ಇನ್ ಮಾಡಿ.';

  @override
  String get sessionEndedBlocked => 'ಈ ಖಾತೆಯನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ.';

  @override
  String get sessionEndedElsewhere => 'ಇನ್ನೊಂದು ಸಾಧನದಿಂದ ನಿಮ್ಮನ್ನು ಸೈನ್ ಔಟ್ ಮಾಡಲಾಗಿದೆ.';

  @override
  String get sessionEndedAdminRevoked =>
      'ನಿಮ್ಮ ಸಂಸ್ಥೆಯ ಅಡ್ಮಿನ್ ಪ್ರವೇಶವನ್ನು ತೆಗೆಯಲಾಗಿದೆ. ನಿಮ್ಮ ಇತರ ಪಾತ್ರಗಳನ್ನು ಬಳಸಲು ಮತ್ತೆ ಸೈನ್ ಇನ್ ಮಾಡಿ.';

  @override
  String get sessionEndedEmailChanged => 'ಈ ಖಾತೆಯ ಇಮೇಲ್ ಬದಲಾಗಿದೆ. ಹೊಸ ವಿಳಾಸದಿಂದ ಸೈನ್ ಇನ್ ಮಾಡಿ.';

  @override
  String get sessionEndedGeneric => 'ನಿಮ್ಮ ಸೆಷನ್ ಮುಗಿದಿದೆ. ಮತ್ತೆ ಸೈನ್ ಇನ್ ಮಾಡಿ.';

  @override
  String get signOutIncomplete =>
      'ನೀವು ಸೈನ್ ಔಟ್ ಆಗಿದ್ದೀರಿ, ಆದರೆ ಈ ಫೋನ್ ನಿಮ್ಮ ಸೈನ್ ಇನ್ ಅಳಿಸಲಾಗಲಿಲ್ಲ. ಪೂರ್ಣಗೊಳಿಸಲು ಸೈನ್ ಇನ್ ಮಾಡಿ ಮತ್ತೆ ಲಾಗ್ ಔಟ್ ಮಾಡಿ.';

  @override
  String get updateRequiredTitle => 'ಅಪ್‌ಡೇಟ್ ಅಗತ್ಯವಿದೆ';

  @override
  String get updateRequiredBody => 'ಆ್ಯಪ್‌ನ ಈ ಆವೃತ್ತಿಗೆ ಬೆಂಬಲ ನಿಂತಿದೆ. ಮುಂದುವರಿಯಲು ಆ್ಯಪ್ ಅಪ್‌ಡೇಟ್ ಮಾಡಿ.';

  @override
  String get updateRequiredAction => 'ಅಪ್‌ಡೇಟ್';

  @override
  String get updateRequiredOpenFailed => 'ಡೌನ್‌ಲೋಡ್ ಲಿಂಕ್ ತೆರೆಯಲಾಗಲಿಲ್ಲ.';

  @override
  String get homeTitle => 'ಮುಖಪುಟ';

  @override
  String get inboxTitle => 'ಸೂಚನೆಗಳು';

  @override
  String get inboxTabOnlyForYou => 'ನಿಮಗಾಗಿ ಮಾತ್ರ';

  @override
  String get inboxTabAll => 'ಎಲ್ಲಾ';

  @override
  String get inboxTabAllTeachers => 'ಎಲ್ಲಾ ಶಿಕ್ಷಕರು';

  @override
  String get inboxTabAllStudents => 'ಎಲ್ಲಾ ವಿದ್ಯಾರ್ಥಿಗಳು';

  @override
  String get inboxMarkAllRead => 'ಎಲ್ಲವನ್ನೂ ಓದಿದೆ ಎಂದು ಗುರುತಿಸಿ';

  @override
  String get inboxClear => 'ಎಲ್ಲವನ್ನೂ ತೆರವುಗೊಳಿಸಿ';

  @override
  String get inboxClearTitle => 'ಸೂಚನೆಗಳನ್ನು ತೆರವುಗೊಳಿಸುವುದೇ?';

  @override
  String inboxClearMessage(String tab) {
    return '\"$tab\" ನಲ್ಲಿರುವ ಪ್ರತಿಯೊಂದು ಸೂಚನೆಯೂ ಶಾಶ್ವತವಾಗಿ ಅಳಿಸಲ್ಪಡುತ್ತದೆ.';
  }

  @override
  String get inboxClearConfirm => 'ತೆರವುಗೊಳಿಸಿ';

  @override
  String get inboxEmptyTitle => 'ಇನ್ನೂ ಏನೂ ಇಲ್ಲ';

  @override
  String get inboxEmptyMessage => 'ನಿಮ್ಮ ಶಾಲೆಯ ಹೊಸ ಸೂಚನೆಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get inboxLoadMore => 'ಇನ್ನಷ್ಟು ತೋರಿಸಿ';

  @override
  String get inboxUnread => 'ಓದಿಲ್ಲ';

  @override
  String get noticeTitle => 'ಸೂಚನೆ';

  @override
  String get inboxSettings => 'ಸೂಚನೆ ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get notificationSettingsTitle => 'ಸೂಚನೆ ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get notificationSettingsIntro =>
      'ನಿಮ್ಮ ಫೋನ್‌ಗೆ ಯಾವ ಸೂಚನೆಗಳು ಬರಬೇಕು ಎಂದು ಆಯ್ಕೆ ಮಾಡಿ. ನೀವು ಆಫ್ ಮಾಡಿದ್ದು ಪಟ್ಟಿಯಲ್ಲಿ ಕಾಣುತ್ತದೆ, ಆದರೆ ಅಲರ್ಟ್ ಬರುವುದಿಲ್ಲ.';

  @override
  String get notificationSettingsAlertsOff =>
      'ನಿಮ್ಮ ಫೋನ್‌ನಲ್ಲಿ ಈ ಆ್ಯಪ್‌ಗೆ ಸೂಚನೆಗಳು ಆಫ್ ಆಗಿವೆ. ಅಲರ್ಟ್ ಪಡೆಯಲು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಆನ್ ಮಾಡಿ.';

  @override
  String get notificationCategoryAttendance => 'ಹಾಜರಾತಿ';

  @override
  String get notificationCategoryAttendanceDetail => 'ನಿಮ್ಮ ಮಗುವನ್ನು ಗೈರು ಎಂದು ಗುರುತಿಸಿದಾಗ';

  @override
  String get notificationCategoryDiary => 'ಡೈರಿ';

  @override
  String get notificationCategoryDiaryDetail => 'ನಿಮ್ಮ ಮಗುವಿನ ಹೊಸ ಡೈರಿ ಬರಹಗಳು';

  @override
  String get notificationCategoryEvent => 'ಕಾರ್ಯಕ್ರಮಗಳು ಮತ್ತು ರಜೆಗಳು';

  @override
  String get notificationCategoryEventDetail => 'ಹೊಸ ಅಥವಾ ಬದಲಾದ ಕಾರ್ಯಕ್ರಮಗಳು ಮತ್ತು ರಜೆಗಳು';

  @override
  String get notificationCategoryExam => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಮತ್ತು ಫಲಿತಾಂಶಗಳು';

  @override
  String get notificationCategoryExamDetail => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿಗಳು, ಅವುಗಳ ಬದಲಾವಣೆಗಳು ಮತ್ತು ಪ್ರಕಟವಾದ ಫಲಿತಾಂಶಗಳು';

  @override
  String get notificationCategoryFees => 'ಶುಲ್ಕ';

  @override
  String get notificationCategoryFeesDetail => 'ಜ್ಞಾಪನೆಗಳು, ಪಾವತಿಗಳು ಮತ್ತು ಅವಧಿ ಮೀರಿದ ಶುಲ್ಕ';

  @override
  String get notificationCategoryAdmission => 'ಪ್ರವೇಶದ ಅನುಸರಣೆ';

  @override
  String get notificationCategoryAdmissionDetail => 'ನೀವು ಇಂದು ಅನುಸರಿಸಬೇಕಾದ ವಿಚಾರಣೆಗಳು';

  @override
  String get notificationCategoryMarksSheet => 'ಅಂಕ ಪಟ್ಟಿಗಳು';

  @override
  String get notificationCategoryMarksSheetDetail => 'ಶಿಕ್ಷಕರು ಸಲ್ಲಿಸಿದ ಅಥವಾ ಬದಲಾಯಿಸಿದ ಅಂಕಗಳು';

  @override
  String get notificationCategoryAnnouncement => 'ಪ್ರಕಟಣೆಗಳು';

  @override
  String get notificationCategoryAnnouncementDetail => 'ನಿಮ್ಮ ಶಾಲೆ ಕಳುಹಿಸುವ ಸಂದೇಶಗಳು';

  @override
  String get notificationCategoryAiReport => 'AI ವರದಿಗಳು';

  @override
  String get notificationCategoryAiReportDetail => 'ನಿಮ್ಮ ಶಾಲೆಗೆ ಹೊಸ AI ವರದಿ';

  @override
  String get notificationCategoryPlatformDue => 'ಪ್ಲಾಟ್‌ಫಾರ್ಮ್ ಬಾಕಿ';

  @override
  String get notificationCategoryPlatformDueDetail => 'BravyNix ನಿಮ್ಮ ಸೊಸೈಟಿಗೆ ಬಾಕಿ ವಿಧಿಸಿದಾಗ';

  @override
  String inboxFrom(String sender, String when) {
    return 'ಇಂದ: $sender · $when';
  }

  @override
  String get bellTooltip => 'ಸೂಚನೆಗಳು';

  @override
  String bellUnread(int count) {
    return '$count ಓದಿಲ್ಲ';
  }

  @override
  String get quickAccessTitle => 'ತ್ವರಿತ ಪ್ರವೇಶ';

  @override
  String get auditTitle => 'ಆಡಿಟ್';

  @override
  String get auditFilterInstitution => 'ಸಂಸ್ಥೆ';

  @override
  String get auditFilterAnyInstitution => 'ಎಲ್ಲಾ ಸಂಸ್ಥೆಗಳು';

  @override
  String get auditFilterFrom => 'ಇಂದ';

  @override
  String get auditFilterTo => 'ವರೆಗೆ';

  @override
  String get auditEmptyTitle => 'ಯಾವುದೂ ದಾಖಲಾಗಿಲ್ಲ';

  @override
  String get auditEmptyMessage => 'ಈ ಫಿಲ್ಟರ್‌ಗಳಿಗೆ ಹೊಂದುವ ನಮೂದು ಇಲ್ಲ.';

  @override
  String get auditOutcomeSuccess => 'ಆಗಿದೆ';

  @override
  String get auditOutcomeDenied => 'ನಿರಾಕರಿಸಲಾಗಿದೆ';

  @override
  String get auditOutcomeFailed => 'ವಿಫಲ';

  @override
  String get auditViaSupport => 'ಬೆಂಬಲ ಪ್ರವೇಶ';

  @override
  String auditViaSupportBy(String actor) {
    return '$actor, ಬೆಂಬಲ ಪ್ರವೇಶದೊಂದಿಗೆ';
  }

  @override
  String auditByActor(String name, String role) {
    return '$name · $role';
  }

  @override
  String get auditSystemActor => 'ಸಿಸ್ಟಮ್';

  @override
  String get auditUnnamedActor => 'ಹೆಸರಿಲ್ಲ';

  @override
  String get auditDetailTitle => 'ಆಡಿಟ್ ನಮೂದು';

  @override
  String get auditDetailAction => 'ಕ್ರಿಯೆ';

  @override
  String get auditDetailBy => 'ಮಾಡಿದವರು';

  @override
  String get auditDetailWhen => 'ಯಾವಾಗ';

  @override
  String get auditDetailOutcome => 'ಫಲಿತಾಂಶ';

  @override
  String get auditDetailRecord => 'ದಾಖಲೆ';

  @override
  String get auditDetailReason => 'ಕಾರಣ';

  @override
  String get auditDetailRequest => 'ವಿನಂತಿ';

  @override
  String get auditChanges => 'ಏನು ಬದಲಾಯಿತು';

  @override
  String auditBefore(String value) {
    return 'ಮೊದಲು: $value';
  }

  @override
  String auditAfter(String value) {
    return 'ನಂತರ: $value';
  }

  @override
  String get auditNoValues => 'ಈ ನಮೂದಿಗೆ ಯಾವುದೇ ಮೌಲ್ಯಗಳು ದಾಖಲಾಗಿಲ್ಲ.';

  @override
  String get auditEmptyValue => 'ಖಾಲಿ';

  @override
  String get homeGreetingMorning => 'ಶುಭೋದಯ';

  @override
  String get homeGreetingAfternoon => 'ಶುಭ ಮಧ್ಯಾಹ್ನ';

  @override
  String get homeGreetingEvening => 'ಶುಭ ಸಂಜೆ';

  @override
  String get homeChildNotFound => 'ಈ ಮಗುವಿನ ವಿವರ ಸಿಗಲಿಲ್ಲ. ನಿಮ್ಮ ಪ್ರವೇಶ ಬದಲಾಗಿರಬಹುದು.';

  @override
  String get homeSomeMissing => 'ಈ ಪುಟದ ಕೆಲವು ಭಾಗಗಳನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ.';

  @override
  String get homeRefreshFailed => 'ರಿಫ್ರೆಶ್ ಆಗಲಿಲ್ಲ. ಮೊದಲು ಲೋಡ್ ಆದದ್ದನ್ನು ತೋರಿಸಲಾಗುತ್ತಿದೆ.';

  @override
  String homeBannerPicture(String title) {
    return 'ಜಾಹೀರಾತು: $title';
  }

  @override
  String get homeBannerOpenFailed => 'ಲಿಂಕ್ ತೆರೆಯಲಾಗಲಿಲ್ಲ.';

  @override
  String get homeTileStudents => 'ಒಟ್ಟು ವಿದ್ಯಾರ್ಥಿಗಳು';

  @override
  String get homeTileStaff => 'ಶಿಕ್ಷಕರು ಮತ್ತು ಸಿಬ್ಬಂದಿ';

  @override
  String get homeTilePending => 'ಬಾಕಿ ಇರುವ ಪ್ರವೇಶಗಳು';

  @override
  String get homeTilePeriods => 'ಇಂದಿನ ಅವಧಿಗಳು';

  @override
  String get homeTileDiaryDue => 'ಬಾಕಿ ಡೈರಿ ಬರಹಗಳು';

  @override
  String homeClassTeacher(String section) {
    return 'ತರಗತಿ ಶಿಕ್ಷಕರು · $section';
  }

  @override
  String homeBadgeUp(String count) {
    return '▲ $count';
  }

  @override
  String homeBadgeDown(String count) {
    return '▼ $count';
  }

  @override
  String homeStudentsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಒಂದು ವಾರದ ಹಿಂದಿಗಿಂತ $count ವಿದ್ಯಾರ್ಥಿಗಳು ಹೆಚ್ಚು',
      one: 'ಒಂದು ವಾರದ ಹಿಂದಿಗಿಂತ $count ವಿದ್ಯಾರ್ಥಿ ಹೆಚ್ಚು',
    );
    return '$_temp0';
  }

  @override
  String homeStudentsFewer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಒಂದು ವಾರದ ಹಿಂದಿಗಿಂತ $count ವಿದ್ಯಾರ್ಥಿಗಳು ಕಡಿಮೆ',
      one: 'ಒಂದು ವಾರದ ಹಿಂದಿಗಿಂತ $count ವಿದ್ಯಾರ್ಥಿ ಕಡಿಮೆ',
    );
    return '$_temp0';
  }

  @override
  String homeStudentsTrendNote(String from, String to) {
    return 'ಕಳೆದ 8 ವಾರಗಳು $from → $to';
  }

  @override
  String homeStudentsTrendLabel(String from, String to) {
    return 'ಕಳೆದ 8 ವಾರಗಳಲ್ಲಿ ವಿದ್ಯಾರ್ಥಿಗಳು, $from ರಿಂದ $to';
  }

  @override
  String homeAdmissionsSplit(int newCount, int visited, int due) {
    return '$newCount ಹೊಸ · $visited ಭೇಟಿ · $due ಬಾಕಿ';
  }

  @override
  String homeAdmissionsSplitLabel(int newCount, int visited, int due) {
    return '$newCount ಹೊಸ ವಿಚಾರಣೆಗಳು, $visited ಭೇಟಿ ನೀಡಿದವರು, $due ಅನುಸರಣೆ ಬಾಕಿ';
  }

  @override
  String get homeWeekAttendanceTitle => 'ಈ ವಾರದ ಹಾಜರಾತಿ';

  @override
  String homeAttendancePercent(String percent) {
    return '$percent%';
  }

  @override
  String get homeAttendanceNone => 'ಈ ವಾರ ಹಾಜರಾತಿ ತೆಗೆದುಕೊಂಡಿಲ್ಲ.';

  @override
  String homeAttendanceUp(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '▲ ಕಳೆದ ವಾರಕ್ಕಿಂತ $points ಅಂಕಗಳು',
      one: '▲ ಕಳೆದ ವಾರಕ್ಕಿಂತ $points ಅಂಕ',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceDown(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '▼ ಕಳೆದ ವಾರಕ್ಕಿಂತ $points ಅಂಕಗಳು',
      one: '▼ ಕಳೆದ ವಾರಕ್ಕಿಂತ $points ಅಂಕ',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceUpSpoken(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'ಕಳೆದ ವಾರಕ್ಕಿಂತ $points ಅಂಕಗಳ ಏರಿಕೆ',
      one: 'ಕಳೆದ ವಾರಕ್ಕಿಂತ $points ಅಂಕ ಏರಿಕೆ',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceDownSpoken(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'ಕಳೆದ ವಾರಕ್ಕಿಂತ $points ಅಂಕಗಳ ಇಳಿಕೆ',
      one: 'ಕಳೆದ ವಾರಕ್ಕಿಂತ $points ಅಂಕ ಇಳಿಕೆ',
    );
    return '$_temp0';
  }

  @override
  String get homeAttendanceSame => 'ಕಳೆದ ವಾರದಷ್ಟೇ';

  @override
  String homeAttendanceDayReading(String day, String percent) {
    return '$day · $percent%';
  }

  @override
  String homeAttendanceDayNone(String day) {
    return '$day · ಹಾಜರಾತಿ ಇಲ್ಲ';
  }

  @override
  String homeAttendanceDaySpoken(String day, String percent) {
    return '$day, $percent% ಹಾಜರು';
  }

  @override
  String homeAttendanceDayNoneSpoken(String day) {
    return '$day, ಹಾಜರಾತಿ ಇಲ್ಲ';
  }

  @override
  String get homeFeesCollected => 'ಸಂಗ್ರಹವಾದ ಶುಲ್ಕ';

  @override
  String get homeFeesDues => 'ಬಾಕಿ ಹಣ';

  @override
  String feeTotalsOf(String total) {
    return '$total ರಲ್ಲಿ';
  }

  @override
  String feeTotalsPercent(String percent) {
    return '$percent%';
  }

  @override
  String feeTotalsPercentLabel(String percent) {
    return '$percent% ಸಂಗ್ರಹವಾಗಿದೆ';
  }

  @override
  String feeTotalsProgressLabel(String percent, String total) {
    return 'ಸಂಗ್ರಹವಾದ ಶುಲ್ಕ, $total ರ $percent%';
  }

  @override
  String get homeActionRequired => 'ಕ್ರಮ ಅಗತ್ಯ';

  @override
  String get homeActionNone => 'ಯಾವುದೇ ಅನುಸರಣೆ ಬಾಕಿ ಇಲ್ಲ.';

  @override
  String get homeViewAll => 'ಎಲ್ಲವನ್ನೂ ನೋಡಿ';

  @override
  String get homeRecentAdmissions => 'ಇತ್ತೀಚಿನ ಪ್ರವೇಶಗಳು';

  @override
  String get homeRecentAdmissionsNone => 'ಇನ್ನೂ ಯಾವುದೇ ವಿಚಾರಣೆಗಳಿಲ್ಲ.';

  @override
  String homeEnquiryFollowUp(String date) {
    return '$date ಅನುಸರಿಸಿ';
  }

  @override
  String get homeUpcomingEvents => 'ಮುಂಬರುವ ಕಾರ್ಯಕ್ರಮಗಳು';

  @override
  String get homeEventsNone => 'ಯಾವುದೇ ಕಾರ್ಯಕ್ರಮಗಳು ಮುಂದಿಲ್ಲ.';

  @override
  String get homeSeeAll => 'ಎಲ್ಲವನ್ನೂ ನೋಡಿ';

  @override
  String get homeTimetableToday => 'ಇಂದಿನ ವೇಳಾಪಟ್ಟಿ';

  @override
  String get homeTimetableNone => 'ಇಂದು ಯಾವುದೇ ಅವಧಿಗಳಿಲ್ಲ.';

  @override
  String get homeFullWeek => 'ಇಡೀ ವಾರ';

  @override
  String homePeriod(int number) {
    return 'ಅವಧಿ $number';
  }

  @override
  String get homeBreak => 'ವಿರಾಮ';

  @override
  String get homeLessonNow => 'ಈಗ';

  @override
  String get homeLessonNext => 'ಮುಂದೆ';

  @override
  String homeBreakMinutes(int minutes) {
    return '$minutes ನಿ.';
  }

  @override
  String homeLessonProgress(int percent) {
    return 'ಅವಧಿಯ $percent% ಕಳೆದಿದೆ';
  }

  @override
  String homeLessonTimes(String start, String end) {
    return '$start ರಿಂದ $end';
  }

  @override
  String get homeAttendanceTitle => 'ಹಾಜರಾತಿ';

  @override
  String get homeMyClass => 'ನನ್ನ ತರಗತಿ';

  @override
  String homeClassOverline(String section, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳು',
      one: '$count ವಿದ್ಯಾರ್ಥಿ',
    );
    return '$section · $_temp0';
  }

  @override
  String get homeClassAttendanceToday => 'ಇಂದಿನ ಹಾಜರಾತಿ';

  @override
  String get homePresentToday => 'ಇಂದು ಹಾಜರು';

  @override
  String homePresentTodaySpoken(int present, int total) {
    return 'ಇಂದು $total ರಲ್ಲಿ $present ಹಾಜರು';
  }

  @override
  String homePresentRest(int present, int rest) {
    return '$present ಹಾಜರು · $rest ಹಾಜರಿಲ್ಲ';
  }

  @override
  String get homeRegisterNotTaken => 'ಹಾಜರಾತಿ ಇನ್ನೂ ತೆಗೆದುಕೊಂಡಿಲ್ಲ';

  @override
  String homeResultPassed(int passed, int total) {
    return '$passed/$total ಉತ್ತೀರ್ಣ';
  }

  @override
  String get homeClassAverageShort => 'ತರಗತಿ ಸರಾಸರಿ';

  @override
  String get homeAttendanceNotSubmitted => 'ಸಲ್ಲಿಸಿಲ್ಲ';

  @override
  String get homeAttendanceSubmitted => 'ಸಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String homeAttendanceHoliday(String title) {
    return 'ರಜಾ ದಿನ: $title';
  }

  @override
  String get homeAttendanceMark => 'ಹಾಜರಾತಿ ಹಾಕಿ';

  @override
  String homeChildToday(String name) {
    return '$name ಇಂದು';
  }

  @override
  String get homeTodayTitle => 'ಇಂದು';

  @override
  String homeStatusToday(String status) {
    return 'ಇಂದು $status';
  }

  @override
  String get homeNotMarkedYet => 'ಇನ್ನೂ ಗುರುತಿಸಿಲ್ಲ';

  @override
  String homeAttendanceMonth(String percentage) {
    return 'ಈ ತಿಂಗಳು $percentage% ಹಾಜರಾತಿ';
  }

  @override
  String get homeAttendanceMonthNone => 'ಈ ತಿಂಗಳು ಇನ್ನೂ ಯಾವ ದಿನವೂ ಗುರುತಿಸಿಲ್ಲ.';

  @override
  String get homeAttendanceThisMonth => 'ಈ ತಿಂಗಳು';

  @override
  String homeLastDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಕೊನೆಯದಾಗಿ ಗುರುತಿಸಿದ $count ದಿನಗಳು',
      one: 'ಕೊನೆಯದಾಗಿ ಗುರುತಿಸಿದ ದಿನ',
    );
    return '$_temp0';
  }

  @override
  String homeStripSpoken(int count, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಕೊನೆಯದಾಗಿ ಗುರುತಿಸಿದ $count ದಿನಗಳು: $parts',
      one: 'ಕೊನೆಯದಾಗಿ ಗುರುತಿಸಿದ ದಿನ: $parts',
    );
    return '$_temp0';
  }

  @override
  String homeStripPart(int count, String status) {
    return '$count $status';
  }

  @override
  String get homeDiaryEntries => 'ಡೈರಿ ಬರಹಗಳು';

  @override
  String get homeDiaryNotes => 'ಡೈರಿ ಮತ್ತು ಮನೆಗೆಲಸ';

  @override
  String homeDiaryBy(String teacher) {
    return '$teacher ಅವರಿಂದ';
  }

  @override
  String get homeDiaryNone => 'ಇನ್ನೂ ಏನೂ ಬರೆದಿಲ್ಲ.';

  @override
  String get homeRecentResults => 'ಇತ್ತೀಚಿನ ಪರೀಕ್ಷಾ ಫಲಿತಾಂಶಗಳು';

  @override
  String get homeRecentResultsNone => 'ಇನ್ನೂ ಯಾವುದೇ ಫಲಿತಾಂಶ ಪ್ರಕಟವಾಗಿಲ್ಲ.';

  @override
  String get homeRecentMarks => 'ಇತ್ತೀಚಿನ ಅಂಕಗಳು';

  @override
  String get homeRecentMarksNone => 'ಇನ್ನೂ ಯಾವುದೇ ಅಂಕಗಳು ಪ್ರಕಟವಾಗಿಲ್ಲ.';

  @override
  String homeMarksLine(String obtained, String total, String percentage) {
    return '$obtained / $total · $percentage%';
  }

  @override
  String get eventsTitle => 'ಕಾರ್ಯಕ್ರಮಗಳು';

  @override
  String get eventsPreviousMonth => 'ಹಿಂದಿನ ತಿಂಗಳು';

  @override
  String get eventsNextMonth => 'ಮುಂದಿನ ತಿಂಗಳು';

  @override
  String get eventsFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get eventsFilterHolidays => 'ರಜೆಗಳು';

  @override
  String get eventsEmptyTitle => 'ಈ ತಿಂಗಳು ಕಾರ್ಯಕ್ರಮಗಳಿಲ್ಲ';

  @override
  String get eventsEmptyMessage => 'ನಿಮ್ಮ ಶಾಲೆ ಸೇರಿಸುವ ಕಾರ್ಯಕ್ರಮಗಳು ಮತ್ತು ರಜೆಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get eventsEmptyHolidaysTitle => 'ಈ ತಿಂಗಳು ರಜೆಗಳಿಲ್ಲ';

  @override
  String get eventHolidayTag => 'ರಜೆ';

  @override
  String get eventWhen => 'ಯಾವಾಗ';

  @override
  String eventOneDay(String date) {
    return '$date';
  }

  @override
  String eventDays(String start, String end) {
    return '$start ರಿಂದ $end';
  }

  @override
  String get eventVenue => 'ಸ್ಥಳ';

  @override
  String get eventAudience => 'ಯಾರಿಗೆ ತಿಳಿಸಲಾಗಿದೆ';

  @override
  String get eventAudienceEveryone => 'ಎಲ್ಲರಿಗೂ';

  @override
  String get eventAudienceStudents => 'ವಿದ್ಯಾರ್ಥಿಗಳು ಮತ್ತು ಪೋಷಕರು';

  @override
  String get eventAudienceStaff => 'ಸಿಬ್ಬಂದಿ';

  @override
  String get eventScope => 'ಯಾರಿಗೆ ಸೇರಿದ್ದು';

  @override
  String get eventScopeSociety => 'ಇಡೀ ಸೊಸೈಟಿ';

  @override
  String get eventScopeInstitution => 'ಒಂದು ಸಂಸ್ಥೆ';

  @override
  String get eventHolidayType => 'ರಜೆಯ ಪ್ರಕಾರ';

  @override
  String get eventHolidayPublic => 'ಸಾರ್ವಜನಿಕ ರಜೆ';

  @override
  String get eventHolidayVacation => 'ದೀರ್ಘ ರಜೆ';

  @override
  String get eventHolidayEvent => 'ಕಾರ್ಯಕ್ರಮದ ರಜೆ';

  @override
  String get eventHolidayOptional => 'ಐಚ್ಛಿಕ';

  @override
  String get eventHolidayFor => 'ಯಾರಿಗೆ ರಜೆ';

  @override
  String get eventHolidayForStudents => 'ವಿದ್ಯಾರ್ಥಿಗಳು';

  @override
  String get eventHolidayForStaff => 'ಸಿಬ್ಬಂದಿ';

  @override
  String get eventHolidayForBoth => 'ವಿದ್ಯಾರ್ಥಿಗಳು ಮತ್ತು ಸಿಬ್ಬಂದಿ';

  @override
  String get eventHolidayClasses => 'ತರಗತಿಗಳು';

  @override
  String get eventHolidayEveryClass => 'ಎಲ್ಲಾ ತರಗತಿಗಳು';

  @override
  String eventHolidaySomeClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ತರಗತಿಗಳು',
      one: '$count ತರಗತಿ',
    );
    return '$_temp0';
  }

  @override
  String get errorEventNotFound => 'ಈ ಕಾರ್ಯಕ್ರಮ ಇನ್ನು ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get errorChildAccessBlocked => 'ಈ ಮಗುವಿನ ಮಾಹಿತಿಗೆ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಶಾಲೆಯನ್ನು ಸಂಪರ್ಕಿಸಿ.';

  @override
  String get logOut => 'ಲಾಗ್ ಔಟ್';

  @override
  String get back => 'ಹಿಂದೆ';

  @override
  String get roleSuperAdmin => 'ಸೂಪರ್ ಅಡ್ಮಿನ್';

  @override
  String get roleSocietyOwner => 'ಸೊಸೈಟಿ ಮಾಲೀಕರು';

  @override
  String get roleInstitutionAdmin => 'ಸಂಸ್ಥೆಯ ಅಡ್ಮಿನ್';

  @override
  String get roleTeacherStaff => 'ಶಿಕ್ಷಕರು / ಸಿಬ್ಬಂದಿ';

  @override
  String get roleStudentParent => 'ಪೋಷಕರು / ವಿದ್ಯಾರ್ಥಿ';

  @override
  String get roleTeacher => 'ಶಿಕ್ಷಕರು';

  @override
  String get roleParent => 'ಪೋಷಕರು';

  @override
  String get roleBlocked => 'ನಿರ್ಬಂಧಿತ';

  @override
  String get chooseRoleTitle => 'ಪಾತ್ರ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get chooseRoleSubtitle => 'ನಂತರ ಪ್ರೊಫೈಲ್‌ನಿಂದ ಪಾತ್ರ ಬದಲಿಸಬಹುದು.';

  @override
  String get roleCurrent => 'ಪ್ರಸ್ತುತ ಪಾತ್ರ';

  @override
  String get noRoleTitle => 'ಯಾವುದೇ ಪಾತ್ರ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get noRoleBody =>
      'ಈ ಖಾತೆಗೆ ಸಕ್ರಿಯ ಪಾತ್ರವಿಲ್ಲ. ನಿಮ್ಮನ್ನು ಸೇರಿಸಲು ನಿಮ್ಮ ಸೊಸೈಟಿಯನ್ನು ಕೇಳಿ, ನಂತರ ಮತ್ತೆ ಸೈನ್ ಇನ್ ಮಾಡಿ.';

  @override
  String get errorContextNotAvailable => 'ಆ ಪಾತ್ರ ಈಗ ನಿಮಗಿಲ್ಲ. ಬೇರೆ ಪಾತ್ರ ಆಯ್ಕೆ ಮಾಡಿ ಅಥವಾ ಮತ್ತೆ ಸೈನ್ ಇನ್ ಮಾಡಿ.';

  @override
  String get errorAccessBlocked =>
      'ಆ ಪಾತ್ರಕ್ಕೆ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಬೇರೆ ಪಾತ್ರ ಆಯ್ಕೆ ಮಾಡಿ ಅಥವಾ ನಿಮ್ಮ ಸೊಸೈಟಿಯನ್ನು ಸಂಪರ್ಕಿಸಿ.';

  @override
  String get errorSectionBlocked => 'ನಿಮ್ಮ ಗುಂಪಿಗೆ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ನಿಮ್ಮ ಸೊಸೈಟಿಯನ್ನು ಸಂಪರ್ಕಿಸಿ.';

  @override
  String get errorSectionBlockedOwners => 'ನಿಮ್ಮ ಸೊಸೈಟಿಗೆ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. BravyNix ಬೆಂಬಲವನ್ನು ಸಂಪರ್ಕಿಸಿ.';

  @override
  String blockedOwnersNotice(String society) {
    return '$society ಗೆ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. BravyNix ಬೆಂಬಲವನ್ನು ಸಂಪರ್ಕಿಸಿ.';
  }

  @override
  String blockedStaffNotice(String society) {
    return '$society ಗೆ ನಿಮ್ಮ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ನಿಮ್ಮ ಸೊಸೈಟಿಯನ್ನು ಸಂಪರ್ಕಿಸಿ.';
  }

  @override
  String blockedChildNotice(String child) {
    return '$child ಅವರ ಮಾಹಿತಿಗೆ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಶಾಲೆಯನ್ನು ಸಂಪರ್ಕಿಸಿ.';
  }

  @override
  String get childSwitchHint => 'ಮಗು ಬದಲಿಸಿ';

  @override
  String get childSwitchTitle => 'ಮಗುವನ್ನು ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String childDetail(String classSection, String institution) {
    return '$classSection, $institution';
  }

  @override
  String get childNoClass => 'ಇನ್ನೂ ತರಗತಿಗೆ ಸೇರಿಸಿಲ್ಲ';

  @override
  String get blockedParentNotice => 'ನಿಮ್ಮ ಮಕ್ಕಳ ಮಾಹಿತಿಗೆ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಶಾಲೆಯನ್ನು ಸಂಪರ್ಕಿಸಿ.';

  @override
  String blocksTitle(String society) {
    return '$society ನಲ್ಲಿ ನಿರ್ಬಂಧಗಳು';
  }

  @override
  String get blockTitleOwners => 'ಮಾಲೀಕರು';

  @override
  String blockTitleStaff(String institution) {
    return '$institution ಸಿಬ್ಬಂದಿ';
  }

  @override
  String blockTitleStudents(String institution) {
    return '$institution ಪೋಷಕರು';
  }

  @override
  String blockReason(String reason) {
    return 'ಕಾರಣ: $reason';
  }

  @override
  String blockedOn(String date) {
    return '$date ರಂದು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ';
  }

  @override
  String get retry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get openSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ';

  @override
  String get profileTitle => 'ಪ್ರೊಫೈಲ್';

  @override
  String get profileEmail => 'ಇಮೇಲ್';

  @override
  String get profileRole => 'ಪಾತ್ರ';

  @override
  String get profileSociety => 'ಸೊಸೈಟಿ';

  @override
  String get themeColour => 'ಥೀಮ್ ಬಣ್ಣ';

  @override
  String get accentTeal => 'BravyNix ಟೀಲ್';

  @override
  String get accentForestGreen => 'ಕಾಡು ಹಸಿರು';

  @override
  String get accentRoyalPurple => 'ರಾಯಲ್ ನೇರಳೆ';

  @override
  String get accentSteelBlue => 'ಉಕ್ಕಿನ ನೀಲಿ';

  @override
  String get accentRosePink => 'ಗುಲಾಬಿ';

  @override
  String get accentSunsetOrange => 'ಸಂಜೆ ಕಿತ್ತಳೆ';

  @override
  String get accentDarkCyan => 'ಗಾಢ ಸಯಾನ್';

  @override
  String get switchRole => 'ಪಾತ್ರ ಬದಲಿಸಿ';

  @override
  String get switchRoleDetail => 'ಬೇರೆ ಪಾತ್ರದಲ್ಲಿ ಆ್ಯಪ್ ಬಳಸಿ';

  @override
  String get platformDuesTitle => 'ಪ್ಲಾಟ್‌ಫಾರ್ಮ್ ಬಾಕಿ';

  @override
  String get platformDuesDetail => 'BravyNix ನಿಮ್ಮ ಸೊಸೈಟಿಗೆ ವಿಧಿಸಿದ ಶುಲ್ಕ';

  @override
  String platformDuesBannerDue(String amount) {
    return 'ನಿಮ್ಮ ಬಾಕಿ $amount';
  }

  @override
  String get platformDuesBannerPaid => 'ಎಲ್ಲಾ ಬಾಕಿ ಪಾವತಿಯಾಗಿದೆ';

  @override
  String get platformDuesBannerPaidDetail => 'ಯಾವುದೇ ಪಾವತಿ ಬಾಕಿ ಇಲ್ಲ.';

  @override
  String get platformDuesEmptyTitle => 'ಇನ್ನೂ ಬಾಕಿ ಇಲ್ಲ';

  @override
  String get platformDuesEmptyMessage => 'BravyNix ಇದುವರೆಗೆ ನಿಮ್ಮ ಸೊಸೈಟಿಗೆ ಯಾವುದೇ ಶುಲ್ಕ ವಿಧಿಸಿಲ್ಲ.';

  @override
  String get platformDuesSection => 'ಬಾಕಿಗಳು';

  @override
  String get platformPriceRatesTitle => 'ಪ್ರತಿ ವಿದ್ಯಾರ್ಥಿಗೆ ದರ';

  @override
  String get platformPriceRatesFailed => 'ದರಗಳನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ.';

  @override
  String platformPriceRatePerStudent(String amount) {
    return 'ಪ್ರತಿ ವಿದ್ಯಾರ್ಥಿಗೆ $amount';
  }

  @override
  String platformPriceRateSince(String date) {
    return '$date ರಿಂದ';
  }

  @override
  String platformPriceRateFrom(String amount, String date) {
    return '$date ರಿಂದ ಪ್ರತಿ ವಿದ್ಯಾರ್ಥಿಗೆ $amount';
  }

  @override
  String get platformPriceRateNotYet => 'ಇನ್ನೂ ಶುಲ್ಕವಿಲ್ಲ';

  @override
  String get platformPriceRateNone => 'ಇನ್ನೂ ದರ ನಿಗದಿಯಾಗಿಲ್ಲ';

  @override
  String get dueStatusDue => 'ಬಾಕಿ';

  @override
  String get dueStatusPaid => 'ಪಾವತಿಯಾಗಿದೆ';

  @override
  String get dueStatusCancelled => 'ರದ್ದಾಗಿದೆ';

  @override
  String get dueStatusOverdue => 'ಅವಧಿ ಮೀರಿದೆ';

  @override
  String duePeriod(String start, String end) {
    return '$start ರಿಂದ $end';
  }

  @override
  String duePayBy(String date) {
    return '$date ಒಳಗೆ ಪಾವತಿಸಿ';
  }

  @override
  String duePaidOn(String date) {
    return '$date ರಂದು ಪಾವತಿಯಾಗಿದೆ';
  }

  @override
  String get dueDetailTitle => 'ಬಾಕಿ';

  @override
  String get duePayByLabel => 'ಕೊನೆಯ ದಿನ';

  @override
  String get duePaidOnLabel => 'ಪಾವತಿಸಿದ ದಿನ';

  @override
  String get dueInvoiceNumber => 'ಇನ್‌ವಾಯ್ಸ್ ಸಂಖ್ಯೆ';

  @override
  String get duePeriodLabel => 'ಅವಧಿ';

  @override
  String get dueTotal => 'ಒಟ್ಟು';

  @override
  String dueStudentsTimesRate(int count, String rate) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ವಿದ್ಯಾರ್ಥಿಗಳು',
      one: '$countString ವಿದ್ಯಾರ್ಥಿ',
    );
    return '$_temp0 × $rate';
  }

  @override
  String get dueAdjustment => 'ಹೊಂದಾಣಿಕೆ';

  @override
  String get dueHowReached => 'ಒಟ್ಟು ಮೊತ್ತ ಹೇಗೆ ಬಂತು';

  @override
  String get duePaymentTitle => 'ಪಾವತಿ';

  @override
  String get duePaidBy => 'ಪಾವತಿ ವಿಧಾನ';

  @override
  String get duePaymentReference => 'ಉಲ್ಲೇಖ';

  @override
  String get dueReceipt => 'ರಸೀದಿ';

  @override
  String get duePaymentProof => 'ಪಾವತಿ ಪುರಾವೆ';

  @override
  String get dueFileHint => 'ನೋಡಿ ಅಥವಾ ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ';

  @override
  String get dueCancelledNote => 'BravyNix ರದ್ದುಮಾಡಿದೆ. ನೀವು ಇದನ್ನು ಪಾವತಿಸಬೇಕಿಲ್ಲ.';

  @override
  String get paymentModeCash => 'ನಗದು';

  @override
  String get paymentModeBankTransfer => 'ಬ್ಯಾಂಕ್ ವರ್ಗಾವಣೆ';

  @override
  String get paymentModeUpi => 'UPI';

  @override
  String get paymentModeCheque => 'ಚೆಕ್';

  @override
  String get cancel => 'ರದ್ದುಮಾಡಿ';

  @override
  String get schoolSetupTitle => 'ಶಾಲೆಯ ಸೆಟಪ್';

  @override
  String get schoolSetupDetail => 'ನಿಮ್ಮ ಸಂಸ್ಥೆಗಳು ಮತ್ತು ಅವುಗಳ ವ್ಯವಸ್ಥೆ';

  @override
  String get institutionsTitle => 'ಸಂಸ್ಥೆಗಳು';

  @override
  String get institutionsDetail => 'ನೀವು ಕೆಲಸ ಮಾಡುವ ಸಂಸ್ಥೆಗಳು';

  @override
  String get institutionsEmptyTitle => 'ಇನ್ನೂ ಸಂಸ್ಥೆಗಳಿಲ್ಲ';

  @override
  String get institutionsEmptyMessage => 'ನೀವು ಕೆಲಸ ಮಾಡಲು ಯಾವುದೇ ಸಕ್ರಿಯ ಸಂಸ್ಥೆ ಇಲ್ಲ.';

  @override
  String get institutionTitle => 'ಸಂಸ್ಥೆ';

  @override
  String get institutionSwitchHint => 'ಸಂಸ್ಥೆ ಬದಲಿಸಿ';

  @override
  String get institutionSwitchTitle => 'ಸಂಸ್ಥೆಯನ್ನು ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get institutionCode => 'ಕೋಡ್';

  @override
  String get institutionPlace => 'ಊರು';

  @override
  String get institutionBoard => 'ಬೋರ್ಡ್';

  @override
  String get institutionAffiliation => 'ಅಫಿಲಿಯೇಷನ್ ಸಂಖ್ಯೆ';

  @override
  String get institutionGstin => 'GSTIN';

  @override
  String get institutionContact => 'ಸಂಪರ್ಕ';

  @override
  String get addressSection => 'ವಿಳಾಸ';

  @override
  String get institutionPhone => 'ಫೋನ್';

  @override
  String get institutionTelephone => 'ದೂರವಾಣಿ';

  @override
  String get institutionClassesOffered => 'ಲಭ್ಯವಿರುವ ತರಗತಿಗಳು';

  @override
  String get institutionNoClassesOffered => 'ಇನ್ನೂ ಯಾವುದೇ ತರಗತಿ ವರ್ಗಗಳಿಲ್ಲ.';

  @override
  String get institutionDeactivate => 'ಸಂಸ್ಥೆಯನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String institutionDeactivateTitle(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get institutionDeactivateMessage =>
      'ಅದು ನಿಮ್ಮ ಪಟ್ಟಿಯಿಂದ ಹೋಗುತ್ತದೆ, ಮತ್ತು ಅದರ ಅಡ್ಮಿನ್‌ಗಳಿಗೆ ಪ್ರವೇಶ ತಪ್ಪುತ್ತದೆ. ಯಾವುದೂ ಅಳಿಯುವುದಿಲ್ಲ.';

  @override
  String get institutionDeactivated => 'ಸಂಸ್ಥೆ ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';

  @override
  String get institutionAdd => 'ಸಂಸ್ಥೆ ಸೇರಿಸಿ';

  @override
  String get institutionAddTitle => 'ಸಂಸ್ಥೆ ಸೇರಿಸಿ';

  @override
  String get institutionEdit => 'ತಿದ್ದಿ';

  @override
  String get institutionEditTitle => 'ಸಂಸ್ಥೆ ತಿದ್ದಿ';

  @override
  String get institutionSaved => 'ಸಂಸ್ಥೆ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get institutionSave => 'ಉಳಿಸಿ';

  @override
  String get institutionFormBasics => 'ವಿವರಗಳು';

  @override
  String get institutionName => 'ಹೆಸರು';

  @override
  String get institutionCodeHelper => 'ಅಕ್ಷರಗಳು ಮತ್ತು ಅಂಕಿಗಳು. ಉಳಿಸಿದ ನಂತರ ಬದಲಿಸಲಾಗದು.';

  @override
  String get institutionBoardNone => 'ನಿಗದಿಯಾಗಿಲ್ಲ';

  @override
  String get addressLine1 => 'ವಿಳಾಸ ಸಾಲು 1';

  @override
  String get addressLine2 => 'ವಿಳಾಸ ಸಾಲು 2';

  @override
  String get addressPincode => 'ಪಿನ್‌ಕೋಡ್';

  @override
  String get placeCountry => 'ದೇಶ';

  @override
  String get placeState => 'ರಾಜ್ಯ';

  @override
  String get placeCity => 'ನಗರ';

  @override
  String get phoneCountryCode => 'ದೇಶದ ಕೋಡ್';

  @override
  String get phoneNumber => 'ಫೋನ್ ಸಂಖ್ಯೆ';

  @override
  String get institutionNoCategories => 'ಆಯ್ಕೆ ಮಾಡಲು ಯಾವುದೇ ತರಗತಿ ವರ್ಗಗಳಿಲ್ಲ.';

  @override
  String get fieldRequired => 'ಕಡ್ಡಾಯ';

  @override
  String get errorFieldRequired => 'ಇದನ್ನು ತುಂಬುವುದು ಕಡ್ಡಾಯ.';

  @override
  String get errorInstitutionDuplicate => 'ಈ ಕೋಡ್ ಅನ್ನು ಬೇರೊಂದು ಸಂಸ್ಥೆ ಬಳಸುತ್ತಿದೆ.';

  @override
  String get errorVersionConflict => 'ಬೇರೆಯವರು ಇದನ್ನು ಬದಲಿಸಿದ್ದಾರೆ. ನಿಮ್ಮ ಬದಲಾವಣೆಗಳು ಉಳಿದಿಲ್ಲ.';

  @override
  String get institutionReload => 'ಮತ್ತೆ ಲೋಡ್ ಮಾಡಿ';

  @override
  String get errorCategoryInUse =>
      'ನೀವು ಗುರುತು ತೆಗೆದ ವರ್ಗವನ್ನು ತರಗತಿಗಳು ಬಳಸುತ್ತಿವೆ, ಹಾಗಾಗಿ ಅದು ಇರಬೇಕು. ಉಳಿಸಲು ಮತ್ತೆ ಗುರುತು ಹಾಕಿ.';

  @override
  String get errorReferenceInactive => 'ನೀವು ಆಯ್ಕೆ ಮಾಡಿದ್ದು ಇನ್ನು ಲಭ್ಯವಿಲ್ಲ. ಮತ್ತೆ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorValidation => 'ಕೆಂಪು ಬಣ್ಣದಲ್ಲಿರುವ ಕ್ಷೇತ್ರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get academicYearsTitle => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷಗಳು';

  @override
  String get academicYearsDetail => 'ಪ್ರತಿ ಸಂಸ್ಥೆಯ ಶಾಲಾ ವರ್ಷಗಳು';

  @override
  String get academicYearsEmptyTitle => 'ಇನ್ನೂ ಶೈಕ್ಷಣಿಕ ವರ್ಷಗಳಿಲ್ಲ';

  @override
  String get academicYearsEmptyMessage => 'ಮೊದಲ ವರ್ಷ ಸೇರಿಸಿ. ಅದೇ ಪ್ರಸ್ತುತ ವರ್ಷವಾಗುತ್ತದೆ.';

  @override
  String get academicYearAdd => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಸೇರಿಸಿ';

  @override
  String get academicYearAddTitle => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಸೇರಿಸಿ';

  @override
  String get academicYearEditTitle => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ ತಿದ್ದಿ';

  @override
  String get academicYearEdit => 'ತಿದ್ದಿ';

  @override
  String get academicYearCurrent => 'ಪ್ರಸ್ತುತ';

  @override
  String get academicYearCurrentHint => 'ಈ ವರ್ಷವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲು, ಮೊದಲು ಬೇರೊಂದು ವರ್ಷವನ್ನು ಪ್ರಸ್ತುತ ವರ್ಷವಾಗಿ ಮಾಡಿ.';

  @override
  String get backToList => 'ಪಟ್ಟಿಗೆ ಹಿಂತಿರುಗಿ';

  @override
  String get academicYearMakeCurrent => 'ಪ್ರಸ್ತುತ ಮಾಡಿ';

  @override
  String get academicYearDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String academicYearDeactivateTitle(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get academicYearDeactivateMessage =>
      'ಅದು ಪಟ್ಟಿಯಿಂದ ಹೋಗುತ್ತದೆ ಮತ್ತು ಅದರ ದಿನಾಂಕಗಳು ಮತ್ತೆ ಖಾಲಿಯಾಗುತ್ತವೆ. ಯಾವುದೂ ಅಳಿಯುವುದಿಲ್ಲ.';

  @override
  String get academicYearDeactivated => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';

  @override
  String academicYearMadeCurrent(String name) {
    return '$name ಈಗ ಪ್ರಸ್ತುತ ವರ್ಷ';
  }

  @override
  String get academicYearSaved => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get academicYearName => 'ಹೆಸರು';

  @override
  String get academicYearNameHelper => 'ಉದಾಹರಣೆಗೆ 2026-2027';

  @override
  String get academicYearStart => 'ಆರಂಭ ದಿನಾಂಕ';

  @override
  String get academicYearEnd => 'ಕೊನೆಯ ದಿನಾಂಕ';

  @override
  String academicYearDates(String start, String end) {
    return '$start ರಿಂದ $end';
  }

  @override
  String get academicYearSave => 'ಉಳಿಸಿ';

  @override
  String get errorYearOverlap => 'ಈ ದಿನಾಂಕಗಳು ಈ ಸಂಸ್ಥೆಯ ಇನ್ನೊಂದು ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ದಿನಗಳೊಂದಿಗೆ ಸೇರುತ್ತವೆ.';

  @override
  String get errorYearDuplicate => 'ಈ ಸಂಸ್ಥೆಯ ಇನ್ನೊಂದು ಶೈಕ್ಷಣಿಕ ವರ್ಷಕ್ಕೆ ಇದೇ ಹೆಸರಿದೆ.';

  @override
  String get examsTitle => 'ಪರೀಕ್ಷೆಗಳು';

  @override
  String get examsDetail => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ಪರೀಕ್ಷೆಗಳ ಹೆಸರು, ಪ್ರಕಾರ ಮತ್ತು ದಿನಾಂಕಗಳು';

  @override
  String get examsEmptyTitle => 'ಇನ್ನೂ ಪರೀಕ್ಷೆಗಳಿಲ್ಲ';

  @override
  String get examsEmptyMessage =>
      'ಈ ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ಪರೀಕ್ಷೆಗಳನ್ನು ಸೇರಿಸಿ, ಉದಾಹರಣೆಗೆ ಟರ್ಮ್ 1. ಅವುಗಳಿಂದಲೇ ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ, ಅಂಕಗಳು ಮತ್ತು ಫಲಿತಾಂಶಗಳು ಸಿದ್ಧವಾಗುತ್ತವೆ.';

  @override
  String get examsFilterYear => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ';

  @override
  String get examsFilterClear => 'ಫಿಲ್ಟರ್ ತೆಗೆಯಿರಿ';

  @override
  String get examsFilterHint => 'ಆಯ್ಕೆಗಳನ್ನು ತೆರೆಯುತ್ತದೆ';

  @override
  String get examAdd => 'ಪರೀಕ್ಷೆ ಸೇರಿಸಿ';

  @override
  String get examAddTitle => 'ಪರೀಕ್ಷೆ ಸೇರಿಸಿ';

  @override
  String get examEditTitle => 'ಪರೀಕ್ಷೆ ತಿದ್ದಿ';

  @override
  String get examEdit => 'ತಿದ್ದಿ';

  @override
  String get examDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String examDeactivateTitle(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get examDeactivateMessage =>
      'ಅದು ಪಟ್ಟಿಯಿಂದ ಹೋಗುತ್ತದೆ ಮತ್ತು ಅದರ ಹೆಸರು ಮತ್ತೆ ಬಳಸಬಹುದು. ಪ್ರಶ್ನೆಪತ್ರಿಕೆಗಳಿರುವ ಪರೀಕ್ಷೆಯನ್ನು, ಅವುಗಳನ್ನು ತೆಗೆಯುವವರೆಗೆ ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗದು.';

  @override
  String get examDeactivated => 'ಪರೀಕ್ಷೆ ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';

  @override
  String get examSaved => 'ಪರೀಕ್ಷೆ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String examDates(String start, String end) {
    return '$start ರಿಂದ $end';
  }

  @override
  String get examDatesheetPublished => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಪ್ರಕಟವಾಗಿದೆ';

  @override
  String examYearNote(String year) {
    return 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ $year. ಪರೀಕ್ಷೆಯ ದಿನಗಳು ಇದರೊಳಗೆ ಬರಬೇಕು.';
  }

  @override
  String get examName => 'ಪರೀಕ್ಷೆಯ ಹೆಸರು';

  @override
  String get examNameHelper => 'ಉದಾಹರಣೆಗೆ ಟರ್ಮ್ 1';

  @override
  String get examType => 'ಪರೀಕ್ಷೆಯ ಪ್ರಕಾರ';

  @override
  String get examStart => 'ಮೊದಲ ದಿನ';

  @override
  String get examEnd => 'ಕೊನೆಯ ದಿನ';

  @override
  String get examSave => 'ಉಳಿಸಿ';

  @override
  String get examTypeUnitTest => 'ಘಟಕ ಪರೀಕ್ಷೆ';

  @override
  String get examTypeMidTerm => 'ಮಧ್ಯಾವಧಿ';

  @override
  String get examTypeFinal => 'ಅಂತಿಮ';

  @override
  String get examTypeQuarterly => 'ತ್ರೈಮಾಸಿಕ';

  @override
  String get examTypeHalfYearly => 'ಅರ್ಧ ವಾರ್ಷಿಕ';

  @override
  String get examTypeAnnual => 'ವಾರ್ಷಿಕ';

  @override
  String get errorExamDuplicate => 'ಈ ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ಇನ್ನೊಂದು ಪರೀಕ್ಷೆಗೆ ಇದೇ ಹೆಸರಿದೆ.';

  @override
  String get errorExamStartOutside => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷದೊಳಗಿನ ದಿನ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorExamEndOutside => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷದೊಳಗಿನ, ಮೊದಲ ದಿನಕ್ಕಿಂತ ಹಿಂದಿನದಲ್ಲದ ದಿನ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorExamPaperOutside =>
      'ಈ ಪರೀಕ್ಷೆಯ ಒಂದು ಪ್ರಶ್ನೆಪತ್ರಿಕೆ ಈ ದಿನಗಳ ಹೊರಗಿದೆ. ಮೊದಲು ಅದರ ದಿನ ಬದಲಿಸಿ ಅಥವಾ ತೆಗೆಯಿರಿ.';

  @override
  String get errorExamInUse => 'ಈ ಪರೀಕ್ಷೆಗೆ ಪ್ರಶ್ನೆಪತ್ರಿಕೆಗಳಿವೆ. ಮೊದಲು ಅವುಗಳನ್ನು ತೆಗೆಯಿರಿ.';

  @override
  String get errorExamYearInactive => 'ಈ ಶೈಕ್ಷಣಿಕ ವರ್ಷವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ.';

  @override
  String get errorExamNotFound => 'ಈ ಪರೀಕ್ಷೆ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get examDatesheet => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ';

  @override
  String get datesheetTitle => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ';

  @override
  String datesheetExamLine(String exam, String start, String end) {
    return '$exam: $start ರಿಂದ $end';
  }

  @override
  String get datesheetEmptyTitle => 'ಇನ್ನೂ ಪ್ರಶ್ನೆಪತ್ರಿಕೆಗಳಿಲ್ಲ';

  @override
  String get datesheetEmptyMessage =>
      'ಈ ಪರೀಕ್ಷೆಯ ಪ್ರಶ್ನೆಪತ್ರಿಕೆಗಳನ್ನು ವಿಭಾಗವಾರು ಸೇರಿಸಿ. ಸಿದ್ಧವಾದಾಗ ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಪ್ರಕಟಿಸಿ, ಆಗ ಪೋಷಕರು ಮತ್ತು ಶಿಕ್ಷಕರು ಓದಬಹುದು.';

  @override
  String get datesheetNoMatchTitle => 'ಈ ವಿಭಾಗಕ್ಕೆ ಪ್ರಶ್ನೆಪತ್ರಿಕೆಗಳಿಲ್ಲ';

  @override
  String get datesheetNoMatchMessage => 'ಎಲ್ಲಾ ವಿಭಾಗಗಳ ಪ್ರಶ್ನೆಪತ್ರಿಕೆಗಳನ್ನು ನೋಡಲು ಫಿಲ್ಟರ್ ತೆಗೆಯಿರಿ.';

  @override
  String get datesheetFilterSection => 'ವಿಭಾಗ';

  @override
  String get examScheduleTitle => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ';

  @override
  String get myPapersTitle => 'ನನ್ನ ಪತ್ರಿಕೆಗಳು ಮತ್ತು ಮೇಲ್ವಿಚಾರಣೆ';

  @override
  String get myPapersEmptyTitle => 'ನಿಮಗೆ ಯಾವ ಪತ್ರಿಕೆಯೂ ಇಲ್ಲ';

  @override
  String get myPapersEmptyMessage =>
      'ಈ ವರ್ಷ ನೀವು ಅಂಕ ನೀಡುವ ಅಥವಾ ಮೇಲ್ವಿಚಾರಣೆ ಮಾಡುವ ಪತ್ರಿಕೆಗಳು, ಶಾಲೆ ಸೇರಿಸಿದ ಕೂಡಲೇ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get errorMyPapersNotFound => 'ಈ ಶಾಲೆಯಲ್ಲಿ ನಿಮ್ಮ ಸಿಬ್ಬಂದಿ ದಾಖಲೆ ಇಲ್ಲ, ಹಾಗಾಗಿ ತೋರಿಸಲು ಪತ್ರಿಕೆಗಳಿಲ್ಲ.';

  @override
  String paperExamLine(String name) {
    return 'ಪರೀಕ್ಷೆ: $name';
  }

  @override
  String get marksTitle => 'ಅಂಕಗಳು';

  @override
  String get paperMarksEnter => 'ಅಂಕ ನಮೂದಿಸಿ';

  @override
  String get paperMarksOpen => 'ಅಂಕಗಳು';

  @override
  String marksSheetPaper(String subject, String exam) {
    return '$subject, $exam';
  }

  @override
  String get marksStatusNotStarted => 'ಆರಂಭಿಸಿಲ್ಲ';

  @override
  String get marksStatusDraft => 'ಕರಡು';

  @override
  String get marksStatusSubmitted => 'ಸಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String get marksStatusLocked => 'ಲಾಕ್ ಆಗಿದೆ';

  @override
  String get marksStatusCancelled => 'ರದ್ದಾಗಿದೆ';

  @override
  String marksVerifiedBy(String name) {
    return '$name ಪರಿಶೀಲಿಸಿದ್ದಾರೆ';
  }

  @override
  String get marksSubmittedNote =>
      'ಈ ಅಂಕ ಪಟ್ಟಿಯನ್ನು ಪರಿಶೀಲನೆಗೆ ಸಲ್ಲಿಸಲಾಗಿದೆ. ನೀವು ಉಳಿಸುವ ಬದಲಾವಣೆಯನ್ನು ಮತ್ತೆ ಪರಿಶೀಲಿಸಲು ಅಡ್ಮಿನ್‌ಗಳಿಗೆ ತೋರಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get marksLockedNote => 'ಈ ಅಂಕ ಪಟ್ಟಿ ಲಾಕ್ ಆಗಿದೆ. ಅದರ ಅಂಕಗಳನ್ನು ಇನ್ನು ಬದಲಿಸಲಾಗದು.';

  @override
  String get marksCancelledNote => 'ಈ ಅಂಕ ಪಟ್ಟಿ ರದ್ದಾಗಿದೆ. ಅದರ ಅಂಕಗಳನ್ನು ಇನ್ನು ಬದಲಿಸಲಾಗದು.';

  @override
  String get marksFieldLabel => 'ಅಂಕಗಳು';

  @override
  String marksOutOf(int max) {
    return '$max ಕ್ಕೆ';
  }

  @override
  String get marksAbsent => 'ಗೈರು';

  @override
  String get marksSaveDraft => 'ಕರಡು ಉಳಿಸಿ';

  @override
  String get marksSubmit => 'ಸಲ್ಲಿಸಿ';

  @override
  String get marksSaveChanges => 'ಬದಲಾವಣೆ ಉಳಿಸಿ';

  @override
  String get marksSaved => 'ಅಂಕಗಳನ್ನು ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get marksSubmitted => 'ಅಂಕಗಳನ್ನು ಪರಿಶೀಲನೆಗೆ ಸಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String get marksEmptyTitle => 'ಪಟ್ಟಿಯಲ್ಲಿ ವಿದ್ಯಾರ್ಥಿಗಳಿಲ್ಲ';

  @override
  String get marksEmptyMessage => 'ಪರೀಕ್ಷೆಯ ದಿನದಂದು ಈ ವಿಭಾಗದಲ್ಲಿ ಯಾವ ವಿದ್ಯಾರ್ಥಿಯೂ ಇಲ್ಲ.';

  @override
  String get marksReload => 'ಅಂಕಗಳನ್ನು ಮತ್ತೆ ಲೋಡ್ ಮಾಡಿ';

  @override
  String get marksVerifyTitle => 'ಪರಿಶೀಲಿಸಬೇಕಾದ ಅಂಕಗಳು';

  @override
  String get marksVerifyFilter => 'ತೋರಿಸಿ';

  @override
  String get marksVerifyToVerify => 'ಪರಿಶೀಲನೆ ಬಾಕಿ';

  @override
  String get marksNoticeCancelledTitle => 'ಈ ಅಂಕ ಪಟ್ಟಿ ರದ್ದಾಗಿದೆ';

  @override
  String get marksNoticeCancelledMessage =>
      'ಸೂಚನೆ ಕಳುಹಿಸಿದ ನಂತರ ಇದು ರದ್ದಾಯಿತು, ಮತ್ತು ಅದರ ಪತ್ರಿಕೆಗೆ ಹೊಸ ಅಂಕ ಪಟ್ಟಿ ಮಾಡಬಹುದು.';

  @override
  String get marksVerifyEmptyTitle => 'ಇಲ್ಲಿ ಅಂಕ ಪಟ್ಟಿಗಳಿಲ್ಲ';

  @override
  String get marksVerifyEmptyMessage =>
      'ಈ ಸ್ಥಿತಿಯಲ್ಲಿ ಯಾವ ಅಂಕ ಪಟ್ಟಿಯೂ ಇಲ್ಲ. ಶಿಕ್ಷಕರು ಪರಿಶೀಲನೆಗೆ ಸಲ್ಲಿಸುವ ಪಟ್ಟಿಗಳು \"ಪರಿಶೀಲನೆ ಬಾಕಿ\" ಅಡಿಯಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String marksVerifyPaperDay(String day) {
    return '$day ರಂದು ಪರೀಕ್ಷೆ';
  }

  @override
  String marksVerifyStudents(int count, int absent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳು',
      one: '$count ವಿದ್ಯಾರ್ಥಿ',
    );
    return '$_temp0, $absent ಗೈರು';
  }

  @override
  String marksVerifyEnteredBy(String name) {
    return '$name ನಮೂದಿಸಿದ್ದಾರೆ';
  }

  @override
  String marksVerifySubmittedBy(String name, String when) {
    return '$name ಅವರು $when ಸಲ್ಲಿಸಿದ್ದಾರೆ';
  }

  @override
  String get marksLock => 'ಪರಿಶೀಲಿಸಿ ಲಾಕ್ ಮಾಡಿ';

  @override
  String get marksLockTitle => 'ಈ ಅಂಕ ಪಟ್ಟಿ ಲಾಕ್ ಮಾಡುವುದೇ?';

  @override
  String get marksLockMessage =>
      'ಅಂಕಗಳು ಅಂತಿಮವಾಗುತ್ತವೆ ಮತ್ತು ಪರಿಶೀಲಿಸಿದವರೆಂದು ನಿಮ್ಮ ಹೆಸರು ಕಾಣುತ್ತದೆ. ಸೊಸೈಟಿ ಮಾಲೀಕರು ಮಾತ್ರ ಇದನ್ನು ಮತ್ತೆ ತೆರೆಯಬಹುದು.';

  @override
  String get marksLockedDone => 'ಅಂಕ ಪಟ್ಟಿ ಲಾಕ್ ಆಗಿದೆ';

  @override
  String get marksSaveBeforeLock => 'ಲಾಕ್ ಮಾಡುವ ಮೊದಲು ಬದಲಾವಣೆಗಳನ್ನು ಉಳಿಸಿ.';

  @override
  String get marksCancelSheet => 'ಪಟ್ಟಿ ರದ್ದುಮಾಡಿ';

  @override
  String get marksCancelTitle => 'ಈ ಅಂಕ ಪಟ್ಟಿ ರದ್ದುಮಾಡುವುದೇ?';

  @override
  String get marksCancelMessage =>
      'ಅಂಕಗಳು ದಾಖಲೆಯಲ್ಲಿ ಉಳಿಯುತ್ತವೆ, ಮತ್ತು ಈ ಪತ್ರಿಕೆಗೆ ಖಾಲಿ ಪಟ್ಟಿಯಿಂದ ಮತ್ತೆ ಆರಂಭಿಸಬೇಕು. ಲಾಕ್ ಆದ ಪಟ್ಟಿಯನ್ನು ರದ್ದುಮಾಡಲಾಗದು.';

  @override
  String get marksCancelReason => 'ಏಕೆ ರದ್ದುಮಾಡುತ್ತಿದ್ದೀರಿ?';

  @override
  String get marksCancelReasonShort => 'ಪಟ್ಟಿಯನ್ನು ಏಕೆ ರದ್ದುಮಾಡುತ್ತಿದ್ದೀರಿ ಎಂದು ತಿಳಿಸಿ.';

  @override
  String get marksCancelConfirm => 'ಪಟ್ಟಿ ರದ್ದುಮಾಡಿ';

  @override
  String get marksKeep => 'ಪಟ್ಟಿ ಉಳಿಸಿಕೊಳ್ಳಿ';

  @override
  String get marksCancelledDone => 'ಅಂಕ ಪಟ್ಟಿ ರದ್ದಾಗಿದೆ';

  @override
  String get marksUnlock => 'ಪಟ್ಟಿ ಅನ್‌ಲಾಕ್ ಮಾಡಿ';

  @override
  String get marksUnlockTitle => 'ಈ ಅಂಕ ಪಟ್ಟಿ ಅನ್‌ಲಾಕ್ ಮಾಡುವುದೇ?';

  @override
  String get marksUnlockMessage =>
      'ಅಂಕ ತಿದ್ದಲು ಪಟ್ಟಿ \"ಸಲ್ಲಿಸಲಾಗಿದೆ\" ಸ್ಥಿತಿಗೆ ಹಿಂತಿರುಗುತ್ತದೆ, ಮತ್ತು ಅಡ್ಮಿನ್ ಮತ್ತೆ ಲಾಕ್ ಮಾಡುತ್ತಾರೆ. ವಿಭಾಗದ ಫಲಿತಾಂಶ ಪ್ರಕಟವಾಗಿರುವಾಗ ಅನ್‌ಲಾಕ್ ಮಾಡಲಾಗದು.';

  @override
  String get marksUnlockReason => 'ಏಕೆ ಅನ್‌ಲಾಕ್ ಮಾಡುತ್ತಿದ್ದೀರಿ?';

  @override
  String get marksUnlockReasonShort => 'ಪಟ್ಟಿಯನ್ನು ಏಕೆ ಅನ್‌ಲಾಕ್ ಮಾಡುತ್ತಿದ್ದೀರಿ ಎಂದು ತಿಳಿಸಿ.';

  @override
  String get marksUnlockConfirm => 'ಅನ್‌ಲಾಕ್';

  @override
  String get marksUnlockedDone => 'ಅಂಕ ಪಟ್ಟಿ ಅನ್‌ಲಾಕ್ ಆಗಿದೆ';

  @override
  String get errorMarksNone => 'ಕನಿಷ್ಠ ಒಬ್ಬ ವಿದ್ಯಾರ್ಥಿಗೆ ಅಂಕ ನಮೂದಿಸಿ, ಅಥವಾ ಗೈರು ಎಂದು ಗುರುತಿಸಿ.';

  @override
  String errorMarksIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳಿಗೆ',
      one: '$count ವಿದ್ಯಾರ್ಥಿಗೆ',
    );
    return 'ಎಲ್ಲಾ ವಿದ್ಯಾರ್ಥಿಗಳಿಗೆ ಅಂಕ ನಮೂದಿಸಿ. $_temp0 ಇನ್ನೂ ಅಂಕ ಇಲ್ಲ.';
  }

  @override
  String errorMarksCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಅಂಕಗಳನ್ನು',
      one: '$count ಅಂಕವನ್ನು',
    );
    return '$_temp0 ಪರಿಶೀಲಿಸಬೇಕು. ಅವುಗಳನ್ನು ಕೆಳಗೆ ತೋರಿಸಲಾಗಿದೆ.';
  }

  @override
  String get errorMarksAboveMax => 'ಒಂದು ಅಂಕ ಈ ಪತ್ರಿಕೆಯ ಗರಿಷ್ಠ ಅಂಕಕ್ಕಿಂತ ಹೆಚ್ಚಿದೆ.';

  @override
  String get errorMarksStateChanged =>
      'ನೀವು ತೆರೆದಾಗಿನಿಂದ ಈ ಅಂಕ ಪಟ್ಟಿಯ ಸ್ಥಿತಿ ಬದಲಾಗಿದೆ. ಈಗಿನ ಸ್ಥಿತಿ ನೋಡಲು ಮತ್ತೆ ಲೋಡ್ ಮಾಡಿ.';

  @override
  String get errorMarksResultPublished =>
      'ಈ ವಿಭಾಗದ ಫಲಿತಾಂಶ ಪ್ರಕಟವಾಗಿದೆ, ಹಾಗಾಗಿ ಅಂಕಗಳನ್ನು ಅನ್‌ಲಾಕ್ ಮಾಡಲಾಗದು. ಮೊದಲು ಪ್ರಕಟಿತ ಫಲಿತಾಂಶ ಹಿಂಪಡೆಯಿರಿ.';

  @override
  String get errorMarksNotEditable => 'ಈ ಅಂಕ ಪಟ್ಟಿ ಲಾಕ್ ಆಗಿದೆ ಅಥವಾ ರದ್ದಾಗಿದೆ, ಇನ್ನು ಬದಲಿಸಲಾಗದು.';

  @override
  String get errorMarksNotAssigned => 'ಈ ಪತ್ರಿಕೆಯ ವಿಷಯ ಶಿಕ್ಷಕರು ಮಾತ್ರ ಅಂಕ ನಮೂದಿಸಬಹುದು.';

  @override
  String get errorMarksPaperNotFound => 'ಈ ಪತ್ರಿಕೆ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ತೆಗೆದಿರಬಹುದು.';

  @override
  String get errorMarksNotInSection => 'ಒಬ್ಬ ವಿದ್ಯಾರ್ಥಿ ಪರೀಕ್ಷೆಯ ದಿನದಂದು ಈ ವಿಭಾಗದಲ್ಲಿಲ್ಲ.';

  @override
  String get errorMarksFieldRequired => 'ಅಂಕ ನಮೂದಿಸಿ, ಅಥವಾ ವಿದ್ಯಾರ್ಥಿಯನ್ನು ಗೈರು ಎಂದು ಗುರುತಿಸಿ.';

  @override
  String errorMarksFieldAbove(int max) {
    return 'ಈ ಪತ್ರಿಕೆಯ ಗರಿಷ್ಠ ಅಂಕ ($max) ಮೀರಿದೆ.';
  }

  @override
  String get errorMarksFieldNotInSection => 'ಪರೀಕ್ಷೆಯ ದಿನದಂದು ಈ ವಿಭಾಗದಲ್ಲಿಲ್ಲ.';

  @override
  String get paperDutyMarks => 'ಈ ಪತ್ರಿಕೆಗೆ ನೀವು ಅಂಕ ನೀಡುತ್ತೀರಿ';

  @override
  String get paperDutyInvigilate => 'ನೀವು ಮೇಲ್ವಿಚಾರಣೆ ಮಾಡುತ್ತೀರಿ';

  @override
  String get childExamsEmptyTitle => 'ಇನ್ನೂ ಪರೀಕ್ಷೆಗಳಿಲ್ಲ';

  @override
  String get childExamsEmptyMessage => 'ಶಾಲೆ ಈ ವರ್ಷಕ್ಕೆ ಇನ್ನೂ ಪರೀಕ್ಷೆ ಸೇರಿಸಿಲ್ಲ.';

  @override
  String get childExamFilter => 'ಪರೀಕ್ಷೆ';

  @override
  String get childDatesheetNotOutTitle => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಇನ್ನೂ ಬಂದಿಲ್ಲ';

  @override
  String get childDatesheetNotOutMessage => 'ಶಾಲೆ ಪ್ರಕಟಿಸಿದಾಗ ನಿಮಗೆ ತಿಳಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get childDatesheetNoPapersTitle => 'ಈ ತರಗತಿಗೆ ಪತ್ರಿಕೆಗಳಿಲ್ಲ';

  @override
  String get childDatesheetNoPapersMessage => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಬಂದಿದೆ, ಆದರೆ ಈ ಮಗುವಿನ ತರಗತಿಗೆ ಪತ್ರಿಕೆ ಇಲ್ಲ.';

  @override
  String datesheetDayDate(String day, String date) {
    return '$day, $date';
  }

  @override
  String datesheetDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಪತ್ರಿಕೆಗಳು',
      one: '$count ಪತ್ರಿಕೆ',
    );
    return '$_temp0';
  }

  @override
  String get datesheetPublish => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಪ್ರಕಟಿಸಿ';

  @override
  String get datesheetPublishTitle => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಪ್ರಕಟಿಸುವುದೇ?';

  @override
  String get datesheetPublishMessage =>
      'ಪೋಷಕರು ಮತ್ತು ಶಿಕ್ಷಕರಿಗೆ ತಿಳಿಸಲಾಗುತ್ತದೆ, ಮತ್ತು ಅಂದಿನಿಂದ ಪೋಷಕರು ಓದಬಹುದು. ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಒಮ್ಮೆ ಮಾತ್ರ ಪ್ರಕಟವಾಗುತ್ತದೆ; ನಂತರ ಪತ್ರಿಕೆ ಬದಲಾದರೆ ತಾನಾಗಿಯೇ ತಿಳಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get paperAdd => 'ಪತ್ರಿಕೆ ಸೇರಿಸಿ';

  @override
  String get paperAddTitle => 'ಪತ್ರಿಕೆ ಸೇರಿಸಿ';

  @override
  String get paperEditTitle => 'ಪತ್ರಿಕೆ ತಿದ್ದಿ';

  @override
  String get paperEdit => 'ತಿದ್ದಿ';

  @override
  String get paperRemove => 'ತೆಗೆಯಿರಿ';

  @override
  String paperRemoveTitle(String subject) {
    return '$subject ಪತ್ರಿಕೆ ತೆಗೆಯುವುದೇ?';
  }

  @override
  String get paperRemoveMessage =>
      'ಅದು ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿಯಿಂದ ಹೋಗುತ್ತದೆ, ಮತ್ತು ಅದರ ವಿಭಾಗ, ಸಮಯ ಹಾಗೂ ಕೊಠಡಿ ಮತ್ತೆ ಖಾಲಿಯಾಗುತ್ತವೆ. ಅಂಕಗಳನ್ನು ಪರಿಶೀಲನೆಗೆ ಕಳುಹಿಸಿದ ಅಥವಾ ಪರಿಶೀಲಿಸಿದ ಪತ್ರಿಕೆಯನ್ನು ತೆಗೆಯಲಾಗದು.';

  @override
  String get paperRemoved => 'ಪತ್ರಿಕೆ ತೆಗೆಯಲಾಗಿದೆ';

  @override
  String get paperSaved => 'ಪತ್ರಿಕೆ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String paperRoom(String room) {
    return 'ಕೊಠಡಿ: $room';
  }

  @override
  String paperMarks(int max, int passing) {
    return 'ಗರಿಷ್ಠ $max, ಉತ್ತೀರ್ಣ $passing';
  }

  @override
  String paperTeacher(String name) {
    return 'ವಿಷಯ ಶಿಕ್ಷಕರು: $name';
  }

  @override
  String paperInvigilator(String name) {
    return 'ಮೇಲ್ವಿಚಾರಕರು: $name';
  }

  @override
  String paperExamNote(String exam, String start, String end) {
    return '$exam $start ರಿಂದ $end ವರೆಗೆ ನಡೆಯುತ್ತದೆ. ಪತ್ರಿಕೆ ಈ ದಿನಗಳಲ್ಲಿ ಒಂದರಂದು ಇರಬೇಕು.';
  }

  @override
  String get paperSection => 'ವಿಭಾಗ';

  @override
  String get paperSubject => 'ವಿಷಯ';

  @override
  String get paperFixedNote => 'ವಿಭಾಗ ಮತ್ತು ವಿಷಯ ಬದಲಿಸಲಾಗದು. ಬದಲಿಸಬೇಕಿದ್ದರೆ ಈ ಪತ್ರಿಕೆ ತೆಗೆದು ಇನ್ನೊಂದು ಸೇರಿಸಿ.';

  @override
  String get paperDate => 'ದಿನ';

  @override
  String get paperStart => 'ಆರಂಭ';

  @override
  String get paperEnd => 'ಮುಕ್ತಾಯ';

  @override
  String get paperRoomLabel => 'ಕೊಠಡಿ (ಐಚ್ಛಿಕ)';

  @override
  String get paperMaxMarks => 'ಗರಿಷ್ಠ ಅಂಕಗಳು';

  @override
  String get paperMaxMarksHelper => '1 ರಿಂದ 1,000';

  @override
  String get paperPassingMarks => 'ಉತ್ತೀರ್ಣ ಅಂಕಗಳು';

  @override
  String get paperPassingMarksHelper => 'ಗರಿಷ್ಠ ಅಂಕಕ್ಕಿಂತ ಹೆಚ್ಚಿರಬಾರದು';

  @override
  String get paperTeacherLabel => 'ವಿಷಯ ಶಿಕ್ಷಕರು (ಐಚ್ಛಿಕ)';

  @override
  String get paperInvigilatorLabel => 'ಮೇಲ್ವಿಚಾರಕರು (ಐಚ್ಛಿಕ)';

  @override
  String get paperNone => 'ಯಾರೂ ಇಲ್ಲ';

  @override
  String get paperSave => 'ಉಳಿಸಿ';

  @override
  String get paperNoOptionsTitle => 'ಆಯ್ಕೆ ಮಾಡಲು ಇನ್ನೂ ಏನೂ ಇಲ್ಲ';

  @override
  String get paperNoOptionsMessage =>
      'ಪತ್ರಿಕೆಗೆ ಒಂದು ವಿಭಾಗ ಮತ್ತು ವಿಷಯ ಬೇಕು. ಮೊದಲು ಈ ಸಂಸ್ಥೆಯ ತರಗತಿಗಳು, ವಿಭಾಗಗಳು ಮತ್ತು ಶಾಲೆಯ ವಿಷಯಗಳನ್ನು ಸೇರಿಸಿ.';

  @override
  String get errorPaperDuplicate => 'ಈ ಪರೀಕ್ಷೆಯಲ್ಲಿ ಈ ವಿಭಾಗಕ್ಕೆ ಈ ವಿಷಯದ ಪತ್ರಿಕೆ ಈಗಾಗಲೇ ಇದೆ.';

  @override
  String get errorPaperOverlap =>
      'ಆ ಸಮಯದಲ್ಲಿ ಈ ವಿಭಾಗಕ್ಕೆ ಇನ್ನೊಂದು ಪತ್ರಿಕೆ ಇದೆ. ಸಮಯಗಳು ಒಂದಕ್ಕೊಂದು ತಾಗಬಹುದು, ಆದರೆ ಸೇರಬಾರದು.';

  @override
  String get errorPaperInvigilatorBusy => 'ಆ ಸಮಯದಲ್ಲಿ ಆ ಮೇಲ್ವಿಚಾರಕರು ಬೇರೊಂದು ಪತ್ರಿಕೆಯಲ್ಲಿದ್ದಾರೆ.';

  @override
  String get errorPaperRoomTaken => 'ಆ ಸಮಯದಲ್ಲಿ ಆ ಕೊಠಡಿ ಬಳಕೆಯಲ್ಲಿದೆ.';

  @override
  String get errorPaperHasMarks =>
      'ಈ ಪತ್ರಿಕೆಗೆ ಅಂಕಗಳನ್ನು ನಮೂದಿಸಲಾಗಿದೆ. ಇದರ ದಿನ ಮತ್ತು ಗರಿಷ್ಠ ಅಂಕ ಬದಲಿಸಲಾಗದು. ಅಂಕಗಳನ್ನು ಪರಿಶೀಲನೆಗೆ ಕಳುಹಿಸಿದ ಅಥವಾ ಪರಿಶೀಲಿಸಿದ ಪತ್ರಿಕೆಯನ್ನು ತೆಗೆಯಲಾಗದು.';

  @override
  String get errorPaperStaffElsewhere => 'ಆ ಸಿಬ್ಬಂದಿ ಬೇರೊಂದು ಸಂಸ್ಥೆಗೆ ಸೇರಿದವರು.';

  @override
  String get errorPaperStaffBlocked => 'ಆ ಸಿಬ್ಬಂದಿಯ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ.';

  @override
  String get errorPaperNotFound => 'ಈ ಪತ್ರಿಕೆ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ತೆಗೆದಿರಬಹುದು.';

  @override
  String get errorPaperMaxMarks => '1 ರಿಂದ 1,000 ವರೆಗಿನ ಗರಿಷ್ಠ ಅಂಕ ನಮೂದಿಸಿ.';

  @override
  String get errorPaperPassingAboveMax => 'ಉತ್ತೀರ್ಣ ಅಂಕ ಗರಿಷ್ಠ ಅಂಕಕ್ಕಿಂತ ಹೆಚ್ಚಿರಬಾರದು.';

  @override
  String get errorPaperEndBeforeStart => 'ಮುಕ್ತಾಯ ಸಮಯ ಆರಂಭದ ನಂತರ ಇರಬೇಕು.';

  @override
  String get errorPaperDayOutside => 'ಪರೀಕ್ಷೆ ನಡೆಯುವ ದಿನವನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorDatesheetEmpty => 'ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಪ್ರಕಟಿಸುವ ಮೊದಲು ಕನಿಷ್ಠ ಒಂದು ಪತ್ರಿಕೆ ಸೇರಿಸಿ.';

  @override
  String get errorDatesheetPublished => 'ಈ ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿ ಈಗಾಗಲೇ ಪ್ರಕಟವಾಗಿದೆ.';

  @override
  String get gradeBandsTitle => 'ಶ್ರೇಣಿ ಪಟ್ಟಿಗಳು';

  @override
  String get gradeBandsDetail => 'ಶೇಕಡಾವಾರು ಆಧರಿಸಿ ಅಂಕ ವರದಿಯಲ್ಲಿ ನೀಡುವ ಶ್ರೇಣಿಗಳು';

  @override
  String get gradeBandsEmptyTitle => 'ಇನ್ನೂ ಶ್ರೇಣಿ ಪಟ್ಟಿಗಳಿಲ್ಲ';

  @override
  String get gradeBandsEmptyMessage => 'ಈ ಸಂಸ್ಥೆಯ ಶ್ರೇಣಿಗಳನ್ನು ಸೇರಿಸಿ. ಕನಿಷ್ಠ ಒಂದಾದರೂ ಇಲ್ಲದೆ ಫಲಿತಾಂಶ ಪ್ರಕಟಿಸಲಾಗದು.';

  @override
  String get gradeBandsRule =>
      'ಪ್ರತಿ ಶ್ರೇಣಿ ಒಂದು ಶೇಕಡಾ ವ್ಯಾಪ್ತಿಯನ್ನು ಒಳಗೊಳ್ಳುತ್ತದೆ, ಎರಡೂ ತುದಿಗಳೂ ಸೇರಿ, ಮತ್ತು ಯಾವ ಎರಡು ಶ್ರೇಣಿಗಳೂ ಒಂದೇ ಮೌಲ್ಯ ಹಂಚಿಕೊಳ್ಳಬಾರದು. 81 ರಿಂದ 90.99 ಮತ್ತು 91 ರಿಂದ 100 ಅಕ್ಕಪಕ್ಕ ಇರುತ್ತವೆ; 81 ರಿಂದ 91 ಮತ್ತು 91 ರಿಂದ 100 ಒಂದರ ಮೇಲೊಂದು ಬರುತ್ತವೆ.';

  @override
  String get gradeBandAdd => 'ಶ್ರೇಣಿ ಸೇರಿಸಿ';

  @override
  String get gradeBandAddTitle => 'ಶ್ರೇಣಿ ಸೇರಿಸಿ';

  @override
  String get gradeBandEditTitle => 'ಶ್ರೇಣಿ ತಿದ್ದಿ';

  @override
  String get gradeBandEdit => 'ತಿದ್ದಿ';

  @override
  String get gradeBandDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String gradeBandDeactivateTitle(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get gradeBandDeactivateMessage =>
      'ಅದು ಪಟ್ಟಿಯಿಂದ ಹೋಗುತ್ತದೆ ಮತ್ತು ಅದರ ಹೆಸರು ಹಾಗೂ ವ್ಯಾಪ್ತಿ ಮತ್ತೆ ಬಳಸಬಹುದು. ಈಗಾಗಲೇ ಪ್ರಕಟವಾದ ಫಲಿತಾಂಶಗಳ ಶ್ರೇಣಿ ಬದಲಾಗುವುದಿಲ್ಲ.';

  @override
  String get gradeBandDeactivated => 'ಶ್ರೇಣಿ ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';

  @override
  String get gradeBandSaved => 'ಶ್ರೇಣಿ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String gradeBandRange(String min, String max) {
    return '$min% ರಿಂದ $max%';
  }

  @override
  String gradeBandPoint(String point) {
    return 'ಗ್ರೇಡ್ ಪಾಯಿಂಟ್ $point';
  }

  @override
  String get gradeBandName => 'ಶ್ರೇಣಿ';

  @override
  String get gradeBandNameHelper => 'ಉದಾಹರಣೆಗೆ A1';

  @override
  String get gradeBandMin => 'ಕನಿಷ್ಠ ಶೇಕಡಾ';

  @override
  String get gradeBandRangeHelper => '0 ರಿಂದ 100';

  @override
  String get gradeBandMax => 'ಗರಿಷ್ಠ ಶೇಕಡಾ';

  @override
  String get gradeBandPointLabel => 'ಗ್ರೇಡ್ ಪಾಯಿಂಟ್ (ಐಚ್ಛಿಕ)';

  @override
  String get gradeBandPointHelper => '0 ರಿಂದ 10';

  @override
  String get gradeBandDescription => 'ವಿವರಣೆ (ಐಚ್ಛಿಕ)';

  @override
  String get gradeBandDescriptionHelper => 'ಉದಾಹರಣೆಗೆ ಉತ್ತಮ';

  @override
  String get gradeBandSave => 'ಉಳಿಸಿ';

  @override
  String get errorGradeBandDuplicate => 'ಈ ಸಂಸ್ಥೆಯ ಇನ್ನೊಂದು ಶ್ರೇಣಿಗೆ ಇದೇ ಹೆಸರಿದೆ.';

  @override
  String get errorGradeBandOverlap =>
      'ಈ ವ್ಯಾಪ್ತಿ ಇನ್ನೊಂದು ಶ್ರೇಣಿಯ ಶೇಕಡಾವನ್ನು ಒಳಗೊಂಡಿದೆ. ವ್ಯಾಪ್ತಿಯ ಎರಡೂ ತುದಿಗಳು ಶ್ರೇಣಿಗೆ ಸೇರುತ್ತವೆ.';

  @override
  String get errorGradeBandMinRange => '0 ರಿಂದ 100 ವರೆಗಿನ ಶೇಕಡಾ ನಮೂದಿಸಿ.';

  @override
  String get errorGradeBandMaxRange => '0 ರಿಂದ 100 ವರೆಗಿನ, ಕನಿಷ್ಠಕ್ಕಿಂತ ಕಡಿಮೆಯಲ್ಲದ ಶೇಕಡಾ ನಮೂದಿಸಿ.';

  @override
  String get errorGradeBandPointRange => '0 ರಿಂದ 10 ವರೆಗಿನ ಗ್ರೇಡ್ ಪಾಯಿಂಟ್ ನಮೂದಿಸಿ.';

  @override
  String get errorGradeBandNotFound => 'ಈ ಶ್ರೇಣಿ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get errorNumberInvalid => '90 ಅಥವಾ 90.5 ರಂತಹ ಸಂಖ್ಯೆ ನಮೂದಿಸಿ.';

  @override
  String get timeSlotsTitle => 'ಅವಧಿಗಳ ಸಮಯ';

  @override
  String get timeSlotsDetail => 'ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ಶಾಲಾ ದಿನದ ಅವಧಿಗಳು';

  @override
  String get timeSlotsEmptyTitle => 'ಇನ್ನೂ ಅವಧಿಗಳಿಲ್ಲ';

  @override
  String get timeSlotsEmptyMessage =>
      'ಶಾಲಾ ದಿನದ ಅವಧಿಗಳು ಮತ್ತು ವಿರಾಮಗಳನ್ನು ಸೇರಿಸಿ. ಅವುಗಳಿಂದಲೇ ತರಗತಿ ವೇಳಾಪಟ್ಟಿ ಸಿದ್ಧವಾಗುತ್ತದೆ.';

  @override
  String get timeSlotAdd => 'ಅವಧಿ ಸೇರಿಸಿ';

  @override
  String get timeSlotAddTitle => 'ಅವಧಿ ಸೇರಿಸಿ';

  @override
  String get timeSlotEditTitle => 'ಅವಧಿ ತಿದ್ದಿ';

  @override
  String get timeSlotEdit => 'ತಿದ್ದಿ';

  @override
  String get timeSlotDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String timeSlotDeactivateTitle(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get timeSlotDeactivateMessage =>
      'ಅದು ಪಟ್ಟಿಯಿಂದ ಹೋಗುತ್ತದೆ ಮತ್ತು ಅದರ ಸಂಖ್ಯೆ ಹಾಗೂ ಸಮಯ ಮತ್ತೆ ಬಳಸಬಹುದು. ಯಾವುದೂ ಅಳಿಯುವುದಿಲ್ಲ.';

  @override
  String get timeSlotDeactivated => 'ಅವಧಿ ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';

  @override
  String get timeSlotSaved => 'ಅವಧಿ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String timeSlotName(int number) {
    return 'ಅವಧಿ $number';
  }

  @override
  String timeSlotTimes(String start, String end) {
    return '$start ರಿಂದ $end';
  }

  @override
  String get timeSlotBreakChip => 'ವಿರಾಮ';

  @override
  String get timeSlotNumber => 'ಅವಧಿ ಸಂಖ್ಯೆ';

  @override
  String get timeSlotNumberHelper => '1 ರಿಂದ 30';

  @override
  String get timeSlotLabel => 'ಹೆಸರು (ಐಚ್ಛಿಕ)';

  @override
  String get timeSlotLabelHelper => 'ಉದಾಹರಣೆಗೆ ಊಟ';

  @override
  String get timeSlotStart => 'ಆರಂಭ ಸಮಯ';

  @override
  String get timeSlotEnd => 'ಮುಕ್ತಾಯ ಸಮಯ';

  @override
  String get timeSlotBreak => 'ಇದು ವಿರಾಮ';

  @override
  String get timeSlotBreakHelper => 'ವಿರಾಮದಲ್ಲಿ ಪಾಠ ಇರುವುದಿಲ್ಲ. ಅವಧಿ ಸೇರಿಸಿದ ನಂತರ ಇದನ್ನು ಬದಲಿಸಲಾಗದು.';

  @override
  String get timeSlotSave => 'ಉಳಿಸಿ';

  @override
  String get errorTimeSlotDuplicate => 'ಈ ವರ್ಷದ ಇನ್ನೊಂದು ಅವಧಿಗೆ ಇದೇ ಸಂಖ್ಯೆ ಇದೆ.';

  @override
  String get errorTimeSlotOverlap =>
      'ಈ ಸಮಯ ಈ ವರ್ಷದ ಇನ್ನೊಂದು ಅವಧಿಯೊಂದಿಗೆ ಸೇರುತ್ತದೆ. ಮುಂದಿನದು ಆರಂಭವಾಗುವಾಗ ಒಂದು ಅವಧಿ ಮುಗಿಯಬಹುದು.';

  @override
  String get errorTimeSlotInUse => 'ಈ ಅವಧಿಯಲ್ಲಿ ವೇಳಾಪಟ್ಟಿಯ ನಮೂದು ಇದೆ. ಮೊದಲು ಅದನ್ನು ವೇಳಾಪಟ್ಟಿಯಿಂದ ತೆಗೆಯಿರಿ.';

  @override
  String get errorTimeSlotNotFound => 'ಈ ಅವಧಿ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get timetableTitle => 'ವೇಳಾಪಟ್ಟಿ';

  @override
  String get timetableEmptyTitle => 'ಇನ್ನೂ ವೇಳಾಪಟ್ಟಿ ಇಲ್ಲ';

  @override
  String get timetableEmptyMessage => 'ವಾರಕ್ಕೆ ಇನ್ನೂ ಯಾವುದೇ ಪಾಠಗಳನ್ನು ಸೇರಿಸಿಲ್ಲ.';

  @override
  String timetableDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಅವಧಿಗಳು',
      one: '$count ಅವಧಿ',
      zero: 'ಅವಧಿಗಳಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String get timetableDayEmpty => 'ಈ ದಿನಕ್ಕೆ ಏನೂ ನಿಗದಿಯಾಗಿಲ್ಲ.';

  @override
  String get timetableBreak => 'ವಿರಾಮ';

  @override
  String get errorTimetableNotAssigned => 'ನೀವು ತರಗತಿ ಶಿಕ್ಷಕರಾಗಿರುವ ಅಥವಾ ಪಾಠ ಮಾಡುವ ವಿಭಾಗದ ವೇಳಾಪಟ್ಟಿಯನ್ನು ನೋಡಬಹುದು.';

  @override
  String get errorTimetableNotFound => 'ಈ ವೇಳಾಪಟ್ಟಿ ಸಿಗಲಿಲ್ಲ.';

  @override
  String get errorTimetableNoYear => 'ಇನ್ನೂ ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ನಿಗದಿಯಾಗಿಲ್ಲ, ಹಾಗಾಗಿ ತೋರಿಸಲು ವೇಳಾಪಟ್ಟಿ ಇಲ್ಲ.';

  @override
  String get timetableEntryAdd => 'ನಮೂದು ಸೇರಿಸಿ';

  @override
  String get timetableEntryAddTitle => 'ನಮೂದು ಸೇರಿಸಿ';

  @override
  String get timetableEntryEditTitle => 'ನಮೂದು ತಿದ್ದಿ';

  @override
  String get timetableEntryEdit => 'ತಿದ್ದಿ';

  @override
  String get timetableEntryDelete => 'ಅಳಿಸಿ';

  @override
  String get timetableEntryDeleteTitle => 'ಈ ನಮೂದು ಅಳಿಸುವುದೇ?';

  @override
  String get timetableEntryDeleteMessage =>
      'ಅದು ವೇಳಾಪಟ್ಟಿಯಿಂದ ಹೋಗುತ್ತದೆ, ಮತ್ತು ಅದರ ಅವಧಿ ವಿಭಾಗಕ್ಕೂ ಶಿಕ್ಷಕರಿಗೂ ಮತ್ತೆ ಖಾಲಿಯಾಗುತ್ತದೆ.';

  @override
  String get timetableEntryDeleted => 'ನಮೂದು ಅಳಿಸಲಾಗಿದೆ';

  @override
  String get timetableEntrySaved => 'ನಮೂದು ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get timetableEntrySave => 'ಉಳಿಸಿ';

  @override
  String get timetableEntryDay => 'ದಿನ';

  @override
  String get timetableEntryPeriod => 'ಅವಧಿ';

  @override
  String get timetableEntryBreak => 'ಇದು ವಿರಾಮ';

  @override
  String get timetableEntryBreakHelper => 'ವಿರಾಮಕ್ಕೆ ವಿಷಯ ಅಥವಾ ಶಿಕ್ಷಕರು ಇರುವುದಿಲ್ಲ.';

  @override
  String get timetableEntrySubject => 'ವಿಷಯ';

  @override
  String get timetableEntryTeacher => 'ಶಿಕ್ಷಕರು';

  @override
  String get timetableEntryNoPeriodsTitle => 'ಇನ್ನೂ ಅವಧಿಗಳಿಲ್ಲ';

  @override
  String get timetableEntryNoPeriodsMessage => 'ಮೊದಲು \"ಅವಧಿಗಳ ಸಮಯ\" ಅಡಿಯಲ್ಲಿ ಶಾಲಾ ದಿನದ ಅವಧಿಗಳನ್ನು ಸೇರಿಸಿ.';

  @override
  String get errorTimetableSlotTaken => 'ಈ ವಿಭಾಗಕ್ಕೆ ಆ ದಿನದ ಆ ಅವಧಿಯಲ್ಲಿ ಈಗಾಗಲೇ ನಮೂದು ಇದೆ.';

  @override
  String get errorTimetableTeacherBusy => 'ಆ ಶಿಕ್ಷಕರಿಗೆ ಆ ದಿನದ ಆ ಅವಧಿಯಲ್ಲಿ ಈಗಾಗಲೇ ಪಾಠವಿದೆ.';

  @override
  String errorTimetableTeacherBusyIn(String section) {
    return 'ಆ ಶಿಕ್ಷಕರು ಆ ದಿನದ ಆ ಅವಧಿಯಲ್ಲಿ ಈಗಾಗಲೇ $section ಗೆ ಪಾಠ ಮಾಡುತ್ತಿದ್ದಾರೆ.';
  }

  @override
  String get errorTimetableInvalidSlot => 'ಆ ಅವಧಿಗೆ ಈ ನಮೂದು ಹಾಕಲಾಗದು. ವಿರಾಮದ ಅವಧಿಗೆ ವಿರಾಮ ಮಾತ್ರ ಹಾಕಬಹುದು.';

  @override
  String get errorTimetableSubjectNotTaught => 'ಆ ಶಿಕ್ಷಕರು ಈ ವಿಷಯ ಬೋಧಿಸುವುದಿಲ್ಲ. ಮೊದಲು ಅವರ ವಿಷಯಗಳಿಗೆ ಇದನ್ನು ಸೇರಿಸಿ.';

  @override
  String get errorTimetableTeacherElsewhere => 'ಆ ಶಿಕ್ಷಕರು ಬೇರೊಂದು ಸಂಸ್ಥೆಗೆ ಸೇರಿದವರು.';

  @override
  String get errorTimetableTeacherBlocked => 'ಆ ಶಿಕ್ಷಕರ ಪ್ರವೇಶವನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ.';

  @override
  String get errorCurrentYearRequired =>
      'ಈ ಸಂಸ್ಥೆಗೆ ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷವಿಲ್ಲ. ಮೊದಲು \"ಶೈಕ್ಷಣಿಕ ವರ್ಷಗಳು\" ಅಡಿಯಲ್ಲಿ ಒಂದನ್ನು ಪ್ರಸ್ತುತ ಮಾಡಿ.';

  @override
  String get errorCurrentYearLocked => 'ಪ್ರಸ್ತುತ ವರ್ಷವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗದು. ಮೊದಲು ಬೇರೊಂದು ವರ್ಷವನ್ನು ಪ್ರಸ್ತುತ ಮಾಡಿ.';

  @override
  String get subjectsTitle => 'ವಿಷಯಗಳು';

  @override
  String get subjectsDetail => 'ಸೊಸೈಟಿಯ ಪ್ರತಿ ಸಂಸ್ಥೆಯಲ್ಲಿ ಬೋಧಿಸುವ ವಿಷಯಗಳು';

  @override
  String get subjectsEmptyTitle => 'ಇನ್ನೂ ವಿಷಯಗಳಿಲ್ಲ';

  @override
  String get subjectsEmptyMessage => 'ನಿಮ್ಮ ಸಂಸ್ಥೆಗಳು ಬೋಧಿಸುವ ವಿಷಯಗಳನ್ನು ಸೇರಿಸಿ. ಎಲ್ಲಾ ಸಂಸ್ಥೆಗಳೂ ಅವನ್ನೇ ಬಳಸುತ್ತವೆ.';

  @override
  String get subjectAdd => 'ವಿಷಯ ಸೇರಿಸಿ';

  @override
  String get subjectAddTitle => 'ವಿಷಯ ಸೇರಿಸಿ';

  @override
  String get subjectEditTitle => 'ವಿಷಯ ತಿದ್ದಿ';

  @override
  String get subjectEdit => 'ತಿದ್ದಿ';

  @override
  String get subjectDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String subjectDeactivateTitle(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get subjectDeactivateMessage =>
      'ಅದು ಪಟ್ಟಿಯಿಂದ ಹೋಗುತ್ತದೆ ಮತ್ತು ಅದರ ಹೆಸರು ಹಾಗೂ ಕೋಡ್ ಮತ್ತೆ ಬಳಸಬಹುದು. ಯಾವುದೂ ಅಳಿಯುವುದಿಲ್ಲ.';

  @override
  String subjectDeactivated(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';
  }

  @override
  String get subjectSaved => 'ವಿಷಯ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get subjectName => 'ಹೆಸರು';

  @override
  String get subjectCode => 'ಕೋಡ್';

  @override
  String get subjectCodeHelper => 'ಐಚ್ಛಿಕ, ಉದಾಹರಣೆಗೆ MATH';

  @override
  String get subjectSave => 'ಉಳಿಸಿ';

  @override
  String get errorSubjectDuplicate => 'ಇನ್ನೊಂದು ವಿಷಯಕ್ಕೆ ಇದೇ ಹೆಸರು ಅಥವಾ ಕೋಡ್ ಇದೆ.';

  @override
  String get errorSubjectNameTaken => 'ಇನ್ನೊಂದು ವಿಷಯಕ್ಕೆ ಇದೇ ಹೆಸರಿದೆ.';

  @override
  String get errorSubjectCodeTaken => 'ಇನ್ನೊಂದು ವಿಷಯಕ್ಕೆ ಇದೇ ಕೋಡ್ ಇದೆ.';

  @override
  String get errorSubjectNotFound => 'ಈ ವಿಷಯ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get classesTitle => 'ತರಗತಿಗಳು';

  @override
  String get classesDetail => 'ಪ್ರತಿ ಸಂಸ್ಥೆಯ ತರಗತಿಗಳು ಮತ್ತು ಅವುಗಳ ವಿಭಾಗಗಳು';

  @override
  String get classesEmptyTitle => 'ಇನ್ನೂ ತರಗತಿಗಳಿಲ್ಲ';

  @override
  String get classesEmptyMessage => 'ಈ ಸಂಸ್ಥೆ ನೀಡುವ ವರ್ಗಗಳಿಂದ, ಇಲ್ಲಿ ನಡೆಯುವ ತರಗತಿಗಳನ್ನು ಸೇರಿಸಿ.';

  @override
  String get classAdd => 'ತರಗತಿ ಸೇರಿಸಿ';

  @override
  String get classAddSeveral => 'ಹಲವು ಸೇರಿಸಿ';

  @override
  String get classAddTitle => 'ತರಗತಿ ಸೇರಿಸಿ';

  @override
  String get classEditTitle => 'ತರಗತಿ ತಿದ್ದಿ';

  @override
  String get classEdit => 'ತಿದ್ದಿ';

  @override
  String get classDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String classDeactivateTitle(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get classDeactivateMessage => 'ಅದರ ವಿಭಾಗಗಳೂ ಅದರೊಂದಿಗೆ ನಿಷ್ಕ್ರಿಯಗೊಳ್ಳುತ್ತವೆ. ಯಾವುದೂ ಅಳಿಯುವುದಿಲ್ಲ.';

  @override
  String classDeactivated(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';
  }

  @override
  String get classSaved => 'ತರಗತಿ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String classesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ತರಗತಿಗಳನ್ನು ಸೇರಿಸಲಾಗಿದೆ',
      one: '$count ತರಗತಿ ಸೇರಿಸಲಾಗಿದೆ',
    );
    return '$_temp0';
  }

  @override
  String classSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿಭಾಗಗಳು',
      one: '$count ವಿಭಾಗ',
      zero: 'ವಿಭಾಗಗಳಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String get classPredefined => 'ತರಗತಿ';

  @override
  String get classStream => 'ಸ್ಟ್ರೀಮ್';

  @override
  String get classStreamHelper => 'ಉದಾಹರಣೆಗೆ PCMC';

  @override
  String get classDisplayName => 'ಹೆಸರು';

  @override
  String get classDisplayNameHint => 'ತರಗತಿಯ ಹೆಸರು';

  @override
  String get classCode => 'ಕೋಡ್';

  @override
  String get classCodeHelper => 'ಐಚ್ಛಿಕ';

  @override
  String get classChooseOne => 'ತರಗತಿ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get classSave => 'ಉಳಿಸಿ';

  @override
  String get classBulkTitle => 'ಹಲವು ತರಗತಿಗಳನ್ನು ಸೇರಿಸಿ';

  @override
  String get classBulkMessage =>
      'ಸೇರಿಸಬೇಕಾದ ತರಗತಿಗಳನ್ನು ಗುರುತಿಸಿ. ಪಿಯು ತರಗತಿಗಳಿಗೆ ಸ್ಟ್ರೀಮ್ ಇರುತ್ತದೆ, ಹಾಗಾಗಿ ಅವನ್ನು ಒಂದೊಂದಾಗಿ ಸೇರಿಸಿ.';

  @override
  String get classBulkAlready => 'ಈಗಾಗಲೇ ಸೇರಿಸಲಾಗಿದೆ';

  @override
  String get classBulkNone => 'ಈ ಸಂಸ್ಥೆ ನೀಡುವ ವರ್ಗಗಳ ಎಲ್ಲಾ ತರಗತಿಗಳನ್ನೂ ಈಗಾಗಲೇ ಸೇರಿಸಲಾಗಿದೆ, ಅಥವಾ ಅವಕ್ಕೆ ಸ್ಟ್ರೀಮ್ ಬೇಕು.';

  @override
  String classBulkAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ತರಗತಿಗಳನ್ನು ಸೇರಿಸಿ',
      one: '$count ತರಗತಿ ಸೇರಿಸಿ',
      zero: 'ತರಗತಿ ಸೇರಿಸಿ',
    );
    return '$_temp0';
  }

  @override
  String get errorClassDuplicate => 'ಈ ಸಂಸ್ಥೆಯ ಇನ್ನೊಂದು ತರಗತಿಗೆ ಇದೇ ಹೆಸರು ಅಥವಾ ಸ್ಟ್ರೀಮ್ ಈಗಾಗಲೇ ಇದೆ.';

  @override
  String get errorClassNameTaken => 'ಈ ಸಂಸ್ಥೆಯ ಇನ್ನೊಂದು ತರಗತಿಗೆ ಇದೇ ಹೆಸರಿದೆ.';

  @override
  String get errorClassTaken => 'ಈ ತರಗತಿಯನ್ನು ಈ ಸಂಸ್ಥೆಗೆ ಈಗಾಗಲೇ ಸೇರಿಸಲಾಗಿದೆ.';

  @override
  String get errorClassNotOffered => 'ಈ ಸಂಸ್ಥೆ ಈ ತರಗತಿಯ ವರ್ಗವನ್ನು ನೀಡುವುದಿಲ್ಲ. ಮೊದಲು ಸಂಸ್ಥೆಯಲ್ಲಿ ಆ ವರ್ಗವನ್ನು ಗುರುತಿಸಿ.';

  @override
  String get errorStreamNotAllowed => 'ಪಿಯು ತರಗತಿಗಳಿಗೆ ಮಾತ್ರ ಸ್ಟ್ರೀಮ್ ಇರುತ್ತದೆ.';

  @override
  String get errorClassHasStudents => 'ಈ ತರಗತಿಯಲ್ಲಿ ವಿದ್ಯಾರ್ಥಿಗಳಿದ್ದಾರೆ. ಮೊದಲು ಅವರನ್ನು ಸ್ಥಳಾಂತರಿಸಿ.';

  @override
  String classBulkItemRefused(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get errorClassNotFound => 'ಈ ತರಗತಿ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get errorSectionNotFound => 'ಈ ವಿಭಾಗ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get classOpenSections => 'ವಿಭಾಗಗಳು';

  @override
  String get sectionsTitle => 'ವಿಭಾಗಗಳು';

  @override
  String get sectionsEmptyTitle => 'ಇನ್ನೂ ವಿಭಾಗಗಳಿಲ್ಲ';

  @override
  String sectionsEmptyMessage(String name) {
    return '$name ನ ವಿಭಾಗಗಳನ್ನು ಸೇರಿಸಿ, ಉದಾಹರಣೆಗೆ A ಮತ್ತು B.';
  }

  @override
  String get sectionAdd => 'ವಿಭಾಗ ಸೇರಿಸಿ';

  @override
  String get sectionAddTitle => 'ವಿಭಾಗ ಸೇರಿಸಿ';

  @override
  String get sectionEditTitle => 'ವಿಭಾಗ ತಿದ್ದಿ';

  @override
  String get sectionEdit => 'ತಿದ್ದಿ';

  @override
  String get sectionDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String sectionDeactivateTitle(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get sectionDeactivateMessage => 'ಅದರ ಹೆಸರನ್ನು ಮತ್ತೆ ಬಳಸಬಹುದು. ಯಾವುದೂ ಅಳಿಯುವುದಿಲ್ಲ.';

  @override
  String sectionDeactivated(String name) {
    return '$name ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';
  }

  @override
  String get sectionSaved => 'ವಿಭಾಗ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String sectionCapacity(int count) {
    return 'ಸಾಮರ್ಥ್ಯ $count';
  }

  @override
  String get sectionNoCapacity => 'ಸಾಮರ್ಥ್ಯ ನಿಗದಿಯಾಗಿಲ್ಲ';

  @override
  String sectionStudents(String count) {
    return 'ವಿದ್ಯಾರ್ಥಿಗಳು $count';
  }

  @override
  String get sectionPredefined => 'ವಿಭಾಗ';

  @override
  String get sectionDisplayName => 'ಹೆಸರು';

  @override
  String get sectionDisplayNameHint => 'ವಿಭಾಗದ ಹೆಸರು';

  @override
  String get sectionCapacityLabel => 'ಸಾಮರ್ಥ್ಯ';

  @override
  String get sectionCapacityHelper => 'ಐಚ್ಛಿಕ. ಇದು ಎಚ್ಚರಿಕೆ ಮಾತ್ರ, ಮಿತಿಯಲ್ಲ';

  @override
  String get sectionCapacityInvalid => '1 ರಿಂದ 32767 ಬಳಸಿ.';

  @override
  String get sectionChooseOne => 'ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get sectionNoneLeft => 'ಎಲ್ಲಾ ಪೂರ್ವನಿಗದಿತ ವಿಭಾಗಗಳನ್ನೂ ಈ ತರಗತಿಗೆ ಈಗಾಗಲೇ ಸೇರಿಸಲಾಗಿದೆ.';

  @override
  String get sectionSave => 'ಉಳಿಸಿ';

  @override
  String get errorSectionDuplicate => 'ಈ ತರಗತಿಯ ಇನ್ನೊಂದು ವಿಭಾಗಕ್ಕೆ ಇದೇ ಹೆಸರು ಈಗಾಗಲೇ ಇದೆ.';

  @override
  String get errorSectionNameTaken => 'ಈ ತರಗತಿಯ ಇನ್ನೊಂದು ವಿಭಾಗಕ್ಕೆ ಇದೇ ಹೆಸರಿದೆ.';

  @override
  String get errorSectionTaken => 'ಈ ವಿಭಾಗವನ್ನು ಈ ತರಗತಿಗೆ ಈಗಾಗಲೇ ಸೇರಿಸಲಾಗಿದೆ.';

  @override
  String get errorSectionHasStudents => 'ಈ ವಿಭಾಗದಲ್ಲಿ ವಿದ್ಯಾರ್ಥಿಗಳಿದ್ದಾರೆ. ಮೊದಲು ಅವರನ್ನು ಸ್ಥಳಾಂತರಿಸಿ.';

  @override
  String get errorYearNotFound => 'ಈ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get errorInstitutionNotFound => 'ಈ ಸಂಸ್ಥೆ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get boardCbse => 'CBSE';

  @override
  String get boardIcse => 'ICSE';

  @override
  String get boardState => 'ರಾಜ್ಯ ಬೋರ್ಡ್';

  @override
  String get boardIb => 'IB';

  @override
  String get boardIgcse => 'IGCSE';

  @override
  String get boardOther => 'ಇತರೆ';

  @override
  String get errorForbidden => 'ನಿಮಗೆ ಇದಕ್ಕೆ ಪ್ರವೇಶವಿಲ್ಲ.';

  @override
  String get errorDueNotFound => 'ಈ ಬಾಕಿ ಸಿಗಲಿಲ್ಲ. ಅದು ಬೇರೆ ಸೊಸೈಟಿಗೆ ಸೇರಿರಬಹುದು.';

  @override
  String get loading => 'ಲೋಡ್ ಆಗುತ್ತಿದೆ';

  @override
  String get filesAddPhoto => 'ಫೋಟೋ ಸೇರಿಸಿ';

  @override
  String get filesChangePhoto => 'ಫೋಟೋ ಬದಲಿಸಿ';

  @override
  String get filesRemovePhoto => 'ಫೋಟೋ ತೆಗೆಯಿರಿ';

  @override
  String get filesPhotoSourceTitle => 'ಫೋಟೋ ಸೇರಿಸಿ';

  @override
  String get filesTakePhoto => 'ಫೋಟೋ ಕ್ಲಿಕ್ಕಿಸಿ';

  @override
  String get filesChooseFromGallery => 'ಗ್ಯಾಲರಿಯಿಂದ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get filesUploadingPhoto => 'ಫೋಟೋ ಅಪ್‌ಲೋಡ್ ಆಗುತ್ತಿದೆ';

  @override
  String profilePhotoOf(String name) {
    return '$name ಅವರ ಫೋಟೋ';
  }

  @override
  String get profilePhotoOpen => 'ಫೋಟೋವನ್ನು ಪೂರ್ಣ ಪರದೆಯಲ್ಲಿ ತೆರೆಯಿರಿ';

  @override
  String get photoViewerClose => 'ಫೋಟೋ ಮುಚ್ಚಿ';

  @override
  String get errorPhotoNotUsable => 'ಈ ಫೋಟೋ ಬಳಸಲಾಗಲಿಲ್ಲ. ಬೇರೊಂದನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get filesAddLogo => 'ಲೋಗೋ ಸೇರಿಸಿ';

  @override
  String get filesChangeLogo => 'ಲೋಗೋ ಬದಲಿಸಿ';

  @override
  String get filesRemoveLogo => 'ಲೋಗೋ ತೆಗೆಯಿರಿ';

  @override
  String get filesUploadingLogo => 'ಲೋಗೋ ಅಪ್‌ಲೋಡ್ ಆಗುತ್ತಿದೆ';

  @override
  String logoOf(String name) {
    return '$name ಲೋಗೋ';
  }

  @override
  String get logoOpen => 'ಲೋಗೋವನ್ನು ಪೂರ್ಣ ಪರದೆಯಲ್ಲಿ ತೆರೆಯಿರಿ';

  @override
  String get errorLogoNotUsable => 'ಈ ಚಿತ್ರವನ್ನು ಲೋಗೋ ಆಗಿ ಬಳಸಲಾಗಲಿಲ್ಲ. ಬೇರೊಂದನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get homeSchoolLogo => 'ಶಾಲೆಯ ಲೋಗೋ';

  @override
  String get institutionLogoHint =>
      'ಮುಖಪುಟದಲ್ಲಿ ಮತ್ತು ಸಂಸ್ಥೆಯ ಹೆಸರಿನ ಪಕ್ಕದಲ್ಲಿ ತೋರಿಸಲಾಗುತ್ತದೆ. ಚೌಕಾಕಾರದ ಚಿತ್ರ ಚೆನ್ನಾಗಿ ಕಾಣುತ್ತದೆ.';

  @override
  String get errorFileEmpty => 'ಈ ಫೈಲ್ ಖಾಲಿ ಇದೆ. ಬೇರೊಂದನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorFileTooLarge => 'ಈ ಫೈಲ್ 5 MB ಗಿಂತ ದೊಡ್ಡದಾಗಿದೆ. ಚಿಕ್ಕದನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorFileTypeNotAllowed => 'ಈ ಬಗೆಯ ಫೈಲ್ ಇಲ್ಲಿ ಬಳಸಲಾಗದು. ಬೇರೊಂದನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorFileCheckFailed => 'ಫೈಲ್ ಹಾಳಾಗಿದೆ ಅಥವಾ ಅದು ಹೇಳಿಕೊಳ್ಳುವ ಬಗೆಯದಲ್ಲ. ಮತ್ತೆ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorFileNotArrived => 'ಫೈಲ್ ತಲುಪಲಿಲ್ಲ. ಮತ್ತೆ ಕಳುಹಿಸಿ.';

  @override
  String get errorFileRefused => 'ಫೈಲ್ ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಕಳುಹಿಸಿ.';

  @override
  String get errorFileSchoolNotFound => 'ಈ ಶಾಲೆಗೆ ನೀವು ಫೈಲ್ ಸೇರಿಸಲಾಗದು.';

  @override
  String get errorFilePickCamera => 'ಕ್ಯಾಮೆರಾ ತೆರೆಯಲಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorFilePickGallery => 'ನಿಮ್ಮ ಫೋಟೋಗಳನ್ನು ತೆರೆಯಲಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorCameraRefused =>
      'ಈ ಆ್ಯಪ್‌ಗೆ ಕ್ಯಾಮೆರಾ ಬಳಸಲು ಅನುಮತಿ ಇಲ್ಲ. ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಅನುಮತಿ ನೀಡಿ, ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorFilePickFiles => 'ನಿಮ್ಮ ಫೈಲ್‌ಗಳನ್ನು ತೆರೆಯಲಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorFileNotFound => 'ಈ ಫೈಲ್ ಇನ್ನು ಅಲ್ಲಿಲ್ಲ, ಅಥವಾ ನೀವು ಅದನ್ನು ತೆರೆಯಲಾಗದು.';

  @override
  String get errorFileNotReady => 'ಈ ಫೈಲ್ ಇನ್ನೂ ಸಿದ್ಧವಾಗುತ್ತಿದೆ. ಕೆಲವು ಸೆಕೆಂಡುಗಳ ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorFileLinkRefused => 'ಈ ಫೈಲ್‌ನ ಲಿಂಕ್ ಅವಧಿ ಮುಗಿದಿದೆ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorFileNoLongerAvailable => 'ಈ ಫೈಲ್ ಇನ್ನು ಲಭ್ಯವಿಲ್ಲ. ಇತ್ತೀಚಿನದನ್ನು ನೋಡಲು ಹಿಂದೆ ಹೋಗಿ.';

  @override
  String get fileView => 'ನೋಡಿ';

  @override
  String get fileDownload => 'ಡೌನ್‌ಲೋಡ್';

  @override
  String get fileViewerClose => 'ಮುಚ್ಚಿ';

  @override
  String get fileViewerNotShowable => 'ಈ ಫೈಲ್ ಅನ್ನು ಇಲ್ಲಿ ತೋರಿಸಲಾಗದು';

  @override
  String get fileViewerNotShowableHint => 'ನಿಮ್ಮ ಫೋನ್‌ನ ಬೇರೆ ಆ್ಯಪ್‌ನಲ್ಲಿ ತೆರೆಯಲು ಅದನ್ನು ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ.';

  @override
  String staffDocumentViewLabel(String title) {
    return '$title ನೋಡಿ';
  }

  @override
  String staffDocumentDownloadLabel(String title) {
    return '$title ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ';
  }

  @override
  String get staffTitle => 'ಶಿಕ್ಷಕರು / ಸಿಬ್ಬಂದಿ';

  @override
  String get staffDetail => 'ಪ್ರತಿ ಸಂಸ್ಥೆಯ ಶಿಕ್ಷಕರು ಮತ್ತು ಸಿಬ್ಬಂದಿ';

  @override
  String get staffSearchHint => 'ಹೆಸರು ಅಥವಾ ID ಹುಡುಕಿ';

  @override
  String get staffSearchClear => 'ಹುಡುಕಾಟ ತೆರವುಗೊಳಿಸಿ';

  @override
  String get staffEmptyTitle => 'ಇನ್ನೂ ಸಿಬ್ಬಂದಿ ಇಲ್ಲ';

  @override
  String get staffEmptyMessage => 'ಈ ಸಂಸ್ಥೆಗೆ ಸೇರಿಸಿದ ಶಿಕ್ಷಕರು ಮತ್ತು ಸಿಬ್ಬಂದಿ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತಾರೆ.';

  @override
  String staffNoMatchTitle(String query) {
    return '\"$query\" ಗೆ ಹೊಂದುವ ಸಿಬ್ಬಂದಿ ಇಲ್ಲ';
  }

  @override
  String get staffNoMatchMessage => 'ಕಾಗುಣಿತ ಪರಿಶೀಲಿಸಿ, ಅಥವಾ ಉದ್ಯೋಗಿ ID ಯಿಂದ ಹುಡುಕಿ.';

  @override
  String get staffLoadMore => 'ಇನ್ನಷ್ಟು ತೋರಿಸಿ';

  @override
  String get staffBlocked => 'ನಿರ್ಬಂಧಿತ';

  @override
  String get staffDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String staffDeactivateTitle(String name) {
    return '$name ಅವರನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get staffDeactivateMessage =>
      'ಅವರು ಇನ್ನು ಸಿಬ್ಬಂದಿಯಾಗಿ ಸೈನ್ ಇನ್ ಮಾಡಲಾಗದು, ಅವರಿಗಿರುವ ಅಡ್ಮಿನ್ ಪ್ರವೇಶ ತೆಗೆಯಲಾಗುತ್ತದೆ, ಮತ್ತು ಅವರ ತರಗತಿ ಹಾಗೂ ವಿಷಯ ನಿಯೋಜನೆಗಳು ಮುಗಿಯುತ್ತವೆ. ಯಾವುದೂ ಅಳಿಯುವುದಿಲ್ಲ.';

  @override
  String staffDeactivated(String name) {
    return '$name ಅವರನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';
  }

  @override
  String get errorStaffNotFound => 'ಈ ಸಿಬ್ಬಂದಿ ಸಿಗಲಿಲ್ಲ. ಅವರನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get errorCannotActOnSelf => 'ನಿಮ್ಮ ಸ್ವಂತ ದಾಖಲೆಗೆ ಹೀಗೆ ಮಾಡಲಾಗದು.';

  @override
  String get staffProfileTitle => 'ಶಿಕ್ಷಕರ ಪ್ರೊಫೈಲ್';

  @override
  String get staffOwnTitle => 'ನನ್ನ ವಿವರಗಳು';

  @override
  String get staffOwnDetail => 'ನಿಮ್ಮ ಸಿಬ್ಬಂದಿ ದಾಖಲೆ ಮತ್ತು ದಾಖಲಾತಿಗಳು';

  @override
  String get personFormContact => 'ಸಂಪರ್ಕ';

  @override
  String get staffSectionEmployment => 'ಉದ್ಯೋಗ';

  @override
  String get staffSectionEducation => 'ಶಿಕ್ಷಣ';

  @override
  String get staffSectionEmergency => 'ತುರ್ತು ಸಂಪರ್ಕಗಳು';

  @override
  String get staffEmployeeId => 'ಉದ್ಯೋಗಿ ID';

  @override
  String get staffDesignation => 'ಹುದ್ದೆ';

  @override
  String get staffCategory => 'ವರ್ಗ';

  @override
  String get personGender => 'ಲಿಂಗ';

  @override
  String get genderMale => 'ಪುರುಷ';

  @override
  String get genderFemale => 'ಮಹಿಳೆ';

  @override
  String get genderOther => 'ಇತರೆ';

  @override
  String get personDateOfBirth => 'ಹುಟ್ಟಿದ ದಿನಾಂಕ';

  @override
  String get personBloodGroup => 'ರಕ್ತದ ಗುಂಪು';

  @override
  String get personNationality => 'ರಾಷ್ಟ್ರೀಯತೆ';

  @override
  String get personMobile => 'ಮೊಬೈಲ್';

  @override
  String get personAlternateNumber => 'ಪರ್ಯಾಯ ಸಂಖ್ಯೆ';

  @override
  String get staffAddress => 'ವಿಳಾಸ';

  @override
  String get staffJoiningDate => 'ಸೇರಿದ ದಿನಾಂಕ';

  @override
  String get staffResignationDate => 'ರಾಜೀನಾಮೆ ದಿನಾಂಕ';

  @override
  String get staffEmploymentType => 'ಉದ್ಯೋಗದ ಪ್ರಕಾರ';

  @override
  String get employmentFullTime => 'ಪೂರ್ಣಾವಧಿ';

  @override
  String get employmentPartTime => 'ಅರೆಕಾಲಿಕ';

  @override
  String get employmentVisiting => 'ಅತಿಥಿ';

  @override
  String get employmentContract => 'ಗುತ್ತಿಗೆ';

  @override
  String get staffPrimaryContact => 'ಮುಖ್ಯ';

  @override
  String staffContactRelation(String name, String relation) {
    return '$name ($relation)';
  }

  @override
  String get staffAddTitle => 'ಸಿಬ್ಬಂದಿ ಸೇರಿಸಿ';

  @override
  String get staffEditTitle => 'ಸಿಬ್ಬಂದಿ ವಿವರ ತಿದ್ದಿ';

  @override
  String get formSave => 'ಉಳಿಸಿ';

  @override
  String get staffSaved => 'ಸಿಬ್ಬಂದಿ ವಿವರ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get personFormPhoto => 'ಫೋಟೋ';

  @override
  String get personPhotoKept => 'ಫೋಟೋ ಉಳಿಸಲಾಗಿದೆ. ಬದಲಿಸಲು ಬೇರೊಂದನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get staffPhotoLabel => 'ಸಿಬ್ಬಂದಿ ಫೋಟೋ';

  @override
  String get personFormPersonal => 'ವೈಯಕ್ತಿಕ ವಿವರಗಳು';

  @override
  String get personFirstName => 'ಮೊದಲ ಹೆಸರು';

  @override
  String get personLastName => 'ಕೊನೆಯ ಹೆಸರು';

  @override
  String get staffEmailAddHelper => 'ಈ ಇಮೇಲ್‌ಗೆ ಕಳುಹಿಸುವ ಕೋಡ್‌ನಿಂದ ಅವರು ಸೈನ್ ಇನ್ ಮಾಡುತ್ತಾರೆ.';

  @override
  String get staffEmailEditHelper => 'ಲಾಗಿನ್ ಇಮೇಲ್ ಅನ್ನು ಇಲ್ಲಿ ಬದಲಿಸಲಾಗದು.';

  @override
  String get personFormAddress => 'ವಿಳಾಸ';

  @override
  String get staffFormEducation => 'ಶಿಕ್ಷಣ';

  @override
  String get staffFormEmergency => 'ತುರ್ತು ಸಂಪರ್ಕಗಳು';

  @override
  String get choiceNone => 'ನಿಗದಿಯಾಗಿಲ್ಲ';

  @override
  String get masterEntryKept => 'ಇನ್ನು ಲಭ್ಯವಿಲ್ಲ (ಉಳಿಸಿಕೊಳ್ಳಲಾಗಿದೆ)';

  @override
  String get chooseDate => 'ದಿನಾಂಕ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String clearDate(String label) {
    return '$label ತೆರವುಗೊಳಿಸಿ';
  }

  @override
  String staffEducationRow(int number) {
    return 'ಶಿಕ್ಷಣ $number';
  }

  @override
  String get staffEducationDegree => 'ಪದವಿ';

  @override
  String get staffEducationQualification => 'ವಿದ್ಯಾರ್ಹತೆ';

  @override
  String get staffEducationSpecialization => 'ವಿಶೇಷ ವಿಷಯ';

  @override
  String get staffEducationSchool => 'ಶಾಲೆ ಅಥವಾ ಕಾಲೇಜು';

  @override
  String get staffEducationYear => 'ಉತ್ತೀರ್ಣರಾದ ವರ್ಷ';

  @override
  String get staffAddEducation => 'ಶಿಕ್ಷಣ ಸೇರಿಸಿ';

  @override
  String staffRemoveEducation(int number) {
    return 'ಶಿಕ್ಷಣ $number ತೆಗೆಯಿರಿ';
  }

  @override
  String staffContactRow(int number) {
    return 'ಸಂಪರ್ಕ $number';
  }

  @override
  String get staffContactName => 'ಹೆಸರು';

  @override
  String get staffContactRelationLabel => 'ಸಂಬಂಧ';

  @override
  String get staffAddContact => 'ತುರ್ತು ಸಂಪರ್ಕ ಸೇರಿಸಿ';

  @override
  String staffRemoveContact(int number) {
    return 'ಸಂಪರ್ಕ $number ತೆಗೆಯಿರಿ';
  }

  @override
  String get personUploadingWait => 'ಫೋಟೋ ಕಳುಹಿಸುವುದು ಮುಗಿಯುವವರೆಗೆ ಕಾಯಿರಿ.';

  @override
  String get staffTabPersonal => 'ವೈಯಕ್ತಿಕ';

  @override
  String get staffTabAccess => 'ಪ್ರವೇಶ';

  @override
  String get staffTabSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get staffAccessSubjects => 'ಅವರು ಬೋಧಿಸಬಹುದಾದ ವಿಷಯಗಳು';

  @override
  String get staffAccessSubjectsHelper => 'ಇವುಗಳನ್ನು ಮಾತ್ರ ವಿಭಾಗದಲ್ಲಿ ಅವರಿಗೆ ನಿಯೋಜಿಸಬಹುದು.';

  @override
  String get staffAccessSubjectsEmpty => 'ಇನ್ನೂ ವಿಷಯಗಳಿಲ್ಲ. \"ಶಾಲೆಯ ಸೆಟಪ್\", \"ವಿಷಯಗಳು\" ಅಡಿಯಲ್ಲಿ ಸೇರಿಸಿ.';

  @override
  String get staffAccessInstitutions => 'ಇತರ ಸಂಸ್ಥೆಗಳು';

  @override
  String get staffAccessInstitutionsHelper => 'ತಮ್ಮ ಸಂಸ್ಥೆಯ ಜೊತೆಗೆ ಈ ಸಂಸ್ಥೆಗಳನ್ನೂ ಅವರು ನೋಡಬಹುದು. ಅಲ್ಲಿ ನೋಡುವುದು ಮಾತ್ರ.';

  @override
  String get staffAccessInstitutionsEmpty => 'ಈ ಸೊಸೈಟಿಯಲ್ಲಿ ಬೇರೆ ಸಂಸ್ಥೆ ಇಲ್ಲ.';

  @override
  String get staffAccessSaveSubjects => 'ವಿಷಯಗಳನ್ನು ಉಳಿಸಿ';

  @override
  String get staffAccessSaveInstitutions => 'ಸಂಸ್ಥೆಗಳನ್ನು ಉಳಿಸಿ';

  @override
  String get staffAccessSaved => 'ಪ್ರವೇಶ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get staffSettingsAccess => 'ಆ್ಯಪ್ ಪ್ರವೇಶ';

  @override
  String get staffSettingsActive => 'ಅವರು ಸಿಬ್ಬಂದಿಯಾಗಿ ಆ್ಯಪ್ ಬಳಸಬಹುದು.';

  @override
  String get staffSettingsBlockedMessage =>
      'ಅವರನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಈ ಸೊಸೈಟಿಯ ಸಿಬ್ಬಂದಿ ಅಥವಾ ಅಡ್ಮಿನ್ ಆಗಿ ಅವರು ಆ್ಯಪ್ ಬಳಸಲಾಗದು.';

  @override
  String get staffBlockAction => 'ಪ್ರವೇಶ ನಿರ್ಬಂಧಿಸಿ';

  @override
  String get staffUnblockAction => 'ನಿರ್ಬಂಧ ತೆಗೆಯಿರಿ';

  @override
  String staffBlockTitle(String name) {
    return '$name ಅವರನ್ನು ನಿರ್ಬಂಧಿಸುವುದೇ?';
  }

  @override
  String get staffBlockMessage =>
      'ಅವರನ್ನು ತಕ್ಷಣ ಸೈನ್ ಔಟ್ ಮಾಡಲಾಗುತ್ತದೆ, ಮತ್ತು ನೀವು ನಿರ್ಬಂಧ ತೆಗೆಯುವವರೆಗೆ ಈ ಸೊಸೈಟಿಯ ಸಿಬ್ಬಂದಿ ಅಥವಾ ಅಡ್ಮಿನ್ ಆಗಿ ಆ್ಯಪ್ ಬಳಸಲಾಗದು. ಅವರ ದಾಖಲೆ ಉಳಿಯುತ್ತದೆ.';

  @override
  String staffUnblockTitle(String name) {
    return '$name ಅವರ ನಿರ್ಬಂಧ ತೆಗೆಯುವುದೇ?';
  }

  @override
  String get staffUnblockMessage => 'ಅವರು ಮತ್ತೆ ಸಿಬ್ಬಂದಿಯಾಗಿ ಆ್ಯಪ್ ಬಳಸಬಹುದು.';

  @override
  String staffBlockDone(String name) {
    return '$name ಅವರನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ';
  }

  @override
  String staffUnblockDone(String name) {
    return '$name ಅವರ ನಿರ್ಬಂಧ ತೆಗೆಯಲಾಗಿದೆ';
  }

  @override
  String get errorStaffAccessState => 'ಅವರ ಪ್ರವೇಶ ಈಗಾಗಲೇ ನೀವು ಬಯಸಿದಂತೆಯೇ ಇದೆ. ಪರದೆ ಈಗ ನವೀಕರಣಗೊಂಡಿದೆ.';

  @override
  String get errorStaffBlockForbidden => 'ಸಂಸ್ಥೆಯ ಅಡ್ಮಿನ್‌ನ ಪ್ರವೇಶವನ್ನು ಸೊಸೈಟಿ ಮಾಲೀಕರು ಮಾತ್ರ ಬದಲಿಸಬಹುದು.';

  @override
  String get errorSubjectAssigned =>
      'ನೀವು ತೆಗೆದ ವಿಷಯಗಳಲ್ಲಿ ಒಂದನ್ನು ಬೋಧಿಸಲು ಅವರನ್ನು ನಿಯೋಜಿಸಲಾಗಿದೆ. ಮೊದಲು ಆ ನಿಯೋಜನೆ ಮುಗಿಸಿ.';

  @override
  String get errorAdminAccessHeld =>
      'ನೀವು ತೆಗೆದ ಸಂಸ್ಥೆಗಳಲ್ಲಿ ಒಂದರಲ್ಲಿ ಅವರು ಅಡ್ಮಿನ್ ಆಗಿದ್ದಾರೆ. ಮೊದಲು ಆ ಅಡ್ಮಿನ್ ಪ್ರವೇಶ ತೆಗೆಯಿರಿ.';

  @override
  String get errorEmployeeIdTaken => 'ಈ ಸಂಸ್ಥೆಯ ಇನ್ನೊಬ್ಬ ಸಿಬ್ಬಂದಿಗೆ ಇದೇ ಉದ್ಯೋಗಿ ID ಇದೆ.';

  @override
  String get errorStaffDuplicate => 'ಈ ವ್ಯಕ್ತಿಗೆ ಈ ಸೊಸೈಟಿಯಲ್ಲಿ ಈಗಾಗಲೇ ಸಿಬ್ಬಂದಿ ದಾಖಲೆ ಇದೆ.';

  @override
  String get staffAdminTitle => 'ಅಡ್ಮಿನ್ ಪ್ರವೇಶ';

  @override
  String get staffAdminHelper =>
      'ಅಡ್ಮಿನ್ ಒಂದು ಸಂಸ್ಥೆಯನ್ನು ನಡೆಸುತ್ತಾರೆ: ಶಾಲೆಯ ಸೆಟಪ್, ಸಿಬ್ಬಂದಿ ಮತ್ತು ವಿದ್ಯಾರ್ಥಿಗಳು. ಈ ಪ್ರವೇಶ ನೀಡಿದಾಗ ಅವರಿಗೆ ಇಮೇಲ್ ಮೂಲಕ ತಿಳಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get staffAdminEmpty => 'ಅಡ್ಮಿನ್ ಪ್ರವೇಶ ನೀಡಬಹುದಾದ ಸಂಸ್ಥೆಯಲ್ಲಿ ಅವರು ಇಲ್ಲ.';

  @override
  String get staffAdminIs => 'ಅಡ್ಮಿನ್';

  @override
  String get staffAdminIsNot => 'ಇಲ್ಲಿ ಅಡ್ಮಿನ್ ಅಲ್ಲ.';

  @override
  String get staffAdminGrantAction => 'ಅಡ್ಮಿನ್ ಮಾಡಿ';

  @override
  String get staffAdminRevokeAction => 'ಅಡ್ಮಿನ್ ಪ್ರವೇಶ ತೆಗೆಯಿರಿ';

  @override
  String staffAdminGrantTitle(String name, String institution) {
    return '$name ಅವರನ್ನು $institution ನ ಅಡ್ಮಿನ್ ಮಾಡುವುದೇ?';
  }

  @override
  String get staffAdminGrantMessage => 'ಅವರು ಈ ಸಂಸ್ಥೆಯನ್ನು ನಡೆಸಬಹುದು. ಅವರಿಗೆ ಇಮೇಲ್ ಮೂಲಕ ತಿಳಿಸಲಾಗುತ್ತದೆ.';

  @override
  String staffAdminRevokeTitle(String name, String institution) {
    return '$institution ನಲ್ಲಿ $name ಅವರ ಅಡ್ಮಿನ್ ಪ್ರವೇಶ ತೆಗೆಯುವುದೇ?';
  }

  @override
  String get staffAdminRevokeMessage =>
      'ಅವರನ್ನು ಈ ಸೊಸೈಟಿಯ ಅಡ್ಮಿನ್ ಆಗಿ ತಕ್ಷಣ ಸೈನ್ ಔಟ್ ಮಾಡಲಾಗುತ್ತದೆ. ಸಿಬ್ಬಂದಿ ಪ್ರವೇಶ ಉಳಿಯುತ್ತದೆ.';

  @override
  String staffAdminGranted(String name, String institution) {
    return '$name ಈಗ $institution ನ ಅಡ್ಮಿನ್';
  }

  @override
  String staffAdminRevoked(String name, String institution) {
    return '$name ಇನ್ನು $institution ನ ಅಡ್ಮಿನ್ ಅಲ್ಲ';
  }

  @override
  String get errorAdminAlready => 'ಅವರು ಈಗಾಗಲೇ ಈ ಸಂಸ್ಥೆಯ ಅಡ್ಮಿನ್. ಪರದೆ ಈಗ ನವೀಕರಣಗೊಂಡಿದೆ.';

  @override
  String get errorAdminStaffBlocked =>
      'ಅವರನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಅಡ್ಮಿನ್ ಪ್ರವೇಶ ನೀಡುವ ಮೊದಲು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ನಿರ್ಬಂಧ ತೆಗೆಯಿರಿ.';

  @override
  String get errorAdminNotAtInstitution => 'ಅವರು ಈ ಸಂಸ್ಥೆಯಲ್ಲಿಲ್ಲ. ಮೊದಲು \"ಇತರ ಸಂಸ್ಥೆಗಳು\" ಅಡಿಯಲ್ಲಿ ಸೇರಿಸಿ ಉಳಿಸಿ.';

  @override
  String get errorAdminNotHeld => 'ಅವರಿಗೆ ಇಲ್ಲಿ ಇನ್ನು ಅಡ್ಮಿನ್ ಪ್ರವೇಶವಿಲ್ಲ. ಪರದೆ ಈಗ ನವೀಕರಣಗೊಂಡಿದೆ.';

  @override
  String get errorAdminAccountState => 'ಅವರ ಖಾತೆ ಸದ್ಯ ಈ ಪಾತ್ರ ಹೊಂದಲಾಗದು.';

  @override
  String get staffClassTeacherTitle => 'ತರಗತಿ ಶಿಕ್ಷಕರು';

  @override
  String get staffClassTeacherHelper =>
      'ಒಂದು ಶೈಕ್ಷಣಿಕ ವರ್ಷದಲ್ಲಿ ಅವರು ನೋಡಿಕೊಳ್ಳುವ ವಿಭಾಗ. ಒಂದು ವಿಭಾಗಕ್ಕೆ ಒಬ್ಬ ತರಗತಿ ಶಿಕ್ಷಕರು, ಮತ್ತು ಒಬ್ಬ ಶಿಕ್ಷಕರಿಗೆ ಒಂದು ವಿಭಾಗ.';

  @override
  String get staffClassTeacherYear => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ';

  @override
  String get staffClassTeacherSection => 'ವಿಭಾಗ';

  @override
  String get staffClassTeacherNone => 'ಯಾವ ವಿಭಾಗವೂ ಇಲ್ಲ';

  @override
  String get staffClassTeacherNoYears => 'ಮೊದಲು \"ಶಾಲೆಯ ಸೆಟಪ್\" ಅಡಿಯಲ್ಲಿ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಸೇರಿಸಿ.';

  @override
  String get staffClassTeacherSave => 'ತರಗತಿ ಶಿಕ್ಷಕರನ್ನು ಉಳಿಸಿ';

  @override
  String get staffClassTeacherSaved => 'ತರಗತಿ ಶಿಕ್ಷಕರನ್ನು ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get errorClassTeacherTaken => 'ಈ ವರ್ಷ ಈ ವಿಭಾಗಕ್ಕೆ ಬೇರೊಬ್ಬರು ಈಗಾಗಲೇ ತರಗತಿ ಶಿಕ್ಷಕರಾಗಿದ್ದಾರೆ.';

  @override
  String get errorClassTeacherNotFound => 'ಸಿಬ್ಬಂದಿ, ವರ್ಷ ಅಥವಾ ವಿಭಾಗ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get errorStaffBlocked => 'ಅವರನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಮೊದಲು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ನಿರ್ಬಂಧ ತೆಗೆಯಿರಿ.';

  @override
  String get staffTeachingTitle => 'ಬೋಧನೆ';

  @override
  String get staffTeachingHelper =>
      'ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ಪ್ರತಿ ವಿಭಾಗದಲ್ಲಿ ಅವರು ಬೋಧಿಸುವ ವಿಷಯಗಳು. ಮೇಲಿನ ಅವರ ಪಟ್ಟಿಯಲ್ಲಿರುವ ವಿಷಯವನ್ನು ಮಾತ್ರ ನೀಡಬಹುದು.';

  @override
  String get staffTeachingYear => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ';

  @override
  String get staffTeachingNoYears => 'ಮೊದಲು \"ಶಾಲೆಯ ಸೆಟಪ್\" ಅಡಿಯಲ್ಲಿ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಸೇರಿಸಿ.';

  @override
  String get staffTeachingNone => 'ಈ ವರ್ಷ ಅವರು ಯಾವ ವಿಭಾಗದಲ್ಲೂ ಬೋಧಿಸುವುದಿಲ್ಲ.';

  @override
  String get staffTeachingNoSubjects => 'ಮೇಲಿನ ಅವರ ಪಟ್ಟಿಗೆ ವಿಷಯಗಳನ್ನು ಸೇರಿಸಿ ಉಳಿಸಿ, ನಂತರ ವಿಭಾಗ ನೀಡಿ.';

  @override
  String get staffTeachingNoSections => 'ಮೊದಲು \"ಶಾಲೆಯ ಸೆಟಪ್\" ಅಡಿಯಲ್ಲಿ ವಿಭಾಗವಿರುವ ತರಗತಿ ಸೇರಿಸಿ.';

  @override
  String get staffTeachingChoose => 'ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get staffTeachingSection => 'ವಿಭಾಗ';

  @override
  String get staffTeachingSubject => 'ವಿಷಯ';

  @override
  String get staffTeachingAssign => 'ನಿಯೋಜಿಸಿ';

  @override
  String get staffTeachingEnd => 'ಮುಗಿಸಿ';

  @override
  String staffTeachingEndTitle(String subject, String section) {
    return '$section ನಲ್ಲಿ $subject ಬೋಧನೆ ಮುಗಿಸುವುದೇ?';
  }

  @override
  String get staffTeachingEndMessage => 'ಅವರು ಅದನ್ನು ಬೋಧಿಸುವುದು ನಿಲ್ಲುತ್ತದೆ. ದಾಖಲೆ ಇತಿಹಾಸವಾಗಿ ಉಳಿಯುತ್ತದೆ.';

  @override
  String get staffTeachingEndAction => 'ನಿಯೋಜನೆ ಮುಗಿಸಿ';

  @override
  String staffTeachingAssigned(String subject, String section) {
    return '$section ನಲ್ಲಿ $subject ನಿಯೋಜಿಸಲಾಗಿದೆ';
  }

  @override
  String staffTeachingEnded(String subject, String section) {
    return '$section ನಲ್ಲಿ $subject ಮುಗಿಸಲಾಗಿದೆ';
  }

  @override
  String get errorTeachingDuplicate => 'ಅವರು ಈ ವರ್ಷ ಈ ವಿಭಾಗದಲ್ಲಿ ಈಗಾಗಲೇ ಈ ವಿಷಯ ಬೋಧಿಸುತ್ತಿದ್ದಾರೆ.';

  @override
  String get errorSubjectNotTaught => 'ಈ ವಿಷಯ ಅವರ ಪಟ್ಟಿಯಲ್ಲಿಲ್ಲ. ಮೊದಲು ಅವರ ವಿಷಯಗಳಿಗೆ ಸೇರಿಸಿ ಉಳಿಸಿ.';

  @override
  String get errorTeachingNotFound => 'ನಿಯೋಜನೆ, ವಿಭಾಗ ಅಥವಾ ವಿಷಯ ಸಿಗಲಿಲ್ಲ. ಅದು ಮುಗಿದಿರಬಹುದು ಅಥವಾ ನಿಷ್ಕ್ರಿಯಗೊಂಡಿರಬಹುದು.';

  @override
  String get identityTitle => 'ಗುರುತು';

  @override
  String get aadhaar => 'ಆಧಾರ್ ಸಂಖ್ಯೆ';

  @override
  String get aadhaarNotSet => 'ನಮೂದಿಸಿಲ್ಲ';

  @override
  String get aadhaarShow => 'ಪೂರ್ಣ ಸಂಖ್ಯೆ ತೋರಿಸಿ';

  @override
  String get aadhaarSet => 'ಸಂಖ್ಯೆ ನಮೂದಿಸಿ';

  @override
  String get aadhaarChange => 'ಸಂಖ್ಯೆ ಬದಲಿಸಿ';

  @override
  String get aadhaarClear => 'ಸಂಖ್ಯೆ ತೆಗೆಯಿರಿ';

  @override
  String get aadhaarSetHelper =>
      'ಹನ್ನೆರಡು ಅಂಕಿಗಳು, ಮೊದಲನೆಯದು 2 ರಿಂದ 9. ಇದನ್ನು ಭದ್ರವಾಗಿ ಇಡಲಾಗುತ್ತದೆ ಮತ್ತು ಮರೆಮಾಡಿ ತೋರಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get aadhaarInvalid => 'ಹನ್ನೆರಡು ಅಂಕಿಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get aadhaarSave => 'ಸಂಖ್ಯೆ ಉಳಿಸಿ';

  @override
  String get aadhaarSaved => 'ಆಧಾರ್ ಸಂಖ್ಯೆ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get aadhaarSavedElsewhere => 'ಆಧಾರ್ ಸಂಖ್ಯೆ ಉಳಿಸಲಾಗಿದೆ. ಸೊಸೈಟಿಯ ಇನ್ನೊಂದು ಸಂಸ್ಥೆಯಲ್ಲೂ ಈ ಸಂಖ್ಯೆ ಇದೆ.';

  @override
  String get aadhaarCleared => 'ಆಧಾರ್ ಸಂಖ್ಯೆ ತೆಗೆಯಲಾಗಿದೆ';

  @override
  String aadhaarClearTitle(String name) {
    return '$name ಅವರ ಆಧಾರ್ ಸಂಖ್ಯೆ ತೆಗೆಯುವುದೇ?';
  }

  @override
  String get aadhaarClearMessage => 'ಸಂಖ್ಯೆ ತೆಗೆಯಲಾಗುತ್ತದೆ. ನಂತರ ಮತ್ತೆ ನಮೂದಿಸಬಹುದು.';

  @override
  String get aadhaarRevealTitle => 'ಆಧಾರ್ ಸಂಖ್ಯೆ ತೋರಿಸಿ';

  @override
  String get aadhaarReason => 'ಕಾರಣ (ಕನಿಷ್ಠ 10 ಅಕ್ಷರಗಳು)';

  @override
  String get aadhaarReasonHelper => 'ಇದನ್ನು ನಿಮ್ಮ ಹೆಸರಿನೊಂದಿಗೆ ಆಡಿಟ್ ದಾಖಲೆಯಲ್ಲಿ ಇಡಲಾಗುತ್ತದೆ.';

  @override
  String get aadhaarReasonShort => 'ಕನಿಷ್ಠ 10 ಅಕ್ಷರಗಳು.';

  @override
  String get aadhaarRevealAction => 'ಸಂಖ್ಯೆ ತೋರಿಸಿ';

  @override
  String get aadhaarRevealed => 'ಮುಚ್ಚಿದಾಗ ಇದು ಮತ್ತೆ ಮರೆಯಾಗುತ್ತದೆ.';

  @override
  String get aadhaarDone => 'ಆಯಿತು';

  @override
  String get errorAadhaarInvalid => 'ಇದು ಸರಿಯಾದ ಆಧಾರ್ ಸಂಖ್ಯೆಯಲ್ಲ. ಹನ್ನೆರಡು ಅಂಕಿಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get errorAadhaarExists => 'ಈ ಆಧಾರ್ ಸಂಖ್ಯೆ ಈ ಸೊಸೈಟಿಯಲ್ಲಿ ಬೇರೊಬ್ಬರಿಗೆ ಈಗಾಗಲೇ ದಾಖಲಾಗಿದೆ.';

  @override
  String get errorAadhaarNotSet => 'ಅವರಿಗೆ ಆಧಾರ್ ಸಂಖ್ಯೆ ನಮೂದಿಸಿಲ್ಲ.';

  @override
  String get errorRevealLimit => 'ಇಂದಿನ ಹತ್ತು ಬಾರಿ ತೋರಿಸುವ ಮಿತಿ ಮುಗಿದಿದೆ. ನಾಳೆ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorRoleConflict => 'ಈ ಇಮೇಲ್ ಪ್ಲಾಟ್‌ಫಾರ್ಮ್ ಖಾತೆಗೆ ಸೇರಿದೆ, ಅದು ಸಿಬ್ಬಂದಿಯೂ ಆಗಲಾಗದು.';

  @override
  String get filesChooseDocument => 'ಫೈಲ್ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get filesChooseCsv => 'CSV ಫೈಲ್ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get filesChangeDocument => 'ಫೈಲ್ ಬದಲಿಸಿ';

  @override
  String get filesRemoveDocument => 'ಫೈಲ್ ತೆಗೆಯಿರಿ';

  @override
  String get filesUploadingDocument => 'ಫೈಲ್ ಅಪ್‌ಲೋಡ್ ಆಗುತ್ತಿದೆ';

  @override
  String get filesDocumentHint => 'PDF, JPG, PNG ಅಥವಾ WebP, 5 MB ವರೆಗೆ.';

  @override
  String get filesCsvHint => 'CSV ಫೈಲ್, 5 MB ವರೆಗೆ.';

  @override
  String get staffTabDocuments => 'ದಾಖಲೆಗಳು';

  @override
  String get staffDocumentsHelper => 'ನೇಮಕಾತಿ ಪತ್ರಗಳು, ಪ್ರಮಾಣಪತ್ರಗಳು ಮತ್ತು ಈ ದಾಖಲೆಯೊಂದಿಗೆ ಇಟ್ಟ ಇತರ ಫೈಲ್‌ಗಳು.';

  @override
  String get staffDocumentsNone => 'ಇನ್ನೂ ದಾಖಲೆಗಳಿಲ್ಲ.';

  @override
  String get staffDocumentAddTitle => 'ದಾಖಲೆ ಸೇರಿಸಿ';

  @override
  String get staffDocumentTitle => 'ಶೀರ್ಷಿಕೆ';

  @override
  String get staffDocumentAttach => 'ದಾಖಲೆ ಸೇರಿಸಿ';

  @override
  String staffDocumentAdded(String title) {
    return '$title ಸೇರಿಸಲಾಗಿದೆ';
  }

  @override
  String filesNameAndSize(String name, String size) {
    return '$name · $size';
  }

  @override
  String staffDocumentOn(String date) {
    return '$date ರಂದು ಸೇರಿಸಲಾಗಿದೆ';
  }

  @override
  String get staffDocumentRemove => 'ತೆಗೆಯಿರಿ';

  @override
  String staffDocumentRemoveTitle(String title) {
    return '$title ತೆಗೆಯುವುದೇ?';
  }

  @override
  String get staffDocumentRemoveMessage => 'ಅದು ಈ ದಾಖಲೆಯಿಂದ ಈಗಲೇ ಹೋಗುತ್ತದೆ. ಫೈಲ್ 30 ದಿನಗಳ ನಂತರ ಅಳಿಸಲ್ಪಡುತ್ತದೆ.';

  @override
  String staffDocumentRemoved(String title) {
    return '$title ತೆಗೆಯಲಾಗಿದೆ';
  }

  @override
  String get errorDocumentDuplicate => 'ಈ ಫೈಲ್ ಈಗಾಗಲೇ ಲಗತ್ತಿಸಲಾಗಿದೆ.';

  @override
  String get errorDocumentInvalid => 'ಈ ಫೈಲ್ ಲಗತ್ತಿಸಲಾಗದು. ಅದನ್ನು ತೆಗೆದು ಮತ್ತೆ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorDocumentNotFound => 'ದಾಖಲೆ, ಫೈಲ್ ಅಥವಾ ಸಿಬ್ಬಂದಿ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ತೆಗೆದಿರಬಹುದು.';

  @override
  String get errorDocumentOpen => 'ಈ ಫೋನ್‌ಗೆ ಫೈಲ್ ತೆರೆಯಲಾಗಲಿಲ್ಲ.';

  @override
  String get classroomTitle => 'ನನ್ನ ವಿದ್ಯಾರ್ಥಿಗಳು';

  @override
  String get classroomDetail => 'ನೀವು ತರಗತಿ ಶಿಕ್ಷಕರಾಗಿರುವ ಅಥವಾ ಪಾಠ ಮಾಡುವ ವಿಭಾಗಗಳ ವಿದ್ಯಾರ್ಥಿಗಳು';

  @override
  String get classroomSearchHint => 'ಹೆಸರು ಅಥವಾ ರೋಲ್ ಹುಡುಕಿ';

  @override
  String get classroomEmptyTitle => 'ನಿಮ್ಮ ವಿಭಾಗಗಳಲ್ಲಿ ಇನ್ನೂ ವಿದ್ಯಾರ್ಥಿಗಳಿಲ್ಲ';

  @override
  String get classroomEmptyMessage =>
      'ಈ ವರ್ಷ ನೀವು ತರಗತಿ ಶಿಕ್ಷಕರಾಗಿರುವ ಅಥವಾ ಪಾಠ ಮಾಡುವ ವಿಭಾಗಗಳ ವಿದ್ಯಾರ್ಥಿಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತಾರೆ.';

  @override
  String get classroomNoMatchMessage => 'ಕಾಗುಣಿತ ಪರಿಶೀಲಿಸಿ, ಅಥವಾ ರೋಲ್ ಸಂಖ್ಯೆಯಿಂದ ಹುಡುಕಿ.';

  @override
  String get studentsTitle => 'ವಿದ್ಯಾರ್ಥಿಗಳು';

  @override
  String get studentsDetail => 'ಪ್ರತಿ ಸಂಸ್ಥೆಯ ವಿದ್ಯಾರ್ಥಿಗಳು';

  @override
  String get studentsSearchHint => 'ಹೆಸರು ಅಥವಾ ID ಹುಡುಕಿ';

  @override
  String get studentsSearchClear => 'ಹುಡುಕಾಟ ತೆರವುಗೊಳಿಸಿ';

  @override
  String get studentsEmptyTitle => 'ಇನ್ನೂ ವಿದ್ಯಾರ್ಥಿಗಳಿಲ್ಲ';

  @override
  String get studentsEmptyMessage => 'ಈ ಸಂಸ್ಥೆಗೆ ಸೇರಿಸಿದ ವಿದ್ಯಾರ್ಥಿಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತಾರೆ.';

  @override
  String studentsNoMatchTitle(String query) {
    return '\"$query\" ಗೆ ಹೊಂದುವ ವಿದ್ಯಾರ್ಥಿಗಳಿಲ್ಲ';
  }

  @override
  String get studentsNoMatchMessage => 'ಕಾಗುಣಿತ ಪರಿಶೀಲಿಸಿ, ಅಥವಾ ಪ್ರವೇಶ ID ಅಥವಾ ರೋಲ್ ಸಂಖ್ಯೆಯಿಂದ ಹುಡುಕಿ.';

  @override
  String get studentsNoFilterMatchTitle => 'ಈ ಆಯ್ಕೆಯಲ್ಲಿ ವಿದ್ಯಾರ್ಥಿಗಳಿಲ್ಲ';

  @override
  String get studentsNoFilterMatchMessage => 'ಬೇರೆ ವರ್ಷ, ತರಗತಿ ಅಥವಾ ವಿಭಾಗ ಪ್ರಯತ್ನಿಸಿ, ಅಥವಾ ಫಿಲ್ಟರ್ ತೆಗೆಯಿರಿ.';

  @override
  String get studentsLoadMore => 'ಇನ್ನಷ್ಟು ತೋರಿಸಿ';

  @override
  String get studentsBlocked => 'ನಿರ್ಬಂಧಿತ';

  @override
  String studentsRoll(String roll) {
    return 'ರೋಲ್ $roll';
  }

  @override
  String studentsAdmissionId(String id) {
    return 'ID $id';
  }

  @override
  String get studentsFilterYear => 'ವರ್ಷ';

  @override
  String get studentsFilterClass => 'ತರಗತಿ';

  @override
  String get studentsFilterSection => 'ವಿಭಾಗ';

  @override
  String get studentsFilterAny => 'ಯಾವುದಾದರೂ';

  @override
  String get studentsFiltersClear => 'ಫಿಲ್ಟರ್ ತೆಗೆಯಿರಿ';

  @override
  String get studentsFilterHint => 'ಆಯ್ಕೆಗಳನ್ನು ತೆರೆಯುತ್ತದೆ';

  @override
  String get studentsDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String studentsDeactivateTitle(String name) {
    return '$name ಅವರನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';
  }

  @override
  String get studentsDeactivateMessage =>
      'ಅವರ ಪಾಲಕರಿಗೆ ಈ ಮಗುವಿನ ಪ್ರವೇಶ ತಪ್ಪುತ್ತದೆ, ಮತ್ತು ತರಗತಿ ನಿಯೋಜನೆ ಇಂದು ಮುಗಿಯುತ್ತದೆ. ಯಾವುದೂ ಅಳಿಯುವುದಿಲ್ಲ. ಏಕೆ ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುತ್ತಿದ್ದೀರಿ?';

  @override
  String get studentsReasonLeft => 'ಸಂಸ್ಥೆ ಬಿಟ್ಟಿದ್ದಾರೆ';

  @override
  String get studentsReasonMistake => 'ತಪ್ಪಾಗಿ ಸೇರಿಸಲಾಗಿತ್ತು';

  @override
  String get studentsReasonOther => 'ಬೇರೆ ಕಾರಣ';

  @override
  String studentsDeactivated(String name) {
    return '$name ಅವರನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';
  }

  @override
  String get errorStudentNotFound => 'ಈ ವಿದ್ಯಾರ್ಥಿ ಸಿಗಲಿಲ್ಲ. ಅವರನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get errorStudentProfileNotFound => 'ಈ ವಿದ್ಯಾರ್ಥಿ ಸಿಗಲಿಲ್ಲ.';

  @override
  String get studentsAddTitle => 'ವಿದ್ಯಾರ್ಥಿ ಸೇರಿಸಿ';

  @override
  String get studentConvertTitle => 'ವಿದ್ಯಾರ್ಥಿಯಾಗಿ ಬದಲಿಸಿ';

  @override
  String get studentFromEnquiryNote =>
      'ವಿಚಾರಣೆಯಿಂದ ತುಂಬಲಾಗಿದೆ. ವಿವರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ, ಕಾಣೆಯಾದ ಪೋಷಕರ ಸಂಖ್ಯೆಗಳನ್ನು ಸೇರಿಸಿ, ಮತ್ತು ವಿಭಾಗ ಹಾಗೂ ರೋಲ್ ಸಂಖ್ಯೆ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get studentPhotoLabel => 'ವಿದ್ಯಾರ್ಥಿಯ ಫೋಟೋ';

  @override
  String get studentFormAdmission => 'ಪ್ರವೇಶ';

  @override
  String get studentAdmissionNo => 'ಪ್ರವೇಶ ID';

  @override
  String get studentAdmissionDate => 'ಪ್ರವೇಶ ದಿನಾಂಕ';

  @override
  String get studentAdmissionDateHelper => 'ತರಗತಿ ನಿಯೋಜನೆ ಆರಂಭವಾಗುವ ದಿನ. ಖಾಲಿ ಬಿಟ್ಟರೆ ಇಂದು.';

  @override
  String get studentContactEmail => 'ವಿದ್ಯಾರ್ಥಿಯ ಇಮೇಲ್';

  @override
  String get studentContactEmailHelper => 'ಇದು ಲಾಗಿನ್ ಅಲ್ಲ. ಪಾಲಕರು ತಮ್ಮ ಸ್ವಂತ ಇಮೇಲ್‌ನಿಂದ ಸೈನ್ ಇನ್ ಮಾಡುತ್ತಾರೆ.';

  @override
  String get studentFormPlacement => 'ತರಗತಿ ಮತ್ತು ವಿಭಾಗ';

  @override
  String get studentYear => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ';

  @override
  String get studentClass => 'ತರಗತಿ';

  @override
  String get studentSection => 'ವಿಭಾಗ';

  @override
  String get studentRollNumber => 'ರೋಲ್ ಸಂಖ್ಯೆ';

  @override
  String get studentFormGuardians => 'ಪೋಷಕರು ಮತ್ತು ಪಾಲಕರು';

  @override
  String get studentFormGuardiansHelper => 'ಒಂದರಿಂದ ಐವರನ್ನು ಸೇರಿಸಿ. ಸರಿಯಾಗಿ ಒಬ್ಬರು ಮುಖ್ಯ ಪಾಲಕರು.';

  @override
  String studentGuardianRow(int number) {
    return 'ಪಾಲಕರು $number';
  }

  @override
  String studentRemoveGuardian(int number) {
    return 'ಪಾಲಕರು $number ತೆಗೆಯಿರಿ';
  }

  @override
  String get studentGuardianRelation => 'ಸಂಬಂಧ';

  @override
  String get relationFather => 'ತಂದೆ';

  @override
  String get relationMother => 'ತಾಯಿ';

  @override
  String get relationGuardian => 'ಪಾಲಕರು';

  @override
  String get relationGrandparent => 'ಅಜ್ಜ/ಅಜ್ಜಿ';

  @override
  String get relationSibling => 'ಸಹೋದರ/ಸಹೋದರಿ';

  @override
  String get relationOther => 'ಇತರೆ';

  @override
  String get studentGuardianEmail => 'ಇಮೇಲ್';

  @override
  String get studentGuardianEmailHelper => 'ಅವರ ಲಾಗಿನ್. ಈಗಾಗಲೇ ಖಾತೆ ಇರುವ ಪೋಷಕರನ್ನು ಈ ಇಮೇಲ್‌ನಿಂದ ಜೋಡಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get studentGuardianOccupation => 'ವೃತ್ತಿ';

  @override
  String get studentGuardianPrimary => 'ಮುಖ್ಯ ಪಾಲಕರು';

  @override
  String get studentGuardianEmergency => 'ತುರ್ತು ಸಂಪರ್ಕ';

  @override
  String get studentAddGuardian => 'ಪಾಲಕರನ್ನು ಸೇರಿಸಿ';

  @override
  String get guardianEditTitle => 'ಪಾಲಕರ ವಿವರ ತಿದ್ದಿ';

  @override
  String get guardianEdit => 'ತಿದ್ದಿ';

  @override
  String get guardianRemove => 'ತೆಗೆಯಿರಿ';

  @override
  String get guardianNoLogin => 'ಇನ್ನೂ ಇಮೇಲ್ ಇಲ್ಲ, ಆದ್ದರಿಂದ ಅವರು ಆ್ಯಪ್‌ಗೆ ಸೈನ್ ಇನ್ ಮಾಡಲಾಗದು.';

  @override
  String get guardianKeepPrimary => 'ಮುಖ್ಯ ಪಾಲಕರನ್ನು ತೆಗೆಯಲು, ಮೊದಲು ಇನ್ನೊಬ್ಬ ಪಾಲಕರನ್ನು ಮುಖ್ಯರನ್ನಾಗಿ ಮಾಡಿ.';

  @override
  String guardianRemoveTitle(String name) {
    return '$name ಅವರನ್ನು ತೆಗೆಯಬೇಕೇ?';
  }

  @override
  String get guardianRemoveMessage => 'ಅವರು ಇನ್ನು ಈ ವಿದ್ಯಾರ್ಥಿಯ ಪಾಲಕರಾಗಿರುವುದಿಲ್ಲ, ಮತ್ತು ಆ್ಯಪ್‌ನಲ್ಲಿ ಇವರನ್ನು ನೋಡಲಾಗದು.';

  @override
  String guardianRemoved(String name) {
    return '$name ಅವರನ್ನು ತೆಗೆಯಲಾಗಿದೆ';
  }

  @override
  String guardianAdded(String name) {
    return '$name ಅವರನ್ನು ಸೇರಿಸಲಾಗಿದೆ';
  }

  @override
  String get guardianLoginChangeTitle => 'ಅವರ ಲಾಗಿನ್ ಇಮೇಲ್ ಬದಲಿಸಬೇಕೇ?';

  @override
  String guardianLoginChangeMessage(String email) {
    return 'ಇನ್ನು ಮುಂದೆ ಈ ವಿದ್ಯಾರ್ಥಿಗಾಗಿ ಅವರು $email ಮೂಲಕ ಸೈನ್ ಇನ್ ಮಾಡುತ್ತಾರೆ. ಹಳೆಯ ವಿಳಾಸದಿಂದ ಆಗದು, ಮತ್ತು ಅದಕ್ಕೆ ಇಮೇಲ್ ಮೂಲಕ ತಿಳಿಸಲಾಗುತ್ತದೆ.';
  }

  @override
  String get guardianLoginChangeConfirm => 'ಇಮೇಲ್ ಬದಲಿಸಿ';

  @override
  String get guardianLoginRemoveTitle => 'ಅವರ ಲಾಗಿನ್ ತೆಗೆಯಬೇಕೇ?';

  @override
  String get guardianLoginRemoveMessage =>
      'ಅವರು ಇನ್ನು ಈ ವಿದ್ಯಾರ್ಥಿಗಾಗಿ ಸೈನ್ ಇನ್ ಮಾಡಲಾಗದು. ಅವರ ವಿಳಾಸಕ್ಕೆ ಇಮೇಲ್ ಮೂಲಕ ತಿಳಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get guardianLoginRemoveConfirm => 'ಲಾಗಿನ್ ತೆಗೆಯಿರಿ';

  @override
  String get errorGuardianAlready => 'ಈ ವ್ಯಕ್ತಿ ಈಗಾಗಲೇ ಈ ವಿದ್ಯಾರ್ಥಿಯ ಪಾಲಕರಾಗಿದ್ದಾರೆ.';

  @override
  String get errorGuardianLimit => 'ಒಬ್ಬ ವಿದ್ಯಾರ್ಥಿಗೆ ಗರಿಷ್ಠ ಐದು ಪಾಲಕರು ಇರಬಹುದು.';

  @override
  String get errorGuardianIsPrimary => 'ಇವರು ಮುಖ್ಯ ಪಾಲಕರು. ಮೊದಲು ಇನ್ನೊಬ್ಬ ಪಾಲಕರನ್ನು ಮುಖ್ಯರನ್ನಾಗಿ ಮಾಡಿ.';

  @override
  String get errorGuardianLast => 'ವಿದ್ಯಾರ್ಥಿಗೆ ಕನಿಷ್ಠ ಒಬ್ಬ ಪಾಲಕರು ಇರಲೇಬೇಕು.';

  @override
  String get errorGuardianBlocked => 'ಈ ಇಮೇಲ್ ನಿರ್ಬಂಧಿಸಿದ ಖಾತೆಗೆ ಸೇರಿದೆ, ಆದ್ದರಿಂದ ಪೋಷಕರ ಲಾಗಿನ್ ಆಗಲಾಗದು.';

  @override
  String get errorGuardianInactive => 'ಈ ಇಮೇಲ್ ನಿಷ್ಕ್ರಿಯ ಖಾತೆಗೆ ಸೇರಿದೆ, ಆದ್ದರಿಂದ ಪೋಷಕರ ಲಾಗಿನ್ ಆಗಲಾಗದು.';

  @override
  String get errorGuardianEmailInUse => 'ಈ ಇಮೇಲ್ ಅನ್ನು ಇದೀಗಷ್ಟೇ ಬಳಸಲಾಗಿದೆ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorGuardianNotFound => 'ಈ ಪಾಲಕರು ಅಥವಾ ವಿದ್ಯಾರ್ಥಿ ಇನ್ನು ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get studentFormIdentity => 'ಗುರುತು';

  @override
  String get studentAadhaar => 'ಆಧಾರ್ ಸಂಖ್ಯೆ';

  @override
  String get studentAadhaarHelper => 'ಐಚ್ಛಿಕ. ಹನ್ನೆರಡು ಅಂಕಿಗಳು, ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಿ ಇಡಲಾಗುತ್ತದೆ.';

  @override
  String get studentBirthCertificate => 'ಜನನ ಪ್ರಮಾಣಪತ್ರ ಸಂಖ್ಯೆ';

  @override
  String get studentCertificateSet => 'ಸಂಖ್ಯೆ ನಮೂದಿಸಿ';

  @override
  String get studentCertificateChange => 'ಸಂಖ್ಯೆ ಬದಲಿಸಿ';

  @override
  String get studentCertificateClear => 'ಸಂಖ್ಯೆ ತೆಗೆಯಿರಿ';

  @override
  String get studentCertificateRequired => 'ಪ್ರಮಾಣಪತ್ರದಲ್ಲಿರುವಂತೆಯೇ ಸಂಖ್ಯೆ ನಮೂದಿಸಿ.';

  @override
  String get studentCertificateSaved => 'ಜನನ ಪ್ರಮಾಣಪತ್ರ ಸಂಖ್ಯೆ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get studentCertificateCleared => 'ಜನನ ಪ್ರಮಾಣಪತ್ರ ಸಂಖ್ಯೆ ತೆಗೆಯಲಾಗಿದೆ';

  @override
  String studentCertificateClearTitle(String name) {
    return '$name ಅವರ ಜನನ ಪ್ರಮಾಣಪತ್ರ ಸಂಖ್ಯೆ ತೆಗೆಯುವುದೇ?';
  }

  @override
  String get studentCertificateClearMessage => 'ಸಂಖ್ಯೆ ತೆಗೆಯಲಾಗುತ್ತದೆ. ನಂತರ ಮತ್ತೆ ನಮೂದಿಸಬಹುದು.';

  @override
  String get studentAccessTitle => 'ಪೋಷಕರ ಪ್ರವೇಶ';

  @override
  String get studentManageTitle => 'ವಿದ್ಯಾರ್ಥಿ ನಿರ್ವಹಣೆ';

  @override
  String get studentAccessActive => 'ಪೋಷಕರು ಮತ್ತು ಪಾಲಕರು ಈ ಮಗುವನ್ನು ನೋಡಬಹುದು.';

  @override
  String get studentAccessBlockedMessage =>
      'ಪೋಷಕರ ಪ್ರವೇಶ ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. ಪೋಷಕರು ಮತ್ತು ಪಾಲಕರು ಈ ಮಗುವನ್ನು ನೋಡಲಾಗದು. ಅವರ ಇತರ ಮಕ್ಕಳ ಮೇಲೆ ಪರಿಣಾಮವಿಲ್ಲ.';

  @override
  String get studentBlockAction => 'ಪೋಷಕರ ಪ್ರವೇಶ ನಿರ್ಬಂಧಿಸಿ';

  @override
  String get studentUnblockAction => 'ಪೋಷಕರ ಪ್ರವೇಶ ಮರಳಿಸಿ';

  @override
  String studentBlockTitle(String name) {
    return '$name ಅವರ ಮಾಹಿತಿಗೆ ಪೋಷಕರ ಪ್ರವೇಶ ನಿರ್ಬಂಧಿಸುವುದೇ?';
  }

  @override
  String get studentBlockMessage =>
      'ನೀವು ಪ್ರವೇಶ ಮರಳಿಸುವವರೆಗೆ ಪೋಷಕರು ಮತ್ತು ಪಾಲಕರಿಗೆ ಈ ಮಗು ಕಾಣುವುದಿಲ್ಲ. ಅವರ ಇತರ ಮಕ್ಕಳು ಮತ್ತು ಖಾತೆಗಳ ಮೇಲೆ ಪರಿಣಾಮವಿಲ್ಲ.';

  @override
  String studentUnblockTitle(String name) {
    return '$name ಅವರ ಮಾಹಿತಿಗೆ ಪೋಷಕರ ಪ್ರವೇಶ ಮರಳಿಸುವುದೇ?';
  }

  @override
  String get studentUnblockMessage => 'ಪೋಷಕರು ಮತ್ತು ಪಾಲಕರು ಈ ಮಗುವನ್ನು ಮತ್ತೆ ನೋಡಬಹುದು.';

  @override
  String studentBlockDone(String name) {
    return '$name ಅವರ ಮಾಹಿತಿಗೆ ಪೋಷಕರ ಪ್ರವೇಶ ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ';
  }

  @override
  String studentUnblockDone(String name) {
    return '$name ಅವರ ಮಾಹಿತಿಗೆ ಪೋಷಕರ ಪ್ರವೇಶ ಮರಳಿಸಲಾಗಿದೆ';
  }

  @override
  String get errorStudentAccessState =>
      'ಈ ಮಗುವಿನ ಪೋಷಕರ ಪ್ರವೇಶವನ್ನು ಬೇರೆಯವರು ಈಗಾಗಲೇ ಬದಲಿಸಿದ್ದಾರೆ. ಪರದೆ ಈಗಿನ ಸ್ಥಿತಿ ತೋರಿಸುತ್ತಿದೆ.';

  @override
  String get studentEditTitle => 'ವಿದ್ಯಾರ್ಥಿ ವಿವರ ತಿದ್ದಿ';

  @override
  String studentSaved(String name) {
    return '$name ಅವರ ವಿವರ ಉಳಿಸಲಾಗಿದೆ';
  }

  @override
  String studentAdded(String name) {
    return '$name ಅವರನ್ನು ಸೇರಿಸಲಾಗಿದೆ';
  }

  @override
  String get studentWarnOverCapacity => 'ವಿಭಾಗ ಈಗ ತನ್ನ ಸಾಮರ್ಥ್ಯ ಮೀರಿದೆ.';

  @override
  String get studentWarnAadhaarElsewhere => 'ಸೊಸೈಟಿಯ ಇನ್ನೊಂದು ಸಂಸ್ಥೆಯಲ್ಲೂ ಈ ಆಧಾರ್ ಸಂಖ್ಯೆ ಇದೆ.';

  @override
  String get studentFormNoPlacesTitle => 'ಮೊದಲು ತರಗತಿ ರಚಿಸಿ';

  @override
  String get studentFormNoPlacesMessage => 'ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು ಸೇರಿಸುವ ಮೊದಲು ಶೈಕ್ಷಣಿಕ ವರ್ಷ, ತರಗತಿ ಮತ್ತು ವಿಭಾಗ ಸೇರಿಸಿ.';

  @override
  String get errorStudentFormNotFound => 'ಸಂಸ್ಥೆ, ವರ್ಷ, ತರಗತಿ, ವಿಭಾಗ ಅಥವಾ ಫೋಟೋ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get errorAdmissionNoTaken => 'ಈ ಸಂಸ್ಥೆಯ ಇನ್ನೊಬ್ಬ ವಿದ್ಯಾರ್ಥಿಗೆ ಇದೇ ಪ್ರವೇಶ ID ಇದೆ.';

  @override
  String get errorRollNumberTaken => 'ಈ ವಿಭಾಗದ ಇನ್ನೊಬ್ಬ ವಿದ್ಯಾರ್ಥಿಗೆ ಇದೇ ರೋಲ್ ಸಂಖ್ಯೆ ಇದೆ.';

  @override
  String get errorAadhaarDuplicateInInstitution => 'ಈ ಸಂಸ್ಥೆಯ ಒಬ್ಬ ವಿದ್ಯಾರ್ಥಿಗೆ ಈಗಾಗಲೇ ಇದೇ ಆಧಾರ್ ಸಂಖ್ಯೆ ಇದೆ.';

  @override
  String get errorTargetClassBelowSource => 'ವಿದ್ಯಾರ್ಥಿಯನ್ನು ಅವರು ಬಂದ ತರಗತಿಗಿಂತ ಕೆಳಗಿನ ತರಗತಿಗೆ ಸೇರಿಸಲಾಗದು.';

  @override
  String get errorClassUnchanged => 'ವಿದ್ಯಾರ್ಥಿ ಈಗಾಗಲೇ ಈ ತರಗತಿಯಲ್ಲಿದ್ದಾರೆ. ಬದಲಾಗಿ ವಿಭಾಗ ಬದಲಿಸಿ.';

  @override
  String get errorNoCurrentPlacement => 'ವಿದ್ಯಾರ್ಥಿ ಈ ವರ್ಷ ಯಾವ ತರಗತಿಯಲ್ಲೂ ಇಲ್ಲ.';

  @override
  String get errorSectionNotInClass => 'ಈ ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿದ ತರಗತಿಯಲ್ಲಿಲ್ಲ.';

  @override
  String get errorStudentYearNotActive => 'ಈ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಸಕ್ರಿಯವಾಗಿಲ್ಲ.';

  @override
  String get errorInactiveSection => 'ಈ ವಿಭಾಗವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ.';

  @override
  String get errorPrimaryGuardianRequired => 'ಸರಿಯಾಗಿ ಒಬ್ಬ ಮುಖ್ಯ ಪಾಲಕರನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorGuardianRoleConflict => 'ಪಾಲಕರ ಇಮೇಲ್ ಪ್ಲಾಟ್‌ಫಾರ್ಮ್ ಖಾತೆಗೆ ಸೇರಿದೆ, ಅವರು ಪೋಷಕರೂ ಆಗಲಾಗದು.';

  @override
  String get studentMoveTitle => 'ತರಗತಿ ಅಥವಾ ವಿಭಾಗ ಬದಲಿಸಿ';

  @override
  String studentMoveSince(String date) {
    return '$date ರಿಂದ';
  }

  @override
  String get studentMoveFrom => 'ಇಂದ';

  @override
  String get studentMoveCorrectHelper =>
      'ವಿದ್ಯಾರ್ಥಿ ಮೊದಲಿನಿಂದಲೇ ಆ ತರಗತಿಯಲ್ಲಿದ್ದಂತೆ, ಇಡೀ ವರ್ಷಕ್ಕೆ ತರಗತಿ ತಿದ್ದಲಾಗುತ್ತದೆ. ಒಂದು ದಿನದಿಂದ ಮಾತ್ರ ಬದಲಿಸಲು, ತರಗತಿ ಹಾಗೆಯೇ ಇಟ್ಟು ಬೇರೆ ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get studentMoveFromHelper =>
      'ಹೊಸ ವಿಭಾಗದಲ್ಲಿ ಅಥವಾ ಹೊಸ ರೋಲ್ ಸಂಖ್ಯೆಯೊಂದಿಗೆ ಮೊದಲ ದಿನ. ಖಾಲಿ ಬಿಟ್ಟರೆ ಇಂದು, ಅಥವಾ ನಿಯೋಜನೆಯ ಮೊದಲ ದಿನ ನಂತರ ಬಂದರೆ ಆ ದಿನ.';

  @override
  String studentMoved(String name) {
    return '$name ಅವರ ನಿಯೋಜನೆ ಬದಲಿಸಲಾಗಿದೆ.';
  }

  @override
  String get studentProfileTitle => 'ವಿದ್ಯಾರ್ಥಿ';

  @override
  String get studentProfileDeactivated => 'ನಿಷ್ಕ್ರಿಯ';

  @override
  String get studentProfileNotSet => 'ನಮೂದಿಸಿಲ್ಲ';

  @override
  String get studentProfileNoContact => 'ವಿದ್ಯಾರ್ಥಿಯ ಸಂಪರ್ಕ ವಿವರ ದಾಖಲಾಗಿಲ್ಲ. ಅವರ ಪಾಲಕರ ವಿವರ ಕೆಳಗಿದೆ.';

  @override
  String get studentsMove => 'ಸ್ಥಳಾಂತರಿಸಿ';

  @override
  String get studentsPromote => 'ಮುಂದಿನ ತರಗತಿಗೆ';

  @override
  String get studentsPromoteClass => 'ತರಗತಿಯನ್ನು ಮುಂದಿನ ತರಗತಿಗೆ ಕಳುಹಿಸಿ';

  @override
  String get studentsMoreActions => 'ಇನ್ನಷ್ಟು ಕ್ರಿಯೆಗಳು';

  @override
  String get promotionTitleOne => 'ವಿದ್ಯಾರ್ಥಿಯನ್ನು ಮುಂದಿನ ತರಗತಿಗೆ ಕಳುಹಿಸಿ';

  @override
  String get promotionTitleGroup => 'ತರಗತಿಯನ್ನು ಮುಂದಿನ ತರಗತಿಗೆ ಕಳುಹಿಸಿ';

  @override
  String get promotionFrom => 'ಈ ತರಗತಿಯಿಂದ';

  @override
  String get promotionTo => 'ಈ ತರಗತಿಗೆ';

  @override
  String get promotionAllSections => 'ಎಲ್ಲಾ ವಿಭಾಗಗಳು';

  @override
  String get promotionCompletes => 'ಅಂತಿಮ ತರಗತಿ ಪೂರ್ಣಗೊಳಿಸುತ್ತದೆ';

  @override
  String get promotionCompletesHelper =>
      'ಅವರು ಶಾಲೆ ಬಿಡುತ್ತಾರೆ. ಪ್ರತಿಯೊಬ್ಬರನ್ನೂ \"ಪೂರ್ಣಗೊಳಿಸಿದವರು\" ಎಂದು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗುತ್ತದೆ, ಮತ್ತು ಅವರ ಪಾಲಕರಿಗೆ ಮಗುವಿನ ಪ್ರವೇಶ ತಪ್ಪುತ್ತದೆ. ಸಂಸ್ಥೆಯ ಕೊನೆಯ ತರಗತಿಗೆ ಮಾತ್ರ.';

  @override
  String get promotionKeepRollNumbers => 'ರೋಲ್ ಸಂಖ್ಯೆ ಉಳಿಸಿಕೊಳ್ಳಿ';

  @override
  String get promotionKeepRollNumbersHelper =>
      'ಆಫ್ ಇದ್ದಾಗ, ಹೊಸ ವಿಭಾಗದಲ್ಲಿರುವ ದೊಡ್ಡ ಸಂಖ್ಯೆಯ ನಂತರದಿಂದ ವಿದ್ಯಾರ್ಥಿಗಳಿಗೆ ಹೊಸ ಸಂಖ್ಯೆ ನೀಡಲಾಗುತ್ತದೆ.';

  @override
  String get promotionRollNumberHelper => 'ರೋಲ್ ಸಂಖ್ಯೆ ಉಳಿಸಿಕೊಳ್ಳಲು ಹಾಗೆಯೇ ಬಿಡಿ.';

  @override
  String get promotionAction => 'ಮುಂದಿನ ತರಗತಿಗೆ ಕಳುಹಿಸಿ';

  @override
  String get promotionDoneAction => 'ಆಯಿತು';

  @override
  String promotionConfirmTitle(String target) {
    return '$target ಗೆ ಕಳುಹಿಸುವುದೇ?';
  }

  @override
  String get promotionConfirmGroup =>
      'ಆಯ್ಕೆ ಮಾಡಿದ ತರಗತಿ ಅಥವಾ ವಿಭಾಗದ ಎಲ್ಲಾ ಸಕ್ರಿಯ ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು ಒಟ್ಟಿಗೆ ಕಳುಹಿಸಲಾಗುತ್ತದೆ, ಎಲ್ಲರನ್ನೂ ಅಥವಾ ಯಾರನ್ನೂ ಇಲ್ಲ. ಹೊಸ ವರ್ಷದಲ್ಲಿ ಈಗಾಗಲೇ ಸ್ಥಾನವಿರುವ ವಿದ್ಯಾರ್ಥಿ ಇರುವಲ್ಲೇ ಉಳಿಯುತ್ತಾರೆ.';

  @override
  String get promotionConfirmCompletesTitle => 'ಅಂತಿಮ ತರಗತಿ ಪೂರ್ಣಗೊಳಿಸುವುದೇ?';

  @override
  String get promotionConfirmCompletes =>
      'ಪ್ರತಿ ವಿದ್ಯಾರ್ಥಿ ಶಾಲೆ ಬಿಡುತ್ತಾರೆ: ಅವರನ್ನು \"ಪೂರ್ಣಗೊಳಿಸಿದವರು\" ಎಂದು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗುತ್ತದೆ, ಮತ್ತು ಅವರ ಪಾಲಕರಿಗೆ ಮಗುವಿನ ಪ್ರವೇಶ ತಪ್ಪುತ್ತದೆ. ಅವರ ದಾಖಲೆಗಳನ್ನು ಓದಬಹುದು.';

  @override
  String promotionDoneOne(String name, String target) {
    return '$name ಅವರನ್ನು $target ಗೆ ಕಳುಹಿಸಲಾಗಿದೆ';
  }

  @override
  String promotionDoneOneCompleted(String name) {
    return '$name ಅಂತಿಮ ತರಗತಿ ಪೂರ್ಣಗೊಳಿಸಿದ್ದಾರೆ';
  }

  @override
  String promotionDoneGroup(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು $target ಗೆ ಕಳುಹಿಸಲಾಗಿದೆ',
      one: '$count ವಿದ್ಯಾರ್ಥಿಯನ್ನು $target ಗೆ ಕಳುಹಿಸಲಾಗಿದೆ',
      zero: 'ಯಾವ ವಿದ್ಯಾರ್ಥಿಯನ್ನೂ ಕಳುಹಿಸಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String promotionDoneCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳು ಅಂತಿಮ ತರಗತಿ ಪೂರ್ಣಗೊಳಿಸಿದ್ದಾರೆ',
      one: '$count ವಿದ್ಯಾರ್ಥಿ ಅಂತಿಮ ತರಗತಿ ಪೂರ್ಣಗೊಳಿಸಿದ್ದಾರೆ',
      zero: 'ಯಾವ ವಿದ್ಯಾರ್ಥಿಯೂ ಅಂತಿಮ ತರಗತಿ ಪೂರ್ಣಗೊಳಿಸಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String promotionSkippedNotInSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳು ಈ ತರಗತಿ ಅಥವಾ ವಿಭಾಗದ ಸಕ್ರಿಯ ವಿದ್ಯಾರ್ಥಿಗಳಲ್ಲ, ಹಾಗಾಗಿ ಬಿಡಲಾಗಿದೆ.',
      one: '$count ವಿದ್ಯಾರ್ಥಿ ಈ ತರಗತಿ ಅಥವಾ ವಿಭಾಗದ ಸಕ್ರಿಯ ವಿದ್ಯಾರ್ಥಿಯಲ್ಲ, ಹಾಗಾಗಿ ಬಿಡಲಾಗಿದೆ.',
    );
    return '$_temp0';
  }

  @override
  String promotionSkippedAlreadyEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳಿಗೆ ಹೊಸ ವರ್ಷದಲ್ಲಿ ಈಗಾಗಲೇ ಸ್ಥಾನವಿದೆ, ಅವರನ್ನು ಇರುವಲ್ಲೇ ಬಿಡಲಾಗಿದೆ.',
      one: '$count ವಿದ್ಯಾರ್ಥಿಗೆ ಹೊಸ ವರ್ಷದಲ್ಲಿ ಈಗಾಗಲೇ ಸ್ಥಾನವಿದೆ, ಅವರನ್ನು ಇರುವಲ್ಲೇ ಬಿಡಲಾಗಿದೆ.',
    );
    return '$_temp0';
  }

  @override
  String get errorPromotionYearNotAfter => 'ಹೊಸ ವರ್ಷ ವಿದ್ಯಾರ್ಥಿಗಳು ಈಗ ಇರುವ ವರ್ಷದ ನಂತರ ಆರಂಭವಾಗಬೇಕು.';

  @override
  String get errorPromotionClassBelow =>
      'ವಿದ್ಯಾರ್ಥಿಗಳು ಈಗಿರುವ ತರಗತಿಗಿಂತ ಕೆಳಗಿನ ತರಗತಿಗೆ ಹೋಗಲಾಗದು. ಪುನರಾವರ್ತಿಸಲು ಅದೇ ತರಗತಿ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorPromotionNotFinalClass => 'ಸಂಸ್ಥೆಯ ಕೊನೆಯ ತರಗತಿಯನ್ನು ಮಾತ್ರ ಪೂರ್ಣಗೊಳಿಸಬಹುದು.';

  @override
  String get errorPromotionAlreadyEnrolled => 'ವಿದ್ಯಾರ್ಥಿಗೆ ಹೊಸ ವರ್ಷದಲ್ಲಿ ಈಗಾಗಲೇ ಸ್ಥಾನವಿದೆ.';

  @override
  String get errorPromotionTooLarge => 'ಅದು ಒಮ್ಮೆಗೆ 500 ಕ್ಕಿಂತ ಹೆಚ್ಚು ವಿದ್ಯಾರ್ಥಿಗಳು. ಒಮ್ಮೆಗೆ ಒಂದು ವಿಭಾಗ ಕಳುಹಿಸಿ.';

  @override
  String get errorPromotionNotFound => 'ವಿದ್ಯಾರ್ಥಿ, ತರಗತಿ, ವರ್ಷ ಅಥವಾ ವಿಭಾಗ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get importStudentsTitle => 'ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು ಅಪ್‌ಲೋಡ್ ಮಾಡಿ';

  @override
  String get importStaffTitle => 'ಸಿಬ್ಬಂದಿಯನ್ನು ಅಪ್‌ಲೋಡ್ ಮಾಡಿ';

  @override
  String get importFromFile => 'ಫೈಲ್‌ನಿಂದ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ';

  @override
  String get importSampleStep => 'ಹಂತ 1. ಮಾದರಿ ಫೈಲ್ ಪಡೆಯಿರಿ';

  @override
  String get importSampleHint =>
      'Excel ಅಥವಾ Google Sheets ನಲ್ಲಿ ಉದಾಹರಣೆ ಸಾಲುಗಳ ಬದಲಿಗೆ ನಿಮ್ಮ ವಿವರ ತುಂಬಿ, CSV UTF-8 ಆಗಿ ಉಳಿಸಿ. ಮೊದಲ ಸಾಲನ್ನು ಹಾಗೆಯೇ ಇಡಿ.';

  @override
  String get importDownloadSample => 'ಮಾದರಿ ಫೈಲ್ ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ';

  @override
  String get importSampleSaved => 'ಮಾದರಿ ಫೈಲ್ ಉಳಿಸಲಾಗಿದೆ.';

  @override
  String get importGuideTitle => 'ಪ್ರತಿ ಕಾಲಂನಲ್ಲಿ ಏನು ತುಂಬಬೇಕು';

  @override
  String get importRequired => 'ಕಡ್ಡಾಯ';

  @override
  String get importOptional => 'ಐಚ್ಛಿಕ';

  @override
  String get importColStudentName => 'ಪೂರ್ಣ ಹೆಸರು, ಉದಾಹರಣೆಗೆ Asha Rao';

  @override
  String get importColRollNumber => 'ಒಂದು ವಿಭಾಗದಲ್ಲಿ ಇಬ್ಬರಿಗೆ ಒಂದೇ ಇರಬಾರದು';

  @override
  String get importColClass => 'ನಿಮ್ಮ ಶಾಲೆಯಲ್ಲಿರುವ ಹೆಸರಿನಂತೆ, ಉದಾಹರಣೆಗೆ 5th';

  @override
  String get importColSection => 'ಉದಾಹರಣೆಗೆ A';

  @override
  String get importColGuardianName => 'ಪೋಷಕರು ಅಥವಾ ಪಾಲಕರು';

  @override
  String get importColGuardianPhone => '10 ಅಂಕಿಗಳು';

  @override
  String get importColGuardianEmail => 'ಪೋಷಕರು ಇದರಿಂದ ಸೈನ್ ಇನ್ ಮಾಡುತ್ತಾರೆ';

  @override
  String get importColStaffName => 'ಪೂರ್ಣ ಹೆಸರು';

  @override
  String get importColEmail => 'ಅವರು ಇದರಿಂದ ಸೈನ್ ಇನ್ ಮಾಡುತ್ತಾರೆ';

  @override
  String get importColPhone => '10 ಅಂಕಿಗಳು';

  @override
  String get importColCategory => 'ಉದಾಹರಣೆಗೆ High School';

  @override
  String get importColDesignation => 'ಉದಾಹರಣೆಗೆ Teacher';

  @override
  String get importColEmployeeId => 'ಇಬ್ಬರಿಗೆ ಒಂದೇ ಇರಬಾರದು';

  @override
  String get importColGender => 'Male, Female ಅಥವಾ Other';

  @override
  String get importColJoiningDate => 'DD-MM-YYYY';

  @override
  String get importColEmploymentType => 'Full time, Part time, Visiting ಅಥವಾ Contract';

  @override
  String get importFileStep => 'ಹಂತ 2. ನೀವು ತುಂಬಿದ ಫೈಲ್ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get importYear => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ';

  @override
  String get importCheck => 'ಫೈಲ್ ಪರಿಶೀಲಿಸಿ';

  @override
  String get importNothingSaved => 'ಇನ್ನೂ ಏನೂ ಉಳಿಸಿಲ್ಲ.';

  @override
  String importFileNothingSaved(String file) {
    return '$file · ಇನ್ನೂ ಏನೂ ಉಳಿಸಿಲ್ಲ.';
  }

  @override
  String get importCheckingTitle => 'ಫೈಲ್ ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get importAddingStudentsTitle => 'ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು ಸೇರಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get importAddingStaffTitle => 'ಸಿಬ್ಬಂದಿಯನ್ನು ಸೇರಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get importWaiting => 'ಆರಂಭವಾಗಲು ಕಾಯುತ್ತಿದೆ.';

  @override
  String importReading(int done, int total) {
    return '$total ರಲ್ಲಿ $done ಸಾಲುಗಳು ಮುಗಿದಿವೆ';
  }

  @override
  String get importCheckLeave => 'ಫೈಲ್ ಪರಿಶೀಲಿಸುವಾಗ ಏನೂ ಉಳಿಸುವುದಿಲ್ಲ. ಪರಿಶೀಲನೆಯ ಫಲಿತಾಂಶ ನೋಡಲು ಇಲ್ಲೇ ಇರಿ.';

  @override
  String get importStudentsLeave =>
      'ನೀವು ಈ ಪರದೆಯಿಂದ ಹೊರಗೆ ಹೋಗಬಹುದು. ಅಪ್‌ಲೋಡ್ ಮುಂದುವರಿಯುತ್ತದೆ, ಮತ್ತು ವಿದ್ಯಾರ್ಥಿಗಳು ಪಟ್ಟಿಯಲ್ಲಿ ಕಾಣಿಸುತ್ತಾರೆ.';

  @override
  String get importStaffLeave =>
      'ನೀವು ಈ ಪರದೆಯಿಂದ ಹೊರಗೆ ಹೋಗಬಹುದು. ಅಪ್‌ಲೋಡ್ ಮುಂದುವರಿಯುತ್ತದೆ, ಮತ್ತು ಸಿಬ್ಬಂದಿ ಪಟ್ಟಿಯಲ್ಲಿ ಕಾಣಿಸುತ್ತಾರೆ.';

  @override
  String get importCheckAgain => 'ಮತ್ತೆ ಪರಿಶೀಲಿಸಿ';

  @override
  String importAllReady(int ready) {
    String _temp0 = intl.Intl.pluralLogic(
      ready,
      locale: localeName,
      other: 'ಎಲ್ಲಾ $ready ಸಾಲುಗಳು ಸಿದ್ಧವಾಗಿವೆ',
      one: '$ready ಸಾಲು ಸಿದ್ಧವಾಗಿದೆ',
      zero: 'ಫೈಲ್‌ನಲ್ಲಿ ಸಾಲುಗಳಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String importSomeReady(int ready, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      ready,
      locale: localeName,
      other: '$ready ಸಾಲುಗಳು ಸಿದ್ಧವಾಗಿವೆ',
      one: '$ready ಸಾಲು ಸಿದ್ಧವಾಗಿದೆ',
      zero: 'ಯಾವ ಸಾಲೂ ಸಿದ್ಧವಿಲ್ಲ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes ರಲ್ಲಿ ತಪ್ಪುಗಳಿವೆ',
      one: '$mistakes ರಲ್ಲಿ ತಪ್ಪಿದೆ',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importMistakeColumn(int row, String column) {
    return 'ಸಾಲು $row · $column';
  }

  @override
  String importMistakeRow(int row) {
    return 'ಸಾಲು $row';
  }

  @override
  String importInYourFile(String value) {
    return 'ನಿಮ್ಮ ಫೈಲ್‌ನಲ್ಲಿ: $value';
  }

  @override
  String get importEmptyInFile => 'ನಿಮ್ಮ ಫೈಲ್‌ನಲ್ಲಿ: ಖಾಲಿ';

  @override
  String importHowToFix(String fix) {
    return 'ಸರಿಪಡಿಸುವುದು ಹೇಗೆ: $fix';
  }

  @override
  String importAddCorrect(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಸರಿಯಿರುವ $count ಸಾಲುಗಳನ್ನು ಸೇರಿಸಿ',
      one: 'ಸರಿಯಿರುವ $count ಸಾಲು ಸೇರಿಸಿ',
    );
    return '$_temp0';
  }

  @override
  String importAddStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು ಸೇರಿಸಿ',
      one: '$count ವಿದ್ಯಾರ್ಥಿಯನ್ನು ಸೇರಿಸಿ',
    );
    return '$_temp0';
  }

  @override
  String importAddStaff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಸಿಬ್ಬಂದಿಯನ್ನು ಸೇರಿಸಿ',
      one: '$count ಸಿಬ್ಬಂದಿಯನ್ನು ಸೇರಿಸಿ',
    );
    return '$_temp0';
  }

  @override
  String get importChooseCorrected => 'ಸರಿಪಡಿಸಿದ ಫೈಲ್ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get importChooseAnother => 'ಬೇರೆ ಫೈಲ್ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get importDoneTitle => 'ಅಪ್‌ಲೋಡ್ ಮುಗಿದಿದೆ';

  @override
  String importStudentsDone(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು ಸೇರಿಸಲಾಗಿದೆ',
      one: '$imported ವಿದ್ಯಾರ್ಥಿಯನ್ನು ಸೇರಿಸಲಾಗಿದೆ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped ಸಾಲುಗಳನ್ನು ಬಿಡಲಾಗಿದೆ',
      one: '$skipped ಸಾಲು ಬಿಡಲಾಗಿದೆ',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importStaffDone(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported ಸಿಬ್ಬಂದಿಯನ್ನು ಸೇರಿಸಲಾಗಿದೆ',
      one: '$imported ಸಿಬ್ಬಂದಿಯನ್ನು ಸೇರಿಸಲಾಗಿದೆ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped ಸಾಲುಗಳನ್ನು ಬಿಡಲಾಗಿದೆ',
      one: '$skipped ಸಾಲು ಬಿಡಲಾಗಿದೆ',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get importOverCapacity => 'ಕೆಲವು ವಿಭಾಗಗಳಲ್ಲಿ ಈಗ ಸಾಮರ್ಥ್ಯಕ್ಕಿಂತ ಹೆಚ್ಚು ವಿದ್ಯಾರ್ಥಿಗಳಿದ್ದಾರೆ.';

  @override
  String importRowErrorsMore(int shown, int total) {
    return 'ತಪ್ಪಿರುವ $total ಸಾಲುಗಳಲ್ಲಿ ಮೊದಲ $shown ತೋರಿಸಲಾಗುತ್ತಿದೆ.';
  }

  @override
  String get importDoneAction => 'ಆಯಿತು';

  @override
  String get importCheckFailedTitle => 'ಫೈಲ್ ಪರಿಶೀಲಿಸಲಾಗಲಿಲ್ಲ';

  @override
  String get importFailedTitle => 'ಅಪ್‌ಲೋಡ್ ನಡೆಸಲಾಗಲಿಲ್ಲ';

  @override
  String get importStoppedTitle => 'ಅಪ್‌ಲೋಡ್ ಅರ್ಧದಲ್ಲೇ ನಿಂತಿದೆ';

  @override
  String importStudentsStopped(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು ಸೇರಿಸಲಾಗಿದೆ',
      one: '$imported ವಿದ್ಯಾರ್ಥಿಯನ್ನು ಸೇರಿಸಲಾಗಿದೆ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped ಸಾಲುಗಳನ್ನು ಬಿಡಲಾಗಿದೆ',
      one: '$skipped ಸಾಲು ಬಿಡಲಾಗಿದೆ',
    );
    return 'ನಿಲ್ಲುವ ಮೊದಲು $_temp0 ಮತ್ತು $_temp1. ಫೈಲ್‌ನಲ್ಲಿ ಸೇರದ ಸಾಲುಗಳನ್ನು ಮಾತ್ರ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ.';
  }

  @override
  String importStaffStopped(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported ಸಿಬ್ಬಂದಿಯನ್ನು ಸೇರಿಸಲಾಗಿದೆ',
      one: '$imported ಸಿಬ್ಬಂದಿಯನ್ನು ಸೇರಿಸಲಾಗಿದೆ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped ಸಾಲುಗಳನ್ನು ಬಿಡಲಾಗಿದೆ',
      one: '$skipped ಸಾಲು ಬಿಡಲಾಗಿದೆ',
    );
    return 'ನಿಲ್ಲುವ ಮೊದಲು $_temp0 ಮತ್ತು $_temp1. ಫೈಲ್‌ನಲ್ಲಿ ಸೇರದ ಸಾಲುಗಳನ್ನು ಮಾತ್ರ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ.';
  }

  @override
  String get errorImportSampleNotSaved => 'ಮಾದರಿ ಫೈಲ್ ಈ ಫೋನ್‌ನಲ್ಲಿ ಉಳಿಸಲಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorImportHeaderInvalid =>
      'ಫೈಲ್‌ನ ಮೊದಲ ಸಾಲಿನಲ್ಲಿ ಮಾದರಿಯ ಕಾಲಂ ಹೆಸರುಗಳಿಲ್ಲ. ಆ ಸಾಲನ್ನು ಹಾಗೆಯೇ ಇಟ್ಟು, ಫೈಲ್ ಮತ್ತೆ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorImportTooLarge =>
      'ಫೈಲ್‌ನಲ್ಲಿ 5,000 ಕ್ಕಿಂತ ಹೆಚ್ಚು ಸಾಲುಗಳಿವೆ. ಅದನ್ನು ಭಾಗಗಳಾಗಿ ಮಾಡಿ ಒಂದರ ನಂತರ ಒಂದು ಅಪ್‌ಲೋಡ್ ಮಾಡಿ.';

  @override
  String get errorImportUnreadable => 'ಫೈಲ್ ಓದಲಾಗಲಿಲ್ಲ. ಅದನ್ನು UTF-8 ನಲ್ಲಿ CSV ಫೈಲ್ ಆಗಿ ಉಳಿಸಿ ಮತ್ತೆ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorImportFailed => 'ನಮ್ಮ ಕಡೆಯಿಂದ ಏನೋ ತಪ್ಪಾಗಿದೆ, ಯಾವುದೂ ಉಳಿದಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorImportFileNotReady => 'ಫೈಲ್ ಸಿದ್ಧವಾಗಿಲ್ಲ. ಮತ್ತೆ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorImportAlreadyRunning =>
      'ಈ ಶಾಲೆಯ ಇನ್ನೊಂದು ಅಪ್‌ಲೋಡ್ ಇನ್ನೂ ನಡೆಯುತ್ತಿದೆ. ಅದು ಮುಗಿದ ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorImportNotFound => 'ನೀವು ಆಯ್ಕೆ ಮಾಡಿದ್ದು ಸಿಗಲಿಲ್ಲ. ಹಿಂದೆ ಹೋಗಿ ಮತ್ತೆ ಆರಂಭಿಸಿ.';

  @override
  String get starSilver => 'ಬೆಳ್ಳಿ';

  @override
  String get starGold => 'ಚಿನ್ನ';

  @override
  String get starPlatinum => 'ಪ್ಲಾಟಿನಂ';

  @override
  String get achievementsTitle => 'ಸ್ಟಾರ್‌ಗಳು';

  @override
  String achievementsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಸ್ಟಾರ್‌ಗಳು',
      one: '$count ಸ್ಟಾರ್',
      zero: 'ಇನ್ನೂ ಸ್ಟಾರ್‌ಗಳಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String get achievementsGiveTitle => 'ಸ್ಟಾರ್ ನೀಡಿ';

  @override
  String get achievementsDescription => 'ವಿದ್ಯಾರ್ಥಿ ಇದನ್ನು ಏಕೆ ಗಳಿಸಿದರು';

  @override
  String get achievementsGive => 'ಸ್ಟಾರ್ ನೀಡಿ';

  @override
  String get achievementsRemove => 'ಹಿಂಪಡೆಯಿರಿ';

  @override
  String get achievementsRemoveTitle => 'ಈ ಸ್ಟಾರ್ ಹಿಂಪಡೆಯುವುದೇ?';

  @override
  String get achievementsRemoveMessage => 'ಸ್ಟಾರ್ ವಿದ್ಯಾರ್ಥಿಯ ಪಟ್ಟಿ ಮತ್ತು ಎಣಿಕೆಯಿಂದ ಹೋಗುತ್ತದೆ.';

  @override
  String get errorNotAssigned => 'ಈ ವಿದ್ಯಾರ್ಥಿ ನಿಮ್ಮ ಯಾವ ವಿಭಾಗದಲ್ಲೂ ಇಲ್ಲ.';

  @override
  String get errorAchievementNotFound => 'ವಿದ್ಯಾರ್ಥಿ ಅಥವಾ ಸ್ಟಾರ್ ಸಿಗಲಿಲ್ಲ. ವಿದ್ಯಾರ್ಥಿಯನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿರಬಹುದು.';

  @override
  String get errorImportRunGone =>
      'ಈ ಅಪ್‌ಲೋಡ್ ಇನ್ನು ಲಭ್ಯವಿಲ್ಲ. ಅಪ್‌ಲೋಡ್‌ಗಳನ್ನು 7 ದಿನ ಇಡಲಾಗುತ್ತದೆ. ಏನು ಸೇರಿದೆ ಎಂದು ಪಟ್ಟಿಯಲ್ಲಿ ಪರಿಶೀಲಿಸಿ.';

  @override
  String get attendanceTitle => 'ಹಾಜರಾತಿ';

  @override
  String get attendanceDate => 'ದಿನಾಂಕ';

  @override
  String get attendanceNoSectionsTitle => 'ಹಾಜರಾತಿ ಹಾಕಲು ಇನ್ನೂ ತರಗತಿಗಳಿಲ್ಲ';

  @override
  String get attendanceNoSectionsMessage =>
      '\"ಶಾಲೆಯ ಸೆಟಪ್\" ನಲ್ಲಿ ತರಗತಿಗಳು ಮತ್ತು ವಿಭಾಗಗಳನ್ನು ಸೇರಿಸಿ. ಅವುಗಳ ವಿದ್ಯಾರ್ಥಿಗಳು ಹಾಜರಾತಿ ಹಾಕಲು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತಾರೆ.';

  @override
  String get attendancePickTitle => 'ತರಗತಿ ಮತ್ತು ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get attendancePickMessage => 'ನೀವು ಹಾಜರಾತಿ ಹಾಕಲು ವಿಭಾಗದ ವಿದ್ಯಾರ್ಥಿಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತಾರೆ.';

  @override
  String get attendanceNoStudentsTitle => 'ಈ ದಿನ ವಿದ್ಯಾರ್ಥಿಗಳಿಲ್ಲ';

  @override
  String get attendanceNoStudentsMessage => 'ಈ ದಿನ ಈ ವಿಭಾಗದಲ್ಲಿ ಯಾವ ವಿದ್ಯಾರ್ಥಿಯೂ ಇಲ್ಲ.';

  @override
  String attendanceSummaryTitle(int present, int total) {
    return '$total ರಲ್ಲಿ $present ಹಾಜರು';
  }

  @override
  String get attendanceSummaryRing => 'ಹಾಜರು';

  @override
  String attendanceMarkCount(String mark, int count) {
    return '$mark: $count';
  }

  @override
  String get attendanceMarkPresent => 'ಹಾಜರು';

  @override
  String get attendanceMarkPresentShort => 'ಹಾ';

  @override
  String get attendanceMarkAbsent => 'ಗೈರು';

  @override
  String get attendanceMarkAbsentShort => 'ಗೈ';

  @override
  String get attendanceMarkLate => 'ತಡ';

  @override
  String get attendanceMarkLateShort => 'ತ';

  @override
  String get attendanceMarkHalfDay => 'ಅರ್ಧ ದಿನ';

  @override
  String get attendanceMarkHalfDayShort => 'ಅದಿ';

  @override
  String get attendanceMarkLeave => 'ರಜೆ';

  @override
  String get attendanceMarkLeaveShort => 'ರ';

  @override
  String get attendanceSubmit => 'ಹಾಜರಾತಿ ದೃಢೀಕರಿಸಿ ಸಲ್ಲಿಸಿ';

  @override
  String get attendanceSaveCorrections => 'ತಿದ್ದುಪಡಿ ಉಳಿಸಿ';

  @override
  String get attendanceVoid => 'ಈ ಹಾಜರಾತಿ ರದ್ದುಮಾಡಿ';

  @override
  String attendanceTakenBy(String name, String time) {
    return '$name ಅವರು $time ರಂದು ತೆಗೆದುಕೊಂಡಿದ್ದಾರೆ';
  }

  @override
  String attendanceHoliday(String title) {
    return 'ರಜಾ ದಿನ: $title';
  }

  @override
  String get attendanceHolidayUntitled => 'ರಜಾ ದಿನ';

  @override
  String get attendanceViewOnly => 'ನಿಮ್ಮ ಸ್ವಂತ ಸಂಸ್ಥೆಯಲ್ಲಿ ಮಾತ್ರ ನೀವು ಹಾಜರಾತಿ ಹಾಕಬಹುದು.';

  @override
  String get attendanceClosed => 'ಈ ದಿನಕ್ಕೆ ಹಾಜರಾತಿ ತೆಗೆದುಕೊಳ್ಳಲಾಗದು. ಅದು ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ಹೊರಗಿರಬಹುದು.';

  @override
  String attendanceSubmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳ ಹಾಜರಾತಿ ಸಲ್ಲಿಸಲಾಗಿದೆ',
      one: '$count ವಿದ್ಯಾರ್ಥಿಯ ಹಾಜರಾತಿ ಸಲ್ಲಿಸಲಾಗಿದೆ',
      zero: 'ಹಾಜರಾತಿ ಸಲ್ಲಿಸಲಾಗಿದೆ',
    );
    return '$_temp0';
  }

  @override
  String get attendanceCorrected => 'ಹಾಜರಾತಿ ತಿದ್ದಲಾಗಿದೆ';

  @override
  String get attendanceVoided => 'ಹಾಜರಾತಿ ರದ್ದಾಗಿದೆ. ಆ ದಿನಕ್ಕೆ ಮತ್ತೆ ಹಾಕಬಹುದು.';

  @override
  String get attendanceVoidTitle => 'ಈ ಹಾಜರಾತಿ ರದ್ದುಮಾಡುವುದೇ?';

  @override
  String get attendanceVoidMessage =>
      'ನಂತರ ಆ ದಿನಕ್ಕೆ ಮತ್ತೆ ಹಾಜರಾತಿ ಹಾಕಬಹುದು. ಗೈರಿನ ಬಗ್ಗೆ ತಿಳಿಸಲಾದ ಪೋಷಕರಿಗೆ ಆ ಅಲರ್ಟ್ ಉಳಿಯುತ್ತದೆ.';

  @override
  String get attendanceVoidReason => 'ಕಾರಣ (ಕನಿಷ್ಠ 5 ಅಕ್ಷರಗಳು)';

  @override
  String get attendanceVoidReasonShort => 'ಕನಿಷ್ಠ 5 ಅಕ್ಷರಗಳು.';

  @override
  String get attendanceVoidConfirm => 'ಹಾಜರಾತಿ ರದ್ದುಮಾಡಿ';

  @override
  String get errorAttendanceNotFound => 'ಈ ವಿಭಾಗ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ಮುಚ್ಚಿರಬಹುದು.';

  @override
  String get errorAttendanceNotAssigned => 'ನಿಮ್ಮ ಸ್ವಂತ ಸಂಸ್ಥೆಯಲ್ಲಿ ಮಾತ್ರ ನೀವು ಹಾಜರಾತಿ ಹಾಕಬಹುದು.';

  @override
  String get errorAttendanceNoYear => 'ಇನ್ನೂ ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ನಿಗದಿಯಾಗಿಲ್ಲ, ಹಾಗಾಗಿ ಹಾಜರಾತಿ ತೆಗೆದುಕೊಳ್ಳಲಾಗದು.';

  @override
  String get errorAttendanceFuture => 'ಈ ದಿನ ಇನ್ನೂ ಬಂದಿಲ್ಲ, ಹಾಗಾಗಿ ಹಾಜರಾತಿ ಹಾಕಲಾಗದು.';

  @override
  String get errorAttendanceOutsideYear => 'ಈ ದಿನ ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ಹೊರಗಿದೆ.';

  @override
  String get errorAttendanceHoliday => 'ಈ ದಿನ ಈ ತರಗತಿಗೆ ರಜೆ, ಹಾಗಾಗಿ ಹಾಜರಾತಿ ಹಾಕಲಾಗದು.';

  @override
  String get errorAttendanceTaken => 'ಈ ನಡುವೆ ಈ ದಿನದ ಹಾಜರಾತಿ ತೆಗೆದುಕೊಳ್ಳಲಾಗಿದೆ. ಅದನ್ನು ತೋರಿಸಲಾಗಿದೆ.';

  @override
  String get errorAttendanceRosterChanged =>
      'ಈ ನಡುವೆ ಒಬ್ಬ ವಿದ್ಯಾರ್ಥಿ ವಿಭಾಗಕ್ಕೆ ಸೇರಿದ್ದಾರೆ ಅಥವಾ ಬಿಟ್ಟಿದ್ದಾರೆ. ಪಟ್ಟಿಯನ್ನು ಮತ್ತೆ ಲೋಡ್ ಮಾಡಲಾಗಿದೆ: ಗುರುತುಗಳನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಸಲ್ಲಿಸಿ.';

  @override
  String get errorAttendanceNotInSection => 'ಒಬ್ಬ ವಿದ್ಯಾರ್ಥಿ ಇನ್ನು ಈ ವಿಭಾಗದಲ್ಲಿಲ್ಲ. ಪಟ್ಟಿಯನ್ನು ಮತ್ತೆ ಲೋಡ್ ಮಾಡಲಾಗಿದೆ.';

  @override
  String get errorAttendanceVersion =>
      'ಈ ನಡುವೆ ಬೇರೆಯವರು ಈ ಹಾಜರಾತಿ ಬದಲಿಸಿದ್ದಾರೆ. ಇತ್ತೀಚಿನದನ್ನು ತೋರಿಸಲಾಗಿದೆ: ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ತಿದ್ದಿ.';

  @override
  String get errorAttendanceVoided => 'ಈ ನಡುವೆ ಈ ಹಾಜರಾತಿ ರದ್ದಾಗಿದೆ. ಆ ದಿನ ಈಗ ಇರುವಂತೆ ತೋರಿಸಲಾಗಿದೆ.';

  @override
  String get errorAttendanceOlderYear => 'ಹಿಂದಿನ ವರ್ಷದ ಹಾಜರಾತಿಯನ್ನು ಮಾಲೀಕರು ಅಥವಾ ಅಡ್ಮಿನ್ ಮಾತ್ರ ತಿದ್ದಬಹುದು.';

  @override
  String errorStudentMoveAttendanceTaken(String date) {
    return '$date ರಂದು ಈ ವಿದ್ಯಾರ್ಥಿ ಸೇರಿದಂತೆ ಹಳೆಯ ವಿಭಾಗದ ಹಾಜರಾತಿ ತೆಗೆದುಕೊಳ್ಳಲಾಗಿದೆ. ನಂತರದ ದಿನ ಆಯ್ಕೆ ಮಾಡಿ, ಅಥವಾ ಆ ಹಾಜರಾತಿ ರದ್ದುಮಾಡಿ ಮತ್ತೆ ತೆಗೆದುಕೊಳ್ಳಿ.';
  }

  @override
  String get errorStudentMoveAttendanceTakenNoDay =>
      'ಈ ವಿದ್ಯಾರ್ಥಿ ಸೇರಿದಂತೆ ಹಳೆಯ ವಿಭಾಗದ ಹಾಜರಾತಿ ಈಗಾಗಲೇ ತೆಗೆದುಕೊಳ್ಳಲಾಗಿದೆ. ನಂತರದ ದಿನ ಆಯ್ಕೆ ಮಾಡಿ, ಅಥವಾ ಆ ಹಾಜರಾತಿ ರದ್ದುಮಾಡಿ ಮತ್ತೆ ತೆಗೆದುಕೊಳ್ಳಿ.';

  @override
  String get attendanceCalendarPartial => 'ಭಾಗಶಃ ಹಾಜರು';

  @override
  String get attendanceCalendarHolidayShort => 'ರದಿ';

  @override
  String get attendanceCalendarNotMarked => 'ಗುರುತಿಸಿಲ್ಲ';

  @override
  String get attendanceCalendarNotEnrolled => 'ದಾಖಲಾಗಿಲ್ಲ';

  @override
  String get attendanceCalendarWeeklyOff => 'ವಾರದ ರಜೆ';

  @override
  String attendanceCalendarLegend(String status, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ದಿನಗಳು',
      one: '$days ದಿನ',
    );
    return '$status: $_temp0';
  }

  @override
  String attendanceCalendarDay(String date, String status) {
    return '$date, $status';
  }

  @override
  String get attendanceCalendarMonthRate => 'ಈ ತಿಂಗಳು';

  @override
  String get attendanceCalendarYearRate => 'ಈ ವರ್ಷ ಇಲ್ಲಿಯವರೆಗೆ';

  @override
  String get attendanceCalendarNoRate => 'ಇನ್ನೂ ಯಾವ ದಿನವೂ ಗುರುತಿಸಿಲ್ಲ';

  @override
  String attendanceCalendarRate(String percent) {
    return '$percent%';
  }

  @override
  String get attendanceCalendarNoChildTitle => 'ತೋರಿಸಲು ಮಗು ಇಲ್ಲ';

  @override
  String get attendanceCalendarNoChildMessage => 'ನಿಮಗೆ ಜೋಡಿಸಲಾದ ಮಗು, ಅವರ ಹಾಜರಾತಿಯೊಂದಿಗೆ, ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತದೆ.';

  @override
  String get attendanceDayTitle => 'ದಿನ';

  @override
  String get attendanceDayMarkedBy => 'ಹಾಜರಾತಿ ಹಾಕಿದವರು';

  @override
  String get attendanceDayMarkedAt => 'ಹಾಜರಾತಿ ಹಾಕಿದ್ದು';

  @override
  String get attendanceDayCorrectedAt => 'ಕೊನೆಯ ತಿದ್ದುಪಡಿ';

  @override
  String get attendanceDaySection => 'ವಿಭಾಗ';

  @override
  String get attendanceDayNoRegister => 'ಈ ದಿನ ಹಾಜರಾತಿ ತೆಗೆದುಕೊಂಡಿಲ್ಲ.';

  @override
  String get attendanceDayCorrect => 'ಈ ಹಾಜರಾತಿ ತಿದ್ದಿ';

  @override
  String get errorAttendanceCalendarOutsideYear => 'ಈ ತಿಂಗಳನ್ನು ಯಾವ ಶೈಕ್ಷಣಿಕ ವರ್ಷವೂ ಒಳಗೊಂಡಿಲ್ಲ.';

  @override
  String get errorAttendanceCalendarNotAssigned =>
      'ನೀವು ತರಗತಿ ಶಿಕ್ಷಕರಾಗಿರುವ ಅಥವಾ ಪಾಠ ಮಾಡುವ ವಿಭಾಗಗಳ ವಿದ್ಯಾರ್ಥಿಗಳ ಹಾಜರಾತಿ ನೋಡಬಹುದು.';

  @override
  String get errorAttendanceCalendarNotFound => 'ಈ ವಿದ್ಯಾರ್ಥಿ ಸಿಗಲಿಲ್ಲ.';

  @override
  String get diaryTitle => 'ಡೈರಿ';

  @override
  String get diaryDate => 'ದಿನಾಂಕ';

  @override
  String get diarySubject => 'ವಿಷಯ';

  @override
  String get diaryDescription => 'ವಿವರಣೆ';

  @override
  String diaryBy(String teacher) {
    return 'ಬರೆದವರು: $teacher';
  }

  @override
  String get diaryAdd => 'ನಮೂದು ಸೇರಿಸಿ';

  @override
  String get diaryAddTitle => 'ಡೈರಿ ನಮೂದು ಸೇರಿಸಿ';

  @override
  String get diaryEditTitle => 'ಡೈರಿ ನಮೂದು ತಿದ್ದಿ';

  @override
  String get diarySave => 'ಉಳಿಸಿ';

  @override
  String get diarySaved => 'ಡೈರಿ ನಮೂದು ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get diaryEdit => 'ನಮೂದು ತಿದ್ದಿ';

  @override
  String get diaryDelete => 'ನಮೂದು ಅಳಿಸಿ';

  @override
  String get diaryDeleteTitle => 'ಈ ನಮೂದು ಅಳಿಸುವುದೇ?';

  @override
  String get diaryDeleteMessage => 'ನಮೂದು ವಿಭಾಗದ ಡೈರಿಯಿಂದ ಹೋಗುತ್ತದೆ, ಮತ್ತು ಪೋಷಕರಿಗೆ ಇನ್ನು ಕಾಣುವುದಿಲ್ಲ.';

  @override
  String get diaryDeleteConfirm => 'ಅಳಿಸಿ';

  @override
  String get diaryDeleted => 'ಡೈರಿ ನಮೂದು ಅಳಿಸಲಾಗಿದೆ';

  @override
  String get diaryChooseSectionTitle => 'ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get diaryChooseSectionMessage => 'ಡೈರಿ ಓದಲು ತರಗತಿ ಮತ್ತು ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get diaryEmptyTitle => 'ಡೈರಿ ನಮೂದುಗಳಿಲ್ಲ';

  @override
  String get diaryEmptyMessage => 'ಈ ದಿನ ಡೈರಿಯಲ್ಲಿ ಏನೂ ಬರೆದಿಲ್ಲ.';

  @override
  String get diaryNoSectionsTitle => 'ಇನ್ನೂ ತರಗತಿಗಳಿಲ್ಲ';

  @override
  String get diaryNoSectionsMessage =>
      '\"ಶಾಲೆಯ ಸೆಟಪ್\" ನಲ್ಲಿ ತರಗತಿಗಳು ಮತ್ತು ವಿಭಾಗಗಳನ್ನು ಸೇರಿಸಿ. ಅವುಗಳ ಡೈರಿ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತದೆ.';

  @override
  String get diaryNoSubjects =>
      'ಈ ವಿಭಾಗದಲ್ಲಿ ನೀವು ಬರೆಯಬಹುದಾದ ಯಾವ ವಿಷಯವೂ ತೆರೆದಿಲ್ಲ, ಹಾಗಾಗಿ ಡೈರಿ ಬರೆಯಲು ಏನೂ ಇಲ್ಲ. ಈ ವಿಭಾಗದ ವಿಷಯಗಳನ್ನು ಪರಿಶೀಲಿಸಲು ಶಾಲೆಯನ್ನು ಕೇಳಿ.';

  @override
  String get diaryNoChildMessage => 'ನಿಮಗೆ ಜೋಡಿಸಲಾದ ಮಗು, ಅವರ ಡೈರಿಯೊಂದಿಗೆ, ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತದೆ.';

  @override
  String get errorDiaryNotAssigned => 'ನೀವು ತರಗತಿ ಶಿಕ್ಷಕರಾಗಿರುವ ಅಥವಾ ಪಾಠ ಮಾಡುವ ವಿಭಾಗದ ಡೈರಿ ಓದಬಹುದು.';

  @override
  String get errorDiaryNotAssignedAdd =>
      'ವಿಭಾಗದಲ್ಲಿ ನೀವು ಬೋಧಿಸುವ ವಿಷಯಕ್ಕೆ, ಅಥವಾ ನೀವು ತರಗತಿ ಶಿಕ್ಷಕರಾಗಿರುವ ವಿಭಾಗದ ಯಾವುದೇ ವಿಷಯಕ್ಕೆ ಡೈರಿ ಬರೆಯಬಹುದು.';

  @override
  String get errorDiaryNotAssignedChange => 'ಈ ನಮೂದು ಬರೆದ ಶಿಕ್ಷಕರು, ಮಾಲೀಕರು ಅಥವಾ ಅಡ್ಮಿನ್ ಮಾತ್ರ ಬದಲಿಸಬಹುದು.';

  @override
  String get errorDiaryNoYear => 'ಇನ್ನೂ ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ನಿಗದಿಯಾಗಿಲ್ಲ, ಹಾಗಾಗಿ ಡೈರಿ ಇಲ್ಲ.';

  @override
  String get errorDiaryNotFound => 'ಡೈರಿ ಸಿಗಲಿಲ್ಲ. ವಿಭಾಗ ಮುಚ್ಚಿರಬಹುದು, ಅಥವಾ ಮಗು ಇನ್ನು ನಿಮಗೆ ಜೋಡಣೆಯಲ್ಲಿಲ್ಲ.';

  @override
  String get errorDiaryEntryGone => 'ಈ ನಮೂದು ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ಅಳಿಸಿರಬಹುದು.';

  @override
  String get errorDiaryFuture => 'ಈ ದಿನಾಂಕ ಇನ್ನೂ ಬಂದಿಲ್ಲ.';

  @override
  String get errorDiaryTooOld => 'ನಮೂದು ಗರಿಷ್ಠ 7 ದಿನ ಹಿಂದಿನ ದಿನಾಂಕದ್ದಾಗಿರಬಹುದು.';

  @override
  String get errorDiaryOutsideYear => 'ಈ ದಿನಾಂಕ ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ಹೊರಗಿದೆ.';

  @override
  String get eventAdd => 'ಕಾರ್ಯಕ್ರಮ ಸೇರಿಸಿ';

  @override
  String get eventAddTitle => 'ಕಾರ್ಯಕ್ರಮ ಸೇರಿಸಿ';

  @override
  String get eventEditTitle => 'ಕಾರ್ಯಕ್ರಮ ತಿದ್ದಿ';

  @override
  String get eventEdit => 'ಕಾರ್ಯಕ್ರಮ ತಿದ್ದಿ';

  @override
  String get eventDelete => 'ಕಾರ್ಯಕ್ರಮ ಅಳಿಸಿ';

  @override
  String get eventDeleteTitle => 'ಈ ಕಾರ್ಯಕ್ರಮ ಅಳಿಸುವುದೇ?';

  @override
  String get eventDeleteMessage =>
      'ತಿಳಿಸಲಾದ ಎಲ್ಲರ ಕ್ಯಾಲೆಂಡರ್‌ನಿಂದ ಅದು ಹೋಗುತ್ತದೆ, ಮತ್ತು ರಜೆ ಇನ್ನು ಹಾಜರಾತಿ ತಡೆಯುವುದಿಲ್ಲ.';

  @override
  String get eventDeleteConfirm => 'ಅಳಿಸಿ';

  @override
  String get eventDeleted => 'ಕಾರ್ಯಕ್ರಮ ಅಳಿಸಲಾಗಿದೆ';

  @override
  String get eventSave => 'ಉಳಿಸಿ';

  @override
  String get eventScopeChange => 'ಯಾರಿಗೆ ಸೇರಿದ್ದು ಎಂಬುದನ್ನು ಬದಲಿಸಿ';

  @override
  String get eventScopeTitle => 'ಈ ಕಾರ್ಯಕ್ರಮ ಯಾರಿಗೆ ಸೇರಿದ್ದು?';

  @override
  String get eventScopeReload => 'ಕಾರ್ಯಕ್ರಮವನ್ನು ಮತ್ತೆ ಲೋಡ್ ಮಾಡಿ';

  @override
  String get eventSaved => 'ಕಾರ್ಯಕ್ರಮ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get eventFieldTitle => 'ಶೀರ್ಷಿಕೆ';

  @override
  String get eventFieldDuration => 'ಅವಧಿ';

  @override
  String get eventFieldDurationHint => 'ಉದಾಹರಣೆಗೆ, 3 ದಿನಗಳ ರಜೆ';

  @override
  String get eventFieldStart => 'ಆರಂಭ';

  @override
  String get eventFieldEnd => 'ಮುಕ್ತಾಯ';

  @override
  String get eventFieldDescription => 'ವಿವರಣೆ';

  @override
  String get eventFieldVenue => 'ಸ್ಥಳ';

  @override
  String get eventFieldPicture => 'ಚಿತ್ರ';

  @override
  String get eventPictureOwn => 'ಅಥವಾ ನಿಮ್ಮದೇ ಚಿತ್ರ ಬಳಸಿ';

  @override
  String get eventPictureChooseInstitution => 'ನಿಮ್ಮದೇ ಚಿತ್ರ ಸೇರಿಸಲು ಮೊದಲು ಸಂಸ್ಥೆಯನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get eventPictureLabel => 'ಕಾರ್ಯಕ್ರಮದ ಚಿತ್ರ';

  @override
  String get eventUploadingWait => 'ಚಿತ್ರ ಕಳುಹಿಸುವುದು ಮುಗಿಯುವವರೆಗೆ ಕಾಯಿರಿ.';

  @override
  String get eventFieldInstitution => 'ಸಂಸ್ಥೆ';

  @override
  String get eventPictureNone => 'ಯಾವುದೂ ಇಲ್ಲ';

  @override
  String get eventPictureAssembly => 'ಸಭೆ';

  @override
  String get eventPictureCelebration => 'ಸಂಭ್ರಮ';

  @override
  String get eventPictureCultural => 'ಸಾಂಸ್ಕೃತಿಕ';

  @override
  String get eventPictureExam => 'ಪರೀಕ್ಷೆ';

  @override
  String get eventPictureFestival => 'ಹಬ್ಬ';

  @override
  String get eventPictureHoliday => 'ರಜೆ';

  @override
  String get eventPictureMeeting => 'ಸಭೆ ಮತ್ತು ಚರ್ಚೆ';

  @override
  String get eventPictureScience => 'ವಿಜ್ಞಾನ';

  @override
  String get eventPictureSports => 'ಕ್ರೀಡೆ';

  @override
  String get eventPictureTrip => 'ಪ್ರವಾಸ';

  @override
  String get eventIsHoliday => 'ಇದು ರಜೆ';

  @override
  String get eventIsHolidayHelper => 'ರಜೆ ಒಳಗೊಳ್ಳುವ ತರಗತಿಗಳಿಗೆ ಆ ದಿನಗಳಲ್ಲಿ ಹಾಜರಾತಿ ಹಾಕಲಾಗದು.';

  @override
  String get eventHolidayClassesHelper => 'ಎಲ್ಲಾ ತರಗತಿಗಳಿಗಾದರೆ ಯಾವುದನ್ನೂ ಗುರುತಿಸಬೇಡಿ.';

  @override
  String get errorEventPictureInstitution =>
      'ಈ ಕಾರ್ಯಕ್ರಮದ ಚಿತ್ರ ಬೇರೆ ಸಂಸ್ಥೆಗೆ ಸೇರಿದೆ. ಮೊದಲು ಚಿತ್ರ ಬದಲಿಸಿ ಅಥವಾ ತೆಗೆಯಿರಿ.';

  @override
  String get errorEventEndBeforeStart => 'ಮುಕ್ತಾಯ ಆರಂಭಕ್ಕಿಂತ ಮೊದಲು ಇರಲಾಗದು.';

  @override
  String get errorEventHolidayWho => 'ರಜೆ ಯಾರಿಗೆ ಎಂದು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorEventScopeNotAllowed =>
      'ಇಡೀ ಸೊಸೈಟಿಯ ಕಾರ್ಯಕ್ರಮವನ್ನು ಮಾಲೀಕರು ಮಾತ್ರ ಸೇರಿಸಬಹುದು ಅಥವಾ ಬದಲಿಸಬಹುದು. ಅಡ್ಮಿನ್ ತಮ್ಮ ಸಂಸ್ಥೆಯ ಕಾರ್ಯಕ್ರಮಗಳನ್ನು ನಿರ್ವಹಿಸುತ್ತಾರೆ.';

  @override
  String get errorEventNoInstitutions => 'ಕಾರ್ಯಕ್ರಮ ಸೇರಿಸಲು ಯಾವ ಸಂಸ್ಥೆಯೂ ಇಲ್ಲ.';

  @override
  String get examResults => 'ಫಲಿತಾಂಶಗಳು';

  @override
  String get resultsTitle => 'ಪರೀಕ್ಷಾ ಫಲಿತಾಂಶಗಳು';

  @override
  String get resultsChooseTitle => 'ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get resultsChooseMessage =>
      'ಫಲಿತಾಂಶವನ್ನು ಒಮ್ಮೆಗೆ ಒಂದು ವಿಭಾಗಕ್ಕೆ ಪ್ರಕಟಿಸಲಾಗುತ್ತದೆ. ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು ನೋಡಲು ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get resultsEmptyTitle => 'ತೋರಿಸಲು ವಿದ್ಯಾರ್ಥಿಗಳಿಲ್ಲ';

  @override
  String get resultsEmptyMessage => 'ಪತ್ರಿಕೆಗಳ ದಿನಗಳಲ್ಲಿ ಈ ವಿಭಾಗದಲ್ಲಿ ಯಾವ ವಿದ್ಯಾರ್ಥಿಯೂ ಇಲ್ಲ.';

  @override
  String get studentMarksTitle => 'ಅಂಕ ತಿದ್ದಿ';

  @override
  String get studentMarksSave => 'ಅಂಕ ಉಳಿಸಿ';

  @override
  String get studentMarksEdit => 'ಅಂಕ ತಿದ್ದಿ';

  @override
  String get studentMarksLockedNote => 'ಪರಿಶೀಲಿಸಿ ಲಾಕ್ ಮಾಡಲಾಗಿದೆ, ಹಾಗಾಗಿ ಇದರ ಅಂಕಗಳನ್ನು ಇಲ್ಲಿ ಬದಲಿಸಲಾಗದು.';

  @override
  String get resultsNoPapersMessage => 'ಮೊದಲು ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿಯಲ್ಲಿ ಪತ್ರಿಕೆಗಳನ್ನು ಸೇರಿಸಿ, ನಂತರ ಫಲಿತಾಂಶಕ್ಕೆ ಬನ್ನಿ.';

  @override
  String resultsSummary(int passed, int total) {
    return '$total ರಲ್ಲಿ $passed ವಿದ್ಯಾರ್ಥಿಗಳು ಉತ್ತೀರ್ಣ';
  }

  @override
  String resultsAverage(String percentage) {
    return 'ತರಗತಿ ಸರಾಸರಿ: $percentage%';
  }

  @override
  String resultsStudentMarks(String obtained, String total, String percentage) {
    return 'ಅಂಕ: $obtained/$total, ಶೇಕಡಾ: $percentage%';
  }

  @override
  String get resultsNoMarks => 'ಇನ್ನೂ ಅಂಕಗಳಿಲ್ಲ';

  @override
  String get resultsPassed => 'ಉತ್ತೀರ್ಣ';

  @override
  String get resultsFailed => 'ಅನುತ್ತೀರ್ಣ';

  @override
  String resultsGrade(String grade) {
    return 'ಶ್ರೇಣಿ $grade';
  }

  @override
  String resultsPublishedOn(String date) {
    return '$date ರಂದು ಪ್ರಕಟಿಸಲಾಗಿದೆ';
  }

  @override
  String get resultsPublishedNote => 'ಈ ವಿಭಾಗದ ಪೋಷಕರು ತಮ್ಮ ಮಗುವಿನ ಫಲಿತಾಂಶ ನೋಡಬಹುದು.';

  @override
  String get resultsBlockerNoPapers =>
      'ಈ ಪರೀಕ್ಷೆಯಲ್ಲಿ ಈ ವಿಭಾಗಕ್ಕೆ ಪತ್ರಿಕೆ ಇಲ್ಲ. ಮೊದಲು ಪರೀಕ್ಷಾ ವೇಳಾಪಟ್ಟಿಯಲ್ಲಿ ಪತ್ರಿಕೆಗಳನ್ನು ಸೇರಿಸಿ.';

  @override
  String get resultsBlockerNoGradeBands =>
      'ಶಾಲೆಯಲ್ಲಿ ಶ್ರೇಣಿ ಪಟ್ಟಿಗಳಿಲ್ಲ, ಹಾಗಾಗಿ ಫಲಿತಾಂಶಕ್ಕೆ ಶ್ರೇಣಿ ಇರುವುದಿಲ್ಲ. \"ಶಾಲೆಯ ಸೆಟಪ್\" ನಲ್ಲಿ \"ಶ್ರೇಣಿ ಪಟ್ಟಿಗಳು\" ಅಡಿಯಲ್ಲಿ ಸೇರಿಸಿ.';

  @override
  String get resultsBlockerSheets => 'ಈ ಪತ್ರಿಕೆಗಳು ಇನ್ನೂ ಪರಿಶೀಲನೆಯಾಗಿಲ್ಲ:';

  @override
  String resultsBlockerPaper(String subject, String status) {
    return '$subject: $status';
  }

  @override
  String get resultsPublish => 'ಫಲಿತಾಂಶ ಪ್ರಕಟಿಸಿ';

  @override
  String get resultsPublishTitle => 'ಈ ಫಲಿತಾಂಶ ಪ್ರಕಟಿಸುವುದೇ?';

  @override
  String get resultsPublishMessage =>
      'ಅಂಕಗಳು ಈಗಿರುವಂತೆಯೇ ಸ್ಥಿರವಾಗುತ್ತವೆ, ಮತ್ತು ಈ ವಿಭಾಗದ ಪೋಷಕರಿಗೆ ತಿಳಿಸಲಾಗುತ್ತದೆ. ತಪ್ಪಿದ್ದರೆ ನಂತರ ಫಲಿತಾಂಶ ಹಿಂಪಡೆಯಬಹುದು.';

  @override
  String get resultsWithdraw => 'ಫಲಿತಾಂಶ ಹಿಂಪಡೆಯಿರಿ';

  @override
  String get resultsWithdrawTitle => 'ಈ ಫಲಿತಾಂಶ ಹಿಂಪಡೆಯುವುದೇ?';

  @override
  String get resultsWithdrawMessage =>
      'ಪೋಷಕರಿಗೆ ತಕ್ಷಣ ಕಾಣುವುದು ನಿಲ್ಲುತ್ತದೆ ಮತ್ತು ಅವರಿಗೆ ತಿಳಿಸುವುದಿಲ್ಲ. ಕಾರಣವನ್ನು ಆಡಿಟ್ ದಾಖಲೆಯಲ್ಲಿ ಇಡಲಾಗುತ್ತದೆ.';

  @override
  String get resultsWithdrawReason => 'ಕಾರಣ';

  @override
  String get resultsWithdrawTooShort => 'ಫಲಿತಾಂಶ ಏಕೆ ಹಿಂಪಡೆಯುತ್ತಿದ್ದೀರಿ ಎಂದು ತಿಳಿಸಿ.';

  @override
  String get resultsPublishedDone => 'ಫಲಿತಾಂಶ ಪ್ರಕಟಿಸಲಾಗಿದೆ';

  @override
  String get resultsWithdrawnDone => 'ಫಲಿತಾಂಶ ಹಿಂಪಡೆಯಲಾಗಿದೆ';

  @override
  String get errorResultsNotFound => 'ಈ ಪರೀಕ್ಷೆ ಅಥವಾ ವಿಭಾಗ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ತೆಗೆದಿರಬಹುದು.';

  @override
  String get errorResultsAlreadyPublished => 'ಈ ವಿಭಾಗದ ಫಲಿತಾಂಶ ಈಗಾಗಲೇ ಪ್ರಕಟವಾಗಿದೆ.';

  @override
  String get errorResultsNoPapers => 'ಈ ಪರೀಕ್ಷೆಯಲ್ಲಿ ಈ ವಿಭಾಗಕ್ಕೆ ಪತ್ರಿಕೆ ಇಲ್ಲ.';

  @override
  String get errorResultsSheetsNotLocked => 'ಕೆಲವು ಪತ್ರಿಕೆಗಳು ಇನ್ನೂ ಪರಿಶೀಲನೆಯಾಗಿಲ್ಲ, ಹಾಗಾಗಿ ಫಲಿತಾಂಶ ಪ್ರಕಟಿಸಲಾಗದು.';

  @override
  String get errorResultsNoGradeBands => 'ಶಾಲೆಯಲ್ಲಿ ಶ್ರೇಣಿ ಪಟ್ಟಿಗಳಿಲ್ಲ, ಹಾಗಾಗಿ ಫಲಿತಾಂಶ ಪ್ರಕಟಿಸಲಾಗದು.';

  @override
  String get errorResultsWithdrawn => 'ಈ ಫಲಿತಾಂಶವನ್ನು ಈಗಾಗಲೇ ಹಿಂಪಡೆಯಲಾಗಿದೆ.';

  @override
  String get studentResultsNotPublished => 'ಇನ್ನೂ ಪ್ರಕಟವಾಗಿಲ್ಲ';

  @override
  String get studentResultsEmptyTitle => 'ಇನ್ನೂ ಫಲಿತಾಂಶಗಳಿಲ್ಲ';

  @override
  String get studentResultsEmptyMessage => 'ಶಾಲೆ ಫಲಿತಾಂಶ ಪ್ರಕಟಿಸಿದಾಗ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತದೆ.';

  @override
  String studentResultsSubjectMarks(String obtained, int max) {
    return '$obtained/$max';
  }

  @override
  String get studentResultsAbsent => 'ಗೈರು';

  @override
  String studentResultsVerifiedBy(String name) {
    return '$name ಪರಿಶೀಲಿಸಿದ್ದಾರೆ';
  }

  @override
  String get errorStudentResultsNotFound => 'ಈ ವಿದ್ಯಾರ್ಥಿ ಸಿಗಲಿಲ್ಲ.';

  @override
  String get errorStudentResultsNotAssigned => 'ನಿಮ್ಮ ವಿಭಾಗಗಳ ವಿದ್ಯಾರ್ಥಿಗಳ ಫಲಿತಾಂಶ ಮಾತ್ರ ಓದಬಹುದು.';

  @override
  String get errorStudentResultsNoYear =>
      'ಶಾಲೆ ಇನ್ನೂ ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ನಿಗದಿಪಡಿಸಿಲ್ಲ, ಹಾಗಾಗಿ ತೋರಿಸಲು ಫಲಿತಾಂಶಗಳಿಲ್ಲ.';

  @override
  String get feesTitle => 'ಶುಲ್ಕ ನಿರ್ವಹಣೆ';

  @override
  String get feesDetail => 'ತರಗತಿವಾರು ಶುಲ್ಕ ರಚನೆಗಳು, ಮತ್ತು ಪ್ರತಿ ವಿದ್ಯಾರ್ಥಿ ಪಾವತಿಸಿದ್ದು';

  @override
  String get feeReceiptTitle => 'ಶುಲ್ಕ ರಸೀದಿ';

  @override
  String get feeReceiptDetail => 'ಶುಲ್ಕ ರಸೀದಿಯಲ್ಲಿನ ಲೋಗೋ, ವಿಳಾಸ ಮತ್ತು ಫೋನ್ ಸಂಖ್ಯೆ';

  @override
  String get feeReceiptLogo => 'ಶಾಲೆಯ ಲೋಗೋ';

  @override
  String get feeReceiptLogoSubtitle => 'ಶಾಲೆಯ ಪ್ರೊಫೈಲ್‌ನಿಂದ';

  @override
  String get feeReceiptNoLogo => 'ಶಾಲೆಯ ಪ್ರೊಫೈಲ್‌ನಲ್ಲಿ ಲೋಗೋ ಇಲ್ಲ. ಮುದ್ರಿಸಲು ಅಲ್ಲಿ ಸೇರಿಸಿ.';

  @override
  String get feeReceiptLogoNotPrintable =>
      'ರಸೀದಿಯಲ್ಲಿ ಈ ಲೋಗೋ ಮುದ್ರಿಸಲಾಗದು. ಶಾಲೆಯ ಪ್ರೊಫೈಲ್‌ನಲ್ಲಿ JPG ಅಥವಾ PNG ಆಗಿ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ.';

  @override
  String get feeReceiptAddress => 'ವಿಳಾಸ';

  @override
  String get feeReceiptAddressField => 'ರಸೀದಿಯಲ್ಲಿನ ವಿಳಾಸ';

  @override
  String get feeReceiptAddressFromProfile => 'ಖಾಲಿ ಬಿಟ್ಟರೆ ಪ್ರೊಫೈಲ್‌ನ ವಿಳಾಸ ಬಳಸಲಾಗುತ್ತದೆ.';

  @override
  String get feeReceiptNotInProfile => 'ಪ್ರೊಫೈಲ್‌ನಲ್ಲಿ ಇಲ್ಲ. ಇಲ್ಲಿ ನಮೂದಿಸಿ.';

  @override
  String get feeReceiptPhone => 'ಫೋನ್ ಸಂಖ್ಯೆ';

  @override
  String get feeReceiptPhoneField => 'ರಸೀದಿಯಲ್ಲಿನ ಫೋನ್';

  @override
  String get feeReceiptPhoneFromProfile => 'ಖಾಲಿ ಬಿಟ್ಟರೆ ಪ್ರೊಫೈಲ್‌ನ ಸಂಖ್ಯೆ ಬಳಸಲಾಗುತ್ತದೆ.';

  @override
  String get errorFeeReceiptAddress => 'ಎಮೋಜಿಯಂತಹ ಕೆಲವು ಅಕ್ಷರಗಳನ್ನು ರಸೀದಿಯಲ್ಲಿ ಮುದ್ರಿಸಲಾಗದು.';

  @override
  String get errorFeeReceiptPhone => '6 ರಿಂದ 20 ಅಂಕಿಗಳನ್ನು ಬಳಸಿ. ಖಾಲಿ ಜಾಗ, ಆವರಣ, ಅಡ್ಡಗೆರೆ ಮತ್ತು ಆರಂಭದಲ್ಲಿ + ಇರಬಹುದು.';

  @override
  String get feeReceiptPreview => 'ರಸೀದಿ ಮುನ್ನೋಟ';

  @override
  String get feeReceiptSave => 'ಉಳಿಸಿ';

  @override
  String get feeReceiptSaved => 'ಉಳಿಸಲಾಗಿದೆ. ಹೊಸ ರಸೀದಿಗಳು ಈ ಆಯ್ಕೆಯಂತೆ ಇರುತ್ತವೆ.';

  @override
  String get feeReceiptPreviewTitle => 'ರಸೀದಿ ಮುನ್ನೋಟ';

  @override
  String get feeReceiptPreviewNote => 'ಮಾದರಿ ವಿದ್ಯಾರ್ಥಿ ಮತ್ತು ಪಾವತಿ. ಯಾವುದೇ ರಸೀದಿ ರಚನೆಯಾಗುವುದಿಲ್ಲ.';

  @override
  String get feeReceiptPreviewFailed => 'ಈ ಫೋನ್‌ನಲ್ಲಿ ಮುನ್ನೋಟ ತೋರಿಸಲಾಗಲಿಲ್ಲ.';

  @override
  String get feesFilterYear => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ';

  @override
  String get feesFilterClass => 'ತರಗತಿ';

  @override
  String get feesFilterSection => 'ವಿಭಾಗ';

  @override
  String get feesFilterAny => 'ಯಾವುದಾದರೂ';

  @override
  String get feesFiltersClear => 'ಫಿಲ್ಟರ್ ತೆಗೆಯಿರಿ';

  @override
  String get feesFilterHint => 'ಆಯ್ಕೆಗಳನ್ನು ತೆರೆಯುತ್ತದೆ';

  @override
  String get feesAdd => 'ಶುಲ್ಕ ಸೇರಿಸಿ';

  @override
  String get feesChooseClassTitle => 'ತರಗತಿ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get feesChooseClassMessage => 'ಶುಲ್ಕ ರಚನೆ ಮತ್ತು ವಿದ್ಯಾರ್ಥಿಗಳು ಪಾವತಿಸಿದ್ದನ್ನು ನೋಡಲು ತರಗತಿ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get feesBreakdownTitle => 'ಶುಲ್ಕದ ವಿವರ';

  @override
  String get feesAppliesToClass => 'ಇಡೀ ತರಗತಿ';

  @override
  String get feesAppliesToSection => 'ಇಡೀ ವಿಭಾಗ';

  @override
  String get feesTotalFees => 'ಒಟ್ಟು ಶುಲ್ಕ';

  @override
  String feesCategoryDiscount(String amount) {
    return 'ರಿಯಾಯಿತಿ $amount';
  }

  @override
  String get feesEdit => 'ತಿದ್ದಿ';

  @override
  String get feesDelete => 'ಅಳಿಸಿ';

  @override
  String get feesDeleteTitle => 'ಈ ಶುಲ್ಕ ರಚನೆ ಅಳಿಸುವುದೇ?';

  @override
  String get feesDeleteMessage =>
      'ತರಗತಿಗೆ ಬೇರೆ ಶುಲ್ಕ ರಚನೆ ಇಲ್ಲದಿದ್ದರೆ, ಈ ವಿದ್ಯಾರ್ಥಿಗಳಿಗೆ ಶುಲ್ಕ ರಚನೆ ಇರುವುದಿಲ್ಲ. ಈಗಾಗಲೇ ನೀಡಿದ ರಸೀದಿಗಳು ಹಾಗೆಯೇ ಇರುತ್ತವೆ.';

  @override
  String get feesDeleteConfirm => 'ಅಳಿಸಿ';

  @override
  String get feesDeleted => 'ಶುಲ್ಕ ರಚನೆ ಅಳಿಸಲಾಗಿದೆ';

  @override
  String get feesTileCollected => 'ಸಂಗ್ರಹ';

  @override
  String feesOwing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳ ಬಾಕಿ ಇದೆ',
      one: '$count ವಿದ್ಯಾರ್ಥಿಯ ಬಾಕಿ ಇದೆ',
    );
    return '$_temp0';
  }

  @override
  String get feesStatusFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get feesStatusFilterPaid => 'ಪಾವತಿಯಾಗಿದೆ';

  @override
  String get feesStatusFilterPartial => 'ಭಾಗಶಃ';

  @override
  String get feesStatusFilterDue => 'ಪಾವತಿಸದ';

  @override
  String get feesStatusFilterNoneTitle => 'ಇಲ್ಲಿ ವಿದ್ಯಾರ್ಥಿಗಳಿಲ್ಲ';

  @override
  String get feesStatusFilterNoneMessage =>
      'ಈ ತರಗತಿಯ ಯಾವ ವಿದ್ಯಾರ್ಥಿಗೂ ಈ ಸ್ಥಿತಿ ಇಲ್ಲ. ಎಲ್ಲರನ್ನೂ ನೋಡಲು \"ಎಲ್ಲಾ\" ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String feesStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿದ್ಯಾರ್ಥಿಗಳು',
      one: '$count ವಿದ್ಯಾರ್ಥಿ',
    );
    return '$_temp0';
  }

  @override
  String get feesTilePending => 'ಬಾಕಿ';

  @override
  String get feesNoStructureTitle => 'ಇನ್ನೂ ಶುಲ್ಕ ರಚನೆ ಇಲ್ಲ';

  @override
  String get feesNoStructureMessage => 'ಶುಲ್ಕ ರಚನೆ ಸೇರಿಸಿ ಮತ್ತು ಫಿಲ್ಟರ್ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get feesNoStudentsTitle => 'ಈ ತರಗತಿಯಲ್ಲಿ ವಿದ್ಯಾರ್ಥಿಗಳಿಲ್ಲ';

  @override
  String get feesNoStudentsMessage => 'ಈ ತರಗತಿ ಅಥವಾ ವಿಭಾಗಕ್ಕೆ ವಿದ್ಯಾರ್ಥಿಗಳನ್ನು ಸೇರಿಸಿದಾಗ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತಾರೆ.';

  @override
  String get feesLoadMore => 'ಇನ್ನಷ್ಟು ತೋರಿಸಿ';

  @override
  String feesAdmissionId(String id) {
    return 'ಪ್ರವೇಶ ID $id';
  }

  @override
  String feesStudentPaid(String amount) {
    return 'ಪಾವತಿಸಿದ್ದು $amount';
  }

  @override
  String feesStudentPending(String amount) {
    return 'ಬಾಕಿ $amount';
  }

  @override
  String get feesStudentNoStructure => 'ಶುಲ್ಕ ರಚನೆ ಇಲ್ಲ';

  @override
  String get feesStatusNotPaid => 'ಪಾವತಿಯಾಗಿಲ್ಲ';

  @override
  String get feesStatusPartiallyPaid => 'ಭಾಗಶಃ ಪಾವತಿ';

  @override
  String get feesStatusFullyPaid => 'ಪೂರ್ಣ ಪಾವತಿ';

  @override
  String get feesFormAddTitle => 'ಶುಲ್ಕ ಸೇರಿಸಿ';

  @override
  String get feesFormEditTitle => 'ಶುಲ್ಕ ತಿದ್ದಿ';

  @override
  String get feesFormScopeNote => 'ರಚನೆಯ ವರ್ಷ, ತರಗತಿ ಮತ್ತು ವಿಭಾಗ ಬದಲಿಸಲಾಗದು. ಬದಲಾಗಿ ಅವಕ್ಕೆ ಇನ್ನೊಂದು ರಚನೆ ಸೇರಿಸಿ.';

  @override
  String get feesFormYear => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ';

  @override
  String get feesFormClass => 'ತರಗತಿ';

  @override
  String get feesFormApplyTo => 'ಯಾರಿಗೆ ಅನ್ವಯ';

  @override
  String get feesFormSection => 'ವಿಭಾಗ';

  @override
  String get feesFormChoose => 'ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get feesFormCategories => 'ಶುಲ್ಕ ವರ್ಗಗಳು';

  @override
  String feesFormCategoryTitle(int number) {
    return 'ವರ್ಗ $number';
  }

  @override
  String get feesFormCategoryName => 'ವರ್ಗದ ಹೆಸರು';

  @override
  String get feesFormCategoryNameHint => 'ಬೋಧನೆ, ಪುಸ್ತಕ, ಸಾರಿಗೆ';

  @override
  String get feesFormCategoryAmount => 'ಮೊತ್ತ (₹)';

  @override
  String get feesFormCategoryDiscount => 'ರಿಯಾಯಿತಿ (₹)';

  @override
  String get feesFormAddCategory => 'ವರ್ಗ ಸೇರಿಸಿ';

  @override
  String feesFormRemoveCategory(int number) {
    return 'ವರ್ಗ $number ತೆಗೆಯಿರಿ';
  }

  @override
  String get feesFormInstalments => 'ಕಂತುಗಳು';

  @override
  String get feesFormInstalmentCount => 'ಕಂತುಗಳ ಸಂಖ್ಯೆ';

  @override
  String feesFormInstalmentDue(int number) {
    return 'ಕಂತು $number ರ ಕೊನೆಯ ದಿನಾಂಕ';
  }

  @override
  String get feesFormInstalmentFewer => 'ಕಂತು ಕಡಿಮೆ ಮಾಡಿ';

  @override
  String get feesFormInstalmentMore => 'ಕಂತು ಹೆಚ್ಚಿಸಿ';

  @override
  String get feesFormTotal => 'ಒಟ್ಟು ಶುಲ್ಕ';

  @override
  String get feesFormSave => 'ಉಳಿಸಿ';

  @override
  String get feesAdded => 'ಶುಲ್ಕ ರಚನೆ ಸೇರಿಸಲಾಗಿದೆ';

  @override
  String get feesUpdated => 'ಶುಲ್ಕ ರಚನೆ ನವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get feesProblemYear => 'ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get feesProblemClass => 'ತರಗತಿ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get feesProblemSection => 'ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get feesProblemName => 'ವರ್ಗದ ಹೆಸರು ನಮೂದಿಸಿ';

  @override
  String get feesProblemAmount => 'ಸರಿಯಾದ ಮೊತ್ತ ನಮೂದಿಸಿ';

  @override
  String get feesProblemDiscount => 'ವರ್ಗದ ಮೊತ್ತಕ್ಕಿಂತ ಹೆಚ್ಚಿಲ್ಲದ ಮೊತ್ತ ನಮೂದಿಸಿ';

  @override
  String get feesProblemDuplicate => 'ಇನ್ನೊಂದು ವರ್ಗಕ್ಕೆ ಇದೇ ಹೆಸರಿದೆ';

  @override
  String get feesProblemDate => 'ಕೊನೆಯ ದಿನಾಂಕ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get feesProblemNotAscending => 'ಪ್ರತಿ ಕೊನೆಯ ದಿನಾಂಕ ಹಿಂದಿನದರ ನಂತರ ಇರಬೇಕು';

  @override
  String get feesProblemOutsideYear => 'ಕೊನೆಯ ದಿನಾಂಕ ಶೈಕ್ಷಣಿಕ ವರ್ಷದೊಳಗೆ ಇರಬೇಕು';

  @override
  String get feesConfirmPaidTitle => 'ಈ ರಚನೆಯಡಿ ವಿದ್ಯಾರ್ಥಿಗಳು ಪಾವತಿಸಿದ್ದಾರೆ';

  @override
  String feesConfirmPaidMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಈ ರಚನೆಯಡಿ $count ವಿದ್ಯಾರ್ಥಿಗಳು ಪಾವತಿಸಿದ್ದಾರೆ.',
      one: 'ಈ ರಚನೆಯಡಿ $count ವಿದ್ಯಾರ್ಥಿ ಪಾವತಿಸಿದ್ದಾರೆ.',
    );
    return '$_temp0 ಉಳಿಸಿದರೆ ಅವರ ಶುಲ್ಕ ಮರು ಲೆಕ್ಕವಾಗುತ್ತದೆ; ಈಗಾಗಲೇ ನೀಡಿದ ರಸೀದಿಗಳು ಬದಲಾಗುವುದಿಲ್ಲ. ಆದರೂ ಉಳಿಸುವುದೇ?';
  }

  @override
  String get feesConfirmPaidSave => 'ಆದರೂ ಉಳಿಸಿ';

  @override
  String get errorFeeStructureExists => 'ಈ ವರ್ಷ ಈ ತರಗತಿ ಅಥವಾ ವಿಭಾಗಕ್ಕೆ ಈಗಾಗಲೇ ಶುಲ್ಕ ರಚನೆ ಇದೆ. ಬದಲಾಗಿ ಅದನ್ನೇ ತಿದ್ದಿ.';

  @override
  String get errorFeeDuplicateCategory => 'ಎರಡು ವರ್ಗಗಳಿಗೆ ಒಂದೇ ಹೆಸರಿದೆ.';

  @override
  String get errorFeeInstalmentOutsideYear => 'ಒಂದು ಕೊನೆಯ ದಿನಾಂಕ ಶೈಕ್ಷಣಿಕ ವರ್ಷದ ಹೊರಗಿದೆ.';

  @override
  String get errorFeeInstalmentsNotAscending => 'ಕೊನೆಯ ದಿನಾಂಕಗಳು ಕ್ರಮವಾಗಿ, ಪ್ರತಿಯೊಂದೂ ಹಿಂದಿನದರ ನಂತರ ಇರಬೇಕು.';

  @override
  String get errorFeeWouldOverpay =>
      'ಒಬ್ಬ ವಿದ್ಯಾರ್ಥಿ ಹೊಸ ಒಟ್ಟು ಮೊತ್ತಕ್ಕಿಂತ ಹೆಚ್ಚು ಈಗಾಗಲೇ ಪಾವತಿಸಿದ್ದಾರೆ. ಮೊದಲು ಶುಲ್ಕ ಹೆಚ್ಚಿಸಿ, ಅಥವಾ ರಸೀದಿ ರದ್ದುಮಾಡಿ.';

  @override
  String get errorFeeStructureInUse => 'ಈ ರಚನೆಯಡಿಯ ಒಬ್ಬ ವಿದ್ಯಾರ್ಥಿಗೆ ಸಕ್ರಿಯ ರಸೀದಿ ಇದೆ. ಮೊದಲು ಆ ರಸೀದಿಗಳನ್ನು ರದ್ದುಮಾಡಿ.';

  @override
  String get errorFeeNotFound => 'ಈ ಶುಲ್ಕ ರಚನೆ, ತರಗತಿ ಅಥವಾ ವರ್ಷ ಸಿಗಲಿಲ್ಲ.';

  @override
  String get feesTabTitle => 'ಶುಲ್ಕ';

  @override
  String get feesTabNotAuthorized => 'ಈ ಪುಟ ನೋಡಲು ನಿಮಗೆ ಅನುಮತಿ ಇಲ್ಲ';

  @override
  String get feesTabNoStructureTitle => 'ಈ ವರ್ಷಕ್ಕೆ ಶುಲ್ಕವಿಲ್ಲ';

  @override
  String get feesTabNoStructureMessage => 'ಆಯ್ಕೆ ಮಾಡಿದ ವರ್ಷದಲ್ಲಿ ಈ ವಿದ್ಯಾರ್ಥಿಗೆ ಯಾವ ಶುಲ್ಕ ರಚನೆಯೂ ಅನ್ವಯಿಸುವುದಿಲ್ಲ.';

  @override
  String get feesSummaryTitle => 'ಶುಲ್ಕದ ಸಾರಾಂಶ';

  @override
  String get feesTotalPayable => 'ಪಾವತಿಸಬೇಕಾದ ಒಟ್ಟು';

  @override
  String get feesPaidLabel => 'ಪಾವತಿಸಿದ್ದು';

  @override
  String get feesBalance => 'ಉಳಿದ ಬಾಕಿ';

  @override
  String get feesInstalmentsTitle => 'ಕಂತುಗಳು';

  @override
  String feesInstalmentNumber(int number) {
    return 'ಕಂತು $number';
  }

  @override
  String get feesInstalmentAmount => 'ಮೊತ್ತ';

  @override
  String feesInstalmentDue(String date) {
    return 'ಕೊನೆಯ ದಿನ $date';
  }

  @override
  String feesInstalmentPaidOf(String paid, String due) {
    return '$due ರಲ್ಲಿ $paid ಪಾವತಿಯಾಗಿದೆ';
  }

  @override
  String get feesInstalmentPaid => 'ಪಾವತಿಯಾಗಿದೆ';

  @override
  String get feesInstalmentPartiallyPaid => 'ಭಾಗಶಃ ಪಾವತಿ';

  @override
  String get feesInstalmentOverdue => 'ಅವಧಿ ಮೀರಿದೆ';

  @override
  String get feesInstalmentDueSoon => 'ಬಾಕಿ';

  @override
  String get feesInstalmentUpcoming => 'ಮುಂಬರುವ';

  @override
  String get feesReceiptsTitle => 'ಪಾವತಿ ರಸೀದಿಗಳು';

  @override
  String get feesReceiptsEmpty => 'ಇನ್ನೂ ಯಾವುದೇ ಪಾವತಿ ದಾಖಲಾಗಿಲ್ಲ.';

  @override
  String get feesReceiptCancelled => 'ರದ್ದಾಗಿದೆ';

  @override
  String feesReceiptTitle(String number) {
    return 'ರಸೀದಿ $number';
  }

  @override
  String feesReceiptViewLabel(String number) {
    return 'ರಸೀದಿ $number ನೋಡಿ';
  }

  @override
  String feesReceiptDownloadLabel(String number) {
    return 'ರಸೀದಿ $number ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ';
  }

  @override
  String get feesReceiptPreparing => 'ರಸೀದಿ ಸಿದ್ಧವಾಗುತ್ತಿದೆ.';

  @override
  String feesReceiptReference(String number) {
    return 'ಉಲ್ಲೇಖ $number';
  }

  @override
  String feesReceiptNote(String note) {
    return 'ಟಿಪ್ಪಣಿ: $note';
  }

  @override
  String feesReceiptCancelReason(String reason) {
    return 'ರದ್ದು: $reason';
  }

  @override
  String feesReceiptMeta(String mode, String date) {
    return '$mode · $date';
  }

  @override
  String get feesModeCash => 'ನಗದು';

  @override
  String get feesModeBankTransfer => 'ಬ್ಯಾಂಕ್ ವರ್ಗಾವಣೆ';

  @override
  String get feesModeUpi => 'UPI';

  @override
  String get feesModeCheque => 'ಚೆಕ್';

  @override
  String get feesModeOnline => 'ಆನ್‌ಲೈನ್';

  @override
  String get feesBreakdownFullTitle => 'ಪೂರ್ಣ ವಿವರ';

  @override
  String get feesBaseFee => 'ಒಟ್ಟು ಮೂಲ ಶುಲ್ಕ';

  @override
  String get feesCategoryDiscounts => 'ವರ್ಗ ರಿಯಾಯಿತಿಗಳು';

  @override
  String get feesAdditionalDiscount => 'ಹೆಚ್ಚುವರಿ ರಿಯಾಯಿತಿ';

  @override
  String feesConcessionNote(String note) {
    return 'ಟಿಪ್ಪಣಿ: $note';
  }

  @override
  String feesLineBase(String amount) {
    return 'ಮೂಲ ಮೊತ್ತ $amount';
  }

  @override
  String feesLineStructureDiscount(String amount) {
    return 'ವರ್ಗ ರಿಯಾಯಿತಿ $amount';
  }

  @override
  String feesLineStudentDiscount(String amount) {
    return 'ಈ ವಿದ್ಯಾರ್ಥಿಯ ರಿಯಾಯಿತಿ $amount';
  }

  @override
  String get feesTotalPaid => 'ಪಾವತಿಸಿದ ಒಟ್ಟು';

  @override
  String get errorFeeStudentNotFound => 'ಈ ವಿದ್ಯಾರ್ಥಿಯ ಶುಲ್ಕ ವಿವರ ಸಿಗಲಿಲ್ಲ.';

  @override
  String get errorFeeReceiptNotReady => 'ರಸೀದಿ ಇನ್ನೂ ಸಿದ್ಧವಾಗುತ್ತಿದೆ. ಕೆಲವು ಸೆಕೆಂಡುಗಳ ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get feesModify => 'ಶುಲ್ಕ ಬದಲಿಸಿ';

  @override
  String get feesModifyHint => 'ಈ ವಿದ್ಯಾರ್ಥಿಗೆ ಹೆಚ್ಚುವರಿ ರಿಯಾಯಿತಿ ನೀಡಿ.';

  @override
  String get feesAdditionalDiscountField => 'ಹೆಚ್ಚುವರಿ ರಿಯಾಯಿತಿ (₹)';

  @override
  String get feesConcessionNoteField => 'ಟಿಪ್ಪಣಿ (ಐಚ್ಛಿಕ)';

  @override
  String get feesNewTotalPayable => 'ಹೊಸ ಪಾವತಿಸಬೇಕಾದ ಒಟ್ಟು';

  @override
  String get feesAdjustSave => 'ಉಳಿಸಿ';

  @override
  String get feesProblemExceedsTotal => 'ರಿಯಾಯಿತಿ ಒಟ್ಟು ಶುಲ್ಕ ಮೀರಬಾರದು';

  @override
  String get feesRevert => 'ಹಿಂತಿರುಗಿಸಿ';

  @override
  String get feesRevertTitle => 'ಹೆಚ್ಚುವರಿ ರಿಯಾಯಿತಿ ತೆಗೆಯುವುದೇ?';

  @override
  String get feesRevertMessage =>
      'ಹೆಚ್ಚುವರಿ ರಿಯಾಯಿತಿ ಮತ್ತು ಅದರ ಟಿಪ್ಪಣಿ ತೆಗೆಯಲಾಗುತ್ತದೆ, ಮತ್ತು ಪಾವತಿಸಬೇಕಾದ ಒಟ್ಟು ಮತ್ತೆ ಹೆಚ್ಚುತ್ತದೆ. ಈಗಾಗಲೇ ನೀಡಿದ ರಸೀದಿಗಳು ಹಾಗೆಯೇ ಇರುತ್ತವೆ.';

  @override
  String get feesRevertConfirm => 'ರಿಯಾಯಿತಿ ತೆಗೆಯಿರಿ';

  @override
  String get feesLineDiscountEdit => 'ರಿಯಾಯಿತಿ ತಿದ್ದಿ';

  @override
  String feesLineDiscountEditLabel(String category) {
    return '$category ರಿಯಾಯಿತಿ ತಿದ್ದಿ';
  }

  @override
  String feesLineDiscountTitle(String category) {
    return '$category ರಿಯಾಯಿತಿ';
  }

  @override
  String get feesLineDiscountField => 'ಈ ವಿದ್ಯಾರ್ಥಿಯ ರಿಯಾಯಿತಿ (₹)';

  @override
  String feesLineDiscountMost(String amount) {
    return 'ನೀವು ನೀಡಬಹುದಾದ ಗರಿಷ್ಠ: $amount';
  }

  @override
  String get feesInstalmentsEdit => 'ಮೊತ್ತ ತಿದ್ದಿ';

  @override
  String get feesInstalmentsEditTitle => 'ಕಂತುಗಳನ್ನು ತಿದ್ದಿ';

  @override
  String get feesInstalmentsEditMessage =>
      'ಪಾವತಿಸಬೇಕಾದ ಒಟ್ಟು ಮೊತ್ತವನ್ನು ಕಂತುಗಳಲ್ಲಿ ಹಂಚಿ. ಕೊನೆಯ ದಿನಾಂಕಗಳು ರಚನೆಯಲ್ಲಿರುವಂತೆಯೇ ಇರುತ್ತವೆ.';

  @override
  String feesInstalmentAmountField(int number) {
    return 'ಕಂತು $number ಮೊತ್ತ (₹)';
  }

  @override
  String get feesInstalmentsAddUp => 'ಕಂತುಗಳ ಮೊತ್ತ ಪಾವತಿಸಬೇಕಾದ ಒಟ್ಟಿಗೆ ಸರಿಹೊಂದುತ್ತದೆ.';

  @override
  String feesInstalmentsLeft(String amount) {
    return 'ಹಂಚಲು ಬಾಕಿ: $amount';
  }

  @override
  String feesInstalmentsOver(String amount) {
    return '$amount ಹೆಚ್ಚಾಗಿದೆ';
  }

  @override
  String get feesAdjustSaved => 'ಶುಲ್ಕ ನವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get feesRevertSaved => 'ಹೆಚ್ಚುವರಿ ರಿಯಾಯಿತಿ ತೆಗೆಯಲಾಗಿದೆ';

  @override
  String get feesAdjustOutdated => 'ಬೇರೆಯವರು ಈ ಶುಲ್ಕವನ್ನು ಬದಲಿಸಿದ್ದಾರೆ. ಮತ್ತೆ ಲೋಡ್ ಮಾಡಲಾಗಿದೆ.';

  @override
  String get errorFeeDiscountExceedsTotal => 'ರಿಯಾಯಿತಿ ಒಟ್ಟು ಶುಲ್ಕ ಮೀರಬಾರದು';

  @override
  String get errorFeeInstalmentsDontAdd => 'ಕಂತುಗಳ ಮೊತ್ತ ಪಾವತಿಸಬೇಕಾದ ಒಟ್ಟಿಗೆ ಸರಿಹೊಂದಬೇಕು.';

  @override
  String get errorFeeAccountWouldOverpay =>
      'ಈ ವಿದ್ಯಾರ್ಥಿ ಹೊಸ ಒಟ್ಟು ಮೊತ್ತಕ್ಕಿಂತ ಹೆಚ್ಚು ಈಗಾಗಲೇ ಪಾವತಿಸಿದ್ದಾರೆ. ರಸೀದಿ ರದ್ದುಮಾಡಿ, ಅಥವಾ ಕಡಿಮೆ ರಿಯಾಯಿತಿ ನೀಡಿ.';

  @override
  String get errorFeeYearClosed => 'ಈ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಮುಕ್ತಾಯವಾಗಿದೆ, ಹಾಗಾಗಿ ಅದರ ಶುಲ್ಕ ಬದಲಿಸಲಾಗದು.';

  @override
  String get feesRecordPayment => 'ಪಾವತಿ ದಾಖಲಿಸಿ';

  @override
  String feesPaymentHint(String amount) {
    return 'ಉಳಿದ ಬಾಕಿ $amount. ರಸೀದಿಗೆ ಸಂಖ್ಯೆ ಸಿಗುತ್ತದೆ ಮತ್ತು ಪೋಷಕರು ಡೌನ್‌ಲೋಡ್ ಮಾಡಬಹುದು.';
  }

  @override
  String get feesPaymentAmountField => 'ಸ್ವೀಕರಿಸಿದ ಮೊತ್ತ (₹)';

  @override
  String get feesPaymentDateField => 'ಪಾವತಿ ದಿನಾಂಕ';

  @override
  String get feesPaymentModeField => 'ಪಾವತಿ ವಿಧಾನ';

  @override
  String get feesPaymentReferenceField => 'ಉಲ್ಲೇಖ ಸಂಖ್ಯೆ';

  @override
  String get feesPaymentNoteField => 'ಟಿಪ್ಪಣಿ (ಐಚ್ಛಿಕ)';

  @override
  String get feesPaymentProofTitle => 'ಪುರಾವೆ (ಐಚ್ಛಿಕ)';

  @override
  String get feesPaymentSave => 'ಪಾವತಿ ದಾಖಲಿಸಿ';

  @override
  String feesPaymentRecorded(String number) {
    return 'ಪಾವತಿ ದಾಖಲಾಗಿದೆ. ರಸೀದಿ $number.';
  }

  @override
  String get feesProblemExceedsBalance => 'ಅದು ಉಳಿದ ಬಾಕಿಗಿಂತ ಹೆಚ್ಚು';

  @override
  String get feesProblemFutureDate => 'ದಿನಾಂಕ ಭವಿಷ್ಯದ್ದಾಗಿರಬಾರದು';

  @override
  String get feesProblemReference => 'ಉಲ್ಲೇಖ ಸಂಖ್ಯೆ ನಮೂದಿಸಿ';

  @override
  String get feesReceiptCancel => 'ರಸೀದಿ ರದ್ದುಮಾಡಿ';

  @override
  String feesReceiptCancelLabel(String number) {
    return 'ರಸೀದಿ $number ರದ್ದುಮಾಡಿ';
  }

  @override
  String feesCancelTitle(String number) {
    return 'ರಸೀದಿ $number ರದ್ದುಮಾಡಿ';
  }

  @override
  String get feesCancelMessage =>
      'ರಸೀದಿ ಇತಿಹಾಸದಲ್ಲಿ \"ರದ್ದಾಗಿದೆ\" ಎಂದು ಉಳಿಯುತ್ತದೆ ಮತ್ತು ಬಾಕಿ ಮತ್ತೆ ಹೆಚ್ಚುತ್ತದೆ. ಕಾರಣವನ್ನು ಆಡಿಟ್ ದಾಖಲೆಯಲ್ಲಿ ಇಡಲಾಗುತ್ತದೆ.';

  @override
  String get feesCancelReasonField => 'ಕಾರಣ';

  @override
  String get feesCancelReasonTooShort => 'ಕನಿಷ್ಠ 5 ಅಕ್ಷರಗಳ ಕಾರಣ ನೀಡಿ';

  @override
  String get feesCancelKeep => 'ರಸೀದಿ ಉಳಿಸಿಕೊಳ್ಳಿ';

  @override
  String feesCancelDone(String number) {
    return 'ರಸೀದಿ $number ರದ್ದಾಗಿದೆ.';
  }

  @override
  String get feesCancelAlready => 'ಈ ರಸೀದಿ ಈಗಾಗಲೇ ರದ್ದಾಗಿತ್ತು. ಶುಲ್ಕ ವಿವರ ಮತ್ತೆ ಲೋಡ್ ಮಾಡಲಾಗಿದೆ.';

  @override
  String get errorFeeAmountExceedsBalance => 'ಅದು ಇನ್ನೂ ಪಾವತಿಸಬೇಕಾದ ಬಾಕಿಗಿಂತ ಹೆಚ್ಚು.';

  @override
  String get errorFeeAccountClosed => 'ಈ ಖಾತೆ ಮುಚ್ಚಿದೆ, ಹಾಗಾಗಿ ಪಾವತಿ ದಾಖಲಿಸಲಾಗದು.';

  @override
  String get errorFeeDateInFuture => 'ಪಾವತಿ ದಿನಾಂಕ ಭವಿಷ್ಯದ್ದಾಗಿರಬಾರದು.';

  @override
  String get errorFeeDateBeforeYear => 'ಪಾವತಿ ದಿನಾಂಕ ಶೈಕ್ಷಣಿಕ ವರ್ಷ ಆರಂಭಕ್ಕಿಂತ ಮೊದಲಿದೆ.';

  @override
  String get errorFeeProofInvalid => 'ಪುರಾವೆ ಫೈಲ್ ಬಳಸಲಾಗಲಿಲ್ಲ. ಅದನ್ನು ತೆಗೆಯಿರಿ ಅಥವಾ ಬೇರೊಂದನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorFeeKeyReused => 'ಪ್ರಯತ್ನಿಸಿದ ನಂತರ ಈ ಪಾವತಿ ಬದಲಾಗಿದೆ. ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ದಾಖಲಿಸಿ.';

  @override
  String get errorFeeKeyRequired => 'ಪಾವತಿ ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorFeePaymentInProgress =>
      'ಮೊದಲ ಪ್ರಯತ್ನ ಇನ್ನೂ ದಾಖಲಾಗುತ್ತಿದೆ. ಸ್ವಲ್ಪ ಕಾಯಿರಿ, ನಂತರ ಮತ್ತೆ \"ಪಾವತಿ ದಾಖಲಿಸಿ\" ಒತ್ತಿ.';

  @override
  String get errorFeeAlreadyCancelled => 'ಈ ರಸೀದಿ ಈಗಾಗಲೇ ರದ್ದಾಗಿದೆ.';

  @override
  String get admissionsTitle => 'ಪ್ರವೇಶಗಳು';

  @override
  String get admissionsSearchHint => 'ಹೆಸರು ಅಥವಾ ಫೋನ್ ಹುಡುಕಿ';

  @override
  String get admissionsSearchClear => 'ಹುಡುಕಾಟ ತೆರವುಗೊಳಿಸಿ';

  @override
  String get admissionsLoadMore => 'ಇನ್ನಷ್ಟು ತೋರಿಸಿ';

  @override
  String get admissionsAdd => 'ವಿಚಾರಣೆ ಸೇರಿಸಿ';

  @override
  String get admissionsFilterYear => 'ವರ್ಷ';

  @override
  String get admissionsFilterAnyYear => 'ಎಲ್ಲಾ ವರ್ಷಗಳು';

  @override
  String get admissionsFiltersHint => 'ಆಯ್ಕೆಗಳನ್ನು ತೆರೆಯುತ್ತದೆ';

  @override
  String get admissionsGroupAll => 'ಎಲ್ಲಾ';

  @override
  String get admissionsGroupPending => 'ಬಾಕಿ';

  @override
  String get admissionsGroupJoined => 'ಸೇರಿದವರು';

  @override
  String get admissionsGroupEnded => 'ಮುಕ್ತಾಯ';

  @override
  String get admissionsEmptyTitle => 'ಇನ್ನೂ ವಿಚಾರಣೆಗಳಿಲ್ಲ';

  @override
  String get admissionsEmptyMessage => 'ಮೊದಲನೆಯದನ್ನು ದಾಖಲಿಸಲು \"ವಿಚಾರಣೆ ಸೇರಿಸಿ\" ಒತ್ತಿ.';

  @override
  String admissionsNoMatchTitle(String query) {
    return '\"$query\" ಗೆ ಹೊಂದುವ ವಿಚಾರಣೆಗಳಿಲ್ಲ';
  }

  @override
  String get admissionsNoMatchMessage => 'ಕಾಗುಣಿತ ಪರಿಶೀಲಿಸಿ, ಅಥವಾ ಫೋನ್ ಸಂಖ್ಯೆ ಅಥವಾ ವಿಚಾರಣೆ ಸಂಖ್ಯೆಯಿಂದ ಹುಡುಕಿ.';

  @override
  String get admissionsEmptyTeacherMessage => 'ನಿಮಗೆ ಇನ್ನೂ ಯಾವ ವಿಚಾರಣೆಯನ್ನೂ ನೀಡಿಲ್ಲ.';

  @override
  String get admissionsNoFilterMatchTitle => 'ಈ ಆಯ್ಕೆಯಲ್ಲಿ ವಿಚಾರಣೆಗಳಿಲ್ಲ';

  @override
  String get admissionsNoFilterMatchMessage => 'ಬೇರೆ ವರ್ಷ ಅಥವಾ ಸ್ಥಿತಿ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get admissionsCall => 'ಕರೆ ಮಾಡಿ';

  @override
  String get admissionsWhatsApp => 'WhatsApp';

  @override
  String get admissionsEdit => 'ತಿದ್ದಿ';

  @override
  String get admissionsDelete => 'ಅಳಿಸಿ';

  @override
  String admissionsCannotOpen(String number) {
    return 'ಈ ಫೋನ್‌ಗೆ ಅದನ್ನು ತೆರೆಯಲಾಗಲಿಲ್ಲ. ಸಂಖ್ಯೆ $number.';
  }

  @override
  String admissionsWhatsAppMessage(String institution, String name, String className) {
    return 'ನಮಸ್ಕಾರ, ನಾವು $institution ನಿಂದ. $className ತರಗತಿಗೆ $name ಅವರ ಬಗ್ಗೆ ಅನುಸರಣೆ ಸಂದೇಶ ಇದು.';
  }

  @override
  String admissionsClassAndNumber(String className, String number) {
    return '$className · $number';
  }

  @override
  String admissionsFollowUpOn(String date) {
    return '$date ರಂದು ಅನುಸರಿಸಿ';
  }

  @override
  String admissionsAssignedTo(String name) {
    return 'ನಿಯೋಜಿತರು: $name';
  }

  @override
  String get admissionsDeleteTitle => 'ಈ ವಿಚಾರಣೆ ಅಳಿಸುವುದೇ?';

  @override
  String admissionsDeleteMessage(String name) {
    return '$name ಅವರು ಇನ್ನು ಪಟ್ಟಿಯಲ್ಲಿರುವುದಿಲ್ಲ.';
  }

  @override
  String get admissionsDeleteConfirm => 'ಅಳಿಸಿ';

  @override
  String admissionsDeleted(String name) {
    return '$name ಅವರ ವಿಚಾರಣೆ ಅಳಿಸಲಾಗಿದೆ';
  }

  @override
  String get enquiryStatusNew => 'ಹೊಸದು';

  @override
  String get enquiryStatusFollowUp => 'ಅನುಸರಣೆ';

  @override
  String get enquiryStatusVisited => 'ಭೇಟಿ ನೀಡಿದ್ದಾರೆ';

  @override
  String get enquiryStatusInterested => 'ಆಸಕ್ತಿ ಇದೆ';

  @override
  String get enquiryStatusAdmitted => 'ಪ್ರವೇಶ ಪಡೆದಿದ್ದಾರೆ';

  @override
  String get enquiryStatusNotInterested => 'ಆಸಕ್ತಿ ಇಲ್ಲ';

  @override
  String get enquiryStatusClosed => 'ಮುಕ್ತಾಯ';

  @override
  String get enquirySourceWalkIn => 'ನೇರ ಭೇಟಿ';

  @override
  String get enquirySourcePhoneCall => 'ಫೋನ್ ಕರೆ';

  @override
  String get enquirySourceReference => 'ಪರಿಚಯದವರಿಂದ';

  @override
  String get enquirySourceNewspaper => 'ದಿನಪತ್ರಿಕೆ';

  @override
  String get enquirySourcePamphlet => 'ಕರಪತ್ರ';

  @override
  String get enquirySourceHoarding => 'ಹೋರ್ಡಿಂಗ್';

  @override
  String get enquirySourceWebsite => 'ವೆಬ್‌ಸೈಟ್';

  @override
  String get enquirySourceSocialMedia => 'ಸಾಮಾಜಿಕ ಮಾಧ್ಯಮ';

  @override
  String get enquirySourceOther => 'ಇತರೆ';

  @override
  String get enquiryAddTitle => 'ವಿಚಾರಣೆ ಸೇರಿಸಿ';

  @override
  String get enquiryEditTitle => 'ವಿಚಾರಣೆ ತಿದ್ದಿ';

  @override
  String get enquirySave => 'ಉಳಿಸಿ';

  @override
  String enquirySaved(String name) {
    return '$name ಅವರ ವಿಚಾರಣೆ ಉಳಿಸಲಾಗಿದೆ';
  }

  @override
  String get enquiryDetailTitle => 'ವಿಚಾರಣೆ';

  @override
  String get enquiryDetailPhone => 'ಫೋನ್';

  @override
  String get enquiryDetailAlternate => 'ಪರ್ಯಾಯ ಸಂಖ್ಯೆ';

  @override
  String get enquiryFollowUpAction => 'ಅನುಸರಣೆ ದಾಖಲಿಸಿ';

  @override
  String get enquiryFollowUpTitle => 'ಅನುಸರಣೆ ದಾಖಲಿಸಿ';

  @override
  String get enquiryFollowUpStatus => 'ಸ್ಥಿತಿ';

  @override
  String get enquiryFollowUpSave => 'ಅನುಸರಣೆ ಉಳಿಸಿ';

  @override
  String enquiryFollowUpSaved(String name) {
    return '$name ಅವರ ಅನುಸರಣೆ ಉಳಿಸಲಾಗಿದೆ';
  }

  @override
  String get enquiryFollowUpNoDate =>
      'ವಿಚಾರಣೆ \"ಪ್ರವೇಶ ಪಡೆದಿದ್ದಾರೆ\", \"ಆಸಕ್ತಿ ಇಲ್ಲ\" ಅಥವಾ \"ಮುಕ್ತಾಯ\" ಆದಮೇಲೆ ದಿನಾಂಕ ಬೇಕಿಲ್ಲ.';

  @override
  String get enquiryConvert => 'ವಿದ್ಯಾರ್ಥಿಯಾಗಿ ಬದಲಿಸಿ';

  @override
  String get enquiryConvertedNote => 'ಈ ವಿಚಾರಣೆ ವಿದ್ಯಾರ್ಥಿ ದಾಖಲೆಯಾಗಿದೆ.';

  @override
  String get enquirySectionQuick => 'ಮಗು';

  @override
  String get enquirySectionMore => 'ಹೆಚ್ಚಿನ ವಿವರಗಳು';

  @override
  String get enquirySectionParents => 'ಪೋಷಕರು';

  @override
  String get enquirySectionFollowUp => 'ಅನುಸರಣೆ';

  @override
  String get enquiryFieldStudent => 'ವಿದ್ಯಾರ್ಥಿಯ ಹೆಸರು';

  @override
  String get enquiryFieldClass => 'ತರಗತಿ';

  @override
  String get enquiryFieldEmail => 'ಇಮೇಲ್';

  @override
  String get enquiryFieldFatherName => 'ತಂದೆಯ ಹೆಸರು';

  @override
  String get enquiryFieldMotherName => 'ತಾಯಿಯ ಹೆಸರು';

  @override
  String get enquiryFieldFatherPhone => 'ತಂದೆಯ ಫೋನ್';

  @override
  String get enquiryFieldMotherPhone => 'ತಾಯಿಯ ಫೋನ್';

  @override
  String get enquiryFieldFatherOccupation => 'ತಂದೆಯ ವೃತ್ತಿ';

  @override
  String get enquiryFieldMotherOccupation => 'ತಾಯಿಯ ವೃತ್ತಿ';

  @override
  String get enquiryFieldAddress => 'ಮನೆ ವಿಳಾಸ';

  @override
  String get enquiryFieldPreviousSchool => 'ಹಿಂದಿನ ಶಾಲೆ';

  @override
  String get enquiryFieldSource => 'ನಮ್ಮ ಬಗ್ಗೆ ಹೇಗೆ ತಿಳಿಯಿತು';

  @override
  String get enquiryFieldSourceDetail => 'ಮೂಲದ ವಿವರ';

  @override
  String get enquiryFieldFollowUpDate => 'ಅನುಸರಣೆ ದಿನಾಂಕ';

  @override
  String get enquiryFieldRemarks => 'ಷರಾ';

  @override
  String get enquiryFieldAssignedTo => 'ನಿಯೋಜಿತರು';

  @override
  String get enquiryUnassigned => 'ನಿಯೋಜಿಸಿಲ್ಲ';

  @override
  String get errorEnquiryNotFound => 'ಈ ವಿಚಾರಣೆ ಸಿಗಲಿಲ್ಲ. ಅದನ್ನು ಅಳಿಸಿರಬಹುದು.';

  @override
  String get errorStudentEnquiryAlreadyConverted => 'ಈ ವಿಚಾರಣೆ ಈಗಾಗಲೇ ವಿದ್ಯಾರ್ಥಿ ದಾಖಲೆಯಾಗಿದೆ, ಹಾಗಾಗಿ ಮತ್ತೆ ಬದಲಿಸಲಾಗದು.';

  @override
  String get errorStudentEnquiryNotAdmitted =>
      '\"ಪ್ರವೇಶ ಪಡೆದಿದ್ದಾರೆ\" ಎಂದು ಗುರುತಿಸಿದ ವಿಚಾರಣೆಯನ್ನು ಮಾತ್ರ ವಿದ್ಯಾರ್ಥಿಯಾಗಿ ಬದಲಿಸಬಹುದು.';

  @override
  String get errorEnquiryAlreadyConverted => 'ಈ ವಿಚಾರಣೆ ಈಗಾಗಲೇ ವಿದ್ಯಾರ್ಥಿ ದಾಖಲೆಯಾಗಿದೆ, ಹಾಗಾಗಿ ಬದಲಿಸಲಾಗದು.';

  @override
  String get errorEnquiryFollowUpPast => 'ಅನುಸರಣೆ ದಿನಾಂಕ ಕಳೆದ ದಿನವಾಗಿರಬಾರದು.';

  @override
  String get errorEnquiryYearNotActive =>
      'ಈ ಶಾಲೆಯಲ್ಲಿ ಪ್ರಸ್ತುತ ಶೈಕ್ಷಣಿಕ ವರ್ಷವಿಲ್ಲ. \"ಶಾಲೆಯ ಸೆಟಪ್\" ನಲ್ಲಿ ಒಂದನ್ನು ಪ್ರಸ್ತುತ ಮಾಡಿ.';

  @override
  String get errorEnquiryNoClasses => 'ವಿಚಾರಣೆ ಸೇರಿಸುವ ಮೊದಲು ಈ ಶಾಲೆಗೆ ತರಗತಿ ಸೇರಿಸಿ.';

  @override
  String get adsManageTitle => 'ಜಾಹೀರಾತು ನಿರ್ವಹಣೆ';

  @override
  String get adsTitle => 'ಜಾಹೀರಾತುಗಳು';

  @override
  String get adsAdd => 'ಬ್ಯಾನರ್ ಸೇರಿಸಿ';

  @override
  String get adsEmptyTitle => 'ಇನ್ನೂ ಬ್ಯಾನರ್‌ಗಳಿಲ್ಲ';

  @override
  String get adsEmptyMessage => 'ಮುಖಪುಟಕ್ಕೆ ಜಾಹೀರಾತು ಬ್ಯಾನರ್ ಸೇರಿಸಲು \"ಬ್ಯಾನರ್ ಸೇರಿಸಿ\" ಒತ್ತಿ.';

  @override
  String get adLive => 'ಈಗ ತೋರಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get adNotLive => 'ತೋರಿಸುತ್ತಿಲ್ಲ';

  @override
  String adDates(String start, String end) {
    return '$start ರಿಂದ $end';
  }

  @override
  String get adAudienceEveryone => 'ಎಲ್ಲರಿಗೂ';

  @override
  String get adAudienceParents => 'ಪೋಷಕರು ಮತ್ತು ವಿದ್ಯಾರ್ಥಿಗಳು';

  @override
  String get adAudienceStaff => 'ಸಿಬ್ಬಂದಿ';

  @override
  String adPictureLabel(String title) {
    return 'ಬ್ಯಾನರ್ ಚಿತ್ರ: $title';
  }

  @override
  String get adEdit => 'ಬ್ಯಾನರ್ ತಿದ್ದಿ';

  @override
  String get adDelete => 'ಬ್ಯಾನರ್ ತೆಗೆಯಿರಿ';

  @override
  String get adCopyLink => 'ಚಿತ್ರದ ಲಿಂಕ್ ನಕಲಿಸಿ';

  @override
  String get adLinkCopied => 'ಚಿತ್ರದ ಲಿಂಕ್ ನಕಲಿಸಲಾಗಿದೆ';

  @override
  String get adDeleteTitle => 'ಈ ಬ್ಯಾನರ್ ತೆಗೆಯುವುದೇ?';

  @override
  String get adDeleteMessage => 'ಈ ಜಾಹೀರಾತು ಬ್ಯಾನರ್ ತೆಗೆಯಲು ನೀವು ಖಚಿತವಾಗಿ ಬಯಸುವಿರಾ?';

  @override
  String get adDeleteConfirm => 'ತೆಗೆಯಿರಿ';

  @override
  String get adDeleted => 'ಬ್ಯಾನರ್ ತೆಗೆಯಲಾಗಿದೆ';

  @override
  String get adAddTitle => 'ಹೊಸ ಬ್ಯಾನರ್';

  @override
  String get adEditTitle => 'ಬ್ಯಾನರ್ ತಿದ್ದಿ';

  @override
  String get adFieldTitle => 'ಶೀರ್ಷಿಕೆ';

  @override
  String get adFieldLink => 'ಲಿಂಕ್ (ಐಚ್ಛಿಕ)';

  @override
  String get adFieldLinkHelper => 'https:// ನಿಂದ ಆರಂಭವಾಗಬೇಕು';

  @override
  String get adFieldStart => 'ಆರಂಭ ದಿನಾಂಕ';

  @override
  String get adFieldEnd => 'ಕೊನೆಯ ದಿನಾಂಕ';

  @override
  String get adFieldAudience => 'ಯಾರಿಗೆ ತೋರಿಸಬೇಕು';

  @override
  String get adFieldOrder => 'ತೋರಿಸುವ ಕ್ರಮ';

  @override
  String get adFieldOrderHelper => 'ಕಡಿಮೆ ಸಂಖ್ಯೆ ಮೊದಲು ಬರುತ್ತದೆ. 0 ರಿಂದ 999.';

  @override
  String get adFieldPicture => 'ಬ್ಯಾನರ್ ಚಿತ್ರ';

  @override
  String get adPictureChooseInstitution => 'ಮೊದಲು ಸಂಸ್ಥೆ ಆಯ್ಕೆ ಮಾಡಿ, ನಂತರ ಚಿತ್ರ ಸೇರಿಸಿ.';

  @override
  String get adPictureFromLink => 'ಅಥವಾ ಲಿಂಕ್‌ನಿಂದ ಚಿತ್ರ ನಕಲಿಸಿ';

  @override
  String get adPictureLinkField => 'ಚಿತ್ರದ ಲಿಂಕ್';

  @override
  String get adPictureUseLink => 'ಈ ಲಿಂಕ್ ಬಳಸಿ';

  @override
  String adPictureCopied(String url) {
    return '$url ನಿಂದ ಚಿತ್ರ ನಕಲಿಸಲಾಗಿದೆ';
  }

  @override
  String get adPictureRemove => 'ಚಿತ್ರ ತೆಗೆಯಿರಿ';

  @override
  String get adSave => 'ಉಳಿಸಿ';

  @override
  String get adSaved => 'ಬ್ಯಾನರ್ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get adUploadingWait => 'ಉಳಿಸುವ ಮೊದಲು ಚಿತ್ರ ಅಪ್‌ಲೋಡ್ ಮುಗಿಯುವವರೆಗೆ ಕಾಯಿರಿ.';

  @override
  String get errorAdNotFound => 'ಈ ಬ್ಯಾನರ್ ಇನ್ನು ಇಲ್ಲ.';

  @override
  String get errorAdScopeNotAllowed =>
      'ಇಡೀ ಸೊಸೈಟಿಯ ಬ್ಯಾನರ್ ಅನ್ನು ಮಾಲೀಕರು ಮಾತ್ರ ಸೇರಿಸಬಹುದು ಅಥವಾ ಬದಲಿಸಬಹುದು. ಅಡ್ಮಿನ್ ತಮ್ಮ ಸಂಸ್ಥೆಯ ಬ್ಯಾನರ್‌ಗಳನ್ನು ನಿರ್ವಹಿಸುತ್ತಾರೆ.';

  @override
  String get errorAdEndBeforeStart => 'ಕೊನೆಯ ದಿನಾಂಕ ಆರಂಭ ದಿನಾಂಕಕ್ಕಿಂತ ಮೊದಲಿದೆ.';

  @override
  String get errorAdUrlInvalid => 'https:// ನಿಂದ ಆರಂಭವಾಗುವ ವಿಳಾಸ ನಮೂದಿಸಿ';

  @override
  String get errorAdPictureRequired => 'ಬ್ಯಾನರ್ ಚಿತ್ರ ಸೇರಿಸಿ.';

  @override
  String get errorAdPictureInvalid => 'ಈ ಚಿತ್ರ ಬಳಸಲಾಗದು. ಬೇರೊಂದನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get errorAdNoInstitutions => 'ಬ್ಯಾನರ್ ಸೇರಿಸಲು ಯಾವ ಸಂಸ್ಥೆಯೂ ಇಲ್ಲ.';

  @override
  String get errorAdUrlNotAllowed => 'ಈ ವಿಳಾಸ ಬಳಸಲಾಗದು. ಚಿತ್ರದ ಸಾರ್ವಜನಿಕ https ವಿಳಾಸ ಬಳಸಿ.';

  @override
  String get errorAdUrlFetchFailed => 'ಈ ವಿಳಾಸದಿಂದ ಚಿತ್ರ ಓದಲಾಗಲಿಲ್ಲ. ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get notesTitle => 'ನನ್ನ ಟಿಪ್ಪಣಿಗಳು';

  @override
  String get notesAdd => 'ಟಿಪ್ಪಣಿ ಸೇರಿಸಿ';

  @override
  String get notesEmptyTitle => 'ಇನ್ನೂ ಟಿಪ್ಪಣಿಗಳಿಲ್ಲ';

  @override
  String get notesEmptyMessage => 'ನೀವು ಬರೆಯುವ ಟಿಪ್ಪಣಿಗಳು ಖಾಸಗಿ. ಬೇರೆ ಯಾರೂ ಓದಲಾಗದು.';

  @override
  String get notesPinned => 'ಪಿನ್ ಮಾಡಿದವು';

  @override
  String get noteTitle => 'ಟಿಪ್ಪಣಿ';

  @override
  String get noteAddTitle => 'ಹೊಸ ಟಿಪ್ಪಣಿ';

  @override
  String get noteEditTitle => 'ಟಿಪ್ಪಣಿ ತಿದ್ದಿ';

  @override
  String get noteFieldTitle => 'ಶೀರ್ಷಿಕೆ (ಐಚ್ಛಿಕ)';

  @override
  String get noteFieldContent => 'ಟಿಪ್ಪಣಿ';

  @override
  String get noteSave => 'ಉಳಿಸಿ';

  @override
  String get noteSaved => 'ಟಿಪ್ಪಣಿ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get notePin => 'ಟಿಪ್ಪಣಿ ಪಿನ್ ಮಾಡಿ';

  @override
  String get noteUnpin => 'ಪಿನ್ ತೆಗೆಯಿರಿ';

  @override
  String get noteEdit => 'ಟಿಪ್ಪಣಿ ತಿದ್ದಿ';

  @override
  String get noteDelete => 'ಟಿಪ್ಪಣಿ ಅಳಿಸಿ';

  @override
  String get noteDeleteTitle => 'ಈ ಟಿಪ್ಪಣಿ ಅಳಿಸುವುದೇ?';

  @override
  String get noteDeleteMessage => 'ಟಿಪ್ಪಣಿ ಶಾಶ್ವತವಾಗಿ ಅಳಿಸಲ್ಪಡುತ್ತದೆ.';

  @override
  String get noteDeleteConfirm => 'ಅಳಿಸಿ';

  @override
  String get noteDeleted => 'ಟಿಪ್ಪಣಿ ಅಳಿಸಲಾಗಿದೆ';

  @override
  String noteUpdated(String when) {
    return '$when ನವೀಕರಿಸಲಾಗಿದೆ';
  }

  @override
  String get errorNoteNotFound => 'ಈ ಟಿಪ್ಪಣಿ ಇನ್ನು ಇಲ್ಲ.';

  @override
  String get checklistsTitle => 'ನನ್ನ ಪರಿಶೀಲನಾ ಪಟ್ಟಿಗಳು';

  @override
  String get checklistsAdd => 'ಪರಿಶೀಲನಾ ಪಟ್ಟಿ ಸೇರಿಸಿ';

  @override
  String get checklistsEmptyTitle => 'ಇನ್ನೂ ಪರಿಶೀಲನಾ ಪಟ್ಟಿಗಳಿಲ್ಲ';

  @override
  String get checklistsEmptyMessage => 'ನೀವು ಮಾಡುವ ಪರಿಶೀಲನಾ ಪಟ್ಟಿಗಳು ಖಾಸಗಿ. ಬೇರೆ ಯಾರೂ ಓದಲಾಗದು.';

  @override
  String checklistProgress(int done, int total) {
    return '$total ರಲ್ಲಿ $done ಮುಗಿದಿದೆ';
  }

  @override
  String checklistProgressLabel(String title, int done, int total) {
    return '$title, $total ರಲ್ಲಿ $done ಅಂಶಗಳು ಮುಗಿದಿವೆ';
  }

  @override
  String get checklistStatusCompleted => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get checklistStatusInProgress => 'ಪ್ರಗತಿಯಲ್ಲಿದೆ';

  @override
  String get checklistTitle => 'ಪರಿಶೀಲನಾ ಪಟ್ಟಿ';

  @override
  String get checklistNoPoints => 'ಈ ಪಟ್ಟಿಯಲ್ಲಿ ಅಂಶಗಳಿಲ್ಲ.';

  @override
  String get checklistAddPoint => 'ಅಂಶ ಸೇರಿಸಿ';

  @override
  String get checklistAddPointTitle => 'ಹೊಸ ಅಂಶ';

  @override
  String get checklistAddPointMessage => 'ಏನು ಮಾಡಬೇಕಿದೆ?';

  @override
  String get checklistPointLabel => 'ಅಂಶ';

  @override
  String get checklistPointTooShort => 'ಅಂಶ ಬರೆಯಿರಿ.';

  @override
  String get checklistPointAdd => 'ಸೇರಿಸಿ';

  @override
  String get checklistRemovePoint => 'ಅಂಶ ತೆಗೆಯಿರಿ';

  @override
  String get checklistMarkAllDone => 'ಎಲ್ಲವನ್ನೂ ಮುಗಿದಿದೆ ಎಂದು ಗುರುತಿಸಿ';

  @override
  String get checklistRename => 'ಪಟ್ಟಿಯ ಹೆಸರು ಬದಲಿಸಿ';

  @override
  String get checklistRenameMessage => 'ಪರಿಶೀಲನಾ ಪಟ್ಟಿಗೆ ಹೊಸ ಹೆಸರು ನೀಡಿ.';

  @override
  String get checklistNameLabel => 'ಹೆಸರು';

  @override
  String get checklistNameTooShort => 'ಹೆಸರು ಬರೆಯಿರಿ.';

  @override
  String get checklistRenameConfirm => 'ಉಳಿಸಿ';

  @override
  String get checklistDelete => 'ಪಟ್ಟಿ ಅಳಿಸಿ';

  @override
  String get checklistDeleteTitle => 'ಈ ಪರಿಶೀಲನಾ ಪಟ್ಟಿ ಅಳಿಸುವುದೇ?';

  @override
  String get checklistDeleteMessage => 'ಪಟ್ಟಿ ಮತ್ತು ಅದರ ಅಂಶಗಳು ಶಾಶ್ವತವಾಗಿ ಅಳಿಸಲ್ಪಡುತ್ತವೆ.';

  @override
  String get checklistDeleteConfirm => 'ಅಳಿಸಿ';

  @override
  String get checklistDeleted => 'ಪರಿಶೀಲನಾ ಪಟ್ಟಿ ಅಳಿಸಲಾಗಿದೆ';

  @override
  String get checklistAddTitle => 'ಹೊಸ ಪರಿಶೀಲನಾ ಪಟ್ಟಿ';

  @override
  String get checklistFieldTitle => 'ಶೀರ್ಷಿಕೆ';

  @override
  String checklistPointN(int number) {
    return 'ಅಂಶ $number';
  }

  @override
  String get checklistAddAnotherPoint => 'ಇನ್ನೊಂದು ಅಂಶ ಸೇರಿಸಿ';

  @override
  String get checklistSave => 'ಉಳಿಸಿ';

  @override
  String get checklistSaved => 'ಪರಿಶೀಲನಾ ಪಟ್ಟಿ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get checklistNeedsPoint => 'ಕನಿಷ್ಠ ಒಂದು ಅಂಶ ಸೇರಿಸಿ.';

  @override
  String get checklistTooManyPoints => 'ಒಂದು ಪಟ್ಟಿಯಲ್ಲಿ 100 ಅಂಶಗಳವರೆಗೆ ಇರಬಹುದು.';

  @override
  String get errorChecklistNotFound => 'ಈ ಪರಿಶೀಲನಾ ಪಟ್ಟಿ ಇನ್ನು ಇಲ್ಲ.';

  @override
  String get inboxSend => 'ಸೂಚನೆ ಕಳುಹಿಸಿ';

  @override
  String get sendNotificationTitle => 'ಸೂಚನೆ ಕಳುಹಿಸಿ';

  @override
  String sendNotifyTitle(String name) {
    return '$name ಅವರಿಗೆ ತಿಳಿಸಿ';
  }

  @override
  String get sendTo => 'ಯಾರಿಗೆ ಕಳುಹಿಸಬೇಕು';

  @override
  String get sendToHint => 'ಯಾರಿಗೆ ಹೋಗಬೇಕು ಎಂದು ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get sendToPerson => 'ಗೆ';

  @override
  String get sendAudienceAll => 'ಎಲ್ಲರಿಗೂ';

  @override
  String get sendAudienceTeachers => 'ಶಿಕ್ಷಕರಿಗೆ ಮಾತ್ರ';

  @override
  String get sendAudienceStudents => 'ವಿದ್ಯಾರ್ಥಿಗಳು ಮತ್ತು ಪೋಷಕರಿಗೆ ಮಾತ್ರ';

  @override
  String get sendAudienceSection => 'ಒಂದು ವಿಭಾಗದ ವಿದ್ಯಾರ್ಥಿಗಳಿಗೆ';

  @override
  String get sendInstitution => 'ಸಂಸ್ಥೆ';

  @override
  String get sendAllInstitutions => 'ನನ್ನ ಎಲ್ಲಾ ಸಂಸ್ಥೆಗಳು';

  @override
  String get sendSection => 'ವಿಭಾಗ';

  @override
  String get sendSectionHint => 'ವಿಭಾಗ ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get sendNoSections => 'ಕಳುಹಿಸಲು ನಿಮಗೆ ಯಾವ ವಿಭಾಗವೂ ಇಲ್ಲ.';

  @override
  String get sendNoAudiences => 'ನೀವು ಸೂಚನೆಗಳನ್ನು ಕಳುಹಿಸಲಾಗದು.';

  @override
  String get sendFieldTitle => 'ಶೀರ್ಷಿಕೆ';

  @override
  String get sendFieldBody => 'ವಿವರಣೆ';

  @override
  String get sendAction => 'ಕಳುಹಿಸಿ';

  @override
  String sendSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಜನರಿಗೆ ಕಳುಹಿಸಲಾಗಿದೆ.',
      one: '$count ವ್ಯಕ್ತಿಗೆ ಕಳುಹಿಸಲಾಗಿದೆ.',
      zero: 'ಕಳುಹಿಸಲಾಗಿದೆ, ಆದರೆ ತಿಳಿಸಲು ಯಾರೂ ಇರಲಿಲ್ಲ.',
    );
    return '$_temp0';
  }

  @override
  String get errorAudienceNotAllowed => 'ಈ ಗುಂಪಿಗೆ ನೀವು ಕಳುಹಿಸಲಾಗದು.';

  @override
  String get errorSendNotFound => 'ಆ ವಿಭಾಗ ಅಥವಾ ವ್ಯಕ್ತಿ ಇನ್ನು ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get aiChatTitle => 'Chat Buddy';

  @override
  String get aiChatOpen => 'Chat Buddy';

  @override
  String aiChatGreeting(String name) {
    return 'ನಮಸ್ಕಾರ $name! ಇಂದು ಏನನ್ನು ತಿಳಿಯಲು ಬಯಸುತ್ತೀರಿ?';
  }

  @override
  String get aiChatInputLabel => 'ನಿಮ್ಮ ಪ್ರಶ್ನೆ';

  @override
  String get aiChatInputHint => 'ಟೈಪ್ ಮಾಡಿ ಅಥವಾ ಮೈಕ್ ಒತ್ತಿ';

  @override
  String get aiChatSend => 'ಕಳುಹಿಸಿ';

  @override
  String get aiChatThinking => 'ಯೋಚಿಸುತ್ತಿದೆ';

  @override
  String get aiChatYouSaid => 'ನೀವು ಹೇಳಿದ್ದು';

  @override
  String get aiChatBuddySaid => 'Chat Buddy ಹೇಳಿದ್ದು';

  @override
  String aiChatQuestionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಇಂದು $count ಪ್ರಶ್ನೆಗಳು ಉಳಿದಿವೆ',
      one: 'ಇಂದು $count ಪ್ರಶ್ನೆ ಉಳಿದಿದೆ',
      zero: 'ಇಂದು ಪ್ರಶ್ನೆಗಳು ಉಳಿದಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String get errorAiDisabled => 'ಈ ಶಾಲೆಗೆ ಸಹಾಯಕ ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get errorAiDailyLimit => 'ಇಂದಿನ ಪ್ರಶ್ನೆಗಳ ಮಿತಿ ಮುಗಿದಿದೆ.';

  @override
  String get errorAiMonthlyLimit => 'ಈ ಶಾಲೆಯ ತಿಂಗಳ AI ಮಿತಿ ಮುಗಿದಿದೆ.';

  @override
  String get errorAiPaused => 'ಸಹಾಯಕ ಸದ್ಯ ನಿಲ್ಲಿಸಲಾಗಿದೆ. ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorAiUnavailable => 'ಸಹಾಯಕ ಕಾರ್ಯನಿರತವಾಗಿದೆ, ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get aiVoiceListening => 'ನಾನು ಕೇಳುತ್ತಿದ್ದೇನೆ\nಸಹಜವಾಗಿ ಮಾತನಾಡಿ';

  @override
  String get aiVoiceMicStart => 'ನಿಮ್ಮ ಪ್ರಶ್ನೆ ಹೇಳಿ';

  @override
  String get aiVoiceMicStop => 'ಕೇಳುವುದನ್ನು ನಿಲ್ಲಿಸಿ';

  @override
  String get aiVoiceSpeakerOn => 'ಉತ್ತರಗಳನ್ನು ಗಟ್ಟಿಯಾಗಿ ಓದಿ';

  @override
  String get aiVoiceSpeakerOff => 'ಉತ್ತರಗಳನ್ನು ಗಟ್ಟಿಯಾಗಿ ಓದುವುದನ್ನು ನಿಲ್ಲಿಸಿ';

  @override
  String get errorVoicePermission => 'ಧ್ವನಿ ಬಳಸಲು ಮೈಕ್ ಅನುಮತಿ ಬೇಕು';

  @override
  String get errorVoiceUnavailable => 'ಈ ಸಾಧನದಲ್ಲಿ ಧ್ವನಿ ಇನ್‌ಪುಟ್ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get errorVoiceNoSpeech => 'ಯಾವ ಮಾತೂ ಕೇಳಿಸಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get aiLessonExample => 'ಹೀಗೆ ಯೋಚಿಸಿ';

  @override
  String get aiLessonPicture => 'ಚಿತ್ರ';

  @override
  String get aiLessonFormula => 'ಹೀಗೆ ಬರೆಯುತ್ತೇವೆ';

  @override
  String get aiLessonSteps => 'ಹಂತ ಹಂತವಾಗಿ';

  @override
  String get aiLessonTurn => 'ಈಗ ನಿಮ್ಮ ಸರದಿ';

  @override
  String get aiFollowSimpler => 'ಇನ್ನೂ ಸರಳವಾಗಿ ವಿವರಿಸಿ';

  @override
  String get aiFollowExample => 'ಒಂದು ಉದಾಹರಣೆ ತೋರಿಸಿ';

  @override
  String get aiFollowQuiz => 'ನನಗೆ ಪ್ರಶ್ನೆ ಕೇಳಿ';

  @override
  String get aiReport => 'ವರದಿ ಮಾಡಿ';

  @override
  String get aiReportedLabel => 'ವರದಿಯಾಗಿದೆ';

  @override
  String get aiReportTitle => 'ಈ ಉತ್ತರದ ಬಗ್ಗೆ ವರದಿ ಮಾಡಿ';

  @override
  String get aiReportQuestion => 'ಈ ಉತ್ತರದಲ್ಲಿ ಏನು ತಪ್ಪಿತ್ತು?';

  @override
  String get aiReportWrong => 'ತಪ್ಪು ಉತ್ತರ';

  @override
  String get aiReportUnsafe => 'ಅನುಮಾನಾಸ್ಪದ ಅಥವಾ ಅಸುರಕ್ಷಿತ';

  @override
  String get aiReportOther => 'ಇತರೆ';

  @override
  String get aiReportComment => 'ಅಭಿಪ್ರಾಯ';

  @override
  String get aiReportCommentMissing => 'ಏನು ತಪ್ಪಿತ್ತು ಎಂದು ತಿಳಿಸಿ.';

  @override
  String get aiReportSend => 'ವರದಿ ಕಳುಹಿಸಿ';

  @override
  String get aiReportSent => 'ಧನ್ಯವಾದಗಳು. BravyNix ಈ ಉತ್ತರವನ್ನು ಪರಿಶೀಲಿಸುತ್ತದೆ.';

  @override
  String get aiReportAlready => 'ನೀವು ಈ ಉತ್ತರದ ಬಗ್ಗೆ ಈಗಾಗಲೇ ವರದಿ ಮಾಡಿದ್ದೀರಿ.';

  @override
  String get errorAiReportNotFound => 'ಈ ಉತ್ತರ ಇಂದಿನ ಚಾಟ್‌ನಲ್ಲಿ ಇನ್ನು ಇಲ್ಲ.';

  @override
  String get aiReportsTitle => 'AI ವರದಿಗಳು';

  @override
  String get aiReportsIntro =>
      'ವಿದ್ಯಾರ್ಥಿಗಳು ಅಥವಾ ಪೋಷಕರು ವರದಿ ಮಾಡಿದ AI ಸಹಾಯಕದ ಉತ್ತರಗಳು. ಕಾರಣ ಮತ್ತು BravyNix ಮಾಡಿದ್ದನ್ನು ನೋಡುತ್ತೀರಿ, ಚಾಟ್ ಎಂದಿಗೂ ಅಲ್ಲ.';

  @override
  String get aiReportsEmptyTitle => 'AI ವರದಿಗಳಿಲ್ಲ';

  @override
  String get aiReportsEmptyMessage => 'ಯಾವ ವಿದ್ಯಾರ್ಥಿ ಅಥವಾ ಪೋಷಕರೂ ಉತ್ತರದ ಬಗ್ಗೆ ವರದಿ ಮಾಡಿಲ್ಲ.';

  @override
  String get aiReportsEmptyFiltered => 'ಈ ಸ್ಥಿತಿಯ ವರದಿ ಇಲ್ಲ.';

  @override
  String get aiReportsStatusAll => 'ಎಲ್ಲಾ';

  @override
  String get aiReportStatusNew => 'ಹೊಸದು';

  @override
  String get aiReportStatusInReview => 'ಪರಿಶೀಲನೆಯಲ್ಲಿದೆ';

  @override
  String get aiReportStatusResolved => 'ಬಗೆಹರಿದಿದೆ';

  @override
  String get aiReportDetailTitle => 'AI ವರದಿ';

  @override
  String get aiReportReasonLabel => 'ಕಾರಣ';

  @override
  String get aiReportReportedOnLabel => 'ವರದಿ ಮಾಡಿದ ದಿನ';

  @override
  String get aiReportsCommentLabel => 'ವಿದ್ಯಾರ್ಥಿ ಅಥವಾ ಪೋಷಕರ ಅಭಿಪ್ರಾಯ';

  @override
  String get aiReportAnswerTitle => 'ವರದಿಯಾದ ಉತ್ತರ';

  @override
  String get aiReportWhatWasDone => 'BravyNix ಮಾಡಿದ್ದು';

  @override
  String get aiReportResolvedOnLabel => 'ಬಗೆಹರಿದ ದಿನ';

  @override
  String get aiReportChatDeleted => 'ವರದಿ ಬಗೆಹರಿದಾಗ ವರದಿಯಾದ ಉತ್ತರ ಮತ್ತು ಚಾಟ್ ಅಳಿಸಲಾಗಿದೆ.';

  @override
  String get aiReportWaiting => 'BravyNix ಇನ್ನೂ ಈ ವರದಿಯನ್ನು ನೋಡಿಲ್ಲ.';

  @override
  String get aiReportInReviewNote => 'BravyNix ಈ ವರದಿಯನ್ನು ಪರಿಶೀಲಿಸುತ್ತಿದೆ.';

  @override
  String get errorAiReportMissing => 'ಈ ವರದಿ ಸಿಗಲಿಲ್ಲ. ಅದು ಬೇರೆ ಶಾಲೆಗೆ ಸೇರಿರಬಹುದು.';
}
