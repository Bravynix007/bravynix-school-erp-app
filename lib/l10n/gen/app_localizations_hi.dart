// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Bravynix ERP';

  @override
  String get languageName => 'हिन्दी';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get authSplashTitle => 'Bravynix ERP';

  @override
  String get authTagline => 'आपके स्कूल की हर ज़रूरत, एक ही जगह';

  @override
  String get authEmailExample => 'you@example.com';

  @override
  String get authSignInHelp => 'मदद चाहिए? अपने स्कूल के ऑफ़िस से संपर्क करें।';

  @override
  String get authCheckingSession => 'आपका साइन इन जाँचा जा रहा है…';

  @override
  String get authRestoreTitle => 'ऐप नहीं खुल सका';

  @override
  String get loginTitle => 'फिर से स्वागत है';

  @override
  String get loginSubtitle => 'अपना ईमेल लिखें। हम 6 अंकों का कोड भेजेंगे।';

  @override
  String get emailLabel => 'ईमेल पता';

  @override
  String get emailRequired => 'अपना ईमेल पता लिखें।';

  @override
  String get emailInvalid => 'सही ईमेल पता लिखें।';

  @override
  String get sendCode => 'कोड भेजें';

  @override
  String get codeTitle => 'कोड लिखें';

  @override
  String get codeSubtitle => 'अगर यह ईमेल रजिस्टर है, तो कोड भेज दिया गया है।';

  @override
  String get codeLabel => '6 अंकों का कोड';

  @override
  String get codeRequired => 'सभी छह अंक लिखें।';

  @override
  String get verify => 'पुष्टि करें';

  @override
  String resendIn(String time) {
    return '$time बाद कोड फिर भेजें';
  }

  @override
  String get resendCode => 'कोड फिर भेजें';

  @override
  String get useDifferentEmail => 'दूसरा ईमेल इस्तेमाल करें';

  @override
  String errorOtpInvalid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कोशिशें बाकी हैं',
      one: '$count कोशिश बाकी है',
    );
    return 'गलत कोड। $_temp0।';
  }

  @override
  String get errorOtpInvalidNoCount => 'गलत कोड।';

  @override
  String get errorOtpExpired => 'इस कोड का समय खत्म हो गया है। नया कोड मँगाएँ।';

  @override
  String get errorOtpAttemptsExceeded => 'बहुत बार गलत कोड डाला गया। नया कोड मँगाएँ।';

  @override
  String errorOtpAttemptsLocked(String duration) {
    return 'बहुत बार गलत कोड डाला गया। $duration बाद फिर कोशिश करें।';
  }

  @override
  String get errorOtpResendTooSoon => 'दूसरा कोड मँगाने से पहले एक मिनट रुकें।';

  @override
  String get errorOtpRequestLimit => 'बहुत सारे कोड मँगाए गए। बाद में फिर कोशिश करें।';

  @override
  String get errorAuthLocked => 'बहुत बार साइन इन विफल हुआ। यह ईमेल 30 मिनट के लिए लॉक है।';

  @override
  String errorAuthLockedFor(String duration) {
    return 'बहुत बार साइन इन विफल हुआ। $duration बाद फिर कोशिश करें।';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिनट',
      one: '$count मिनट',
    );
    return '$_temp0';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे',
      one: '$count घंटे',
    );
    return '$_temp0';
  }

  @override
  String get startAgain => 'फिर से शुरू करें';

  @override
  String get errorRateLimited => 'बहुत ज़्यादा कोशिशें हुईं। थोड़ी देर में फिर कोशिश करें।';

  @override
  String get errorAccountBlocked => 'यह खाता ब्लॉक है और ऐप इस्तेमाल नहीं कर सकता।';

  @override
  String get errorNetwork => 'सर्वर तक नहीं पहुँच पा रहे। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get errorOffline => 'इंटरनेट नहीं है। वाई-फ़ाई या मोबाइल डेटा चालू करें और फिर कोशिश करें।';

  @override
  String get dismiss => 'खारिज करें';

  @override
  String get errorGeneric => 'कुछ गड़बड़ हो गई। फिर कोशिश करें।';

  @override
  String get errorDeviceStorage => 'इस फ़ोन पर आपका साइन इन पढ़ा या सेव नहीं हो सका। फिर कोशिश करें।';

  @override
  String errorWithRequestId(String requestId) {
    return 'कुछ गड़बड़ हो गई। संदर्भ: $requestId';
  }

  @override
  String get sessionEndedExpired => 'आपका सेशन खत्म हो गया। फिर से साइन इन करें।';

  @override
  String get sessionEndedBlocked => 'यह खाता ब्लॉक है।';

  @override
  String get sessionEndedElsewhere => 'आपको दूसरे डिवाइस से साइन आउट कर दिया गया।';

  @override
  String get sessionEndedAdminRevoked =>
      'आपका संस्थान एडमिन अधिकार हटा दिया गया। अपनी दूसरी भूमिकाएँ इस्तेमाल करने के लिए फिर साइन इन करें।';

  @override
  String get sessionEndedEmailChanged => 'इस खाते का ईमेल बदल दिया गया है। नए पते से साइन इन करें।';

  @override
  String get sessionEndedGeneric => 'आपका सेशन खत्म हो गया है। फिर से साइन इन करें।';

  @override
  String get signOutIncomplete =>
      'आप साइन आउट हो गए हैं, पर यह फ़ोन आपका साइन इन भुला नहीं सका। पूरा करने के लिए साइन इन करके फिर लॉग आउट करें।';

  @override
  String get updateRequiredTitle => 'अपडेट ज़रूरी है';

  @override
  String get updateRequiredBody => 'ऐप का यह वर्शन अब नहीं चलता। आगे बढ़ने के लिए ऐप अपडेट करें।';

  @override
  String get updateRequiredAction => 'अपडेट करें';

  @override
  String get updateRequiredOpenFailed => 'डाउनलोड लिंक नहीं खुल सका।';

  @override
  String get homeTitle => 'होम';

  @override
  String get inboxTitle => 'सूचनाएँ';

  @override
  String get inboxTabOnlyForYou => 'सिर्फ़ आपके लिए';

  @override
  String get inboxTabAll => 'सभी';

  @override
  String get inboxTabAllTeachers => 'सभी शिक्षक';

  @override
  String get inboxTabAllStudents => 'सभी विद्यार्थी';

  @override
  String get inboxMarkAllRead => 'सब पढ़ा हुआ करें';

  @override
  String get inboxClear => 'सब हटाएँ';

  @override
  String get inboxClearTitle => 'सूचनाएँ हटाएँ?';

  @override
  String inboxClearMessage(String tab) {
    return '\"$tab\" की हर सूचना हमेशा के लिए मिट जाएगी।';
  }

  @override
  String get inboxClearConfirm => 'साफ़ करें';

  @override
  String get inboxEmptyTitle => 'अभी यहाँ कुछ नहीं है';

  @override
  String get inboxEmptyMessage => 'आपके स्कूल की नई सूचनाएँ यहाँ दिखेंगी।';

  @override
  String get inboxLoadMore => 'और दिखाएँ';

  @override
  String get inboxUnread => 'नहीं पढ़ी';

  @override
  String get noticeTitle => 'सूचना';

  @override
  String get inboxSettings => 'सूचना सेटिंग';

  @override
  String get notificationSettingsTitle => 'सूचना सेटिंग';

  @override
  String get notificationSettingsIntro =>
      'चुनें कि कौन-सी सूचनाएँ आपके फ़ोन पर आएँ। जिसे आप बंद करेंगे वह आपकी सूची में फिर भी दिखेगी, बस उसका अलर्ट नहीं आएगा।';

  @override
  String get notificationSettingsAlertsOff =>
      'आपके फ़ोन पर इस ऐप की सूचनाएँ बंद हैं। अलर्ट पाने के लिए सेटिंग में उन्हें चालू करें।';

  @override
  String get notificationCategoryAttendance => 'हाज़िरी';

  @override
  String get notificationCategoryAttendanceDetail => 'जब आपका बच्चा अनुपस्थित दर्ज हो';

  @override
  String get notificationCategoryDiary => 'डायरी';

  @override
  String get notificationCategoryDiaryDetail => 'आपके बच्चे की नई डायरी प्रविष्टियाँ';

  @override
  String get notificationCategoryEvent => 'कार्यक्रम और अवकाश';

  @override
  String get notificationCategoryEventDetail => 'नए या बदले हुए कार्यक्रम और अवकाश';

  @override
  String get notificationCategoryExam => 'परीक्षा की डेटशीट और परिणाम';

  @override
  String get notificationCategoryExamDetail => 'डेटशीट, उनमें बदलाव और प्रकाशित परिणाम';

  @override
  String get notificationCategoryFees => 'फ़ीस';

  @override
  String get notificationCategoryFeesDetail => 'याद दिलाने के संदेश, भुगतान और तारीख़ निकल चुकी फ़ीस';

  @override
  String get notificationCategoryAdmission => 'दाख़िले के फ़ॉलो-अप';

  @override
  String get notificationCategoryAdmissionDetail => 'वे पूछताछ जिन पर आज आपको फ़ॉलो-अप करना है';

  @override
  String get notificationCategoryMarksSheet => 'अंक तालिकाएँ';

  @override
  String get notificationCategoryMarksSheetDetail => 'शिक्षकों के जमा किए या बदले हुए अंक';

  @override
  String get notificationCategoryAnnouncement => 'घोषणाएँ';

  @override
  String get notificationCategoryAnnouncementDetail => 'आपके स्कूल के भेजे संदेश';

  @override
  String get notificationCategoryAiReport => 'AI रिपोर्ट';

  @override
  String get notificationCategoryAiReportDetail => 'आपके स्कूल की एक नई AI रिपोर्ट';

  @override
  String get notificationCategoryPlatformDue => 'प्लेटफ़ॉर्म बकाया';

  @override
  String get notificationCategoryPlatformDueDetail => 'जब BravyNix आपकी सोसाइटी पर कोई बकाया लगाए';

  @override
  String inboxFrom(String sender, String when) {
    return 'भेजने वाले: $sender · $when';
  }

  @override
  String get bellTooltip => 'सूचनाएँ';

  @override
  String bellUnread(int count) {
    return '$count नहीं पढ़ी';
  }

  @override
  String get quickAccessTitle => 'झटपट पहुँच';

  @override
  String get auditTitle => 'ऑडिट';

  @override
  String get auditFilterInstitution => 'संस्थान';

  @override
  String get auditFilterAnyInstitution => 'सभी संस्थान';

  @override
  String get auditFilterFrom => 'इस तारीख़ से';

  @override
  String get auditFilterTo => 'इस तारीख़ तक';

  @override
  String get auditEmptyTitle => 'कुछ दर्ज नहीं है';

  @override
  String get auditEmptyMessage => 'इन फ़िल्टर से कोई प्रविष्टि नहीं मिलती।';

  @override
  String get auditOutcomeSuccess => 'हो गया';

  @override
  String get auditOutcomeDenied => 'मना किया गया';

  @override
  String get auditOutcomeFailed => 'विफल';

  @override
  String get auditViaSupport => 'सपोर्ट एक्सेस';

  @override
  String auditViaSupportBy(String actor) {
    return '$actor, सपोर्ट एक्सेस के साथ';
  }

  @override
  String auditByActor(String name, String role) {
    return '$name · $role';
  }

  @override
  String get auditSystemActor => 'सिस्टम';

  @override
  String get auditUnnamedActor => 'बिना नाम';

  @override
  String get auditDetailTitle => 'ऑडिट प्रविष्टि';

  @override
  String get auditDetailAction => 'कार्रवाई';

  @override
  String get auditDetailBy => 'किसने';

  @override
  String get auditDetailWhen => 'कब';

  @override
  String get auditDetailOutcome => 'नतीजा';

  @override
  String get auditDetailRecord => 'रिकॉर्ड';

  @override
  String get auditDetailReason => 'कारण';

  @override
  String get auditDetailRequest => 'अनुरोध';

  @override
  String get auditChanges => 'क्या बदला';

  @override
  String auditBefore(String value) {
    return 'पहले: $value';
  }

  @override
  String auditAfter(String value) {
    return 'बाद में: $value';
  }

  @override
  String get auditNoValues => 'इस प्रविष्टि के लिए कोई मान दर्ज नहीं हुआ।';

  @override
  String get auditEmptyValue => 'खाली';

  @override
  String get homeGreetingMorning => 'सुप्रभात';

  @override
  String get homeGreetingAfternoon => 'नमस्कार';

  @override
  String get homeGreetingEvening => 'शुभ संध्या';

  @override
  String get homeChildNotFound => 'यह बच्चा नहीं मिला। हो सकता है कि इसकी पहुँच बदल गई हो।';

  @override
  String get homeSomeMissing => 'इस पेज की कुछ जानकारी लोड नहीं हो सकी।';

  @override
  String get homeRefreshFailed => 'रीफ़्रेश नहीं हो सका। पहले लोड की गई जानकारी दिखाई जा रही है।';

  @override
  String homeBannerPicture(String title) {
    return 'विज्ञापन: $title';
  }

  @override
  String get homeBannerOpenFailed => 'लिंक नहीं खुल सका।';

  @override
  String get homeTileStudents => 'कुल विद्यार्थी';

  @override
  String get homeTileStaff => 'शिक्षक और स्टाफ़';

  @override
  String get homeTilePending => 'बाकी दाख़िले';

  @override
  String get homeTilePeriods => 'आज के पीरियड';

  @override
  String get homeTileDiaryDue => 'बाकी डायरी प्रविष्टियाँ';

  @override
  String homeClassTeacher(String section) {
    return 'कक्षा शिक्षक · $section';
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
      other: 'एक हफ़्ता पहले से $count विद्यार्थी ज़्यादा',
      one: 'एक हफ़्ता पहले से $count विद्यार्थी ज़्यादा',
    );
    return '$_temp0';
  }

  @override
  String homeStudentsFewer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'एक हफ़्ता पहले से $count विद्यार्थी कम',
      one: 'एक हफ़्ता पहले से $count विद्यार्थी कम',
    );
    return '$_temp0';
  }

  @override
  String homeStudentsTrendNote(String from, String to) {
    return 'पिछले 8 हफ़्ते $from → $to';
  }

  @override
  String homeStudentsTrendLabel(String from, String to) {
    return 'पिछले 8 हफ़्तों में विद्यार्थी, $from से $to';
  }

  @override
  String homeAdmissionsSplit(int newCount, int visited, int due) {
    return '$newCount नई · $visited आए · $due बाकी';
  }

  @override
  String homeAdmissionsSplitLabel(int newCount, int visited, int due) {
    return '$newCount नई पूछताछ, $visited आ चुके, $due फ़ॉलो-अप बाकी';
  }

  @override
  String get homeWeekAttendanceTitle => 'इस हफ़्ते की हाज़िरी';

  @override
  String homeAttendancePercent(String percent) {
    return '$percent%';
  }

  @override
  String get homeAttendanceNone => 'इस हफ़्ते कोई हाज़िरी नहीं ली गई।';

  @override
  String homeAttendanceUp(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '▲ पिछले हफ़्ते से $points अंक',
      one: '▲ पिछले हफ़्ते से $points अंक',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceDown(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '▼ पिछले हफ़्ते से $points अंक',
      one: '▼ पिछले हफ़्ते से $points अंक',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceUpSpoken(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'पिछले हफ़्ते से $points अंक ऊपर',
      one: 'पिछले हफ़्ते से $points अंक ऊपर',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceDownSpoken(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'पिछले हफ़्ते से $points अंक नीचे',
      one: 'पिछले हफ़्ते से $points अंक नीचे',
    );
    return '$_temp0';
  }

  @override
  String get homeAttendanceSame => 'पिछले हफ़्ते जितनी';

  @override
  String homeAttendanceDayReading(String day, String percent) {
    return '$day · $percent%';
  }

  @override
  String homeAttendanceDayNone(String day) {
    return '$day · हाज़िरी नहीं ली';
  }

  @override
  String homeAttendanceDaySpoken(String day, String percent) {
    return '$day, $percent% उपस्थित';
  }

  @override
  String homeAttendanceDayNoneSpoken(String day) {
    return '$day, हाज़िरी नहीं ली गई';
  }

  @override
  String get homeFeesCollected => 'जमा हुई फ़ीस';

  @override
  String get homeFeesDues => 'बाकी राशि';

  @override
  String feeTotalsOf(String total) {
    return 'कुल $total में से';
  }

  @override
  String feeTotalsPercent(String percent) {
    return '$percent%';
  }

  @override
  String feeTotalsPercentLabel(String percent) {
    return '$percent% जमा';
  }

  @override
  String feeTotalsProgressLabel(String percent, String total) {
    return 'जमा हुई फ़ीस, $total का $percent%';
  }

  @override
  String get homeActionRequired => 'कार्रवाई ज़रूरी';

  @override
  String get homeActionNone => 'कोई फ़ॉलो-अप बाकी नहीं है।';

  @override
  String get homeViewAll => 'सभी देखें';

  @override
  String get homeRecentAdmissions => 'हाल के दाख़िले';

  @override
  String get homeRecentAdmissionsNone => 'अभी कोई पूछताछ नहीं।';

  @override
  String homeEnquiryFollowUp(String date) {
    return '$date को फ़ॉलो-अप';
  }

  @override
  String get homeUpcomingEvents => 'आने वाले कार्यक्रम';

  @override
  String get homeEventsNone => 'कोई कार्यक्रम आने वाला नहीं है।';

  @override
  String get homeSeeAll => 'पूरा देखें';

  @override
  String get homeTimetableToday => 'आज का टाइम टेबल';

  @override
  String get homeTimetableNone => 'आज कोई पीरियड नहीं।';

  @override
  String get homeFullWeek => 'पूरा हफ़्ता';

  @override
  String homePeriod(int number) {
    return 'पीरियड $number';
  }

  @override
  String get homeBreak => 'ब्रेक';

  @override
  String get homeLessonNow => 'अभी';

  @override
  String get homeLessonNext => 'अगला';

  @override
  String homeBreakMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String homeLessonProgress(int percent) {
    return 'पीरियड का $percent% बीत चुका';
  }

  @override
  String homeLessonTimes(String start, String end) {
    return '$start से $end';
  }

  @override
  String get homeAttendanceTitle => 'हाज़िरी';

  @override
  String get homeMyClass => 'मेरी कक्षा';

  @override
  String homeClassOverline(String section, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थी',
      one: '$count विद्यार्थी',
    );
    return '$section · $_temp0';
  }

  @override
  String get homeClassAttendanceToday => 'आज की हाज़िरी';

  @override
  String get homePresentToday => 'आज उपस्थित';

  @override
  String homePresentTodaySpoken(int present, int total) {
    return 'आज $total में से $present उपस्थित';
  }

  @override
  String homePresentRest(int present, int rest) {
    return '$present उपस्थित · $rest उपस्थित नहीं';
  }

  @override
  String get homeRegisterNotTaken => 'अभी हाज़िरी नहीं ली गई';

  @override
  String homeResultPassed(int passed, int total) {
    return '$passed/$total पास';
  }

  @override
  String get homeClassAverageShort => 'कक्षा औसत';

  @override
  String get homeAttendanceNotSubmitted => 'जमा नहीं हुई';

  @override
  String get homeAttendanceSubmitted => 'जमा हो गई';

  @override
  String homeAttendanceHoliday(String title) {
    return 'अवकाश: $title';
  }

  @override
  String get homeAttendanceMark => 'हाज़िरी लगाएँ';

  @override
  String homeChildToday(String name) {
    return 'आज $name';
  }

  @override
  String get homeTodayTitle => 'आज';

  @override
  String homeStatusToday(String status) {
    return 'आज $status';
  }

  @override
  String get homeNotMarkedYet => 'अभी दर्ज नहीं';

  @override
  String homeAttendanceMonth(String percentage) {
    return 'इस महीने $percentage% हाज़िरी';
  }

  @override
  String get homeAttendanceMonthNone => 'इस महीने अभी कोई दिन दर्ज नहीं है।';

  @override
  String get homeAttendanceThisMonth => 'इस महीने';

  @override
  String homeLastDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आख़िरी $count दर्ज दिन',
      one: 'आख़िरी दर्ज दिन',
    );
    return '$_temp0';
  }

  @override
  String homeStripSpoken(int count, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आख़िरी $count दर्ज दिन: $parts',
      one: 'आख़िरी दर्ज दिन: $parts',
    );
    return '$_temp0';
  }

  @override
  String homeStripPart(int count, String status) {
    return '$count $status';
  }

  @override
  String get homeDiaryEntries => 'डायरी प्रविष्टियाँ';

  @override
  String get homeDiaryNotes => 'डायरी और होमवर्क';

  @override
  String homeDiaryBy(String teacher) {
    return '$teacher की ओर से';
  }

  @override
  String get homeDiaryNone => 'अभी कुछ नहीं लिखा गया।';

  @override
  String get homeRecentResults => 'हाल के परीक्षा परिणाम';

  @override
  String get homeRecentResultsNone => 'अभी कोई परिणाम प्रकाशित नहीं हुआ।';

  @override
  String get homeRecentMarks => 'हाल के अंक';

  @override
  String get homeRecentMarksNone => 'अभी कोई अंक प्रकाशित नहीं हुए।';

  @override
  String homeMarksLine(String obtained, String total, String percentage) {
    return '$obtained / $total · $percentage%';
  }

  @override
  String get eventsTitle => 'कार्यक्रम';

  @override
  String get eventsPreviousMonth => 'पिछला महीना';

  @override
  String get eventsNextMonth => 'अगला महीना';

  @override
  String get eventsFilterAll => 'सभी';

  @override
  String get eventsFilterHolidays => 'अवकाश';

  @override
  String get eventsEmptyTitle => 'इस महीने कोई कार्यक्रम नहीं';

  @override
  String get eventsEmptyMessage => 'आपके स्कूल के जोड़े कार्यक्रम और अवकाश यहाँ दिखेंगे।';

  @override
  String get eventsEmptyHolidaysTitle => 'इस महीने कोई अवकाश नहीं';

  @override
  String get eventHolidayTag => 'अवकाश';

  @override
  String get eventWhen => 'कब';

  @override
  String eventOneDay(String date) {
    return '$date';
  }

  @override
  String eventDays(String start, String end) {
    return '$start से $end';
  }

  @override
  String get eventVenue => 'स्थान';

  @override
  String get eventAudience => 'किन्हें बताया गया';

  @override
  String get eventAudienceEveryone => 'सभी को';

  @override
  String get eventAudienceStudents => 'विद्यार्थी और माता-पिता';

  @override
  String get eventAudienceStaff => 'स्टाफ़';

  @override
  String get eventScope => 'किसका है';

  @override
  String get eventScopeSociety => 'पूरी सोसाइटी';

  @override
  String get eventScopeInstitution => 'एक संस्थान';

  @override
  String get eventHolidayType => 'अवकाश का प्रकार';

  @override
  String get eventHolidayPublic => 'सार्वजनिक अवकाश';

  @override
  String get eventHolidayVacation => 'वेकेशन';

  @override
  String get eventHolidayEvent => 'कार्यक्रम का अवकाश';

  @override
  String get eventHolidayOptional => 'वैकल्पिक';

  @override
  String get eventHolidayFor => 'अवकाश किसके लिए';

  @override
  String get eventHolidayForStudents => 'विद्यार्थी';

  @override
  String get eventHolidayForStaff => 'स्टाफ़';

  @override
  String get eventHolidayForBoth => 'विद्यार्थी और स्टाफ़';

  @override
  String get eventHolidayClasses => 'कक्षाएँ';

  @override
  String get eventHolidayEveryClass => 'हर कक्षा';

  @override
  String eventHolidaySomeClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कक्षाएँ',
      one: '$count कक्षा',
    );
    return '$_temp0';
  }

  @override
  String get errorEventNotFound => 'यह कार्यक्रम अब उपलब्ध नहीं है।';

  @override
  String get errorChildAccessBlocked => 'इस बच्चे की जानकारी तक पहुँच ब्लॉक है। स्कूल से संपर्क करें।';

  @override
  String get logOut => 'लॉग आउट';

  @override
  String get back => 'वापस';

  @override
  String get roleSuperAdmin => 'सुपर एडमिन';

  @override
  String get roleSocietyOwner => 'सोसाइटी के मालिक';

  @override
  String get roleInstitutionAdmin => 'संस्थान एडमिन';

  @override
  String get roleTeacherStaff => 'शिक्षक / स्टाफ़';

  @override
  String get roleStudentParent => 'माता-पिता / विद्यार्थी';

  @override
  String get roleTeacher => 'शिक्षक';

  @override
  String get roleParent => 'माता-पिता';

  @override
  String get roleBlocked => 'ब्लॉक';

  @override
  String get chooseRoleTitle => 'भूमिका चुनें';

  @override
  String get chooseRoleSubtitle => 'आप बाद में प्रोफ़ाइल से भूमिका बदल सकते हैं।';

  @override
  String get roleCurrent => 'मौजूदा भूमिका';

  @override
  String get noRoleTitle => 'कोई भूमिका उपलब्ध नहीं';

  @override
  String get noRoleBody =>
      'इस खाते की कोई सक्रिय भूमिका नहीं है। अपनी सोसाइटी से खुद को जोड़ने के लिए कहें, फिर दोबारा साइन इन करें।';

  @override
  String get errorContextNotAvailable => 'वह भूमिका अब आपके पास नहीं है। दूसरी चुनें या फिर से साइन इन करें।';

  @override
  String get errorAccessBlocked => 'उस भूमिका के लिए पहुँच ब्लॉक है। दूसरी चुनें या अपनी सोसाइटी से संपर्क करें।';

  @override
  String get errorSectionBlocked => 'आपके समूह के लिए पहुँच ब्लॉक है। अपनी सोसाइटी से संपर्क करें।';

  @override
  String get errorSectionBlockedOwners => 'आपकी सोसाइटी तक पहुँच ब्लॉक है। BravyNix सपोर्ट से संपर्क करें।';

  @override
  String blockedOwnersNotice(String society) {
    return '$society तक पहुँच ब्लॉक है। BravyNix सपोर्ट से संपर्क करें।';
  }

  @override
  String blockedStaffNotice(String society) {
    return '$society तक आपकी पहुँच ब्लॉक है। अपनी सोसाइटी से संपर्क करें।';
  }

  @override
  String blockedChildNotice(String child) {
    return '$child की जानकारी तक पहुँच ब्लॉक है। स्कूल से संपर्क करें।';
  }

  @override
  String get childSwitchHint => 'बच्चा बदलें';

  @override
  String get childSwitchTitle => 'बच्चा चुनें';

  @override
  String childDetail(String classSection, String institution) {
    return '$classSection, $institution';
  }

  @override
  String get childNoClass => 'अभी किसी कक्षा में नहीं रखा गया';

  @override
  String get blockedParentNotice => 'आपके बच्चों की जानकारी तक पहुँच ब्लॉक है। स्कूल से संपर्क करें।';

  @override
  String blocksTitle(String society) {
    return '$society में ब्लॉक';
  }

  @override
  String get blockTitleOwners => 'मालिक';

  @override
  String blockTitleStaff(String institution) {
    return '$institution का स्टाफ़';
  }

  @override
  String blockTitleStudents(String institution) {
    return '$institution के माता-पिता';
  }

  @override
  String blockReason(String reason) {
    return 'कारण: $reason';
  }

  @override
  String blockedOn(String date) {
    return '$date को ब्लॉक किया गया';
  }

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get openSettings => 'सेटिंग खोलें';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get profileEmail => 'ईमेल';

  @override
  String get profileRole => 'भूमिका';

  @override
  String get profileSociety => 'सोसाइटी';

  @override
  String get themeColour => 'थीम का रंग';

  @override
  String get accentTeal => 'BravyNix टील';

  @override
  String get accentForestGreen => 'जंगल हरा';

  @override
  String get accentRoyalPurple => 'शाही बैंगनी';

  @override
  String get accentSteelBlue => 'स्टील नीला';

  @override
  String get accentRosePink => 'गुलाबी';

  @override
  String get accentSunsetOrange => 'सूर्यास्त नारंगी';

  @override
  String get accentDarkCyan => 'गहरा सियान';

  @override
  String get switchRole => 'भूमिका बदलें';

  @override
  String get switchRoleDetail => 'किसी दूसरी भूमिका में ऐप इस्तेमाल करें';

  @override
  String get platformDuesTitle => 'प्लेटफ़ॉर्म बकाया';

  @override
  String get platformDuesDetail => 'BravyNix ने आपकी सोसाइटी पर क्या शुल्क लगाया है';

  @override
  String platformDuesBannerDue(String amount) {
    return 'आप पर $amount बकाया है';
  }

  @override
  String get platformDuesBannerPaid => 'सारा बकाया चुका दिया गया है';

  @override
  String get platformDuesBannerPaidDetail => 'कोई भुगतान बाकी नहीं है।';

  @override
  String get platformDuesEmptyTitle => 'अभी कोई बकाया नहीं';

  @override
  String get platformDuesEmptyMessage => 'BravyNix ने अब तक आपकी सोसाइटी पर कोई शुल्क नहीं लगाया।';

  @override
  String get platformDuesSection => 'बकाया राशियाँ';

  @override
  String get platformPriceRatesTitle => 'प्रति विद्यार्थी दाम';

  @override
  String get platformPriceRatesFailed => 'दाम लोड नहीं हो सके।';

  @override
  String platformPriceRatePerStudent(String amount) {
    return 'प्रति विद्यार्थी $amount';
  }

  @override
  String platformPriceRateSince(String date) {
    return '$date से';
  }

  @override
  String platformPriceRateFrom(String amount, String date) {
    return '$date से प्रति विद्यार्थी $amount';
  }

  @override
  String get platformPriceRateNotYet => 'अभी कोई शुल्क नहीं';

  @override
  String get platformPriceRateNone => 'अभी कोई दाम तय नहीं';

  @override
  String get dueStatusDue => 'बकाया';

  @override
  String get dueStatusPaid => 'भुगतान हो गया';

  @override
  String get dueStatusCancelled => 'रद्द';

  @override
  String get dueStatusOverdue => 'तारीख़ निकल चुकी';

  @override
  String duePeriod(String start, String end) {
    return '$start से $end';
  }

  @override
  String duePayBy(String date) {
    return '$date तक भुगतान करें';
  }

  @override
  String duePaidOn(String date) {
    return '$date को भुगतान हुआ';
  }

  @override
  String get dueDetailTitle => 'बकाया';

  @override
  String get duePayByLabel => 'भुगतान की आख़िरी तारीख़';

  @override
  String get duePaidOnLabel => 'भुगतान की तारीख़';

  @override
  String get dueInvoiceNumber => 'इनवॉइस नंबर';

  @override
  String get duePeriodLabel => 'अवधि';

  @override
  String get dueTotal => 'कुल';

  @override
  String dueStudentsTimesRate(int count, String rate) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString विद्यार्थी',
      one: '$countString विद्यार्थी',
    );
    return '$_temp0 × $rate';
  }

  @override
  String get dueAdjustment => 'समायोजन';

  @override
  String get dueHowReached => 'कुल राशि कैसे बनी';

  @override
  String get duePaymentTitle => 'भुगतान';

  @override
  String get duePaidBy => 'भुगतान का तरीका';

  @override
  String get duePaymentReference => 'संदर्भ';

  @override
  String get dueReceipt => 'रसीद';

  @override
  String get duePaymentProof => 'भुगतान का सबूत';

  @override
  String get dueFileHint => 'देखें या डाउनलोड करें';

  @override
  String get dueCancelledNote => 'BravyNix ने इसे रद्द कर दिया है। आपको यह नहीं देना है।';

  @override
  String get paymentModeCash => 'नकद';

  @override
  String get paymentModeBankTransfer => 'बैंक ट्रांसफ़र';

  @override
  String get paymentModeUpi => 'UPI';

  @override
  String get paymentModeCheque => 'चेक';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get schoolSetupTitle => 'स्कूल सेटअप';

  @override
  String get schoolSetupDetail => 'आपके संस्थान और उनकी व्यवस्था';

  @override
  String get institutionsTitle => 'संस्थान';

  @override
  String get institutionsDetail => 'जिन संस्थानों में आप काम करते हैं';

  @override
  String get institutionsEmptyTitle => 'अभी कोई संस्थान नहीं';

  @override
  String get institutionsEmptyMessage => 'आपके काम करने के लिए कोई सक्रिय संस्थान नहीं है।';

  @override
  String get institutionTitle => 'संस्थान';

  @override
  String get institutionSwitchHint => 'दूसरा संस्थान चुनें';

  @override
  String get institutionSwitchTitle => 'संस्थान चुनें';

  @override
  String get institutionCode => 'कोड';

  @override
  String get institutionPlace => 'जगह';

  @override
  String get institutionBoard => 'बोर्ड';

  @override
  String get institutionAffiliation => 'संबद्धता संख्या';

  @override
  String get institutionGstin => 'GSTIN';

  @override
  String get institutionContact => 'संपर्क';

  @override
  String get addressSection => 'पता';

  @override
  String get institutionPhone => 'फ़ोन';

  @override
  String get institutionTelephone => 'टेलीफ़ोन';

  @override
  String get institutionClassesOffered => 'उपलब्ध कक्षाएँ';

  @override
  String get institutionNoClassesOffered => 'अभी कोई कक्षा श्रेणी उपलब्ध नहीं है।';

  @override
  String get institutionDeactivate => 'संस्थान निष्क्रिय करें';

  @override
  String institutionDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get institutionDeactivateMessage =>
      'यह आपकी सूची से हट जाएगा और इसके संस्थान एडमिन इस तक नहीं पहुँच पाएँगे। कुछ भी मिटाया नहीं जाता।';

  @override
  String get institutionDeactivated => 'संस्थान निष्क्रिय किया गया';

  @override
  String get institutionAdd => 'संस्थान जोड़ें';

  @override
  String get institutionAddTitle => 'संस्थान जोड़ें';

  @override
  String get institutionEdit => 'बदलें';

  @override
  String get institutionEditTitle => 'संस्थान बदलें';

  @override
  String get institutionSaved => 'संस्थान सेव हो गया';

  @override
  String get institutionSave => 'सेव करें';

  @override
  String get institutionFormBasics => 'विवरण';

  @override
  String get institutionName => 'नाम';

  @override
  String get institutionCodeHelper => 'अक्षर और अंक। सेव करने के बाद इसे बदला नहीं जा सकता।';

  @override
  String get institutionBoardNone => 'तय नहीं';

  @override
  String get addressLine1 => 'पता पंक्ति 1';

  @override
  String get addressLine2 => 'पता पंक्ति 2';

  @override
  String get addressPincode => 'पिनकोड';

  @override
  String get placeCountry => 'देश';

  @override
  String get placeState => 'राज्य';

  @override
  String get placeCity => 'शहर';

  @override
  String get phoneCountryCode => 'देश का कोड';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get institutionNoCategories => 'चुनने के लिए कोई कक्षा श्रेणी नहीं है।';

  @override
  String get fieldRequired => 'ज़रूरी';

  @override
  String get errorFieldRequired => 'इसे भरना ज़रूरी है।';

  @override
  String get errorInstitutionDuplicate => 'यह कोड किसी दूसरे संस्थान का है।';

  @override
  String get errorVersionConflict => 'इसे किसी और ने बदल दिया है। आपके बदलाव सेव नहीं हुए।';

  @override
  String get institutionReload => 'फिर लोड करें';

  @override
  String get errorCategoryInUse =>
      'आपने जिस श्रेणी से टिक हटाया है उसमें कक्षाएँ पहले से हैं, इसलिए वह उपलब्ध रहनी चाहिए। सेव करने के लिए उस पर फिर टिक लगाएँ।';

  @override
  String get errorReferenceInactive => 'आपका चुना हुआ कुछ अब उपलब्ध नहीं है। फिर से चुनें।';

  @override
  String get errorValidation => 'लाल निशान वाली जगहें जाँचें।';

  @override
  String get academicYearsTitle => 'शैक्षणिक सत्र';

  @override
  String get academicYearsDetail => 'हर संस्थान के स्कूल वर्ष';

  @override
  String get academicYearsEmptyTitle => 'अभी कोई शैक्षणिक सत्र नहीं';

  @override
  String get academicYearsEmptyMessage => 'पहला सत्र जोड़ें। वही मौजूदा सत्र बन जाएगा।';

  @override
  String get academicYearAdd => 'शैक्षणिक सत्र जोड़ें';

  @override
  String get academicYearAddTitle => 'शैक्षणिक सत्र जोड़ें';

  @override
  String get academicYearEditTitle => 'शैक्षणिक सत्र बदलें';

  @override
  String get academicYearEdit => 'बदलें';

  @override
  String get academicYearCurrent => 'मौजूदा';

  @override
  String get academicYearCurrentHint => 'इस सत्र को निष्क्रिय करने के लिए पहले किसी दूसरे सत्र को मौजूदा बनाएँ।';

  @override
  String get backToList => 'सूची पर वापस जाएँ';

  @override
  String get academicYearMakeCurrent => 'मौजूदा बनाएँ';

  @override
  String get academicYearDeactivate => 'निष्क्रिय करें';

  @override
  String academicYearDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get academicYearDeactivateMessage =>
      'यह सूची से हट जाएगा और इसकी तारीख़ें फिर खाली हो जाएँगी। कुछ भी मिटाया नहीं जाता।';

  @override
  String get academicYearDeactivated => 'शैक्षणिक सत्र निष्क्रिय किया गया';

  @override
  String academicYearMadeCurrent(String name) {
    return '$name अब मौजूदा सत्र है';
  }

  @override
  String get academicYearSaved => 'शैक्षणिक सत्र सेव हो गया';

  @override
  String get academicYearName => 'नाम';

  @override
  String get academicYearNameHelper => 'जैसे 2026-2027';

  @override
  String get academicYearStart => 'शुरू होने की तारीख़';

  @override
  String get academicYearEnd => 'खत्म होने की तारीख़';

  @override
  String academicYearDates(String start, String end) {
    return '$start से $end';
  }

  @override
  String get academicYearSave => 'सेव करें';

  @override
  String get errorYearOverlap => 'ये तारीख़ें इस संस्थान के किसी दूसरे शैक्षणिक सत्र से टकराती हैं।';

  @override
  String get errorYearDuplicate => 'इस संस्थान के किसी दूसरे शैक्षणिक सत्र का यही नाम है।';

  @override
  String get examsTitle => 'परीक्षाएँ';

  @override
  String get examsDetail => 'शैक्षणिक सत्र की परीक्षाओं के नाम, उनके प्रकार और तारीख़ें';

  @override
  String get examsEmptyTitle => 'अभी कोई परीक्षा नहीं';

  @override
  String get examsEmptyMessage =>
      'इस सत्र की परीक्षाएँ जोड़ें (जैसे Term 1)। उनकी डेटशीट, अंक और परिणाम इन्हीं से बनते हैं।';

  @override
  String get examsFilterYear => 'शैक्षणिक सत्र';

  @override
  String get examsFilterClear => 'फ़िल्टर हटाएँ';

  @override
  String get examsFilterHint => 'विकल्प खोलता है';

  @override
  String get examAdd => 'परीक्षा जोड़ें';

  @override
  String get examAddTitle => 'परीक्षा जोड़ें';

  @override
  String get examEditTitle => 'परीक्षा बदलें';

  @override
  String get examEdit => 'बदलें';

  @override
  String get examDeactivate => 'निष्क्रिय करें';

  @override
  String examDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get examDeactivateMessage =>
      'यह सूची से हट जाएगी और इसका नाम फिर खाली हो जाएगा। जिस परीक्षा में पेपर हों, उन्हें हटाए बिना उसे निष्क्रिय नहीं किया जा सकता।';

  @override
  String get examDeactivated => 'परीक्षा निष्क्रिय की गई';

  @override
  String get examSaved => 'परीक्षा सेव हो गई';

  @override
  String examDates(String start, String end) {
    return '$start से $end';
  }

  @override
  String get examDatesheetPublished => 'डेटशीट प्रकाशित';

  @override
  String examYearNote(String year) {
    return 'परीक्षा के दिन शैक्षणिक सत्र $year के अंदर होने चाहिए।';
  }

  @override
  String get examName => 'परीक्षा का नाम';

  @override
  String get examNameHelper => 'जैसे Term 1';

  @override
  String get examType => 'परीक्षा का प्रकार';

  @override
  String get examStart => 'पहला दिन';

  @override
  String get examEnd => 'आख़िरी दिन';

  @override
  String get examSave => 'सेव करें';

  @override
  String get examTypeUnitTest => 'यूनिट टेस्ट';

  @override
  String get examTypeMidTerm => 'मध्यावधि';

  @override
  String get examTypeFinal => 'अंतिम';

  @override
  String get examTypeQuarterly => 'तिमाही';

  @override
  String get examTypeHalfYearly => 'अर्धवार्षिक';

  @override
  String get examTypeAnnual => 'वार्षिक';

  @override
  String get errorExamDuplicate => 'इस शैक्षणिक सत्र की किसी दूसरी परीक्षा का यही नाम है।';

  @override
  String get errorExamStartOutside => 'शैक्षणिक सत्र के अंदर का दिन चुनें।';

  @override
  String get errorExamEndOutside => 'शैक्षणिक सत्र के अंदर का दिन चुनें, जो पहले दिन से पहले न हो।';

  @override
  String get errorExamPaperOutside =>
      'इस परीक्षा का एक पेपर इन दिनों के बाहर पड़ता है। पहले पेपर को दूसरे दिन रखें या हटाएँ।';

  @override
  String get errorExamInUse => 'इस परीक्षा में पेपर हैं। पहले उन्हें हटाएँ।';

  @override
  String get errorExamYearInactive => 'यह शैक्षणिक सत्र निष्क्रिय कर दिया गया है।';

  @override
  String get errorExamNotFound => 'यह परीक्षा नहीं मिली। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get examDatesheet => 'डेटशीट';

  @override
  String get datesheetTitle => 'डेटशीट';

  @override
  String datesheetExamLine(String exam, String start, String end) {
    return '$exam: $start से $end';
  }

  @override
  String get datesheetEmptyTitle => 'अभी कोई पेपर नहीं';

  @override
  String get datesheetEmptyMessage =>
      'इस परीक्षा के पेपर हर सेक्शन के लिए जोड़ें। तैयार होने पर डेटशीट प्रकाशित करें, ताकि माता-पिता और शिक्षक इसे देख सकें।';

  @override
  String get datesheetNoMatchTitle => 'इस सेक्शन का कोई पेपर नहीं';

  @override
  String get datesheetNoMatchMessage => 'सभी सेक्शन के पेपर देखने के लिए फ़िल्टर हटाएँ।';

  @override
  String get datesheetFilterSection => 'सेक्शन';

  @override
  String get examScheduleTitle => 'परीक्षा की डेटशीट';

  @override
  String get myPapersTitle => 'मेरे पेपर और निरीक्षण ड्यूटी';

  @override
  String get myPapersEmptyTitle => 'आपके लिए कोई पेपर नहीं';

  @override
  String get myPapersEmptyMessage =>
      'इस साल आप जिन पेपरों के अंक देंगे या निरीक्षण करेंगे, वे स्कूल के जोड़ते ही यहाँ दिखेंगे।';

  @override
  String get errorMyPapersNotFound =>
      'इस स्कूल में आपका कोई स्टाफ़ रिकॉर्ड नहीं है, इसलिए दिखाने के लिए कोई पेपर नहीं है।';

  @override
  String paperExamLine(String name) {
    return 'परीक्षा: $name';
  }

  @override
  String get marksTitle => 'अंक';

  @override
  String get paperMarksEnter => 'अंक भरें';

  @override
  String get paperMarksOpen => 'अंक';

  @override
  String marksSheetPaper(String subject, String exam) {
    return '$subject, $exam';
  }

  @override
  String get marksStatusNotStarted => 'शुरू नहीं हुई';

  @override
  String get marksStatusDraft => 'ड्राफ़्ट';

  @override
  String get marksStatusSubmitted => 'जमा';

  @override
  String get marksStatusLocked => 'लॉक';

  @override
  String get marksStatusCancelled => 'रद्द';

  @override
  String marksVerifiedBy(String name) {
    return '$name ने जाँचा';
  }

  @override
  String get marksSubmittedNote =>
      'यह अंक तालिका जाँच के लिए जमा है। आप जो बदलाव सेव करेंगे, वह एडमिन को दोबारा जाँचने के लिए दिखेगा।';

  @override
  String get marksLockedNote => 'यह अंक तालिका लॉक है। इसके अंक अब बदले नहीं जा सकते।';

  @override
  String get marksCancelledNote => 'यह अंक तालिका रद्द कर दी गई थी। इसके अंक अब बदले नहीं जा सकते।';

  @override
  String get marksFieldLabel => 'अंक';

  @override
  String marksOutOf(int max) {
    return '$max में से';
  }

  @override
  String get marksAbsent => 'अनुपस्थित';

  @override
  String get marksSaveDraft => 'ड्राफ़्ट सेव करें';

  @override
  String get marksSubmit => 'जमा करें';

  @override
  String get marksSaveChanges => 'बदलाव सेव करें';

  @override
  String get marksSaved => 'अंक सेव हो गए';

  @override
  String get marksSubmitted => 'अंक जाँच के लिए जमा किए गए';

  @override
  String get marksEmptyTitle => 'सूची में कोई विद्यार्थी नहीं';

  @override
  String get marksEmptyMessage => 'पेपर के दिन इस सेक्शन में कोई विद्यार्थी नहीं रखा गया है।';

  @override
  String get marksReload => 'अंक फिर से पढ़ें';

  @override
  String get marksVerifyTitle => 'जाँचने के लिए अंक';

  @override
  String get marksVerifyFilter => 'दिखाएँ';

  @override
  String get marksVerifyToVerify => 'जाँचना बाकी';

  @override
  String get marksNoticeCancelledTitle => 'यह अंक तालिका रद्द कर दी गई थी';

  @override
  String get marksNoticeCancelledMessage =>
      'सूचना भेजे जाने के बाद इसे रद्द किया गया, और इसका पेपर नई अंक तालिका के लिए खाली है।';

  @override
  String get marksVerifyEmptyTitle => 'यहाँ कोई अंक तालिका नहीं';

  @override
  String get marksVerifyEmptyMessage =>
      'इस स्थिति में कोई अंक तालिका नहीं है। शिक्षकों की जाँच के लिए जमा की गई तालिकाएँ \"जाँचना बाकी\" में दिखती हैं।';

  @override
  String marksVerifyPaperDay(String day) {
    return 'पेपर $day को';
  }

  @override
  String marksVerifyStudents(int count, int absent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थी',
      one: '$count विद्यार्थी',
    );
    return '$_temp0, $absent अनुपस्थित';
  }

  @override
  String marksVerifyEnteredBy(String name) {
    return '$name ने भरे';
  }

  @override
  String marksVerifySubmittedBy(String name, String when) {
    return '$name ने $when को जमा किए';
  }

  @override
  String get marksLock => 'जाँचकर लॉक करें';

  @override
  String get marksLockTitle => 'यह अंक तालिका लॉक करें?';

  @override
  String get marksLockMessage =>
      'अंक अंतिम हो जाएँगे और जाँचने वाले के रूप में आपका नाम दिखेगा। इस तालिका को सिर्फ़ सोसाइटी के मालिक ही दोबारा खोल सकते हैं।';

  @override
  String get marksLockedDone => 'अंक तालिका लॉक हो गई';

  @override
  String get marksSaveBeforeLock => 'तालिका लॉक करने से पहले अपने बदलाव सेव करें।';

  @override
  String get marksCancelSheet => 'अंक तालिका रद्द करें';

  @override
  String get marksCancelTitle => 'यह अंक तालिका रद्द करें?';

  @override
  String get marksCancelMessage =>
      'अंक रिकॉर्ड में रखे जाते हैं, और पेपर की खाली अंक तालिका फिर से शुरू होती है। लॉक तालिका रद्द नहीं की जा सकती।';

  @override
  String get marksCancelReason => 'इसे क्यों रद्द किया जा रहा है?';

  @override
  String get marksCancelReasonShort => 'बताएँ कि अंक तालिका क्यों रद्द की जा रही है।';

  @override
  String get marksCancelConfirm => 'अंक तालिका रद्द करें';

  @override
  String get marksKeep => 'अंक तालिका रहने दें';

  @override
  String get marksCancelledDone => 'अंक तालिका रद्द हो गई';

  @override
  String get marksUnlock => 'अंक तालिका अनलॉक करें';

  @override
  String get marksUnlockTitle => 'यह अंक तालिका अनलॉक करें?';

  @override
  String get marksUnlockMessage =>
      'तालिका वापस \"जमा\" में जाएगी ताकि अंक ठीक किए जा सकें, और एडमिन इसे फिर लॉक करेंगे। सेक्शन का परिणाम प्रकाशित रहते इसे अनलॉक नहीं किया जा सकता।';

  @override
  String get marksUnlockReason => 'इसे क्यों अनलॉक किया जा रहा है?';

  @override
  String get marksUnlockReasonShort => 'बताएँ कि अंक तालिका क्यों अनलॉक की जा रही है।';

  @override
  String get marksUnlockConfirm => 'अनलॉक करें';

  @override
  String get marksUnlockedDone => 'अंक तालिका अनलॉक हो गई';

  @override
  String get errorMarksNone => 'कम से कम एक विद्यार्थी के अंक भरें, या किसी विद्यार्थी को अनुपस्थित दर्ज करें।';

  @override
  String errorMarksIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थियों के अंक अभी बाकी हैं',
      one: '$count विद्यार्थी के अंक अभी बाकी हैं',
    );
    return 'कृपया सभी विद्यार्थियों के अंक भरें। $_temp0।';
  }

  @override
  String errorMarksCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अंकों को',
      one: '$count अंक को',
    );
    return '$_temp0 दोबारा देखना होगा। वे नीचे दिखाए गए हैं।';
  }

  @override
  String get errorMarksAboveMax => 'कोई अंक इस पेपर के पूर्णांक से ज़्यादा है।';

  @override
  String get errorMarksStateChanged =>
      'जब आपने यह अंक तालिका खोली थी, तब से इसकी स्थिति बदल गई है। मौजूदा स्थिति देखने के लिए इसे फिर से पढ़ें।';

  @override
  String get errorMarksResultPublished =>
      'इस सेक्शन का परिणाम प्रकाशित है, इसलिए इसके अंक अनलॉक नहीं किए जा सकते। पहले प्रकाशित परिणाम वापस लें।';

  @override
  String get errorMarksNotEditable => 'यह अंक तालिका लॉक या रद्द है और अब बदली नहीं जा सकती।';

  @override
  String get errorMarksNotAssigned => 'इस पेपर के अंक सिर्फ़ इसके विषय शिक्षक भर सकते हैं।';

  @override
  String get errorMarksPaperNotFound => 'यह पेपर नहीं मिला। हो सकता है कि इसे हटा दिया गया हो।';

  @override
  String get errorMarksNotInSection => 'पेपर के दिन कोई विद्यार्थी इस सेक्शन में नहीं है।';

  @override
  String get errorMarksFieldRequired => 'अंक भरें, या विद्यार्थी को अनुपस्थित दर्ज करें।';

  @override
  String errorMarksFieldAbove(int max) {
    return 'इस पेपर के पूर्णांक ($max) से ज़्यादा है।';
  }

  @override
  String get errorMarksFieldNotInSection => 'पेपर के दिन इस सेक्शन में नहीं।';

  @override
  String get paperDutyMarks => 'इस पेपर के अंक आप देंगे';

  @override
  String get paperDutyInvigilate => 'निरीक्षण आपका है';

  @override
  String get childExamsEmptyTitle => 'अभी कोई परीक्षा नहीं';

  @override
  String get childExamsEmptyMessage => 'स्कूल ने इस साल के लिए कोई परीक्षा नहीं जोड़ी है।';

  @override
  String get childExamFilter => 'परीक्षा';

  @override
  String get childDatesheetNotOutTitle => 'डेटशीट अभी नहीं आई';

  @override
  String get childDatesheetNotOutMessage => 'स्कूल इसे प्रकाशित करेगा तो आपको बताया जाएगा।';

  @override
  String get childDatesheetNoPapersTitle => 'इस कक्षा का कोई पेपर नहीं';

  @override
  String get childDatesheetNoPapersMessage => 'डेटशीट आ गई है पर इसमें इस बच्चे की कक्षा का कोई पेपर नहीं है।';

  @override
  String datesheetDayDate(String day, String date) {
    return '$day, $date';
  }

  @override
  String datesheetDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेपर',
      one: '$count पेपर',
    );
    return '$_temp0';
  }

  @override
  String get datesheetPublish => 'डेटशीट प्रकाशित करें';

  @override
  String get datesheetPublishTitle => 'डेटशीट प्रकाशित करें?';

  @override
  String get datesheetPublishMessage =>
      'माता-पिता और शिक्षकों को बताया जाएगा, और तब से माता-पिता इसे देख सकेंगे। डेटशीट एक ही बार प्रकाशित होती है; बाद में पेपर बदलने पर उन्हें अपने-आप बताया जाता है।';

  @override
  String get paperAdd => 'पेपर जोड़ें';

  @override
  String get paperAddTitle => 'पेपर जोड़ें';

  @override
  String get paperEditTitle => 'पेपर बदलें';

  @override
  String get paperEdit => 'बदलें';

  @override
  String get paperRemove => 'हटाएँ';

  @override
  String paperRemoveTitle(String subject) {
    return '$subject का पेपर हटाएँ?';
  }

  @override
  String get paperRemoveMessage =>
      'यह डेटशीट से हट जाएगा, और इसका सेक्शन, समय और कमरा फिर खाली हो जाएँगे। जिस पेपर के अंक जाँच के लिए भेजे गए या जाँचे गए हों, उसे हटाया नहीं जा सकता।';

  @override
  String get paperRemoved => 'पेपर हटा दिया गया';

  @override
  String get paperSaved => 'पेपर सेव हो गया';

  @override
  String paperRoom(String room) {
    return 'कमरा: $room';
  }

  @override
  String paperMarks(int max, int passing) {
    return 'पूर्णांक $max, पास होने के अंक $passing';
  }

  @override
  String paperTeacher(String name) {
    return 'विषय शिक्षक: $name';
  }

  @override
  String paperInvigilator(String name) {
    return 'निरीक्षक: $name';
  }

  @override
  String paperExamNote(String exam, String start, String end) {
    return '$exam $start से $end तक चलती है। पेपर इन्हीं दिनों में से किसी दिन होना चाहिए।';
  }

  @override
  String get paperSection => 'सेक्शन';

  @override
  String get paperSubject => 'विषय';

  @override
  String get paperFixedNote => 'सेक्शन और विषय बदले नहीं जा सकते। इन्हें बदलने के लिए पेपर हटाकर दूसरा जोड़ें।';

  @override
  String get paperDate => 'दिन';

  @override
  String get paperStart => 'शुरू होने का समय';

  @override
  String get paperEnd => 'खत्म होने का समय';

  @override
  String get paperRoomLabel => 'कमरा (वैकल्पिक)';

  @override
  String get paperMaxMarks => 'पूर्णांक';

  @override
  String get paperMaxMarksHelper => '1 से 1,000';

  @override
  String get paperPassingMarks => 'पास होने के अंक';

  @override
  String get paperPassingMarksHelper => 'पूर्णांक से ज़्यादा नहीं';

  @override
  String get paperTeacherLabel => 'विषय शिक्षक (वैकल्पिक)';

  @override
  String get paperInvigilatorLabel => 'निरीक्षक (वैकल्पिक)';

  @override
  String get paperNone => 'कोई नहीं';

  @override
  String get paperSave => 'सेव करें';

  @override
  String get paperNoOptionsTitle => 'अभी चुनने के लिए कुछ नहीं';

  @override
  String get paperNoOptionsMessage =>
      'पेपर के लिए सेक्शन और विषय चाहिए। पहले इस संस्थान की कक्षाएँ और सेक्शन तथा स्कूल के विषय जोड़ें।';

  @override
  String get errorPaperDuplicate => 'इस परीक्षा में इस सेक्शन का इस विषय का पेपर पहले से है।';

  @override
  String get errorPaperOverlap => 'इस सेक्शन का उसी समय दूसरा पेपर है। पेपर के समय जुड़ सकते हैं पर टकरा नहीं सकते।';

  @override
  String get errorPaperInvigilatorBusy => 'वह निरीक्षक उस समय दूसरे पेपर पर हैं।';

  @override
  String get errorPaperRoomTaken => 'वह कमरा उस समय इस्तेमाल में है।';

  @override
  String get errorPaperHasMarks =>
      'इस पेपर के अंक भरे जा चुके हैं। इसका दिन और पूर्णांक बदले नहीं जा सकते। जिस पेपर के अंक जाँच के लिए भेजे गए या जाँचे गए हों, उसे हटाया नहीं जा सकता।';

  @override
  String get errorPaperStaffElsewhere => 'वह स्टाफ़ सदस्य दूसरे संस्थान में हैं।';

  @override
  String get errorPaperStaffBlocked => 'उस स्टाफ़ सदस्य की पहुँच ब्लॉक है।';

  @override
  String get errorPaperNotFound => 'यह पेपर नहीं मिला। हो सकता है कि इसे हटा दिया गया हो।';

  @override
  String get errorPaperMaxMarks => '1 से 1,000 तक पूर्णांक लिखें।';

  @override
  String get errorPaperPassingAboveMax => 'पास होने के अंक पूर्णांक से ज़्यादा नहीं हो सकते।';

  @override
  String get errorPaperEndBeforeStart => 'खत्म होने का समय शुरू होने के बाद होना चाहिए।';

  @override
  String get errorPaperDayOutside => 'ऐसा दिन चुनें जब परीक्षा चल रही हो।';

  @override
  String get errorDatesheetEmpty => 'डेटशीट प्रकाशित करने से पहले कम से कम एक पेपर जोड़ें।';

  @override
  String get errorDatesheetPublished => 'यह डेटशीट पहले ही प्रकाशित हो चुकी है।';

  @override
  String get gradeBandsTitle => 'ग्रेड सीमाएँ';

  @override
  String get gradeBandsDetail => 'रिपोर्ट कार्ड में प्रतिशत के हिसाब से मिलने वाले ग्रेड';

  @override
  String get gradeBandsEmptyTitle => 'अभी कोई ग्रेड सीमा नहीं';

  @override
  String get gradeBandsEmptyMessage =>
      'इस संस्थान के ग्रेड जोड़ें। कम से कम एक ग्रेड के बिना परिणाम प्रकाशित नहीं हो सकता।';

  @override
  String get gradeBandsRule =>
      'हर सीमा प्रतिशत का एक दायरा है, दोनों सिरे शामिल, और कोई मान दो सीमाओं में नहीं हो सकता। 81 से 90.99 और 91 से 100 साथ-साथ ठीक हैं; 81 से 91 और 91 से 100 टकराते हैं।';

  @override
  String get gradeBandAdd => 'ग्रेड सीमा जोड़ें';

  @override
  String get gradeBandAddTitle => 'ग्रेड सीमा जोड़ें';

  @override
  String get gradeBandEditTitle => 'ग्रेड सीमा बदलें';

  @override
  String get gradeBandEdit => 'बदलें';

  @override
  String get gradeBandDeactivate => 'निष्क्रिय करें';

  @override
  String gradeBandDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get gradeBandDeactivateMessage =>
      'यह सूची से हट जाएगी और इसका नाम और दायरा फिर खाली हो जाएँगे। पहले से प्रकाशित परिणामों का ग्रेड वही रहता है।';

  @override
  String get gradeBandDeactivated => 'ग्रेड सीमा निष्क्रिय की गई';

  @override
  String get gradeBandSaved => 'ग्रेड सीमा सेव हो गई';

  @override
  String gradeBandRange(String min, String max) {
    return '$min% से $max%';
  }

  @override
  String gradeBandPoint(String point) {
    return 'ग्रेड पॉइंट $point';
  }

  @override
  String get gradeBandName => 'ग्रेड';

  @override
  String get gradeBandNameHelper => 'जैसे A1';

  @override
  String get gradeBandMin => 'सबसे कम प्रतिशत';

  @override
  String get gradeBandRangeHelper => '0 से 100';

  @override
  String get gradeBandMax => 'सबसे ज़्यादा प्रतिशत';

  @override
  String get gradeBandPointLabel => 'ग्रेड पॉइंट (वैकल्पिक)';

  @override
  String get gradeBandPointHelper => '0 से 10';

  @override
  String get gradeBandDescription => 'वर्णन (वैकल्पिक)';

  @override
  String get gradeBandDescriptionHelper => 'जैसे “अच्छा”';

  @override
  String get gradeBandSave => 'सेव करें';

  @override
  String get errorGradeBandDuplicate => 'इस संस्थान की किसी दूसरी ग्रेड सीमा का यही नाम है।';

  @override
  String get errorGradeBandOverlap =>
      'इस दायरे का कुछ प्रतिशत किसी दूसरी ग्रेड सीमा में भी है। दायरे के दोनों सिरे उसी सीमा में गिने जाते हैं।';

  @override
  String get errorGradeBandMinRange => '0 से 100 तक प्रतिशत लिखें।';

  @override
  String get errorGradeBandMaxRange => '0 से 100 तक प्रतिशत लिखें, जो सबसे कम से नीचे न हो।';

  @override
  String get errorGradeBandPointRange => '0 से 10 तक ग्रेड पॉइंट लिखें।';

  @override
  String get errorGradeBandNotFound => 'यह ग्रेड सीमा नहीं मिली। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get errorNumberInvalid => 'कोई संख्या लिखें (जैसे 90 या 90.5)।';

  @override
  String get timeSlotsTitle => 'पीरियड का समय';

  @override
  String get timeSlotsDetail => 'मौजूदा शैक्षणिक सत्र के लिए स्कूल के दिन के पीरियड';

  @override
  String get timeSlotsEmptyTitle => 'अभी कोई पीरियड नहीं';

  @override
  String get timeSlotsEmptyMessage => 'स्कूल के दिन के पीरियड और ब्रेक जोड़ें। कक्षा का टाइम टेबल इन्हीं से बनता है।';

  @override
  String get timeSlotAdd => 'पीरियड जोड़ें';

  @override
  String get timeSlotAddTitle => 'पीरियड जोड़ें';

  @override
  String get timeSlotEditTitle => 'पीरियड बदलें';

  @override
  String get timeSlotEdit => 'बदलें';

  @override
  String get timeSlotDeactivate => 'निष्क्रिय करें';

  @override
  String timeSlotDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get timeSlotDeactivateMessage =>
      'यह सूची से हट जाएगा और इसका नंबर और समय फिर खाली हो जाएँगे। कुछ भी मिटाया नहीं जाता।';

  @override
  String get timeSlotDeactivated => 'पीरियड निष्क्रिय किया गया';

  @override
  String get timeSlotSaved => 'पीरियड सेव हो गया';

  @override
  String timeSlotName(int number) {
    return 'पीरियड $number';
  }

  @override
  String timeSlotTimes(String start, String end) {
    return '$start से $end';
  }

  @override
  String get timeSlotBreakChip => 'ब्रेक';

  @override
  String get timeSlotNumber => 'पीरियड नंबर';

  @override
  String get timeSlotNumberHelper => '1 से 30';

  @override
  String get timeSlotLabel => 'नाम (वैकल्पिक)';

  @override
  String get timeSlotLabelHelper => 'जैसे Lunch';

  @override
  String get timeSlotStart => 'शुरू होने का समय';

  @override
  String get timeSlotEnd => 'खत्म होने का समय';

  @override
  String get timeSlotBreak => 'यह ब्रेक है';

  @override
  String get timeSlotBreakHelper => 'ब्रेक में कोई पाठ नहीं होता। पीरियड जोड़ने के बाद इसे बदला नहीं जा सकता।';

  @override
  String get timeSlotSave => 'सेव करें';

  @override
  String get errorTimeSlotDuplicate => 'इस सत्र के किसी दूसरे पीरियड का यही नंबर है।';

  @override
  String get errorTimeSlotOverlap =>
      'यह समय इस सत्र के किसी दूसरे पीरियड से टकराता है। एक पीरियड वहाँ खत्म हो सकता है जहाँ अगला शुरू होता है।';

  @override
  String get errorTimeSlotInUse => 'इस पीरियड में टाइम टेबल की प्रविष्टि है। पहले उसे टाइम टेबल से हटाएँ।';

  @override
  String get errorTimeSlotNotFound => 'यह पीरियड नहीं मिला। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get timetableTitle => 'टाइम टेबल';

  @override
  String get timetableEmptyTitle => 'अभी कोई टाइम टेबल नहीं';

  @override
  String get timetableEmptyMessage => 'हफ़्ते में अभी कोई पाठ नहीं जोड़ा गया है।';

  @override
  String timetableDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पीरियड',
      one: '$count पीरियड',
      zero: 'कोई पीरियड नहीं',
    );
    return '$_temp0';
  }

  @override
  String get timetableDayEmpty => 'इस दिन के लिए कुछ तय नहीं है।';

  @override
  String get timetableBreak => 'ब्रेक';

  @override
  String get errorTimetableNotAssigned =>
      'आप उसी सेक्शन का टाइम टेबल देख सकते हैं जिसके आप कक्षा शिक्षक हैं या जिसे पढ़ाते हैं।';

  @override
  String get errorTimetableNotFound => 'यह टाइम टेबल नहीं मिला।';

  @override
  String get errorTimetableNoYear =>
      'अभी कोई मौजूदा शैक्षणिक सत्र तय नहीं है, इसलिए दिखाने के लिए कोई टाइम टेबल नहीं है।';

  @override
  String get timetableEntryAdd => 'प्रविष्टि जोड़ें';

  @override
  String get timetableEntryAddTitle => 'प्रविष्टि जोड़ें';

  @override
  String get timetableEntryEditTitle => 'प्रविष्टि बदलें';

  @override
  String get timetableEntryEdit => 'बदलें';

  @override
  String get timetableEntryDelete => 'मिटाएँ';

  @override
  String get timetableEntryDeleteTitle => 'यह प्रविष्टि मिटाएँ?';

  @override
  String get timetableEntryDeleteMessage =>
      'यह टाइम टेबल से हट जाएगी, और इसका पीरियड सेक्शन और शिक्षक के लिए फिर खाली हो जाएगा।';

  @override
  String get timetableEntryDeleted => 'प्रविष्टि मिटा दी गई';

  @override
  String get timetableEntrySaved => 'प्रविष्टि सेव हो गई';

  @override
  String get timetableEntrySave => 'सेव करें';

  @override
  String get timetableEntryDay => 'दिन';

  @override
  String get timetableEntryPeriod => 'पीरियड';

  @override
  String get timetableEntryBreak => 'यह ब्रेक है';

  @override
  String get timetableEntryBreakHelper => 'ब्रेक में कोई विषय या शिक्षक नहीं होता।';

  @override
  String get timetableEntrySubject => 'विषय';

  @override
  String get timetableEntryTeacher => 'शिक्षक';

  @override
  String get timetableEntryNoPeriodsTitle => 'अभी कोई पीरियड नहीं';

  @override
  String get timetableEntryNoPeriodsMessage => 'पहले \"पीरियड का समय\" में स्कूल के दिन के पीरियड जोड़ें।';

  @override
  String get errorTimetableSlotTaken => 'उस दिन उस पीरियड में इस सेक्शन की प्रविष्टि पहले से है।';

  @override
  String get errorTimetableTeacherBusy => 'उस दिन उस पीरियड में उन शिक्षक का पाठ पहले से है।';

  @override
  String errorTimetableTeacherBusyIn(String section) {
    return 'उस दिन उस पीरियड में वे शिक्षक पहले से $section को पढ़ा रहे हैं।';
  }

  @override
  String get errorTimetableInvalidSlot =>
      'उस पीरियड में यह प्रविष्टि नहीं हो सकती। ब्रेक के पीरियड में सिर्फ़ ब्रेक होता है।';

  @override
  String get errorTimetableSubjectNotTaught => 'वे शिक्षक यह विषय नहीं पढ़ाते। पहले इसे उनके विषयों में जोड़ें।';

  @override
  String get errorTimetableTeacherElsewhere => 'वे शिक्षक दूसरे संस्थान में हैं।';

  @override
  String get errorTimetableTeacherBlocked => 'उन शिक्षक की पहुँच ब्लॉक है।';

  @override
  String get errorCurrentYearRequired =>
      'इस संस्थान का कोई मौजूदा शैक्षणिक सत्र नहीं है। पहले \"शैक्षणिक सत्र\" में किसी एक को मौजूदा बनाएँ।';

  @override
  String get errorCurrentYearLocked =>
      'मौजूदा सत्र को निष्क्रिय नहीं किया जा सकता। पहले किसी दूसरे सत्र को मौजूदा बनाएँ।';

  @override
  String get subjectsTitle => 'विषय';

  @override
  String get subjectsDetail => 'वे विषय जो सोसाइटी का हर संस्थान पढ़ाता है';

  @override
  String get subjectsEmptyTitle => 'अभी कोई विषय नहीं';

  @override
  String get subjectsEmptyMessage => 'आपके संस्थान जो विषय पढ़ाते हैं उन्हें जोड़ें। ये सबके लिए साझा हैं।';

  @override
  String get subjectAdd => 'विषय जोड़ें';

  @override
  String get subjectAddTitle => 'विषय जोड़ें';

  @override
  String get subjectEditTitle => 'विषय बदलें';

  @override
  String get subjectEdit => 'बदलें';

  @override
  String get subjectDeactivate => 'निष्क्रिय करें';

  @override
  String subjectDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get subjectDeactivateMessage =>
      'यह सूची से हट जाएगा और इसका नाम और कोड फिर खाली हो जाएँगे। कुछ भी मिटाया नहीं जाता।';

  @override
  String subjectDeactivated(String name) {
    return '$name निष्क्रिय किया गया';
  }

  @override
  String get subjectSaved => 'विषय सेव हो गया';

  @override
  String get subjectName => 'नाम';

  @override
  String get subjectCode => 'कोड';

  @override
  String get subjectCodeHelper => 'वैकल्पिक, जैसे MATH';

  @override
  String get subjectSave => 'सेव करें';

  @override
  String get errorSubjectDuplicate => 'किसी दूसरे विषय का यही नाम या कोड है।';

  @override
  String get errorSubjectNameTaken => 'किसी दूसरे विषय का यही नाम है।';

  @override
  String get errorSubjectCodeTaken => 'किसी दूसरे विषय का यही कोड है।';

  @override
  String get errorSubjectNotFound => 'यह विषय नहीं मिला। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get classesTitle => 'कक्षाएँ';

  @override
  String get classesDetail => 'हर संस्थान की कक्षाएँ और उनके सेक्शन';

  @override
  String get classesEmptyTitle => 'अभी कोई कक्षा नहीं';

  @override
  String get classesEmptyMessage => 'इस संस्थान में पढ़ाई जाने वाली कक्षाएँ, उसकी उपलब्ध श्रेणियों से जोड़ें।';

  @override
  String get classAdd => 'कक्षा जोड़ें';

  @override
  String get classAddSeveral => 'कई जोड़ें';

  @override
  String get classAddTitle => 'कक्षा जोड़ें';

  @override
  String get classEditTitle => 'कक्षा बदलें';

  @override
  String get classEdit => 'बदलें';

  @override
  String get classDeactivate => 'निष्क्रिय करें';

  @override
  String classDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get classDeactivateMessage => 'इसके साथ इसके सेक्शन भी निष्क्रिय हो जाएँगे। कुछ भी मिटाया नहीं जाता।';

  @override
  String classDeactivated(String name) {
    return '$name निष्क्रिय की गई';
  }

  @override
  String get classSaved => 'कक्षा सेव हो गई';

  @override
  String classesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कक्षाएँ जोड़ी गईं',
      one: '$count कक्षा जोड़ी गई',
    );
    return '$_temp0';
  }

  @override
  String classSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेक्शन',
      one: '$count सेक्शन',
      zero: 'कोई सेक्शन नहीं',
    );
    return '$_temp0';
  }

  @override
  String get classPredefined => 'कक्षा';

  @override
  String get classStream => 'स्ट्रीम';

  @override
  String get classStreamHelper => 'जैसे PCMC';

  @override
  String get classDisplayName => 'नाम';

  @override
  String get classDisplayNameHint => 'कक्षा का नाम';

  @override
  String get classCode => 'कोड';

  @override
  String get classCodeHelper => 'वैकल्पिक';

  @override
  String get classChooseOne => 'कक्षा चुनें';

  @override
  String get classSave => 'सेव करें';

  @override
  String get classBulkTitle => 'कई कक्षाएँ जोड़ें';

  @override
  String get classBulkMessage =>
      'जो कक्षाएँ जोड़नी हैं उन पर टिक लगाएँ। प्री-यूनिवर्सिटी कक्षाओं में स्ट्रीम होती है, इसलिए उन्हें एक-एक करके जोड़ें।';

  @override
  String get classBulkAlready => 'पहले से जुड़ी';

  @override
  String get classBulkNone =>
      'इस संस्थान की उपलब्ध श्रेणियों की हर कक्षा या तो पहले से जुड़ी है, या उसे स्ट्रीम चाहिए।';

  @override
  String classBulkAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कक्षाएँ जोड़ें',
      one: '$count कक्षा जोड़ें',
      zero: 'कक्षाएँ जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String get errorClassDuplicate => 'इस संस्थान की किसी दूसरी कक्षा का यही नाम या स्ट्रीम पहले से है।';

  @override
  String get errorClassNameTaken => 'इस संस्थान की किसी दूसरी कक्षा का यही नाम है।';

  @override
  String get errorClassTaken => 'यह कक्षा इस संस्थान में पहले से जुड़ी है।';

  @override
  String get errorClassNotOffered =>
      'यह संस्थान इस कक्षा की श्रेणी नहीं चलाता। पहले संस्थान में उस श्रेणी पर टिक लगाएँ।';

  @override
  String get errorStreamNotAllowed => 'स्ट्रीम सिर्फ़ प्री-यूनिवर्सिटी कक्षाओं में होती है।';

  @override
  String get errorClassHasStudents => 'इस कक्षा में विद्यार्थी हैं। पहले उन्हें दूसरी जगह रखें।';

  @override
  String classBulkItemRefused(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get errorClassNotFound => 'यह कक्षा नहीं मिली। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get errorSectionNotFound => 'यह सेक्शन नहीं मिला। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get classOpenSections => 'सेक्शन';

  @override
  String get sectionsTitle => 'सेक्शन';

  @override
  String get sectionsEmptyTitle => 'अभी कोई सेक्शन नहीं';

  @override
  String sectionsEmptyMessage(String name) {
    return '$name के सेक्शन जोड़ें (जैसे A और B)।';
  }

  @override
  String get sectionAdd => 'सेक्शन जोड़ें';

  @override
  String get sectionAddTitle => 'सेक्शन जोड़ें';

  @override
  String get sectionEditTitle => 'सेक्शन बदलें';

  @override
  String get sectionEdit => 'बदलें';

  @override
  String get sectionDeactivate => 'निष्क्रिय करें';

  @override
  String sectionDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get sectionDeactivateMessage => 'इसका नाम फिर इस्तेमाल हो सकता है। कुछ भी मिटाया नहीं जाता।';

  @override
  String sectionDeactivated(String name) {
    return '$name निष्क्रिय किया गया';
  }

  @override
  String get sectionSaved => 'सेक्शन सेव हो गया';

  @override
  String sectionCapacity(int count) {
    return 'क्षमता $count';
  }

  @override
  String get sectionNoCapacity => 'क्षमता तय नहीं';

  @override
  String sectionStudents(String count) {
    return 'विद्यार्थी $count';
  }

  @override
  String get sectionPredefined => 'सेक्शन';

  @override
  String get sectionDisplayName => 'नाम';

  @override
  String get sectionDisplayNameHint => 'सेक्शन का नाम';

  @override
  String get sectionCapacityLabel => 'क्षमता';

  @override
  String get sectionCapacityHelper => 'वैकल्पिक। यह चेतावनी है, सीमा नहीं';

  @override
  String get sectionCapacityInvalid => '1 से 32767 तक लिखें।';

  @override
  String get sectionChooseOne => 'सेक्शन चुनें';

  @override
  String get sectionNoneLeft => 'पहले से तय हर सेक्शन इस कक्षा में जुड़ चुका है।';

  @override
  String get sectionSave => 'सेव करें';

  @override
  String get errorSectionDuplicate => 'इस कक्षा के किसी दूसरे सेक्शन का यही नाम पहले से है।';

  @override
  String get errorSectionNameTaken => 'इस कक्षा के किसी दूसरे सेक्शन का यही नाम है।';

  @override
  String get errorSectionTaken => 'यह सेक्शन इस कक्षा में पहले से जुड़ा है।';

  @override
  String get errorSectionHasStudents => 'इस सेक्शन में विद्यार्थी हैं। पहले उन्हें दूसरी जगह रखें।';

  @override
  String get errorYearNotFound => 'यह शैक्षणिक सत्र नहीं मिला। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get errorInstitutionNotFound => 'यह संस्थान नहीं मिला। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get boardCbse => 'CBSE';

  @override
  String get boardIcse => 'ICSE';

  @override
  String get boardState => 'राज्य बोर्ड';

  @override
  String get boardIb => 'IB';

  @override
  String get boardIgcse => 'IGCSE';

  @override
  String get boardOther => 'अन्य';

  @override
  String get errorForbidden => 'आपको इसकी अनुमति नहीं है।';

  @override
  String get errorDueNotFound => 'यह बकाया नहीं मिला। हो सकता है कि यह किसी दूसरी सोसाइटी का हो।';

  @override
  String get loading => 'लोड हो रहा है';

  @override
  String get filesAddPhoto => 'फ़ोटो जोड़ें';

  @override
  String get filesChangePhoto => 'फ़ोटो बदलें';

  @override
  String get filesRemovePhoto => 'फ़ोटो हटाएँ';

  @override
  String get filesPhotoSourceTitle => 'फ़ोटो कहाँ से जोड़ें';

  @override
  String get filesTakePhoto => 'कैमरे से फ़ोटो लें';

  @override
  String get filesChooseFromGallery => 'गैलरी से चुनें';

  @override
  String get filesUploadingPhoto => 'फ़ोटो अपलोड हो रही है';

  @override
  String profilePhotoOf(String name) {
    return '$name की फ़ोटो';
  }

  @override
  String get profilePhotoOpen => 'फ़ोटो पूरी स्क्रीन पर खोलें';

  @override
  String get photoViewerClose => 'फ़ोटो बंद करें';

  @override
  String get errorPhotoNotUsable => 'यह फ़ोटो इस्तेमाल नहीं हो सकी। कोई दूसरी चुनें।';

  @override
  String get filesAddLogo => 'लोगो जोड़ें';

  @override
  String get filesChangeLogo => 'लोगो बदलें';

  @override
  String get filesRemoveLogo => 'लोगो हटाएँ';

  @override
  String get filesUploadingLogo => 'लोगो अपलोड हो रहा है';

  @override
  String logoOf(String name) {
    return '$name का लोगो';
  }

  @override
  String get logoOpen => 'लोगो पूरी स्क्रीन पर खोलें';

  @override
  String get errorLogoNotUsable => 'इस तस्वीर को लोगो के रूप में इस्तेमाल नहीं किया जा सका। कोई दूसरी चुनें।';

  @override
  String get homeSchoolLogo => 'स्कूल का लोगो';

  @override
  String get institutionLogoHint =>
      'होम स्क्रीन पर और संस्थान के नाम के साथ दिखता है। चौकोर तस्वीर सबसे अच्छी दिखती है।';

  @override
  String get errorFileEmpty => 'यह फ़ाइल खाली है। कोई दूसरी चुनें।';

  @override
  String get errorFileTooLarge => 'यह फ़ाइल 5 MB से बड़ी है। कोई छोटी फ़ाइल चुनें।';

  @override
  String get errorFileTypeNotAllowed => 'इस तरह की फ़ाइल यहाँ इस्तेमाल नहीं हो सकती। कोई दूसरी चुनें।';

  @override
  String get errorFileCheckFailed => 'फ़ाइल खराब है या वह नहीं है जो होने का दावा करती है। इसे फिर से चुनें।';

  @override
  String get errorFileNotArrived => 'फ़ाइल नहीं पहुँची। इसे फिर से भेजें।';

  @override
  String get errorFileRefused => 'फ़ाइल भेजी नहीं जा सकी। इसे फिर से भेजें।';

  @override
  String get errorFileSchoolNotFound => 'आप इस स्कूल के लिए फ़ाइलें नहीं जोड़ सकते।';

  @override
  String get errorFilePickCamera => 'कैमरा नहीं खुल सका। फिर कोशिश करें।';

  @override
  String get errorFilePickGallery => 'आपकी फ़ोटो नहीं खुल सकीं। फिर कोशिश करें।';

  @override
  String get errorCameraRefused =>
      'इस ऐप को कैमरा इस्तेमाल करने की अनुमति नहीं है। सेटिंग में अनुमति दें, फिर दोबारा कोशिश करें।';

  @override
  String get errorFilePickFiles => 'आपकी फ़ाइलें नहीं खुल सकीं। फिर कोशिश करें।';

  @override
  String get errorFileNotFound => 'यह फ़ाइल अब वहाँ नहीं है, या आप इसे खोल नहीं सकते।';

  @override
  String get errorFileNotReady => 'यह फ़ाइल अभी तैयार हो रही है। कुछ सेकंड बाद फिर कोशिश करें।';

  @override
  String get errorFileLinkRefused => 'इस फ़ाइल के लिंक का समय खत्म हो गया। फिर कोशिश करें।';

  @override
  String get errorFileNoLongerAvailable => 'यह फ़ाइल अब उपलब्ध नहीं है। नई जानकारी देखने के लिए वापस जाएँ।';

  @override
  String get fileView => 'देखें';

  @override
  String get fileDownload => 'डाउनलोड करें';

  @override
  String get fileViewerClose => 'बंद करें';

  @override
  String get fileViewerNotShowable => 'यह फ़ाइल यहाँ नहीं दिखाई जा सकती';

  @override
  String get fileViewerNotShowableHint => 'इसे अपने फ़ोन के किसी दूसरे ऐप से खोलने के लिए डाउनलोड करें।';

  @override
  String staffDocumentViewLabel(String title) {
    return '$title देखें';
  }

  @override
  String staffDocumentDownloadLabel(String title) {
    return '$title डाउनलोड करें';
  }

  @override
  String get staffTitle => 'शिक्षक / स्टाफ़';

  @override
  String get staffDetail => 'हर संस्थान के शिक्षक और स्टाफ़';

  @override
  String get staffSearchHint => 'नाम या ID से खोजें';

  @override
  String get staffSearchClear => 'खोज साफ़ करें';

  @override
  String get staffEmptyTitle => 'अभी कोई स्टाफ़ नहीं';

  @override
  String get staffEmptyMessage => 'इस संस्थान में जोड़े गए शिक्षक और स्टाफ़ यहाँ दिखते हैं।';

  @override
  String staffNoMatchTitle(String query) {
    return '\"$query\" से कोई स्टाफ़ नहीं मिला';
  }

  @override
  String get staffNoMatchMessage => 'वर्तनी जाँचें, या कर्मचारी ID से खोजें।';

  @override
  String get staffLoadMore => 'और दिखाएँ';

  @override
  String get staffBlocked => 'ब्लॉक';

  @override
  String get staffDeactivate => 'निष्क्रिय करें';

  @override
  String staffDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get staffDeactivateMessage =>
      'वे अब स्टाफ़ के रूप में साइन इन नहीं कर सकेंगे, उनका एडमिन अधिकार हटा लिया जाएगा, और उनकी कक्षा और विषय की ज़िम्मेदारियाँ खत्म हो जाएँगी। कुछ भी मिटाया नहीं जाता।';

  @override
  String staffDeactivated(String name) {
    return '$name को निष्क्रिय किया गया';
  }

  @override
  String get errorStaffNotFound => 'ये स्टाफ़ सदस्य नहीं मिले। हो सकता है कि इन्हें निष्क्रिय कर दिया गया हो।';

  @override
  String get errorCannotActOnSelf => 'आप अपने ही रिकॉर्ड के साथ यह नहीं कर सकते।';

  @override
  String get staffProfileTitle => 'शिक्षक प्रोफ़ाइल';

  @override
  String get staffOwnTitle => 'मेरा विवरण';

  @override
  String get staffOwnDetail => 'आपका स्टाफ़ रिकॉर्ड और दस्तावेज़';

  @override
  String get personFormContact => 'संपर्क';

  @override
  String get staffSectionEmployment => 'नौकरी';

  @override
  String get staffSectionEducation => 'शिक्षा';

  @override
  String get staffSectionEmergency => 'आपातकालीन संपर्क';

  @override
  String get staffEmployeeId => 'कर्मचारी ID';

  @override
  String get staffDesignation => 'पद';

  @override
  String get staffCategory => 'श्रेणी';

  @override
  String get personGender => 'लिंग';

  @override
  String get genderMale => 'पुरुष';

  @override
  String get genderFemale => 'महिला';

  @override
  String get genderOther => 'अन्य';

  @override
  String get personDateOfBirth => 'जन्म तारीख़';

  @override
  String get personBloodGroup => 'ब्लड ग्रुप';

  @override
  String get personNationality => 'राष्ट्रीयता';

  @override
  String get personMobile => 'मोबाइल';

  @override
  String get personAlternateNumber => 'दूसरा नंबर';

  @override
  String get staffAddress => 'पता';

  @override
  String get staffJoiningDate => 'नियुक्ति की तारीख़';

  @override
  String get staffResignationDate => 'इस्तीफ़े की तारीख़';

  @override
  String get staffEmploymentType => 'नौकरी का प्रकार';

  @override
  String get employmentFullTime => 'पूर्णकालिक';

  @override
  String get employmentPartTime => 'अंशकालिक';

  @override
  String get employmentVisiting => 'विज़िटिंग';

  @override
  String get employmentContract => 'अनुबंध पर';

  @override
  String get staffPrimaryContact => 'मुख्य';

  @override
  String staffContactRelation(String name, String relation) {
    return '$name ($relation)';
  }

  @override
  String get staffAddTitle => 'स्टाफ़ जोड़ें';

  @override
  String get staffEditTitle => 'स्टाफ़ बदलें';

  @override
  String get formSave => 'सेव करें';

  @override
  String get staffSaved => 'स्टाफ़ सेव हो गया';

  @override
  String get personFormPhoto => 'फ़ोटो';

  @override
  String get personPhotoKept => 'एक फ़ोटो सेव है। उसे बदलने के लिए दूसरी चुनें।';

  @override
  String get staffPhotoLabel => 'स्टाफ़ की फ़ोटो';

  @override
  String get personFormPersonal => 'निजी विवरण';

  @override
  String get personFirstName => 'पहला नाम';

  @override
  String get personLastName => 'उपनाम';

  @override
  String get staffEmailAddHelper => 'वे इस ईमेल पर भेजे गए कोड से साइन इन करते हैं।';

  @override
  String get staffEmailEditHelper => 'लॉगिन ईमेल यहाँ बदला नहीं जा सकता।';

  @override
  String get personFormAddress => 'पता';

  @override
  String get staffFormEducation => 'शिक्षा';

  @override
  String get staffFormEmergency => 'आपातकालीन संपर्क';

  @override
  String get choiceNone => 'तय नहीं';

  @override
  String get masterEntryKept => 'अब उपलब्ध नहीं (रखा गया)';

  @override
  String get chooseDate => 'तारीख़ चुनें';

  @override
  String clearDate(String label) {
    return '$label हटाएँ';
  }

  @override
  String staffEducationRow(int number) {
    return 'शिक्षा $number';
  }

  @override
  String get staffEducationDegree => 'डिग्री';

  @override
  String get staffEducationQualification => 'योग्यता';

  @override
  String get staffEducationSpecialization => 'विशेषज्ञता';

  @override
  String get staffEducationSchool => 'स्कूल या कॉलेज';

  @override
  String get staffEducationYear => 'पास होने का साल';

  @override
  String get staffAddEducation => 'शिक्षा जोड़ें';

  @override
  String staffRemoveEducation(int number) {
    return 'शिक्षा $number हटाएँ';
  }

  @override
  String staffContactRow(int number) {
    return 'संपर्क $number';
  }

  @override
  String get staffContactName => 'नाम';

  @override
  String get staffContactRelationLabel => 'रिश्ता';

  @override
  String get staffAddContact => 'आपातकालीन संपर्क जोड़ें';

  @override
  String staffRemoveContact(int number) {
    return 'संपर्क $number हटाएँ';
  }

  @override
  String get personUploadingWait => 'फ़ोटो भेजना पूरा होने तक रुकें।';

  @override
  String get staffTabPersonal => 'निजी';

  @override
  String get staffTabAccess => 'पहुँच';

  @override
  String get staffTabSettings => 'सेटिंग';

  @override
  String get staffAccessSubjects => 'जो विषय वे पढ़ा सकते हैं';

  @override
  String get staffAccessSubjectsHelper => 'सेक्शन में उन्हें सिर्फ़ यही विषय दिए जा सकते हैं।';

  @override
  String get staffAccessSubjectsEmpty => 'अभी कोई विषय नहीं। \"स्कूल सेटअप\", \"विषय\" में जोड़ें।';

  @override
  String get staffAccessInstitutions => 'दूसरे संस्थान';

  @override
  String get staffAccessInstitutionsHelper =>
      'वे अपने संस्थान के अलावा इन संस्थानों को भी देख सकते हैं। वहाँ वे सिर्फ़ देखते हैं।';

  @override
  String get staffAccessInstitutionsEmpty => 'इस सोसाइटी में कोई दूसरा संस्थान नहीं है।';

  @override
  String get staffAccessSaveSubjects => 'विषय सेव करें';

  @override
  String get staffAccessSaveInstitutions => 'संस्थान सेव करें';

  @override
  String get staffAccessSaved => 'पहुँच सेव हो गई';

  @override
  String get staffSettingsAccess => 'ऐप तक पहुँच';

  @override
  String get staffSettingsActive => 'वे स्टाफ़ के रूप में ऐप इस्तेमाल कर सकते हैं।';

  @override
  String get staffSettingsBlockedMessage =>
      'वे ब्लॉक हैं। वे इस सोसाइटी के स्टाफ़ या एडमिन के रूप में ऐप इस्तेमाल नहीं कर सकते।';

  @override
  String get staffBlockAction => 'पहुँच ब्लॉक करें';

  @override
  String get staffUnblockAction => 'पहुँच अनब्लॉक करें';

  @override
  String staffBlockTitle(String name) {
    return '$name को ब्लॉक करें?';
  }

  @override
  String get staffBlockMessage =>
      'वे तुरंत साइन आउट हो जाएँगे और आपके अनब्लॉक करने तक इस सोसाइटी के स्टाफ़ या एडमिन के रूप में ऐप इस्तेमाल नहीं कर सकेंगे। उनका रिकॉर्ड रखा जाता है।';

  @override
  String staffUnblockTitle(String name) {
    return '$name को अनब्लॉक करें?';
  }

  @override
  String get staffUnblockMessage => 'वे फिर से स्टाफ़ के रूप में ऐप इस्तेमाल कर सकेंगे।';

  @override
  String staffBlockDone(String name) {
    return '$name को ब्लॉक किया गया';
  }

  @override
  String staffUnblockDone(String name) {
    return '$name को अनब्लॉक किया गया';
  }

  @override
  String get errorStaffAccessState => 'उनकी पहुँच पहले से वैसी ही है जैसी आपने माँगी। स्क्रीन अब ताज़ा है।';

  @override
  String get errorStaffBlockForbidden => 'संस्थान एडमिन की पहुँच सिर्फ़ सोसाइटी के मालिक बदल सकते हैं।';

  @override
  String get errorSubjectAssigned =>
      'आपके हटाए किसी विषय को पढ़ाने की ज़िम्मेदारी उन्हें दी हुई है। पहले वह ज़िम्मेदारी खत्म करें।';

  @override
  String get errorAdminAccessHeld => 'आपके हटाए किसी संस्थान में वे संस्थान एडमिन हैं। पहले वह एडमिन अधिकार हटाएँ।';

  @override
  String get errorEmployeeIdTaken => 'इस संस्थान के किसी दूसरे स्टाफ़ सदस्य की यही कर्मचारी ID है।';

  @override
  String get errorStaffDuplicate => 'इस सोसाइटी में इस व्यक्ति का स्टाफ़ रिकॉर्ड पहले से है।';

  @override
  String get staffAdminTitle => 'एडमिन अधिकार';

  @override
  String get staffAdminHelper =>
      'एडमिन संस्थान चलाते हैं: उसका स्कूल सेटअप, स्टाफ़ और विद्यार्थी। अधिकार मिलने पर उन्हें ईमेल से बताया जाता है।';

  @override
  String get staffAdminEmpty => 'वे ऐसे किसी संस्थान में नहीं हैं जिसका एडमिन अधिकार दिया जा सके।';

  @override
  String get staffAdminIs => 'एडमिन';

  @override
  String get staffAdminIsNot => 'यहाँ एडमिन नहीं हैं।';

  @override
  String get staffAdminGrantAction => 'एडमिन बनाएँ';

  @override
  String get staffAdminRevokeAction => 'एडमिन अधिकार हटाएँ';

  @override
  String staffAdminGrantTitle(String name, String institution) {
    return '$name को $institution का एडमिन बनाएँ?';
  }

  @override
  String get staffAdminGrantMessage => 'वे इस संस्थान को चला सकेंगे। उन्हें ईमेल से बताया जाता है।';

  @override
  String staffAdminRevokeTitle(String name, String institution) {
    return '$institution पर $name का एडमिन अधिकार हटाएँ?';
  }

  @override
  String get staffAdminRevokeMessage =>
      'वे इस सोसाइटी के एडमिन के रूप में तुरंत साइन आउट हो जाएँगे। उनकी स्टाफ़ पहुँच बनी रहेगी।';

  @override
  String staffAdminGranted(String name, String institution) {
    return '$name अब $institution के एडमिन हैं';
  }

  @override
  String staffAdminRevoked(String name, String institution) {
    return '$name अब $institution के एडमिन नहीं हैं';
  }

  @override
  String get errorAdminAlready => 'वे पहले से इस संस्थान के एडमिन हैं। स्क्रीन अब ताज़ा है।';

  @override
  String get errorAdminStaffBlocked => 'वे ब्लॉक हैं। एडमिन अधिकार देने से पहले \"सेटिंग\" में उन्हें अनब्लॉक करें।';

  @override
  String get errorAdminNotAtInstitution =>
      'वे इस संस्थान में नहीं हैं। पहले \"दूसरे संस्थान\" में इसे जोड़कर सेव करें।';

  @override
  String get errorAdminNotHeld => 'अब उनके पास यहाँ एडमिन अधिकार नहीं है। स्क्रीन अब ताज़ा है।';

  @override
  String get errorAdminAccountState => 'उनका खाता इस समय यह भूमिका नहीं रख सकता।';

  @override
  String get staffClassTeacherTitle => 'कक्षा शिक्षक';

  @override
  String get staffClassTeacherHelper =>
      'वह सेक्शन जिसके वे किसी शैक्षणिक सत्र में कक्षा शिक्षक हैं। एक सेक्शन का एक ही कक्षा शिक्षक होता है, और एक शिक्षक एक ही सेक्शन के कक्षा शिक्षक होते हैं।';

  @override
  String get staffClassTeacherYear => 'शैक्षणिक सत्र';

  @override
  String get staffClassTeacherSection => 'सेक्शन';

  @override
  String get staffClassTeacherNone => 'कोई सेक्शन नहीं';

  @override
  String get staffClassTeacherNoYears => 'पहले \"स्कूल सेटअप\" में शैक्षणिक सत्र जोड़ें।';

  @override
  String get staffClassTeacherSave => 'कक्षा शिक्षक सेव करें';

  @override
  String get staffClassTeacherSaved => 'कक्षा शिक्षक सेव हो गए';

  @override
  String get errorClassTeacherTaken => 'इस सत्र में इस सेक्शन के कक्षा शिक्षक कोई और हैं।';

  @override
  String get errorClassTeacherNotFound =>
      'स्टाफ़ सदस्य, सत्र या सेक्शन नहीं मिला। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get errorStaffBlocked => 'वे ब्लॉक हैं। पहले \"सेटिंग\" में उन्हें अनब्लॉक करें।';

  @override
  String get staffTeachingTitle => 'पढ़ाने की ज़िम्मेदारी';

  @override
  String get staffTeachingHelper =>
      'किसी शैक्षणिक सत्र में वे हर सेक्शन में कौन-से विषय पढ़ाते हैं। उन्हें सिर्फ़ ऊपर की सूची वाला विषय दिया जा सकता है।';

  @override
  String get staffTeachingYear => 'शैक्षणिक सत्र';

  @override
  String get staffTeachingNoYears => 'पहले \"स्कूल सेटअप\" में शैक्षणिक सत्र जोड़ें।';

  @override
  String get staffTeachingNone => 'वे इस सत्र में किसी सेक्शन में नहीं पढ़ाते।';

  @override
  String get staffTeachingNoSubjects => 'ऊपर उनकी सूची में विषय जोड़कर सेव करें, फिर उन्हें कोई सेक्शन दें।';

  @override
  String get staffTeachingNoSections => 'पहले \"स्कूल सेटअप\" में सेक्शन वाली कक्षा जोड़ें।';

  @override
  String get staffTeachingChoose => 'चुनें';

  @override
  String get staffTeachingSection => 'सेक्शन';

  @override
  String get staffTeachingSubject => 'विषय';

  @override
  String get staffTeachingAssign => 'ज़िम्मेदारी दें';

  @override
  String get staffTeachingEnd => 'खत्म करें';

  @override
  String staffTeachingEndTitle(String subject, String section) {
    return '$section में $subject खत्म करें?';
  }

  @override
  String get staffTeachingEndMessage => 'वे इसे पढ़ाना बंद कर देंगे। रिकॉर्ड इतिहास के रूप में रहता है।';

  @override
  String get staffTeachingEndAction => 'ज़िम्मेदारी खत्म करें';

  @override
  String staffTeachingAssigned(String subject, String section) {
    return '$section में $subject दिया गया';
  }

  @override
  String staffTeachingEnded(String subject, String section) {
    return '$section में $subject खत्म किया गया';
  }

  @override
  String get errorTeachingDuplicate => 'वे इस सत्र में इस सेक्शन को यह विषय पहले से पढ़ाते हैं।';

  @override
  String get errorSubjectNotTaught => 'यह विषय उनकी सूची में नहीं है। पहले इसे उनके विषयों में जोड़कर सेव करें।';

  @override
  String get errorTeachingNotFound =>
      'ज़िम्मेदारी, सेक्शन या विषय नहीं मिला। हो सकता है कि इसे खत्म या निष्क्रिय कर दिया गया हो।';

  @override
  String get identityTitle => 'पहचान';

  @override
  String get aadhaar => 'आधार नंबर';

  @override
  String get aadhaarNotSet => 'दर्ज नहीं';

  @override
  String get aadhaarShow => 'पूरा नंबर दिखाएँ';

  @override
  String get aadhaarSet => 'नंबर दर्ज करें';

  @override
  String get aadhaarChange => 'नंबर बदलें';

  @override
  String get aadhaarClear => 'नंबर हटाएँ';

  @override
  String get aadhaarSetHelper => 'बारह अंक, पहला अंक 2 से 9 तक। इसे सीलबंद रखा जाता है और छिपाकर दिखाया जाता है।';

  @override
  String get aadhaarInvalid => 'बारह अंक जाँचें।';

  @override
  String get aadhaarSave => 'नंबर सेव करें';

  @override
  String get aadhaarSaved => 'आधार नंबर सेव हो गया';

  @override
  String get aadhaarSavedElsewhere => 'आधार नंबर सेव हो गया। सोसाइटी के किसी दूसरे संस्थान में भी यह नंबर दर्ज है।';

  @override
  String get aadhaarCleared => 'आधार नंबर हटा दिया गया';

  @override
  String aadhaarClearTitle(String name) {
    return '$name का आधार नंबर हटाएँ?';
  }

  @override
  String get aadhaarClearMessage => 'नंबर हटा दिया जाएगा। आप इसे बाद में फिर दर्ज कर सकते हैं।';

  @override
  String get aadhaarRevealTitle => 'आधार नंबर दिखाएँ';

  @override
  String get aadhaarReason => 'कारण (कम से कम 10 अक्षर)';

  @override
  String get aadhaarReasonHelper => 'यह आपके नाम के साथ ऑडिट लॉग में रखा जाता है।';

  @override
  String get aadhaarReasonShort => 'कम से कम 10 अक्षर।';

  @override
  String get aadhaarRevealAction => 'नंबर दिखाएँ';

  @override
  String get aadhaarRevealed => 'बंद करने पर यह फिर छिप जाएगा।';

  @override
  String get aadhaarDone => 'हो गया';

  @override
  String get errorAadhaarInvalid => 'यह सही आधार नंबर नहीं है। बारह अंक जाँचें।';

  @override
  String get errorAadhaarExists => 'इस सोसाइटी में यह आधार नंबर पहले से किसी के नाम दर्ज है।';

  @override
  String get errorAadhaarNotSet => 'उनका कोई आधार नंबर दर्ज नहीं है।';

  @override
  String get errorRevealLimit => 'आज दस बार नंबर देखने की सीमा पूरी हो गई है। कल फिर कोशिश करें।';

  @override
  String get errorRoleConflict => 'यह ईमेल प्लेटफ़ॉर्म खाते का है, जो स्टाफ़ भी नहीं हो सकता।';

  @override
  String get filesChooseDocument => 'फ़ाइल चुनें';

  @override
  String get filesChooseCsv => 'CSV फ़ाइल चुनें';

  @override
  String get filesChangeDocument => 'फ़ाइल बदलें';

  @override
  String get filesRemoveDocument => 'फ़ाइल हटाएँ';

  @override
  String get filesUploadingDocument => 'फ़ाइल अपलोड हो रही है';

  @override
  String get filesDocumentHint => 'PDF, JPG, PNG या WebP, 5 MB तक।';

  @override
  String get filesCsvHint => 'CSV फ़ाइल, 5 MB तक।';

  @override
  String get staffTabDocuments => 'दस्तावेज़';

  @override
  String get staffDocumentsHelper => 'नियुक्ति पत्र, प्रमाणपत्र और इस रिकॉर्ड के साथ रखी दूसरी फ़ाइलें।';

  @override
  String get staffDocumentsNone => 'अभी कोई दस्तावेज़ नहीं।';

  @override
  String get staffDocumentAddTitle => 'दस्तावेज़ जोड़ें';

  @override
  String get staffDocumentTitle => 'शीर्षक';

  @override
  String get staffDocumentAttach => 'दस्तावेज़ जोड़ें';

  @override
  String staffDocumentAdded(String title) {
    return '$title जोड़ा गया';
  }

  @override
  String filesNameAndSize(String name, String size) {
    return '$name · $size';
  }

  @override
  String staffDocumentOn(String date) {
    return '$date को जोड़ा गया';
  }

  @override
  String get staffDocumentRemove => 'हटाएँ';

  @override
  String staffDocumentRemoveTitle(String title) {
    return '$title हटाएँ?';
  }

  @override
  String get staffDocumentRemoveMessage => 'यह अभी इस रिकॉर्ड से हट जाएगा। फ़ाइल खुद 30 दिन बाद मिटाई जाती है।';

  @override
  String staffDocumentRemoved(String title) {
    return '$title हटाया गया';
  }

  @override
  String get errorDocumentDuplicate => 'यह फ़ाइल पहले से जुड़ी है।';

  @override
  String get errorDocumentInvalid => 'यह फ़ाइल जोड़ी नहीं जा सकती। इसे हटाकर फिर से चुनें।';

  @override
  String get errorDocumentNotFound => 'दस्तावेज़, फ़ाइल या स्टाफ़ सदस्य नहीं मिला। हो सकता है कि इसे हटा दिया गया हो।';

  @override
  String get errorDocumentOpen => 'यह फ़ोन फ़ाइल नहीं खोल सका।';

  @override
  String get classroomTitle => 'मेरे विद्यार्थी';

  @override
  String get classroomDetail => 'उन सेक्शन के विद्यार्थी जिनके आप कक्षा शिक्षक हैं या जिन्हें पढ़ाते हैं';

  @override
  String get classroomSearchHint => 'नाम या रोल नंबर से खोजें';

  @override
  String get classroomEmptyTitle => 'आपके सेक्शन में अभी कोई विद्यार्थी नहीं';

  @override
  String get classroomEmptyMessage =>
      'इस साल आप जिन सेक्शन के कक्षा शिक्षक हैं या जिन्हें पढ़ाते हैं, उनके विद्यार्थी यहाँ दिखते हैं।';

  @override
  String get classroomNoMatchMessage => 'वर्तनी जाँचें, या रोल नंबर से खोजें।';

  @override
  String get studentsTitle => 'विद्यार्थी';

  @override
  String get studentsDetail => 'हर संस्थान के विद्यार्थी';

  @override
  String get studentsSearchHint => 'नाम या ID से खोजें';

  @override
  String get studentsSearchClear => 'खोज साफ़ करें';

  @override
  String get studentsEmptyTitle => 'अभी कोई विद्यार्थी नहीं';

  @override
  String get studentsEmptyMessage => 'इस संस्थान में जोड़े गए विद्यार्थी यहाँ दिखते हैं।';

  @override
  String studentsNoMatchTitle(String query) {
    return '\"$query\" से कोई विद्यार्थी नहीं मिला';
  }

  @override
  String get studentsNoMatchMessage => 'वर्तनी जाँचें, या दाख़िला ID या रोल नंबर से खोजें।';

  @override
  String get studentsNoFilterMatchTitle => 'इस चयन में कोई विद्यार्थी नहीं';

  @override
  String get studentsNoFilterMatchMessage => 'कोई दूसरा साल, कक्षा या सेक्शन आज़माएँ, या फ़िल्टर हटाएँ।';

  @override
  String get studentsLoadMore => 'और दिखाएँ';

  @override
  String get studentsBlocked => 'ब्लॉक';

  @override
  String studentsRoll(String roll) {
    return 'रोल $roll';
  }

  @override
  String studentsAdmissionId(String id) {
    return 'ID $id';
  }

  @override
  String get studentsFilterYear => 'साल';

  @override
  String get studentsFilterClass => 'कक्षा';

  @override
  String get studentsFilterSection => 'सेक्शन';

  @override
  String get studentsFilterAny => 'कोई भी';

  @override
  String get studentsFiltersClear => 'फ़िल्टर हटाएँ';

  @override
  String get studentsFilterHint => 'विकल्प खोलता है';

  @override
  String get studentsDeactivate => 'निष्क्रिय करें';

  @override
  String studentsDeactivateTitle(String name) {
    return '$name को निष्क्रिय करें?';
  }

  @override
  String get studentsDeactivateMessage =>
      'इनके अभिभावक इस बच्चे तक नहीं पहुँच पाएँगे, और इनकी कक्षा की जगह आज खत्म हो जाएगी। कुछ भी मिटाया नहीं जाता। आप निष्क्रिय क्यों कर रहे हैं?';

  @override
  String get studentsReasonLeft => 'संस्थान छोड़ दिया';

  @override
  String get studentsReasonMistake => 'गलती से जोड़ा गया';

  @override
  String get studentsReasonOther => 'कोई और कारण';

  @override
  String studentsDeactivated(String name) {
    return '$name को निष्क्रिय किया गया';
  }

  @override
  String get errorStudentNotFound => 'यह विद्यार्थी नहीं मिला। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get errorStudentProfileNotFound => 'यह विद्यार्थी नहीं मिला।';

  @override
  String get studentsAddTitle => 'विद्यार्थी जोड़ें';

  @override
  String get studentConvertTitle => 'विद्यार्थी बनाएँ';

  @override
  String get studentFromEnquiryNote =>
      'पूछताछ से भरा गया है। विवरण जाँचें, माता-पिता के जो नंबर नहीं हैं वे जोड़ें, और सेक्शन व रोल नंबर चुनें।';

  @override
  String get studentPhotoLabel => 'विद्यार्थी की फ़ोटो';

  @override
  String get studentFormAdmission => 'दाख़िला';

  @override
  String get studentAdmissionNo => 'दाख़िला ID';

  @override
  String get studentAdmissionDate => 'दाख़िले की तारीख़';

  @override
  String get studentAdmissionDateHelper => 'जिस दिन से कक्षा में जगह शुरू होती है। खाली छोड़ने पर आज।';

  @override
  String get studentContactEmail => 'विद्यार्थी का ईमेल';

  @override
  String get studentContactEmailHelper => 'यह लॉगिन नहीं है। अभिभावक अपने ईमेल से साइन इन करते हैं।';

  @override
  String get studentFormPlacement => 'कक्षा और सेक्शन';

  @override
  String get studentYear => 'शैक्षणिक सत्र';

  @override
  String get studentClass => 'कक्षा';

  @override
  String get studentSection => 'सेक्शन';

  @override
  String get studentRollNumber => 'रोल नंबर';

  @override
  String get studentFormGuardians => 'माता-पिता और अभिभावक';

  @override
  String get studentFormGuardiansHelper => 'एक से पाँच जोड़ें। ठीक एक मुख्य अभिभावक होते हैं।';

  @override
  String studentGuardianRow(int number) {
    return 'अभिभावक $number';
  }

  @override
  String studentRemoveGuardian(int number) {
    return 'अभिभावक $number हटाएँ';
  }

  @override
  String get studentGuardianRelation => 'रिश्ता';

  @override
  String get relationFather => 'पिता';

  @override
  String get relationMother => 'माता';

  @override
  String get relationGuardian => 'अभिभावक';

  @override
  String get relationGrandparent => 'दादा-दादी / नाना-नानी';

  @override
  String get relationSibling => 'भाई / बहन';

  @override
  String get relationOther => 'अन्य';

  @override
  String get studentGuardianEmail => 'ईमेल';

  @override
  String get studentGuardianEmailHelper => 'यह उनका लॉगिन है। जिनका खाता पहले से है, वे इसी ईमेल से जुड़ जाते हैं।';

  @override
  String get studentGuardianOccupation => 'पेशा';

  @override
  String get studentGuardianPrimary => 'मुख्य अभिभावक';

  @override
  String get studentGuardianEmergency => 'आपातकालीन संपर्क';

  @override
  String get studentAddGuardian => 'अभिभावक जोड़ें';

  @override
  String get guardianEditTitle => 'अभिभावक बदलें';

  @override
  String get guardianEdit => 'बदलें';

  @override
  String get guardianRemove => 'हटाएँ';

  @override
  String get guardianNoLogin => 'अभी ईमेल नहीं है, इसलिए वे ऐप में साइन इन नहीं कर सकते।';

  @override
  String get guardianKeepPrimary => 'मुख्य अभिभावक को हटाने से पहले किसी दूसरे अभिभावक को मुख्य बनाएँ।';

  @override
  String guardianRemoveTitle(String name) {
    return '$name को हटाएँ?';
  }

  @override
  String get guardianRemoveMessage => 'वे इस विद्यार्थी के अभिभावक नहीं रहेंगे और ऐप में इन्हें नहीं देख पाएँगे।';

  @override
  String guardianRemoved(String name) {
    return '$name को हटा दिया गया';
  }

  @override
  String guardianAdded(String name) {
    return '$name को जोड़ दिया गया';
  }

  @override
  String get guardianLoginChangeTitle => 'उनका लॉगिन ईमेल बदलें?';

  @override
  String guardianLoginChangeMessage(String email) {
    return 'अब से इस विद्यार्थी के लिए वे $email से साइन इन करेंगे। पुराने पते से नहीं होगा, और उसे ईमेल से बता दिया जाएगा।';
  }

  @override
  String get guardianLoginChangeConfirm => 'ईमेल बदलें';

  @override
  String get guardianLoginRemoveTitle => 'उनका लॉगिन हटाएँ?';

  @override
  String get guardianLoginRemoveMessage =>
      'वे इस विद्यार्थी के लिए साइन इन नहीं कर पाएँगे। उनके पते पर ईमेल से बता दिया जाएगा।';

  @override
  String get guardianLoginRemoveConfirm => 'लॉगिन हटाएँ';

  @override
  String get errorGuardianAlready => 'यह व्यक्ति पहले से इस विद्यार्थी के अभिभावक हैं।';

  @override
  String get errorGuardianLimit => 'एक विद्यार्थी के ज़्यादा से ज़्यादा पाँच अभिभावक हो सकते हैं।';

  @override
  String get errorGuardianIsPrimary => 'ये मुख्य अभिभावक हैं। पहले किसी दूसरे अभिभावक को मुख्य बनाएँ।';

  @override
  String get errorGuardianLast => 'विद्यार्थी का कम से कम एक अभिभावक रहना ज़रूरी है।';

  @override
  String get errorGuardianBlocked => 'यह ईमेल ब्लॉक किए गए खाते का है, इसलिए माता-पिता का लॉगिन नहीं हो सकता।';

  @override
  String get errorGuardianInactive => 'यह ईमेल निष्क्रिय खाते का है, इसलिए माता-पिता का लॉगिन नहीं हो सकता।';

  @override
  String get errorGuardianEmailInUse => 'यह ईमेल अभी-अभी ले लिया गया। फिर कोशिश करें।';

  @override
  String get errorGuardianNotFound => 'यह अभिभावक या विद्यार्थी अब उपलब्ध नहीं है।';

  @override
  String get studentFormIdentity => 'पहचान';

  @override
  String get studentAadhaar => 'आधार नंबर';

  @override
  String get studentAadhaarHelper => 'वैकल्पिक। बारह अंक, एन्क्रिप्ट करके रखे जाते हैं।';

  @override
  String get studentBirthCertificate => 'जन्म प्रमाणपत्र संख्या';

  @override
  String get studentCertificateSet => 'संख्या दर्ज करें';

  @override
  String get studentCertificateChange => 'संख्या बदलें';

  @override
  String get studentCertificateClear => 'संख्या हटाएँ';

  @override
  String get studentCertificateRequired => 'संख्या वैसी ही लिखें जैसी प्रमाणपत्र पर लिखी है।';

  @override
  String get studentCertificateSaved => 'जन्म प्रमाणपत्र संख्या सेव हो गई';

  @override
  String get studentCertificateCleared => 'जन्म प्रमाणपत्र संख्या हटा दी गई';

  @override
  String studentCertificateClearTitle(String name) {
    return '$name की जन्म प्रमाणपत्र संख्या हटाएँ?';
  }

  @override
  String get studentCertificateClearMessage => 'संख्या हटा दी जाएगी। आप इसे बाद में फिर दर्ज कर सकते हैं।';

  @override
  String get studentAccessTitle => 'माता-पिता की पहुँच';

  @override
  String get studentManageTitle => 'विद्यार्थी का प्रबंधन';

  @override
  String get studentAccessActive => 'माता-पिता और अभिभावक इस बच्चे को देख सकते हैं।';

  @override
  String get studentAccessBlockedMessage =>
      'माता-पिता की पहुँच ब्लॉक है। माता-पिता और अभिभावक इस बच्चे को नहीं देख सकते। उनके दूसरे बच्चों पर असर नहीं पड़ता।';

  @override
  String get studentBlockAction => 'माता-पिता की पहुँच ब्लॉक करें';

  @override
  String get studentUnblockAction => 'माता-पिता की पहुँच बहाल करें';

  @override
  String studentBlockTitle(String name) {
    return '$name तक माता-पिता की पहुँच ब्लॉक करें?';
  }

  @override
  String get studentBlockMessage =>
      'जब तक आप पहुँच बहाल नहीं करेंगे, माता-पिता और अभिभावक इस बच्चे को नहीं देख सकेंगे। उनके दूसरे बच्चों और उनके खातों पर असर नहीं पड़ता।';

  @override
  String studentUnblockTitle(String name) {
    return '$name तक माता-पिता की पहुँच बहाल करें?';
  }

  @override
  String get studentUnblockMessage => 'माता-पिता और अभिभावक इस बच्चे को फिर देख सकेंगे।';

  @override
  String studentBlockDone(String name) {
    return '$name तक माता-पिता की पहुँच ब्लॉक की गई';
  }

  @override
  String studentUnblockDone(String name) {
    return '$name तक माता-पिता की पहुँच बहाल की गई';
  }

  @override
  String get errorStudentAccessState =>
      'किसी और ने इस बच्चे की माता-पिता पहुँच पहले ही बदल दी है। स्क्रीन पर अब मौजूदा स्थिति दिख रही है।';

  @override
  String get studentEditTitle => 'विद्यार्थी बदलें';

  @override
  String studentSaved(String name) {
    return '$name सेव हो गया';
  }

  @override
  String studentAdded(String name) {
    return '$name को जोड़ा गया';
  }

  @override
  String get studentWarnOverCapacity => 'सेक्शन अब अपनी क्षमता से ज़्यादा भर गया है।';

  @override
  String get studentWarnAadhaarElsewhere => 'सोसाइटी के किसी दूसरे संस्थान में यह आधार नंबर दर्ज है।';

  @override
  String get studentFormNoPlacesTitle => 'पहले कक्षा बनाएँ';

  @override
  String get studentFormNoPlacesMessage => 'विद्यार्थी जोड़ने से पहले शैक्षणिक सत्र, कक्षा और सेक्शन जोड़ें।';

  @override
  String get errorStudentFormNotFound =>
      'संस्थान, सत्र, कक्षा, सेक्शन या फ़ोटो नहीं मिली। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get errorAdmissionNoTaken => 'इस संस्थान के किसी दूसरे विद्यार्थी की यही दाख़िला ID है।';

  @override
  String get errorRollNumberTaken => 'इस सेक्शन के किसी दूसरे विद्यार्थी का यही रोल नंबर है।';

  @override
  String get errorAadhaarDuplicateInInstitution => 'इस संस्थान के किसी विद्यार्थी का यह आधार नंबर पहले से है।';

  @override
  String get errorTargetClassBelowSource =>
      'विद्यार्थी को जिस कक्षा से आया है उससे नीचे की कक्षा में नहीं रखा जा सकता।';

  @override
  String get errorClassUnchanged => 'विद्यार्थी पहले से इसी कक्षा में है। इसकी जगह सेक्शन बदलें।';

  @override
  String get errorNoCurrentPlacement => 'विद्यार्थी इस साल किसी कक्षा में नहीं है।';

  @override
  String get errorSectionNotInClass => 'यह सेक्शन चुनी हुई कक्षा में नहीं है।';

  @override
  String get errorStudentYearNotActive => 'यह शैक्षणिक सत्र सक्रिय नहीं है।';

  @override
  String get errorInactiveSection => 'यह सेक्शन निष्क्रिय है।';

  @override
  String get errorPrimaryGuardianRequired => 'ठीक एक मुख्य अभिभावक चुनें।';

  @override
  String get errorGuardianRoleConflict => 'अभिभावक का ईमेल प्लेटफ़ॉर्म खाते का है, जो माता-पिता भी नहीं हो सकता।';

  @override
  String get studentMoveTitle => 'कक्षा या सेक्शन बदलें';

  @override
  String studentMoveSince(String date) {
    return '$date से';
  }

  @override
  String get studentMoveFrom => 'किस तारीख़ से';

  @override
  String get studentMoveCorrectHelper =>
      'कक्षा पूरे साल के लिए सुधारी जाती है, जैसे विद्यार्थी शुरू से उसी में रहा हो। सिर्फ़ किसी दिन से बदलने के लिए कक्षा वही रखें और दूसरा सेक्शन चुनें।';

  @override
  String get studentMoveFromHelper =>
      'नए सेक्शन में या नए रोल नंबर के साथ पहला दिन। खाली छोड़ने पर आज, या कक्षा में जगह का पहला दिन अगर वह बाद में आता है।';

  @override
  String studentMoved(String name) {
    return '$name की कक्षा की जगह बदल दी गई।';
  }

  @override
  String get studentProfileTitle => 'विद्यार्थी';

  @override
  String get studentProfileDeactivated => 'निष्क्रिय';

  @override
  String get studentProfileNotSet => 'दर्ज नहीं';

  @override
  String get studentProfileNoContact => 'विद्यार्थी का कोई संपर्क विवरण दर्ज नहीं है। उनके अभिभावकों का नीचे है।';

  @override
  String get studentsMove => 'जगह बदलें';

  @override
  String get studentsPromote => 'अगली कक्षा में भेजें';

  @override
  String get studentsPromoteClass => 'कक्षा को अगली कक्षा में भेजें';

  @override
  String get studentsMoreActions => 'और विकल्प';

  @override
  String get promotionTitleOne => 'विद्यार्थी को अगली कक्षा में भेजें';

  @override
  String get promotionTitleGroup => 'कक्षा को अगली कक्षा में भेजें';

  @override
  String get promotionFrom => 'इस कक्षा से';

  @override
  String get promotionTo => 'इस कक्षा में';

  @override
  String get promotionAllSections => 'हर सेक्शन';

  @override
  String get promotionCompletes => 'आख़िरी कक्षा पूरी करता है';

  @override
  String get promotionCompletesHelper =>
      'वे स्कूल छोड़ देते हैं। हर एक को पढ़ाई पूरी के रूप में निष्क्रिय किया जाता है, और अभिभावकों की इस बच्चे तक पहुँच खत्म हो जाती है। सिर्फ़ संस्थान की आख़िरी कक्षा के लिए।';

  @override
  String get promotionKeepRollNumbers => 'रोल नंबर वही रखें';

  @override
  String get promotionKeepRollNumbersHelper =>
      'बंद होने पर, विद्यार्थियों को नए सेक्शन में वहाँ के सबसे बड़े नंबर के बाद से फिर नंबर दिए जाते हैं।';

  @override
  String get promotionRollNumberHelper => 'रोल नंबर वही रखने के लिए इसे ऐसे ही छोड़ दें।';

  @override
  String get promotionAction => 'अगली कक्षा में भेजें';

  @override
  String get promotionDoneAction => 'हो गया';

  @override
  String promotionConfirmTitle(String target) {
    return '$target में भेजें?';
  }

  @override
  String get promotionConfirmGroup =>
      'चुनी हुई कक्षा या सेक्शन के हर सक्रिय विद्यार्थी को एक साथ भेजा जाता है, सब या कोई नहीं। जिसकी नए सत्र में पहले से जगह है, उसे वहीं रहने दिया जाता है।';

  @override
  String get promotionConfirmCompletesTitle => 'आख़िरी कक्षा पूरी करें?';

  @override
  String get promotionConfirmCompletes =>
      'हर विद्यार्थी स्कूल छोड़ देता है: उसे पढ़ाई पूरी के रूप में निष्क्रिय किया जाता है, और अभिभावकों की इस बच्चे तक पहुँच खत्म हो जाती है। उनके रिकॉर्ड पढ़े जा सकते हैं।';

  @override
  String promotionDoneOne(String name, String target) {
    return '$name को $target में भेजा गया';
  }

  @override
  String promotionDoneOneCompleted(String name) {
    return '$name ने आख़िरी कक्षा पूरी की';
  }

  @override
  String promotionDoneGroup(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थियों को $target में भेजा गया',
      one: '$count विद्यार्थी को $target में भेजा गया',
      zero: 'किसी विद्यार्थी को नहीं भेजा गया',
    );
    return '$_temp0';
  }

  @override
  String promotionDoneCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थियों ने आख़िरी कक्षा पूरी की',
      one: '$count विद्यार्थी ने आख़िरी कक्षा पूरी की',
      zero: 'किसी विद्यार्थी ने आख़िरी कक्षा पूरी नहीं की',
    );
    return '$_temp0';
  }

  @override
  String promotionSkippedNotInSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थी इस कक्षा या सेक्शन के सक्रिय विद्यार्थी नहीं हैं, इसलिए छोड़ दिए गए।',
      one: '$count विद्यार्थी इस कक्षा या सेक्शन का सक्रिय विद्यार्थी नहीं है, इसलिए छोड़ दिया गया।',
    );
    return '$_temp0';
  }

  @override
  String promotionSkippedAlreadyEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थियों की नए सत्र में पहले से जगह है, इसलिए उन्हें वहीं रहने दिया गया।',
      one: '$count विद्यार्थी की नए सत्र में पहले से जगह है, इसलिए उसे वहीं रहने दिया गया।',
    );
    return '$_temp0';
  }

  @override
  String get errorPromotionYearNotAfter => 'नया सत्र उस सत्र के बाद शुरू होना चाहिए जिसमें विद्यार्थी अभी हैं।';

  @override
  String get errorPromotionClassBelow =>
      'विद्यार्थी अपनी कक्षा से नीचे की कक्षा में नहीं जा सकते। कक्षा दोहराने के लिए वही कक्षा चुनें।';

  @override
  String get errorPromotionNotFinalClass => 'सिर्फ़ संस्थान की आख़िरी कक्षा पूरी की जा सकती है।';

  @override
  String get errorPromotionAlreadyEnrolled => 'विद्यार्थी की नए सत्र में पहले से जगह है।';

  @override
  String get errorPromotionTooLarge => 'यह एक साथ 500 से ज़्यादा विद्यार्थी हैं। एक बार में एक सेक्शन भेजें।';

  @override
  String get errorPromotionNotFound =>
      'विद्यार्थी, कक्षा, सत्र या सेक्शन नहीं मिला। हो सकता है कि इसे निष्क्रिय कर दिया गया हो।';

  @override
  String get importStudentsTitle => 'विद्यार्थी अपलोड करें';

  @override
  String get importStaffTitle => 'स्टाफ़ अपलोड करें';

  @override
  String get importFromFile => 'फ़ाइल से अपलोड करें';

  @override
  String get importSampleStep => 'चरण 1. नमूना फ़ाइल लें';

  @override
  String get importSampleHint =>
      'इसे Excel या Google Sheets में भरें, उदाहरण वाली पंक्तियों की जगह अपनी लिखें, और CSV UTF-8 के रूप में सेव करें। पहली पंक्ति जैसी है वैसी ही रखें।';

  @override
  String get importDownloadSample => 'नमूना फ़ाइल डाउनलोड करें';

  @override
  String get importSampleSaved => 'नमूना फ़ाइल सेव हो गई।';

  @override
  String get importGuideTitle => 'किस कॉलम में क्या लिखें';

  @override
  String get importRequired => 'ज़रूरी';

  @override
  String get importOptional => 'वैकल्पिक';

  @override
  String get importColStudentName => 'पूरा नाम, जैसे Asha Rao';

  @override
  String get importColRollNumber => 'एक सेक्शन में दो के एक जैसे नहीं';

  @override
  String get importColClass => 'जैसा नाम आपके स्कूल में है, जैसे 5th';

  @override
  String get importColSection => 'जैसे A';

  @override
  String get importColGuardianName => 'माता-पिता या अभिभावक';

  @override
  String get importColGuardianPhone => '10 अंक';

  @override
  String get importColGuardianEmail => 'माता-पिता इसी से साइन इन करते हैं';

  @override
  String get importColStaffName => 'पूरा नाम';

  @override
  String get importColEmail => 'वे इसी से साइन इन करते हैं';

  @override
  String get importColPhone => '10 अंक';

  @override
  String get importColCategory => 'जैसे High School';

  @override
  String get importColDesignation => 'जैसे Teacher';

  @override
  String get importColEmployeeId => 'दो के एक जैसे नहीं';

  @override
  String get importColGender => 'Male, Female या Other';

  @override
  String get importColJoiningDate => 'DD-MM-YYYY';

  @override
  String get importColEmploymentType => 'Full time, Part time, Visiting या Contract';

  @override
  String get importFileStep => 'चरण 2. अपनी भरी हुई फ़ाइल चुनें';

  @override
  String get importYear => 'शैक्षणिक सत्र';

  @override
  String get importCheck => 'फ़ाइल जाँचें';

  @override
  String get importNothingSaved => 'अभी कुछ भी सेव नहीं हुआ है।';

  @override
  String importFileNothingSaved(String file) {
    return '$file · अभी कुछ भी सेव नहीं हुआ है।';
  }

  @override
  String get importCheckingTitle => 'फ़ाइल जाँची जा रही है';

  @override
  String get importAddingStudentsTitle => 'विद्यार्थी जोड़े जा रहे हैं';

  @override
  String get importAddingStaffTitle => 'स्टाफ़ जोड़ा जा रहा है';

  @override
  String get importWaiting => 'शुरू होने का इंतज़ार है।';

  @override
  String importReading(int done, int total) {
    return '$total में से $done पंक्तियाँ हो गईं';
  }

  @override
  String get importCheckLeave => 'फ़ाइल जाँचते समय कुछ भी सेव नहीं होता। जाँच का नतीजा देखने के लिए यहीं रहें।';

  @override
  String get importStudentsLeave => 'आप यह स्क्रीन छोड़ सकते हैं। अपलोड चलता रहेगा, और विद्यार्थी सूची में दिखेंगे।';

  @override
  String get importStaffLeave => 'आप यह स्क्रीन छोड़ सकते हैं। अपलोड चलता रहेगा, और स्टाफ़ सूची में दिखेगा।';

  @override
  String get importCheckAgain => 'फिर जाँचें';

  @override
  String importAllReady(int ready) {
    String _temp0 = intl.Intl.pluralLogic(
      ready,
      locale: localeName,
      other: 'सभी $ready पंक्तियाँ तैयार हैं',
      one: '$ready पंक्ति तैयार है',
      zero: 'फ़ाइल में कोई पंक्ति नहीं है',
    );
    return '$_temp0';
  }

  @override
  String importSomeReady(int ready, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      ready,
      locale: localeName,
      other: '$ready पंक्तियाँ तैयार हैं',
      one: '$ready पंक्ति तैयार है',
      zero: 'कोई पंक्ति तैयार नहीं',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes में गलतियाँ हैं',
      one: '$mistakes में गलती है',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importMistakeColumn(int row, String column) {
    return 'पंक्ति $row · $column';
  }

  @override
  String importMistakeRow(int row) {
    return 'पंक्ति $row';
  }

  @override
  String importInYourFile(String value) {
    return 'आपकी फ़ाइल में: $value';
  }

  @override
  String get importEmptyInFile => 'आपकी फ़ाइल में: खाली';

  @override
  String importHowToFix(String fix) {
    return 'कैसे ठीक करें: $fix';
  }

  @override
  String importAddCorrect(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सही पंक्तियाँ जोड़ें',
      one: '$count सही पंक्ति जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String importAddStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थी जोड़ें',
      one: '$count विद्यार्थी जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String importAddStaff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्टाफ़ जोड़ें',
      one: '$count स्टाफ़ सदस्य जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String get importChooseCorrected => 'सुधारी हुई फ़ाइल चुनें';

  @override
  String get importChooseAnother => 'दूसरी फ़ाइल चुनें';

  @override
  String get importDoneTitle => 'अपलोड पूरा हुआ';

  @override
  String importStudentsDone(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported विद्यार्थी जोड़े गए',
      one: '$imported विद्यार्थी जोड़ा गया',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped पंक्तियाँ छोड़ी गईं',
      one: '$skipped पंक्ति छोड़ी गई',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importStaffDone(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported स्टाफ़ जोड़े गए',
      one: '$imported स्टाफ़ सदस्य जोड़ा गया',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped पंक्तियाँ छोड़ी गईं',
      one: '$skipped पंक्ति छोड़ी गई',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get importOverCapacity => 'कुछ सेक्शन में अब क्षमता से ज़्यादा विद्यार्थी हैं।';

  @override
  String importRowErrorsMore(int shown, int total) {
    return 'गलती वाली $total पंक्तियों में से पहली $shown दिखाई जा रही हैं।';
  }

  @override
  String get importDoneAction => 'हो गया';

  @override
  String get importCheckFailedTitle => 'फ़ाइल जाँची नहीं जा सकी';

  @override
  String get importFailedTitle => 'अपलोड नहीं चल सका';

  @override
  String get importStoppedTitle => 'अपलोड बीच में रुक गया';

  @override
  String importStudentsStopped(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported विद्यार्थी जोड़े गए',
      one: '$imported विद्यार्थी जोड़ा गया',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped पंक्तियाँ छोड़ी गईं',
      one: '$skipped पंक्ति छोड़ी गई',
    );
    return 'रुकने से पहले $_temp0 और $_temp1। फ़ाइल की सिर्फ़ वे पंक्तियाँ अपलोड करें जो नहीं जुड़ीं।';
  }

  @override
  String importStaffStopped(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported स्टाफ़ जोड़े गए',
      one: '$imported स्टाफ़ सदस्य जोड़ा गया',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped पंक्तियाँ छोड़ी गईं',
      one: '$skipped पंक्ति छोड़ी गई',
    );
    return 'रुकने से पहले $_temp0 और $_temp1। फ़ाइल की सिर्फ़ वे पंक्तियाँ अपलोड करें जो नहीं जुड़ीं।';
  }

  @override
  String get errorImportSampleNotSaved => 'नमूना फ़ाइल इस फ़ोन पर सेव नहीं हो सकी। फिर कोशिश करें।';

  @override
  String get errorImportHeaderInvalid =>
      'फ़ाइल की पहली पंक्ति नमूने के कॉलम के नाम नहीं है। उस पंक्ति को जैसी है वैसी रखें, और फ़ाइल फिर से चुनें।';

  @override
  String get errorImportTooLarge =>
      'फ़ाइल में 5,000 से ज़्यादा पंक्तियाँ हैं। इसे हिस्सों में बाँटें और एक के बाद एक अपलोड करें।';

  @override
  String get errorImportUnreadable =>
      'फ़ाइल पढ़ी नहीं जा सकी। इसे UTF-8 वाली CSV फ़ाइल के रूप में सेव करें और फिर से चुनें।';

  @override
  String get errorImportFailed => 'हमारी तरफ़ कुछ गड़बड़ हो गई और कुछ भी सेव नहीं हुआ। फिर कोशिश करें।';

  @override
  String get errorImportFileNotReady => 'फ़ाइल तैयार नहीं है। इसे फिर से चुनें।';

  @override
  String get errorImportAlreadyRunning => 'इस स्कूल का एक और अपलोड अभी चल रहा है। उसके खत्म होने पर फिर कोशिश करें।';

  @override
  String get errorImportNotFound => 'आपने जो चुना वह नहीं मिला। वापस जाएँ और फिर से शुरू करें।';

  @override
  String get starSilver => 'सिल्वर';

  @override
  String get starGold => 'गोल्ड';

  @override
  String get starPlatinum => 'प्लैटिनम';

  @override
  String get achievementsTitle => 'सितारे';

  @override
  String achievementsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सितारे',
      one: '$count सितारा',
      zero: 'अभी कोई सितारा नहीं',
    );
    return '$_temp0';
  }

  @override
  String get achievementsGiveTitle => 'सितारा दें';

  @override
  String get achievementsDescription => 'विद्यार्थी को यह क्यों मिला';

  @override
  String get achievementsGive => 'सितारा दें';

  @override
  String get achievementsRemove => 'वापस लें';

  @override
  String get achievementsRemoveTitle => 'यह सितारा वापस लें?';

  @override
  String get achievementsRemoveMessage => 'सितारा विद्यार्थी की सूची और गिनती से हट जाएगा।';

  @override
  String get errorNotAssigned => 'यह विद्यार्थी आपके किसी सेक्शन में नहीं है।';

  @override
  String get errorAchievementNotFound =>
      'विद्यार्थी या सितारा नहीं मिला। हो सकता है कि विद्यार्थी को निष्क्रिय कर दिया गया हो।';

  @override
  String get errorImportRunGone =>
      'यह अपलोड अब उपलब्ध नहीं है। अपलोड 7 दिन तक रखे जाते हैं। क्या जुड़ा यह सूची में देखें।';

  @override
  String get attendanceTitle => 'हाज़िरी';

  @override
  String get attendanceDate => 'तारीख़';

  @override
  String get attendanceNoSectionsTitle => 'हाज़िरी के लिए अभी कोई कक्षा नहीं';

  @override
  String get attendanceNoSectionsMessage =>
      '\"स्कूल सेटअप\" में कक्षाएँ और सेक्शन जोड़ें, फिर उनके विद्यार्थी हाज़िरी के लिए यहाँ दिखेंगे।';

  @override
  String get attendancePickTitle => 'कक्षा और सेक्शन चुनें';

  @override
  String get attendancePickMessage => 'सेक्शन के विद्यार्थी हाज़िरी लगाने के लिए यहाँ दिखते हैं।';

  @override
  String get attendanceNoStudentsTitle => 'इस दिन कोई विद्यार्थी नहीं';

  @override
  String get attendanceNoStudentsMessage => 'इस दिन इस सेक्शन में कोई विद्यार्थी नहीं रखा गया है।';

  @override
  String attendanceSummaryTitle(int present, int total) {
    return '$total में से $present उपस्थित';
  }

  @override
  String get attendanceSummaryRing => 'उपस्थित';

  @override
  String attendanceMarkCount(String mark, int count) {
    return '$mark: $count';
  }

  @override
  String get attendanceMarkPresent => 'उपस्थित';

  @override
  String get attendanceMarkPresentShort => 'उ';

  @override
  String get attendanceMarkAbsent => 'अनुपस्थित';

  @override
  String get attendanceMarkAbsentShort => 'अ';

  @override
  String get attendanceMarkLate => 'देर से';

  @override
  String get attendanceMarkLateShort => 'दे';

  @override
  String get attendanceMarkHalfDay => 'आधा दिन';

  @override
  String get attendanceMarkHalfDayShort => 'आधा';

  @override
  String get attendanceMarkLeave => 'छुट्टी';

  @override
  String get attendanceMarkLeaveShort => 'छु';

  @override
  String get attendanceSubmit => 'हाज़िरी पक्की करके जमा करें';

  @override
  String get attendanceSaveCorrections => 'सुधार सेव करें';

  @override
  String get attendanceVoid => 'यह रजिस्टर रद्द करें';

  @override
  String attendanceTakenBy(String name, String time) {
    return '$name ने $time पर ली';
  }

  @override
  String attendanceHoliday(String title) {
    return 'अवकाश: $title';
  }

  @override
  String get attendanceHolidayUntitled => 'अवकाश';

  @override
  String get attendanceViewOnly => 'आप सिर्फ़ अपने संस्थान में हाज़िरी लगाते हैं।';

  @override
  String get attendanceClosed => 'इस दिन की हाज़िरी नहीं ली जा सकती। हो सकता है कि यह मौजूदा शैक्षणिक सत्र के बाहर हो।';

  @override
  String attendanceSubmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थियों की हाज़िरी जमा हो गई',
      one: '$count विद्यार्थी की हाज़िरी जमा हो गई',
      zero: 'हाज़िरी जमा हो गई',
    );
    return '$_temp0';
  }

  @override
  String get attendanceCorrected => 'हाज़िरी सुधारी गई';

  @override
  String get attendanceVoided => 'रजिस्टर रद्द किया गया। इस दिन की हाज़िरी फिर लगाई जा सकती है।';

  @override
  String get attendanceVoidTitle => 'यह रजिस्टर रद्द करें?';

  @override
  String get attendanceVoidMessage =>
      'इसके बाद इस दिन की हाज़िरी फिर लगाई जा सकती है। जिन माता-पिता को अनुपस्थिति बताई गई थी, उनके पास वह अलर्ट रहता है।';

  @override
  String get attendanceVoidReason => 'कारण (कम से कम 5 अक्षर)';

  @override
  String get attendanceVoidReasonShort => 'कम से कम 5 अक्षर।';

  @override
  String get attendanceVoidConfirm => 'रजिस्टर रद्द करें';

  @override
  String get errorAttendanceNotFound => 'यह सेक्शन नहीं मिला। हो सकता है कि इसे बंद कर दिया गया हो।';

  @override
  String get errorAttendanceNotAssigned => 'आप सिर्फ़ अपने संस्थान में हाज़िरी लगाते हैं।';

  @override
  String get errorAttendanceNoYear => 'अभी कोई मौजूदा शैक्षणिक सत्र तय नहीं है, इसलिए हाज़िरी नहीं ली जा सकती।';

  @override
  String get errorAttendanceFuture => 'यह दिन अभी आया नहीं है, इसलिए इसकी हाज़िरी नहीं लगाई जा सकती।';

  @override
  String get errorAttendanceOutsideYear => 'यह दिन मौजूदा शैक्षणिक सत्र के बाहर है।';

  @override
  String get errorAttendanceHoliday => 'इस दिन कक्षा का अवकाश है, इसलिए हाज़िरी नहीं लगाई जा सकती।';

  @override
  String get errorAttendanceTaken => 'इस बीच इस दिन की हाज़िरी ले ली गई। रजिस्टर दिखाया गया है।';

  @override
  String get errorAttendanceRosterChanged =>
      'इस बीच कोई विद्यार्थी सेक्शन में आया या गया। सूची फिर पढ़ी गई है: निशान जाँचें और एक बार फिर जमा करें।';

  @override
  String get errorAttendanceNotInSection => 'एक विद्यार्थी अब इस सेक्शन में नहीं है। सूची फिर पढ़ी गई है।';

  @override
  String get errorAttendanceVersion =>
      'इस बीच किसी और ने यह रजिस्टर बदल दिया। नया रजिस्टर दिखाया गया है: इसे जाँचें और फिर सुधारें।';

  @override
  String get errorAttendanceVoided => 'इस बीच यह रजिस्टर रद्द कर दिया गया। दिन अब जैसा है वैसा दिखाया गया है।';

  @override
  String get errorAttendanceOlderYear => 'पिछले साल का रजिस्टर सिर्फ़ मालिक या एडमिन सुधार सकते हैं।';

  @override
  String errorStudentMoveAttendanceTaken(String date) {
    return '$date को पुराने सेक्शन की हाज़िरी इस विद्यार्थी के साथ ली गई थी। बाद का दिन चुनें, या वह रजिस्टर रद्द करके हाज़िरी फिर लें।';
  }

  @override
  String get errorStudentMoveAttendanceTakenNoDay =>
      'पुराने सेक्शन की हाज़िरी इस विद्यार्थी के साथ पहले ही ली जा चुकी है। बाद का दिन चुनें, या वह रजिस्टर रद्द करके हाज़िरी फिर लें।';

  @override
  String get attendanceCalendarPartial => 'कुछ समय उपस्थित';

  @override
  String get attendanceCalendarHolidayShort => 'अव';

  @override
  String get attendanceCalendarNotMarked => 'हाज़िरी दर्ज नहीं';

  @override
  String get attendanceCalendarNotEnrolled => 'दाख़िल नहीं';

  @override
  String get attendanceCalendarWeeklyOff => 'साप्ताहिक छुट्टी';

  @override
  String attendanceCalendarLegend(String status, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '$days दिन',
    );
    return '$status: $_temp0';
  }

  @override
  String attendanceCalendarDay(String date, String status) {
    return '$date, $status';
  }

  @override
  String get attendanceCalendarMonthRate => 'इस महीने';

  @override
  String get attendanceCalendarYearRate => 'इस सत्र में अब तक';

  @override
  String get attendanceCalendarNoRate => 'अभी कोई दिन दर्ज नहीं';

  @override
  String attendanceCalendarRate(String percent) {
    return '$percent%';
  }

  @override
  String get attendanceCalendarNoChildTitle => 'दिखाने के लिए कोई बच्चा नहीं';

  @override
  String get attendanceCalendarNoChildMessage => 'आपसे जुड़ा बच्चा अपनी हाज़िरी के साथ यहाँ दिखता है।';

  @override
  String get attendanceDayTitle => 'दिन';

  @override
  String get attendanceDayMarkedBy => 'हाज़िरी किसने लगाई';

  @override
  String get attendanceDayMarkedAt => 'कब लगाई गई';

  @override
  String get attendanceDayCorrectedAt => 'आख़िरी सुधार';

  @override
  String get attendanceDaySection => 'सेक्शन';

  @override
  String get attendanceDayNoRegister => 'इस दिन कोई हाज़िरी नहीं ली गई।';

  @override
  String get attendanceDayCorrect => 'यह रजिस्टर सुधारें';

  @override
  String get errorAttendanceCalendarOutsideYear => 'इस महीने के लिए कोई शैक्षणिक सत्र नहीं है।';

  @override
  String get errorAttendanceCalendarNotAssigned =>
      'आप उन्हीं सेक्शन के विद्यार्थियों की हाज़िरी देख सकते हैं जिनके आप कक्षा शिक्षक हैं या जिन्हें पढ़ाते हैं।';

  @override
  String get errorAttendanceCalendarNotFound => 'यह विद्यार्थी नहीं मिला।';

  @override
  String get diaryTitle => 'डायरी';

  @override
  String get diaryDate => 'तारीख़';

  @override
  String get diarySubject => 'विषय';

  @override
  String get diaryDescription => 'विवरण';

  @override
  String diaryBy(String teacher) {
    return 'लिखने वाले: $teacher';
  }

  @override
  String get diaryAdd => 'प्रविष्टि जोड़ें';

  @override
  String get diaryAddTitle => 'डायरी प्रविष्टि जोड़ें';

  @override
  String get diaryEditTitle => 'डायरी प्रविष्टि बदलें';

  @override
  String get diarySave => 'सेव करें';

  @override
  String get diarySaved => 'डायरी प्रविष्टि सेव हो गई';

  @override
  String get diaryEdit => 'प्रविष्टि बदलें';

  @override
  String get diaryDelete => 'प्रविष्टि मिटाएँ';

  @override
  String get diaryDeleteTitle => 'यह प्रविष्टि मिटाएँ?';

  @override
  String get diaryDeleteMessage => 'प्रविष्टि सेक्शन की डायरी से हट जाएगी, और उसके माता-पिता इसे नहीं देख पाएँगे।';

  @override
  String get diaryDeleteConfirm => 'मिटाएँ';

  @override
  String get diaryDeleted => 'डायरी प्रविष्टि मिटा दी गई';

  @override
  String get diaryChooseSectionTitle => 'सेक्शन चुनें';

  @override
  String get diaryChooseSectionMessage => 'डायरी पढ़ने के लिए कक्षा और सेक्शन चुनें।';

  @override
  String get diaryEmptyTitle => 'डायरी में कोई प्रविष्टि नहीं';

  @override
  String get diaryEmptyMessage => 'इस दिन की डायरी में कुछ नहीं लिखा गया।';

  @override
  String get diaryNoSectionsTitle => 'अभी कोई कक्षा नहीं';

  @override
  String get diaryNoSectionsMessage => '\"स्कूल सेटअप\" में कक्षाएँ और सेक्शन जोड़ें, फिर उनकी डायरी यहाँ दिखेगी।';

  @override
  String get diaryNoSubjects =>
      'इस सेक्शन में जिन विषयों के लिए आप लिख सकते हैं उनमें से कोई खुला नहीं है, इसलिए डायरी लिखने के लिए कुछ नहीं है। स्कूल से इस सेक्शन के विषय जाँचने को कहें।';

  @override
  String get diaryNoChildMessage => 'आपसे जुड़ा बच्चा अपनी डायरी के साथ यहाँ दिखता है।';

  @override
  String get errorDiaryNotAssigned =>
      'आप उसी सेक्शन की डायरी पढ़ सकते हैं जिसके आप कक्षा शिक्षक हैं या जिसे पढ़ाते हैं।';

  @override
  String get errorDiaryNotAssignedAdd =>
      'आप सेक्शन में अपने पढ़ाए विषय की, या अपने कक्षा शिक्षक वाले सेक्शन के किसी भी विषय की डायरी लिख सकते हैं।';

  @override
  String get errorDiaryNotAssignedChange =>
      'इस प्रविष्टि को सिर्फ़ इसे लिखने वाले शिक्षक, मालिक या एडमिन बदल सकते हैं।';

  @override
  String get errorDiaryNoYear => 'अभी कोई मौजूदा शैक्षणिक सत्र तय नहीं है, इसलिए कोई डायरी नहीं है।';

  @override
  String get errorDiaryNotFound =>
      'डायरी नहीं मिली। हो सकता है कि सेक्शन बंद कर दिया गया हो, या बच्चा अब आपसे जुड़ा न हो।';

  @override
  String get errorDiaryEntryGone => 'यह प्रविष्टि नहीं मिली। हो सकता है कि इसे मिटा दिया गया हो।';

  @override
  String get errorDiaryFuture => 'यह तारीख़ अभी आई नहीं है।';

  @override
  String get errorDiaryTooOld => 'प्रविष्टि ज़्यादा से ज़्यादा 7 दिन पहले की तारीख़ की हो सकती है।';

  @override
  String get errorDiaryOutsideYear => 'यह तारीख़ मौजूदा शैक्षणिक सत्र के बाहर है।';

  @override
  String get eventAdd => 'कार्यक्रम जोड़ें';

  @override
  String get eventAddTitle => 'कार्यक्रम जोड़ें';

  @override
  String get eventEditTitle => 'कार्यक्रम बदलें';

  @override
  String get eventEdit => 'कार्यक्रम बदलें';

  @override
  String get eventDelete => 'कार्यक्रम मिटाएँ';

  @override
  String get eventDeleteTitle => 'यह कार्यक्रम मिटाएँ?';

  @override
  String get eventDeleteMessage =>
      'जिन्हें बताया गया था उन सबके कैलेंडर से यह हट जाएगा, और अवकाश अब हाज़िरी नहीं रोकेगा।';

  @override
  String get eventDeleteConfirm => 'मिटाएँ';

  @override
  String get eventDeleted => 'कार्यक्रम मिटा दिया गया';

  @override
  String get eventSave => 'सेव करें';

  @override
  String get eventScopeChange => 'बदलें कि यह किसका है';

  @override
  String get eventScopeTitle => 'यह कार्यक्रम किसका है?';

  @override
  String get eventScopeReload => 'कार्यक्रम फिर से पढ़ें';

  @override
  String get eventSaved => 'कार्यक्रम सेव हो गया';

  @override
  String get eventFieldTitle => 'शीर्षक';

  @override
  String get eventFieldDuration => 'अवधि';

  @override
  String get eventFieldDurationHint => 'जैसे, 3 दिन का अवकाश';

  @override
  String get eventFieldStart => 'शुरू होने की तारीख़';

  @override
  String get eventFieldEnd => 'खत्म होने की तारीख़';

  @override
  String get eventFieldDescription => 'विवरण';

  @override
  String get eventFieldVenue => 'स्थान';

  @override
  String get eventFieldPicture => 'तस्वीर';

  @override
  String get eventPictureOwn => 'या अपनी तस्वीर इस्तेमाल करें';

  @override
  String get eventPictureChooseInstitution => 'अपनी तस्वीर जोड़ने के लिए पहले संस्थान चुनें।';

  @override
  String get eventPictureLabel => 'कार्यक्रम की तस्वीर';

  @override
  String get eventUploadingWait => 'तस्वीर भेजना पूरा होने तक रुकें।';

  @override
  String get eventFieldInstitution => 'संस्थान';

  @override
  String get eventPictureNone => 'कोई नहीं';

  @override
  String get eventPictureAssembly => 'प्रार्थना सभा';

  @override
  String get eventPictureCelebration => 'जश्न';

  @override
  String get eventPictureCultural => 'सांस्कृतिक';

  @override
  String get eventPictureExam => 'परीक्षा';

  @override
  String get eventPictureFestival => 'त्योहार';

  @override
  String get eventPictureHoliday => 'अवकाश';

  @override
  String get eventPictureMeeting => 'बैठक';

  @override
  String get eventPictureScience => 'विज्ञान';

  @override
  String get eventPictureSports => 'खेल';

  @override
  String get eventPictureTrip => 'यात्रा';

  @override
  String get eventIsHoliday => 'यह अवकाश है';

  @override
  String get eventIsHolidayHelper => 'अवकाश अपने दिनों पर, उसमें शामिल कक्षाओं की हाज़िरी रोकता है।';

  @override
  String get eventHolidayClassesHelper => 'सभी कक्षाओं के लिए किसी कक्षा पर टिक न लगाएँ।';

  @override
  String get errorEventPictureInstitution =>
      'इस कार्यक्रम की तस्वीर किसी दूसरे संस्थान की है। पहले तस्वीर बदलें या हटाएँ।';

  @override
  String get errorEventEndBeforeStart => 'खत्म होने की तारीख़ शुरू होने से पहले नहीं हो सकती।';

  @override
  String get errorEventHolidayWho => 'चुनें कि अवकाश किसके लिए है।';

  @override
  String get errorEventScopeNotAllowed =>
      'पूरी सोसाइटी का कार्यक्रम सिर्फ़ मालिक जोड़ या बदल सकते हैं। एडमिन अपने संस्थान के कार्यक्रमों पर काम करते हैं।';

  @override
  String get errorEventNoInstitutions => 'कार्यक्रम जोड़ने के लिए कोई संस्थान नहीं है।';

  @override
  String get examResults => 'परिणाम';

  @override
  String get resultsTitle => 'परीक्षा परिणाम';

  @override
  String get resultsChooseTitle => 'सेक्शन चुनें';

  @override
  String get resultsChooseMessage =>
      'परिणाम एक बार में एक सेक्शन का प्रकाशित होता है। विद्यार्थी देखने के लिए सेक्शन चुनें।';

  @override
  String get resultsEmptyTitle => 'दिखाने के लिए कोई विद्यार्थी नहीं';

  @override
  String get resultsEmptyMessage => 'पेपर के दिनों पर इस सेक्शन में कोई विद्यार्थी नहीं रखा गया है।';

  @override
  String get studentMarksTitle => 'अंक बदलें';

  @override
  String get studentMarksSave => 'अंक सेव करें';

  @override
  String get studentMarksEdit => 'अंक बदलें';

  @override
  String get studentMarksLockedNote => 'जाँचे और लॉक किए हुए हैं, इसलिए इसके अंक यहाँ नहीं बदले जाते।';

  @override
  String get resultsNoPapersMessage => 'पहले डेटशीट में इसके पेपर जोड़ें, फिर परिणाम के लिए वापस आएँ।';

  @override
  String resultsSummary(int passed, int total) {
    return '$total में से $passed विद्यार्थी पास';
  }

  @override
  String resultsAverage(String percentage) {
    return 'कक्षा औसत: $percentage%';
  }

  @override
  String resultsStudentMarks(String obtained, String total, String percentage) {
    return 'अंक: $obtained/$total, प्रतिशत: $percentage%';
  }

  @override
  String get resultsNoMarks => 'अभी कोई अंक नहीं';

  @override
  String get resultsPassed => 'पास';

  @override
  String get resultsFailed => 'फ़ेल';

  @override
  String resultsGrade(String grade) {
    return 'ग्रेड $grade';
  }

  @override
  String resultsPublishedOn(String date) {
    return '$date को प्रकाशित';
  }

  @override
  String get resultsPublishedNote => 'इस सेक्शन के माता-पिता अपने बच्चे का परिणाम देख सकते हैं।';

  @override
  String get resultsBlockerNoPapers =>
      'इस सेक्शन का इस परीक्षा में कोई पेपर नहीं है। पहले डेटशीट में इसके पेपर जोड़ें।';

  @override
  String get resultsBlockerNoGradeBands =>
      'स्कूल की कोई ग्रेड सीमा नहीं है, इसलिए परिणाम में ग्रेड नहीं होगा। उन्हें \"स्कूल सेटअप\" के \"ग्रेड सीमाएँ\" में जोड़ें।';

  @override
  String get resultsBlockerSheets => 'ये पेपर अभी जाँचे नहीं गए:';

  @override
  String resultsBlockerPaper(String subject, String status) {
    return '$subject: $status';
  }

  @override
  String get resultsPublish => 'परिणाम प्रकाशित करें';

  @override
  String get resultsPublishTitle => 'यह परिणाम प्रकाशित करें?';

  @override
  String get resultsPublishMessage =>
      'अंक जैसे अभी हैं वैसे ही तय हो जाएँगे, और इस सेक्शन के माता-पिता को बताया जाएगा। गलती होने पर आप बाद में परिणाम वापस ले सकते हैं।';

  @override
  String get resultsWithdraw => 'परिणाम वापस लें';

  @override
  String get resultsWithdrawTitle => 'यह परिणाम वापस लें?';

  @override
  String get resultsWithdrawMessage =>
      'माता-पिता को यह तुरंत दिखना बंद हो जाएगा और उन्हें बताया नहीं जाएगा। कारण ऑडिट लॉग में रखा जाता है।';

  @override
  String get resultsWithdrawReason => 'कारण';

  @override
  String get resultsWithdrawTooShort => 'बताएँ कि परिणाम क्यों वापस लिया जा रहा है।';

  @override
  String get resultsPublishedDone => 'परिणाम प्रकाशित हुआ';

  @override
  String get resultsWithdrawnDone => 'परिणाम वापस लिया गया';

  @override
  String get errorResultsNotFound => 'यह परीक्षा या सेक्शन नहीं मिला। हो सकता है कि इसे हटा दिया गया हो।';

  @override
  String get errorResultsAlreadyPublished => 'इस सेक्शन का परिणाम पहले ही प्रकाशित हो चुका है।';

  @override
  String get errorResultsNoPapers => 'इस सेक्शन का इस परीक्षा में कोई पेपर नहीं है।';

  @override
  String get errorResultsSheetsNotLocked => 'कुछ पेपर अभी जाँचे नहीं गए, इसलिए परिणाम प्रकाशित नहीं हो सकता।';

  @override
  String get errorResultsNoGradeBands => 'स्कूल की कोई ग्रेड सीमा नहीं है, इसलिए परिणाम प्रकाशित नहीं हो सकता।';

  @override
  String get errorResultsWithdrawn => 'यह परिणाम पहले ही वापस लिया जा चुका है।';

  @override
  String get studentResultsNotPublished => 'अभी प्रकाशित नहीं';

  @override
  String get studentResultsEmptyTitle => 'अभी कोई परिणाम नहीं';

  @override
  String get studentResultsEmptyMessage => 'स्कूल के प्रकाशित करते ही परिणाम यहाँ दिखेगा।';

  @override
  String studentResultsSubjectMarks(String obtained, int max) {
    return '$obtained/$max';
  }

  @override
  String get studentResultsAbsent => 'अनुपस्थित';

  @override
  String studentResultsVerifiedBy(String name) {
    return '$name ने जाँचा';
  }

  @override
  String get errorStudentResultsNotFound => 'यह विद्यार्थी नहीं मिला।';

  @override
  String get errorStudentResultsNotAssigned => 'आप सिर्फ़ अपने सेक्शन के विद्यार्थियों के परिणाम पढ़ सकते हैं।';

  @override
  String get errorStudentResultsNoYear =>
      'स्कूल ने अभी कोई मौजूदा शैक्षणिक सत्र तय नहीं किया है, इसलिए दिखाने के लिए कोई परिणाम नहीं है।';

  @override
  String get feesTitle => 'फ़ीस का प्रबंधन';

  @override
  String get feesDetail => 'कक्षा के हिसाब से फ़ीस ढाँचे, और हर विद्यार्थी ने कितना चुकाया';

  @override
  String get feeReceiptTitle => 'फ़ीस रसीद';

  @override
  String get feeReceiptDetail => 'फ़ीस रसीद पर लोगो, पता और फ़ोन नंबर';

  @override
  String get feeReceiptLogo => 'स्कूल का लोगो';

  @override
  String get feeReceiptLogoSubtitle => 'स्कूल प्रोफ़ाइल से';

  @override
  String get feeReceiptNoLogo => 'स्कूल प्रोफ़ाइल में कोई लोगो नहीं है। उसे छापने के लिए वहाँ जोड़ें।';

  @override
  String get feeReceiptLogoNotPrintable =>
      'रसीद पर यह लोगो नहीं छप सकता। इसे स्कूल प्रोफ़ाइल में JPG या PNG के रूप में अपलोड करें।';

  @override
  String get feeReceiptAddress => 'पता';

  @override
  String get feeReceiptAddressField => 'रसीद पर पता';

  @override
  String get feeReceiptAddressFromProfile => 'खाली रखने पर प्रोफ़ाइल का पता छपता है।';

  @override
  String get feeReceiptNotInProfile => 'प्रोफ़ाइल में कुछ नहीं है। यहाँ लिखें।';

  @override
  String get feeReceiptPhone => 'फ़ोन नंबर';

  @override
  String get feeReceiptPhoneField => 'रसीद पर फ़ोन नंबर';

  @override
  String get feeReceiptPhoneFromProfile => 'खाली रखने पर प्रोफ़ाइल का नंबर छपता है।';

  @override
  String get errorFeeReceiptAddress => 'रसीद पर इनमें से कुछ अक्षर नहीं छप सकते, जैसे इमोजी।';

  @override
  String get errorFeeReceiptPhone => '6 से 20 अंक लिखें। स्पेस, ब्रैकेट, हाइफ़न और शुरू में + चल सकते हैं।';

  @override
  String get feeReceiptPreview => 'रसीद का प्रीव्यू देखें';

  @override
  String get feeReceiptSave => 'सेव करें';

  @override
  String get feeReceiptSaved => 'सेव हो गया। नई रसीदें इसी पसंद के अनुसार बनेंगी।';

  @override
  String get feeReceiptPreviewTitle => 'रसीद का प्रीव्यू';

  @override
  String get feeReceiptPreviewNote => 'एक नमूना विद्यार्थी और भुगतान। कोई रसीद नहीं बनती।';

  @override
  String get feeReceiptPreviewFailed => 'यह प्रीव्यू इस फ़ोन पर नहीं दिखाया जा सका।';

  @override
  String get feesFilterYear => 'शैक्षणिक सत्र';

  @override
  String get feesFilterClass => 'कक्षा';

  @override
  String get feesFilterSection => 'सेक्शन';

  @override
  String get feesFilterAny => 'कोई भी';

  @override
  String get feesFiltersClear => 'फ़िल्टर हटाएँ';

  @override
  String get feesFilterHint => 'विकल्प खोलता है';

  @override
  String get feesAdd => 'फ़ीस जोड़ें';

  @override
  String get feesChooseClassTitle => 'कक्षा चुनें';

  @override
  String get feesChooseClassMessage => 'फ़ीस ढाँचा और विद्यार्थियों का भुगतान देखने के लिए कक्षा चुनें।';

  @override
  String get feesBreakdownTitle => 'फ़ीस का ब्योरा';

  @override
  String get feesAppliesToClass => 'पूरी कक्षा';

  @override
  String get feesAppliesToSection => 'पूरा सेक्शन';

  @override
  String get feesTotalFees => 'कुल फ़ीस';

  @override
  String feesCategoryDiscount(String amount) {
    return 'छूट $amount';
  }

  @override
  String get feesEdit => 'बदलें';

  @override
  String get feesDelete => 'मिटाएँ';

  @override
  String get feesDeleteTitle => 'यह फ़ीस ढाँचा मिटाएँ?';

  @override
  String get feesDeleteMessage =>
      'इसके विद्यार्थियों का कोई फ़ीस ढाँचा नहीं रहेगा, जब तक कक्षा का न हो। जारी हो चुकी रसीदें वैसी ही रहती हैं।';

  @override
  String get feesDeleteConfirm => 'मिटाएँ';

  @override
  String get feesDeleted => 'फ़ीस ढाँचा मिटा दिया गया';

  @override
  String get feesTileCollected => 'जमा';

  @override
  String feesOwing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थियों पर बकाया',
      one: '$count विद्यार्थी पर बकाया',
    );
    return '$_temp0';
  }

  @override
  String get feesStatusFilterAll => 'सभी';

  @override
  String get feesStatusFilterPaid => 'चुकाई';

  @override
  String get feesStatusFilterPartial => 'आंशिक';

  @override
  String get feesStatusFilterDue => 'बिना भुगतान';

  @override
  String get feesStatusFilterNoneTitle => 'यहाँ कोई विद्यार्थी नहीं';

  @override
  String get feesStatusFilterNoneMessage =>
      'इस कक्षा के किसी विद्यार्थी की यह स्थिति नहीं है। सबको देखने के लिए \"सभी\" चुनें।';

  @override
  String feesStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थी',
      one: '$count विद्यार्थी',
    );
    return '$_temp0';
  }

  @override
  String get feesTilePending => 'बाकी';

  @override
  String get feesNoStructureTitle => 'अभी कोई फ़ीस ढाँचा नहीं';

  @override
  String get feesNoStructureMessage => 'कृपया फ़ीस ढाँचा जोड़ें और फ़िल्टर चुनें।';

  @override
  String get feesNoStudentsTitle => 'इस कक्षा में कोई विद्यार्थी नहीं मिला';

  @override
  String get feesNoStudentsMessage => 'इस कक्षा या सेक्शन के विद्यार्थी जुड़ने के बाद यहाँ दिखते हैं।';

  @override
  String get feesLoadMore => 'और दिखाएँ';

  @override
  String feesAdmissionId(String id) {
    return 'दाख़िला ID $id';
  }

  @override
  String feesStudentPaid(String amount) {
    return 'चुकाए $amount';
  }

  @override
  String feesStudentPending(String amount) {
    return 'बाकी $amount';
  }

  @override
  String get feesStudentNoStructure => 'कोई फ़ीस ढाँचा नहीं';

  @override
  String get feesStatusNotPaid => 'नहीं चुकाई';

  @override
  String get feesStatusPartiallyPaid => 'आंशिक चुकाई';

  @override
  String get feesStatusFullyPaid => 'पूरी चुकाई';

  @override
  String get feesFormAddTitle => 'फ़ीस जोड़ें';

  @override
  String get feesFormEditTitle => 'फ़ीस बदलें';

  @override
  String get feesFormScopeNote => 'ढाँचे का सत्र, कक्षा और सेक्शन बदले नहीं जा सकते। उनके लिए एक और ढाँचा जोड़ें।';

  @override
  String get feesFormYear => 'शैक्षणिक सत्र';

  @override
  String get feesFormClass => 'कक्षा';

  @override
  String get feesFormApplyTo => 'किस पर लागू';

  @override
  String get feesFormSection => 'सेक्शन';

  @override
  String get feesFormChoose => 'चुनें';

  @override
  String get feesFormCategories => 'फ़ीस की मदें';

  @override
  String feesFormCategoryTitle(int number) {
    return 'मद $number';
  }

  @override
  String get feesFormCategoryName => 'मद का नाम';

  @override
  String get feesFormCategoryNameHint => 'ट्यूशन, किताबें, ट्रांसपोर्ट';

  @override
  String get feesFormCategoryAmount => 'राशि (₹)';

  @override
  String get feesFormCategoryDiscount => 'छूट (₹)';

  @override
  String get feesFormAddCategory => 'मद जोड़ें';

  @override
  String feesFormRemoveCategory(int number) {
    return 'मद $number हटाएँ';
  }

  @override
  String get feesFormInstalments => 'किस्तें';

  @override
  String get feesFormInstalmentCount => 'किस्तों की संख्या';

  @override
  String feesFormInstalmentDue(int number) {
    return 'किस्त $number की आख़िरी तारीख़';
  }

  @override
  String get feesFormInstalmentFewer => 'किस्तें घटाएँ';

  @override
  String get feesFormInstalmentMore => 'किस्तें बढ़ाएँ';

  @override
  String get feesFormTotal => 'कुल फ़ीस';

  @override
  String get feesFormSave => 'सेव करें';

  @override
  String get feesAdded => 'फ़ीस ढाँचा जोड़ दिया गया';

  @override
  String get feesUpdated => 'फ़ीस ढाँचा अपडेट कर दिया गया';

  @override
  String get feesProblemYear => 'कृपया शैक्षणिक सत्र चुनें';

  @override
  String get feesProblemClass => 'कृपया कक्षा चुनें';

  @override
  String get feesProblemSection => 'कृपया सेक्शन चुनें';

  @override
  String get feesProblemName => 'कृपया मद का नाम लिखें';

  @override
  String get feesProblemAmount => 'कृपया सही राशि लिखें';

  @override
  String get feesProblemDiscount => 'ऐसी राशि लिखें जो मद की राशि से ज़्यादा न हो';

  @override
  String get feesProblemDuplicate => 'किसी दूसरी मद का यही नाम है';

  @override
  String get feesProblemDate => 'कृपया आख़िरी तारीख़ चुनें';

  @override
  String get feesProblemNotAscending => 'हर आख़िरी तारीख़ पिछली के बाद होनी चाहिए';

  @override
  String get feesProblemOutsideYear => 'आख़िरी तारीख़ शैक्षणिक सत्र के अंदर होनी चाहिए';

  @override
  String get feesConfirmPaidTitle => 'विद्यार्थी इस ढाँचे के तहत भुगतान कर चुके हैं';

  @override
  String feesConfirmPaidMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विद्यार्थियों ने',
      one: '$count विद्यार्थी ने',
    );
    return '$_temp0 इस ढाँचे के तहत भुगतान किया है। सेव करने पर उनकी फ़ीस फिर से गिनी जाएगी; जारी हो चुकी रसीदें कभी नहीं बदलतीं। फिर भी सेव करें?';
  }

  @override
  String get feesConfirmPaidSave => 'फिर भी सेव करें';

  @override
  String get errorFeeStructureExists => 'इस साल इस कक्षा या सेक्शन का फ़ीस ढाँचा पहले से है। उसी को बदलें।';

  @override
  String get errorFeeDuplicateCategory => 'दो मदों का नाम एक जैसा है।';

  @override
  String get errorFeeInstalmentOutsideYear => 'एक आख़िरी तारीख़ शैक्षणिक सत्र के बाहर है।';

  @override
  String get errorFeeInstalmentsNotAscending => 'आख़िरी तारीख़ें क्रम में होनी चाहिए, हर एक पिछली के बाद।';

  @override
  String get errorFeeWouldOverpay =>
      'एक विद्यार्थी नए कुल से ज़्यादा पहले ही चुका चुका है। पहले फ़ीस बढ़ाएँ, या रसीद रद्द करें।';

  @override
  String get errorFeeStructureInUse => 'इस ढाँचे के एक विद्यार्थी की सक्रिय रसीद है। पहले वे रसीदें रद्द करें।';

  @override
  String get errorFeeNotFound => 'यह फ़ीस ढाँचा, कक्षा या सत्र नहीं मिला।';

  @override
  String get feesTabTitle => 'फ़ीस';

  @override
  String get feesTabNotAuthorized => 'आपको यह पेज देखने की अनुमति नहीं है';

  @override
  String get feesTabNoStructureTitle => 'इस साल की कोई फ़ीस नहीं';

  @override
  String get feesTabNoStructureMessage => 'चुने हुए साल में इस विद्यार्थी पर कोई फ़ीस ढाँचा लागू नहीं है।';

  @override
  String get feesSummaryTitle => 'फ़ीस का सारांश';

  @override
  String get feesTotalPayable => 'कुल देय';

  @override
  String get feesPaidLabel => 'चुकाए';

  @override
  String get feesBalance => 'शेष';

  @override
  String get feesInstalmentsTitle => 'किस्तें';

  @override
  String feesInstalmentNumber(int number) {
    return 'किस्त $number';
  }

  @override
  String get feesInstalmentAmount => 'राशि';

  @override
  String feesInstalmentDue(String date) {
    return 'आख़िरी तारीख़ $date';
  }

  @override
  String feesInstalmentPaidOf(String paid, String due) {
    return '$due में से $paid चुकाए';
  }

  @override
  String get feesInstalmentPaid => 'चुकाई';

  @override
  String get feesInstalmentPartiallyPaid => 'आंशिक चुकाई';

  @override
  String get feesInstalmentOverdue => 'तारीख़ निकल चुकी';

  @override
  String get feesInstalmentDueSoon => 'बकाया';

  @override
  String get feesInstalmentUpcoming => 'आने वाली';

  @override
  String get feesReceiptsTitle => 'भुगतान की रसीदें';

  @override
  String get feesReceiptsEmpty => 'अभी कोई भुगतान दर्ज नहीं हुआ है।';

  @override
  String get feesReceiptCancelled => 'रद्द';

  @override
  String feesReceiptTitle(String number) {
    return 'रसीद $number';
  }

  @override
  String feesReceiptViewLabel(String number) {
    return 'रसीद $number देखें';
  }

  @override
  String feesReceiptDownloadLabel(String number) {
    return 'रसीद $number डाउनलोड करें';
  }

  @override
  String get feesReceiptPreparing => 'रसीद तैयार हो रही है।';

  @override
  String feesReceiptReference(String number) {
    return 'संदर्भ $number';
  }

  @override
  String feesReceiptNote(String note) {
    return 'टिप्पणी: $note';
  }

  @override
  String feesReceiptCancelReason(String reason) {
    return 'रद्द: $reason';
  }

  @override
  String feesReceiptMeta(String mode, String date) {
    return '$mode · $date';
  }

  @override
  String get feesModeCash => 'नकद';

  @override
  String get feesModeBankTransfer => 'बैंक ट्रांसफ़र';

  @override
  String get feesModeUpi => 'UPI';

  @override
  String get feesModeCheque => 'चेक';

  @override
  String get feesModeOnline => 'ऑनलाइन';

  @override
  String get feesBreakdownFullTitle => 'पूरा ब्योरा';

  @override
  String get feesBaseFee => 'कुल मूल फ़ीस';

  @override
  String get feesCategoryDiscounts => 'मदों पर छूट';

  @override
  String get feesAdditionalDiscount => 'अतिरिक्त छूट';

  @override
  String feesConcessionNote(String note) {
    return 'टिप्पणी: $note';
  }

  @override
  String feesLineBase(String amount) {
    return 'मूल राशि $amount';
  }

  @override
  String feesLineStructureDiscount(String amount) {
    return 'मद की छूट $amount';
  }

  @override
  String feesLineStudentDiscount(String amount) {
    return 'इस विद्यार्थी के लिए छूट $amount';
  }

  @override
  String get feesTotalPaid => 'कुल चुकाए';

  @override
  String get errorFeeStudentNotFound => 'इस विद्यार्थी की फ़ीस नहीं मिली।';

  @override
  String get errorFeeReceiptNotReady => 'रसीद अभी तैयार हो रही है। कुछ सेकंड बाद फिर कोशिश करें।';

  @override
  String get feesModify => 'फ़ीस में बदलाव करें';

  @override
  String get feesModifyHint => 'इस विद्यार्थी को अतिरिक्त छूट दें।';

  @override
  String get feesAdditionalDiscountField => 'अतिरिक्त छूट (₹)';

  @override
  String get feesConcessionNoteField => 'टिप्पणी (वैकल्पिक)';

  @override
  String get feesNewTotalPayable => 'नया कुल देय';

  @override
  String get feesAdjustSave => 'सेव करें';

  @override
  String get feesProblemExceedsTotal => 'छूट कुल फ़ीस से ज़्यादा नहीं हो सकती';

  @override
  String get feesRevert => 'छूट हटाएँ';

  @override
  String get feesRevertTitle => 'अतिरिक्त छूट हटाएँ?';

  @override
  String get feesRevertMessage =>
      'अतिरिक्त छूट और उसकी टिप्पणी हटा दी जाती है, और कुल देय फिर बढ़ जाता है। जारी हो चुकी रसीदें वैसी ही रहती हैं।';

  @override
  String get feesRevertConfirm => 'छूट हटा दें';

  @override
  String get feesLineDiscountEdit => 'छूट बदलें';

  @override
  String feesLineDiscountEditLabel(String category) {
    return '$category की छूट बदलें';
  }

  @override
  String feesLineDiscountTitle(String category) {
    return '$category की छूट';
  }

  @override
  String get feesLineDiscountField => 'इस विद्यार्थी के लिए छूट (₹)';

  @override
  String feesLineDiscountMost(String amount) {
    return 'आप ज़्यादा से ज़्यादा दे सकते हैं: $amount';
  }

  @override
  String get feesInstalmentsEdit => 'राशियाँ बदलें';

  @override
  String get feesInstalmentsEditTitle => 'किस्तें बदलें';

  @override
  String get feesInstalmentsEditMessage => 'कुल देय को किस्तों में बाँटें। आख़िरी तारीख़ें ढाँचे वाली ही रहती हैं।';

  @override
  String feesInstalmentAmountField(int number) {
    return 'किस्त $number की राशि (₹)';
  }

  @override
  String get feesInstalmentsAddUp => 'किस्तों का जोड़ कुल देय के बराबर है।';

  @override
  String feesInstalmentsLeft(String amount) {
    return 'बाँटने को बाकी: $amount';
  }

  @override
  String feesInstalmentsOver(String amount) {
    return '$amount ज़्यादा';
  }

  @override
  String get feesAdjustSaved => 'फ़ीस अपडेट कर दी गई';

  @override
  String get feesRevertSaved => 'अतिरिक्त छूट हटा दी गई';

  @override
  String get feesAdjustOutdated => 'किसी और ने यह फ़ीस बदल दी। इसे फिर से पढ़ा गया है।';

  @override
  String get errorFeeDiscountExceedsTotal => 'छूट कुल फ़ीस से ज़्यादा नहीं हो सकती';

  @override
  String get errorFeeInstalmentsDontAdd => 'किस्तों का जोड़ कुल देय के बराबर होना चाहिए।';

  @override
  String get errorFeeAccountWouldOverpay =>
      'यह विद्यार्थी नए कुल देय से ज़्यादा पहले ही चुका चुका है। कोई रसीद रद्द करें, या छूट कम दें।';

  @override
  String get errorFeeYearClosed => 'यह शैक्षणिक सत्र बंद है, इसलिए इसकी फ़ीस बदली नहीं जा सकती।';

  @override
  String get feesRecordPayment => 'भुगतान दर्ज करें';

  @override
  String feesPaymentHint(String amount) {
    return '$amount अभी शेष है। रसीद को नंबर मिलता है और माता-पिता उसे डाउनलोड कर सकते हैं।';
  }

  @override
  String get feesPaymentAmountField => 'मिली हुई राशि (₹)';

  @override
  String get feesPaymentDateField => 'भुगतान की तारीख़';

  @override
  String get feesPaymentModeField => 'भुगतान का तरीका';

  @override
  String get feesPaymentReferenceField => 'संदर्भ संख्या';

  @override
  String get feesPaymentNoteField => 'टिप्पणी (वैकल्पिक)';

  @override
  String get feesPaymentProofTitle => 'सबूत (वैकल्पिक)';

  @override
  String get feesPaymentSave => 'भुगतान दर्ज करें';

  @override
  String feesPaymentRecorded(String number) {
    return 'भुगतान दर्ज हुआ। रसीद $number बन गई है।';
  }

  @override
  String get feesProblemExceedsBalance => 'यह शेष राशि से ज़्यादा है';

  @override
  String get feesProblemFutureDate => 'तारीख़ आगे की नहीं हो सकती';

  @override
  String get feesProblemReference => 'संदर्भ संख्या लिखें';

  @override
  String get feesReceiptCancel => 'रसीद रद्द करें';

  @override
  String feesReceiptCancelLabel(String number) {
    return 'रसीद $number रद्द करें';
  }

  @override
  String feesCancelTitle(String number) {
    return 'रसीद $number रद्द करें';
  }

  @override
  String get feesCancelMessage =>
      'रसीद इतिहास में रद्द के रूप में रहती है और शेष राशि फिर बढ़ जाती है। कारण ऑडिट लॉग में रखा जाता है।';

  @override
  String get feesCancelReasonField => 'कारण';

  @override
  String get feesCancelReasonTooShort => 'कम से कम 5 अक्षरों का कारण लिखें';

  @override
  String get feesCancelKeep => 'रसीद रहने दें';

  @override
  String feesCancelDone(String number) {
    return 'रसीद $number रद्द की गई।';
  }

  @override
  String get feesCancelAlready => 'यह रसीद पहले ही रद्द हो चुकी थी। फ़ीस फिर से पढ़ी गई है।';

  @override
  String get errorFeeAmountExceedsBalance => 'यह चुकाने को बाकी राशि से ज़्यादा है।';

  @override
  String get errorFeeAccountClosed => 'यह खाता बंद है, इसलिए कोई भुगतान दर्ज नहीं हो सकता।';

  @override
  String get errorFeeDateInFuture => 'भुगतान की तारीख़ आगे की नहीं हो सकती।';

  @override
  String get errorFeeDateBeforeYear => 'भुगतान की तारीख़ शैक्षणिक सत्र शुरू होने से पहले की है।';

  @override
  String get errorFeeProofInvalid => 'सबूत की फ़ाइल इस्तेमाल नहीं हो सकी। इसे हटाएँ या दूसरी चुनें।';

  @override
  String get errorFeeKeyReused => 'भेजने की कोशिश के बाद यह भुगतान बदल दिया गया। इसे जाँचें और फिर दर्ज करें।';

  @override
  String get errorFeeKeyRequired => 'भुगतान भेजा नहीं जा सका। फिर कोशिश करें।';

  @override
  String get errorFeePaymentInProgress =>
      'पहली कोशिश अभी दर्ज हो रही है। थोड़ा रुकें, फिर \"भुगतान दर्ज करें\" दोबारा दबाएँ।';

  @override
  String get errorFeeAlreadyCancelled => 'यह रसीद पहले ही रद्द है।';

  @override
  String get admissionsTitle => 'दाख़िले';

  @override
  String get admissionsSearchHint => 'नाम या फ़ोन से खोजें';

  @override
  String get admissionsSearchClear => 'खोज साफ़ करें';

  @override
  String get admissionsLoadMore => 'और दिखाएँ';

  @override
  String get admissionsAdd => 'पूछताछ जोड़ें';

  @override
  String get admissionsFilterYear => 'साल';

  @override
  String get admissionsFilterAnyYear => 'हर साल';

  @override
  String get admissionsFiltersHint => 'विकल्प खोलता है';

  @override
  String get admissionsGroupAll => 'सभी';

  @override
  String get admissionsGroupPending => 'बाकी';

  @override
  String get admissionsGroupJoined => 'दाख़िल हुए';

  @override
  String get admissionsGroupEnded => 'बंद';

  @override
  String get admissionsEmptyTitle => 'अभी कोई पूछताछ नहीं';

  @override
  String get admissionsEmptyMessage => 'पहली पूछताछ दर्ज करने के लिए \"पूछताछ जोड़ें\" दबाएँ।';

  @override
  String admissionsNoMatchTitle(String query) {
    return '\"$query\" से कोई पूछताछ नहीं मिली';
  }

  @override
  String get admissionsNoMatchMessage => 'वर्तनी जाँचें, या फ़ोन नंबर या पूछताछ नंबर से खोजें।';

  @override
  String get admissionsEmptyTeacherMessage => 'अभी आपको कोई पूछताछ नहीं दी गई है।';

  @override
  String get admissionsNoFilterMatchTitle => 'इस चयन में कोई पूछताछ नहीं';

  @override
  String get admissionsNoFilterMatchMessage => 'कोई दूसरा साल या स्थिति आज़माएँ।';

  @override
  String get admissionsCall => 'कॉल करें';

  @override
  String get admissionsWhatsApp => 'WhatsApp';

  @override
  String get admissionsEdit => 'बदलें';

  @override
  String get admissionsDelete => 'मिटाएँ';

  @override
  String admissionsCannotOpen(String number) {
    return 'यह फ़ोन इसे नहीं खोल सका। नंबर $number है।';
  }

  @override
  String admissionsWhatsAppMessage(String institution, String name, String className) {
    return 'नमस्ते, हम $institution से हैं। यह $className कक्षा के लिए $name के बारे में फ़ॉलो-अप है।';
  }

  @override
  String admissionsClassAndNumber(String className, String number) {
    return '$className · $number';
  }

  @override
  String admissionsFollowUpOn(String date) {
    return '$date को फ़ॉलो-अप';
  }

  @override
  String admissionsAssignedTo(String name) {
    return '$name को सौंपी गई';
  }

  @override
  String get admissionsDeleteTitle => 'यह पूछताछ मिटाएँ?';

  @override
  String admissionsDeleteMessage(String name) {
    return '$name अब सूची में नहीं रहेंगे।';
  }

  @override
  String get admissionsDeleteConfirm => 'मिटाएँ';

  @override
  String admissionsDeleted(String name) {
    return '$name की पूछताछ मिटा दी गई';
  }

  @override
  String get enquiryStatusNew => 'नई';

  @override
  String get enquiryStatusFollowUp => 'फ़ॉलो-अप';

  @override
  String get enquiryStatusVisited => 'आ चुके';

  @override
  String get enquiryStatusInterested => 'इच्छुक';

  @override
  String get enquiryStatusAdmitted => 'दाख़िल';

  @override
  String get enquiryStatusNotInterested => 'इच्छुक नहीं';

  @override
  String get enquiryStatusClosed => 'बंद';

  @override
  String get enquirySourceWalkIn => 'सीधे आए';

  @override
  String get enquirySourcePhoneCall => 'फ़ोन कॉल';

  @override
  String get enquirySourceReference => 'किसी के ज़रिए';

  @override
  String get enquirySourceNewspaper => 'अख़बार';

  @override
  String get enquirySourcePamphlet => 'पर्चा';

  @override
  String get enquirySourceHoarding => 'होर्डिंग';

  @override
  String get enquirySourceWebsite => 'वेबसाइट';

  @override
  String get enquirySourceSocialMedia => 'सोशल मीडिया';

  @override
  String get enquirySourceOther => 'अन्य';

  @override
  String get enquiryAddTitle => 'पूछताछ जोड़ें';

  @override
  String get enquiryEditTitle => 'पूछताछ बदलें';

  @override
  String get enquirySave => 'सेव करें';

  @override
  String enquirySaved(String name) {
    return '$name की पूछताछ सेव हो गई';
  }

  @override
  String get enquiryDetailTitle => 'पूछताछ';

  @override
  String get enquiryDetailPhone => 'फ़ोन';

  @override
  String get enquiryDetailAlternate => 'दूसरा नंबर';

  @override
  String get enquiryFollowUpAction => 'फ़ॉलो-अप दर्ज करें';

  @override
  String get enquiryFollowUpTitle => 'फ़ॉलो-अप दर्ज करें';

  @override
  String get enquiryFollowUpStatus => 'स्थिति';

  @override
  String get enquiryFollowUpSave => 'फ़ॉलो-अप सेव करें';

  @override
  String enquiryFollowUpSaved(String name) {
    return '$name का फ़ॉलो-अप सेव हो गया';
  }

  @override
  String get enquiryFollowUpNoDate => 'पूछताछ दाख़िल, इच्छुक नहीं या बंद होने पर तारीख़ की ज़रूरत नहीं।';

  @override
  String get enquiryConvert => 'विद्यार्थी बनाएँ';

  @override
  String get enquiryConvertedNote => 'यह पूछताछ विद्यार्थी बन चुकी है।';

  @override
  String get enquirySectionQuick => 'बच्चा';

  @override
  String get enquirySectionMore => 'और विवरण';

  @override
  String get enquirySectionParents => 'माता-पिता';

  @override
  String get enquirySectionFollowUp => 'फ़ॉलो-अप';

  @override
  String get enquiryFieldStudent => 'विद्यार्थी का नाम';

  @override
  String get enquiryFieldClass => 'कक्षा';

  @override
  String get enquiryFieldEmail => 'ईमेल';

  @override
  String get enquiryFieldFatherName => 'पिता का नाम';

  @override
  String get enquiryFieldMotherName => 'माता का नाम';

  @override
  String get enquiryFieldFatherPhone => 'पिता का फ़ोन';

  @override
  String get enquiryFieldMotherPhone => 'माता का फ़ोन';

  @override
  String get enquiryFieldFatherOccupation => 'पिता का पेशा';

  @override
  String get enquiryFieldMotherOccupation => 'माता का पेशा';

  @override
  String get enquiryFieldAddress => 'घर का पता';

  @override
  String get enquiryFieldPreviousSchool => 'पिछला स्कूल';

  @override
  String get enquiryFieldSource => 'हमारे बारे में कैसे पता चला';

  @override
  String get enquiryFieldSourceDetail => 'स्रोत का विवरण';

  @override
  String get enquiryFieldFollowUpDate => 'फ़ॉलो-अप की तारीख़';

  @override
  String get enquiryFieldRemarks => 'टिप्पणी';

  @override
  String get enquiryFieldAssignedTo => 'किसे सौंपी';

  @override
  String get enquiryUnassigned => 'किसी को नहीं सौंपी';

  @override
  String get errorEnquiryNotFound => 'यह पूछताछ नहीं मिली। हो सकता है कि इसे मिटा दिया गया हो।';

  @override
  String get errorStudentEnquiryAlreadyConverted =>
      'यह पूछताछ पहले ही विद्यार्थी बन चुकी है, इसलिए इसे फिर नहीं बदला जा सकता।';

  @override
  String get errorStudentEnquiryNotAdmitted => 'सिर्फ़ \"दाख़िल\" वाली पूछताछ को विद्यार्थी बनाया जा सकता है।';

  @override
  String get errorEnquiryAlreadyConverted => 'यह पूछताछ पहले ही विद्यार्थी बन चुकी है, इसलिए इसमें बदलाव नहीं हो सकता।';

  @override
  String get errorEnquiryFollowUpPast => 'फ़ॉलो-अप की तारीख़ बीती हुई नहीं हो सकती।';

  @override
  String get errorEnquiryYearNotActive =>
      'इस स्कूल का कोई मौजूदा शैक्षणिक सत्र नहीं है। \"स्कूल सेटअप\" में एक को मौजूदा बनाएँ।';

  @override
  String get errorEnquiryNoClasses => 'पूछताछ जोड़ने से पहले इस स्कूल में कक्षा जोड़ें।';

  @override
  String get adsManageTitle => 'विज्ञापन प्रबंधन';

  @override
  String get adsTitle => 'विज्ञापन';

  @override
  String get adsAdd => 'बैनर जोड़ें';

  @override
  String get adsEmptyTitle => 'अभी कोई बैनर नहीं जोड़ा गया';

  @override
  String get adsEmptyMessage => 'होम स्क्रीन पर विज्ञापन बैनर लगाने के लिए \"बैनर जोड़ें\" दबाएँ।';

  @override
  String get adLive => 'अभी दिख रहा है';

  @override
  String get adNotLive => 'नहीं दिख रहा';

  @override
  String adDates(String start, String end) {
    return '$start से $end';
  }

  @override
  String get adAudienceEveryone => 'सभी को';

  @override
  String get adAudienceParents => 'माता-पिता और विद्यार्थी';

  @override
  String get adAudienceStaff => 'स्टाफ़';

  @override
  String adPictureLabel(String title) {
    return 'बैनर की तस्वीर: $title';
  }

  @override
  String get adEdit => 'बैनर बदलें';

  @override
  String get adDelete => 'बैनर हटाएँ';

  @override
  String get adCopyLink => 'तस्वीर का लिंक कॉपी करें';

  @override
  String get adLinkCopied => 'तस्वीर का लिंक कॉपी हो गया';

  @override
  String get adDeleteTitle => 'यह बैनर हटाएँ?';

  @override
  String get adDeleteMessage => 'क्या आप वाकई यह विज्ञापन बैनर हटाना चाहते हैं?';

  @override
  String get adDeleteConfirm => 'हटाएँ';

  @override
  String get adDeleted => 'बैनर हटा दिया गया';

  @override
  String get adAddTitle => 'नया बैनर';

  @override
  String get adEditTitle => 'बैनर बदलें';

  @override
  String get adFieldTitle => 'शीर्षक';

  @override
  String get adFieldLink => 'लिंक (वैकल्पिक)';

  @override
  String get adFieldLinkHelper => 'https:// से शुरू होता है';

  @override
  String get adFieldStart => 'शुरू होने की तारीख़';

  @override
  String get adFieldEnd => 'खत्म होने की तारीख़';

  @override
  String get adFieldAudience => 'किन्हें दिखे';

  @override
  String get adFieldOrder => 'दिखाने का क्रम';

  @override
  String get adFieldOrderHelper => 'छोटे नंबर पहले आते हैं। 0 से 999 तक।';

  @override
  String get adFieldPicture => 'बैनर की तस्वीर';

  @override
  String get adPictureChooseInstitution => 'पहले संस्थान चुनें, फिर तस्वीर जोड़ें।';

  @override
  String get adPictureFromLink => 'या किसी लिंक से तस्वीर कॉपी करें';

  @override
  String get adPictureLinkField => 'तस्वीर का लिंक';

  @override
  String get adPictureUseLink => 'यह लिंक इस्तेमाल करें';

  @override
  String adPictureCopied(String url) {
    return '$url से तस्वीर कॉपी की गई';
  }

  @override
  String get adPictureRemove => 'तस्वीर हटाएँ';

  @override
  String get adSave => 'सेव करें';

  @override
  String get adSaved => 'बैनर सेव हो गया';

  @override
  String get adUploadingWait => 'सेव करने से पहले तस्वीर भेजना पूरा होने तक रुकें।';

  @override
  String get errorAdNotFound => 'यह बैनर अब नहीं है।';

  @override
  String get errorAdScopeNotAllowed =>
      'पूरी सोसाइटी का बैनर सिर्फ़ मालिक जोड़ या बदल सकते हैं। एडमिन अपने संस्थान के बैनरों पर काम करते हैं।';

  @override
  String get errorAdEndBeforeStart => 'खत्म होने की तारीख़ शुरू होने की तारीख़ से पहले है।';

  @override
  String get errorAdUrlInvalid => 'https:// से शुरू होने वाला पता लिखें';

  @override
  String get errorAdPictureRequired => 'बैनर की तस्वीर जोड़ें।';

  @override
  String get errorAdPictureInvalid => 'यह तस्वीर इस्तेमाल नहीं हो सकती। कोई दूसरी चुनें।';

  @override
  String get errorAdNoInstitutions => 'बैनर जोड़ने के लिए कोई संस्थान नहीं है।';

  @override
  String get errorAdUrlNotAllowed => 'यह पता इस्तेमाल नहीं हो सकता। किसी तस्वीर का सार्वजनिक https पता लिखें।';

  @override
  String get errorAdUrlFetchFailed => 'इस पते से तस्वीर नहीं पढ़ी जा सकी। पता जाँचें और फिर कोशिश करें।';

  @override
  String get notesTitle => 'मेरे नोट्स';

  @override
  String get notesAdd => 'नोट जोड़ें';

  @override
  String get notesEmptyTitle => 'अभी कोई नोट नहीं';

  @override
  String get notesEmptyMessage => 'आपके लिखे नोट निजी होते हैं। इन्हें कोई और नहीं पढ़ सकता।';

  @override
  String get notesPinned => 'पिन किए हुए';

  @override
  String get noteTitle => 'नोट';

  @override
  String get noteAddTitle => 'नया नोट';

  @override
  String get noteEditTitle => 'नोट बदलें';

  @override
  String get noteFieldTitle => 'शीर्षक (वैकल्पिक)';

  @override
  String get noteFieldContent => 'नोट';

  @override
  String get noteSave => 'सेव करें';

  @override
  String get noteSaved => 'नोट सेव हो गया';

  @override
  String get notePin => 'नोट पिन करें';

  @override
  String get noteUnpin => 'नोट से पिन हटाएँ';

  @override
  String get noteEdit => 'नोट बदलें';

  @override
  String get noteDelete => 'नोट मिटाएँ';

  @override
  String get noteDeleteTitle => 'यह नोट मिटाएँ?';

  @override
  String get noteDeleteMessage => 'नोट हमेशा के लिए मिट जाएगा।';

  @override
  String get noteDeleteConfirm => 'मिटाएँ';

  @override
  String get noteDeleted => 'नोट मिटा दिया गया';

  @override
  String noteUpdated(String when) {
    return '$when को बदला गया';
  }

  @override
  String get errorNoteNotFound => 'यह नोट अब नहीं है।';

  @override
  String get checklistsTitle => 'मेरी चेकलिस्ट';

  @override
  String get checklistsAdd => 'चेकलिस्ट जोड़ें';

  @override
  String get checklistsEmptyTitle => 'अभी कोई चेकलिस्ट नहीं';

  @override
  String get checklistsEmptyMessage => 'आपकी बनाई चेकलिस्ट निजी होती हैं। इन्हें कोई और नहीं पढ़ सकता।';

  @override
  String checklistProgress(int done, int total) {
    return '$total में से $done हो गए';
  }

  @override
  String checklistProgressLabel(String title, int done, int total) {
    return '$title, $total में से $done बिंदु हो गए';
  }

  @override
  String get checklistStatusCompleted => 'पूरी हुई';

  @override
  String get checklistStatusInProgress => 'जारी';

  @override
  String get checklistTitle => 'चेकलिस्ट';

  @override
  String get checklistNoPoints => 'इस चेकलिस्ट में कोई बिंदु नहीं है।';

  @override
  String get checklistAddPoint => 'बिंदु जोड़ें';

  @override
  String get checklistAddPointTitle => 'नया बिंदु';

  @override
  String get checklistAddPointMessage => 'क्या करना है?';

  @override
  String get checklistPointLabel => 'बिंदु';

  @override
  String get checklistPointTooShort => 'बिंदु लिखें।';

  @override
  String get checklistPointAdd => 'जोड़ें';

  @override
  String get checklistRemovePoint => 'बिंदु हटाएँ';

  @override
  String get checklistMarkAllDone => 'सब पूरा करें';

  @override
  String get checklistRename => 'चेकलिस्ट का नाम बदलें';

  @override
  String get checklistRenameMessage => 'चेकलिस्ट को नया नाम दें।';

  @override
  String get checklistNameLabel => 'नाम';

  @override
  String get checklistNameTooShort => 'नाम लिखें।';

  @override
  String get checklistRenameConfirm => 'सेव करें';

  @override
  String get checklistDelete => 'चेकलिस्ट मिटाएँ';

  @override
  String get checklistDeleteTitle => 'यह चेकलिस्ट मिटाएँ?';

  @override
  String get checklistDeleteMessage => 'चेकलिस्ट और उसके बिंदु हमेशा के लिए मिट जाएँगे।';

  @override
  String get checklistDeleteConfirm => 'मिटाएँ';

  @override
  String get checklistDeleted => 'चेकलिस्ट मिटा दी गई';

  @override
  String get checklistAddTitle => 'नई चेकलिस्ट';

  @override
  String get checklistFieldTitle => 'शीर्षक';

  @override
  String checklistPointN(int number) {
    return 'बिंदु $number';
  }

  @override
  String get checklistAddAnotherPoint => 'एक और बिंदु जोड़ें';

  @override
  String get checklistSave => 'सेव करें';

  @override
  String get checklistSaved => 'चेकलिस्ट सेव हो गई';

  @override
  String get checklistNeedsPoint => 'कम से कम एक बिंदु जोड़ें।';

  @override
  String get checklistTooManyPoints => 'एक चेकलिस्ट में 100 तक बिंदु होते हैं।';

  @override
  String get errorChecklistNotFound => 'यह चेकलिस्ट अब नहीं है।';

  @override
  String get inboxSend => 'सूचना भेजें';

  @override
  String get sendNotificationTitle => 'सूचना भेजें';

  @override
  String sendNotifyTitle(String name) {
    return '$name को सूचना दें';
  }

  @override
  String get sendTo => 'किसे भेजें';

  @override
  String get sendToHint => 'चुनें कि किसे मिले';

  @override
  String get sendToPerson => 'किसे';

  @override
  String get sendAudienceAll => 'सभी को';

  @override
  String get sendAudienceTeachers => 'सिर्फ़ शिक्षक';

  @override
  String get sendAudienceStudents => 'सिर्फ़ विद्यार्थी और माता-पिता';

  @override
  String get sendAudienceSection => 'एक सेक्शन के विद्यार्थी';

  @override
  String get sendInstitution => 'संस्थान';

  @override
  String get sendAllInstitutions => 'मेरे सभी संस्थान';

  @override
  String get sendSection => 'सेक्शन';

  @override
  String get sendSectionHint => 'सेक्शन चुनें';

  @override
  String get sendNoSections => 'भेजने के लिए आपके पास कोई सेक्शन नहीं है।';

  @override
  String get sendNoAudiences => 'आप सूचनाएँ नहीं भेज सकते।';

  @override
  String get sendFieldTitle => 'शीर्षक';

  @override
  String get sendFieldBody => 'विवरण';

  @override
  String get sendAction => 'भेजें';

  @override
  String sendSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोगों को भेजा गया।',
      one: '$count व्यक्ति को भेजा गया।',
      zero: 'भेज दिया गया, पर बताने के लिए कोई नहीं था।',
    );
    return '$_temp0';
  }

  @override
  String get errorAudienceNotAllowed => 'आप इन लोगों को नहीं भेज सकते।';

  @override
  String get errorSendNotFound => 'वह सेक्शन या व्यक्ति अब उपलब्ध नहीं है।';

  @override
  String get aiChatTitle => 'Chat Buddy';

  @override
  String get aiChatOpen => 'Chat Buddy';

  @override
  String aiChatGreeting(String name) {
    return 'नमस्ते $name! आज आप क्या जानना चाहेंगे?';
  }

  @override
  String get aiChatInputLabel => 'आपका सवाल';

  @override
  String get aiChatInputHint => 'लिखें या माइक दबाएँ';

  @override
  String get aiChatSend => 'भेजें';

  @override
  String get aiChatThinking => 'सोच रहा है';

  @override
  String get aiChatYouSaid => 'आपने कहा';

  @override
  String get aiChatBuddySaid => 'Chat Buddy ने कहा';

  @override
  String aiChatQuestionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज $count सवाल बाकी हैं',
      one: 'आज $count सवाल बाकी है',
      zero: 'आज कोई सवाल बाकी नहीं',
    );
    return '$_temp0';
  }

  @override
  String get errorAiDisabled => 'सहायक इस स्कूल के लिए उपलब्ध नहीं है।';

  @override
  String get errorAiDailyLimit => 'आज के सवालों की सीमा पूरी हो गई।';

  @override
  String get errorAiMonthlyLimit => 'इस स्कूल की महीने की AI सीमा पूरी हो गई।';

  @override
  String get errorAiPaused => 'सहायक अभी रोका गया है। बाद में फिर कोशिश करें।';

  @override
  String get errorAiUnavailable => 'सहायक व्यस्त है, कृपया फिर कोशिश करें।';

  @override
  String get aiVoiceListening => 'मैं सुन रहा हूँ\nआराम से बोलें';

  @override
  String get aiVoiceMicStart => 'अपना सवाल बोलें';

  @override
  String get aiVoiceMicStop => 'सुनना बंद करें';

  @override
  String get aiVoiceSpeakerOn => 'जवाब पढ़कर सुनाएँ';

  @override
  String get aiVoiceSpeakerOff => 'जवाब पढ़कर सुनाना बंद करें';

  @override
  String get errorVoicePermission => 'बोलकर पूछने के लिए माइक की अनुमति चाहिए';

  @override
  String get errorVoiceUnavailable => 'इस डिवाइस पर बोलकर पूछना उपलब्ध नहीं है';

  @override
  String get errorVoiceNoSpeech => 'कोई आवाज़ नहीं सुनाई दी। कृपया फिर कोशिश करें।';

  @override
  String get aiLessonExample => 'इसे ऐसे समझिए';

  @override
  String get aiLessonPicture => 'चित्र';

  @override
  String get aiLessonFormula => 'ऐसे लिखते हैं';

  @override
  String get aiLessonSteps => 'एक-एक कदम';

  @override
  String get aiLessonTurn => 'अब आपकी बारी';

  @override
  String get aiFollowSimpler => 'और आसान करके समझाइए';

  @override
  String get aiFollowExample => 'एक उदाहरण दिखाइए';

  @override
  String get aiFollowQuiz => 'मुझसे सवाल पूछिए';

  @override
  String get aiReport => 'रिपोर्ट करें';

  @override
  String get aiReportedLabel => 'रिपोर्ट की गई';

  @override
  String get aiReportTitle => 'इस जवाब की रिपोर्ट करें';

  @override
  String get aiReportQuestion => 'इस जवाब में क्या गलत था?';

  @override
  String get aiReportWrong => 'गलत जवाब';

  @override
  String get aiReportUnsafe => 'संदिग्ध या असुरक्षित';

  @override
  String get aiReportOther => 'अन्य';

  @override
  String get aiReportComment => 'टिप्पणी';

  @override
  String get aiReportCommentMissing => 'बताएँ कि क्या गलत था।';

  @override
  String get aiReportSend => 'रिपोर्ट भेजें';

  @override
  String get aiReportSent => 'धन्यवाद। BravyNix इस जवाब को देखेगा।';

  @override
  String get aiReportAlready => 'आप इस जवाब की रिपोर्ट पहले ही कर चुके हैं।';

  @override
  String get errorAiReportNotFound => 'यह जवाब अब आज की चैट में नहीं है।';

  @override
  String get aiReportsTitle => 'AI रिपोर्ट';

  @override
  String get aiReportsIntro =>
      'AI सहायक के वे जवाब जिनकी विद्यार्थियों या माता-पिता ने रिपोर्ट की। आप कारण और BravyNix ने क्या किया यह देखते हैं, चैट कभी नहीं।';

  @override
  String get aiReportsEmptyTitle => 'कोई AI रिपोर्ट नहीं';

  @override
  String get aiReportsEmptyMessage => 'किसी विद्यार्थी या माता-पिता ने किसी जवाब की रिपोर्ट नहीं की है।';

  @override
  String get aiReportsEmptyFiltered => 'इस स्थिति की कोई रिपोर्ट नहीं है।';

  @override
  String get aiReportsStatusAll => 'सभी';

  @override
  String get aiReportStatusNew => 'नई';

  @override
  String get aiReportStatusInReview => 'जाँच में';

  @override
  String get aiReportStatusResolved => 'सुलझाई गई';

  @override
  String get aiReportDetailTitle => 'AI रिपोर्ट';

  @override
  String get aiReportReasonLabel => 'कारण';

  @override
  String get aiReportReportedOnLabel => 'रिपोर्ट की तारीख़';

  @override
  String get aiReportsCommentLabel => 'विद्यार्थी या माता-पिता की टिप्पणी';

  @override
  String get aiReportAnswerTitle => 'जिस जवाब की रिपोर्ट हुई';

  @override
  String get aiReportWhatWasDone => 'BravyNix ने क्या किया';

  @override
  String get aiReportResolvedOnLabel => 'सुलझाने की तारीख़';

  @override
  String get aiReportChatDeleted => 'रिपोर्ट सुलझने पर रिपोर्ट किया गया जवाब और चैट मिटा दिए गए।';

  @override
  String get aiReportWaiting => 'BravyNix ने अभी यह रिपोर्ट नहीं देखी है।';

  @override
  String get aiReportInReviewNote => 'BravyNix यह रिपोर्ट देख रहा है।';

  @override
  String get errorAiReportMissing => 'यह रिपोर्ट नहीं मिली। हो सकता है कि यह किसी दूसरे स्कूल की हो।';
}
