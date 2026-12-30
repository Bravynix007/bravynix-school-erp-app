// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appName => 'Bravynix ERP';

  @override
  String get languageName => 'తెలుగు';

  @override
  String get languageTitle => 'భాష';

  @override
  String get authSplashTitle => 'Bravynix ERP';

  @override
  String get authTagline => 'మీ పాఠశాలకు కావలసినవన్నీ ఒకే చోట';

  @override
  String get authEmailExample => 'you@example.com';

  @override
  String get authSignInHelp => 'సహాయం కావాలా? మీ పాఠశాల కార్యాలయాన్ని సంప్రదించండి.';

  @override
  String get authCheckingSession => 'మీ సైన్ ఇన్ సరిచూస్తున్నాం…';

  @override
  String get authRestoreTitle => 'యాప్‌ను తెరవలేకపోయాం';

  @override
  String get loginTitle => 'తిరిగి స్వాగతం';

  @override
  String get loginSubtitle => 'మీ ఇమెయిల్ రాయండి. 6 అంకెల కోడ్ పంపుతాం.';

  @override
  String get emailLabel => 'ఇమెయిల్ చిరునామా';

  @override
  String get emailRequired => 'మీ ఇమెయిల్ చిరునామా రాయండి.';

  @override
  String get emailInvalid => 'సరైన ఇమెయిల్ చిరునామా రాయండి.';

  @override
  String get sendCode => 'కోడ్ పంపండి';

  @override
  String get codeTitle => 'కోడ్ రాయండి';

  @override
  String get codeSubtitle => 'ఈ ఇమెయిల్ నమోదై ఉంటే, కోడ్ పంపబడింది.';

  @override
  String get codeLabel => '6 అంకెల కోడ్';

  @override
  String get codeRequired => 'ఆరు అంకెలూ రాయండి.';

  @override
  String get verify => 'నిర్ధారించండి';

  @override
  String resendIn(String time) {
    return '$time తర్వాత కోడ్ మళ్ళీ పంపండి';
  }

  @override
  String get resendCode => 'కోడ్ మళ్ళీ పంపండి';

  @override
  String get useDifferentEmail => 'వేరే ఇమెయిల్ వాడండి';

  @override
  String errorOtpInvalid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఇంకా $count ప్రయత్నాలు మిగిలాయి',
      one: 'ఇంకా $count ప్రయత్నం మిగిలింది',
    );
    return 'తప్పు కోడ్. $_temp0.';
  }

  @override
  String get errorOtpInvalidNoCount => 'తప్పు కోడ్.';

  @override
  String get errorOtpExpired => 'ఈ కోడ్ గడువు ముగిసింది. కొత్త కోడ్ అడగండి.';

  @override
  String get errorOtpAttemptsExceeded => 'చాలాసార్లు తప్పు కోడ్ ఇచ్చారు. కొత్త కోడ్ అడగండి.';

  @override
  String errorOtpAttemptsLocked(String duration) {
    return 'చాలాసార్లు తప్పు కోడ్ ఇచ్చారు. $duration తర్వాత మళ్ళీ ప్రయత్నించండి.';
  }

  @override
  String get errorOtpResendTooSoon => 'మరో కోడ్ అడిగే ముందు ఒక నిమిషం ఆగండి.';

  @override
  String get errorOtpRequestLimit => 'చాలా ఎక్కువ కోడ్‌లు అడిగారు. తర్వాత ప్రయత్నించండి.';

  @override
  String get errorAuthLocked => 'చాలాసార్లు సైన్ ఇన్ విఫలమైంది. ఈ ఇమెయిల్ 30 నిమిషాలు లాక్ అయింది.';

  @override
  String errorAuthLockedFor(String duration) {
    return 'చాలాసార్లు సైన్ ఇన్ విఫలమైంది. $duration తర్వాత మళ్ళీ ప్రయత్నించండి.';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count నిమిషాలు',
      one: '$count నిమిషం',
    );
    return '$_temp0';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count గంటలు',
      one: '$count గంట',
    );
    return '$_temp0';
  }

  @override
  String get startAgain => 'మళ్ళీ మొదలుపెట్టండి';

  @override
  String get errorRateLimited => 'చాలా ఎక్కువ ప్రయత్నాలు జరిగాయి. కొంతసేపటి తర్వాత ప్రయత్నించండి.';

  @override
  String get errorAccountBlocked => 'ఈ ఖాతా బ్లాక్ అయింది, యాప్‌ను వాడలేదు.';

  @override
  String get errorNetwork => 'సర్వర్‌ను చేరలేకపోతున్నాం. మీ కనెక్షన్ సరిచూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorOffline => 'ఇంటర్నెట్ లేదు. వై-ఫై లేదా మొబైల్ డేటా ఆన్ చేసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get dismiss => 'మూసివేయండి';

  @override
  String get errorGeneric => 'ఏదో పొరపాటు జరిగింది. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorDeviceStorage => 'ఈ ఫోన్‌లో మీ సైన్ ఇన్‌ను చదవలేకపోయాం లేదా సేవ్ చేయలేకపోయాం. మళ్ళీ ప్రయత్నించండి.';

  @override
  String errorWithRequestId(String requestId) {
    return 'ఏదో పొరపాటు జరిగింది. రిఫరెన్స్: $requestId';
  }

  @override
  String get sessionEndedExpired => 'మీ సెషన్ గడువు ముగిసింది. మళ్ళీ సైన్ ఇన్ చేయండి.';

  @override
  String get sessionEndedBlocked => 'ఈ ఖాతా బ్లాక్ అయింది.';

  @override
  String get sessionEndedElsewhere => 'వేరే పరికరం నుండి మిమ్మల్ని సైన్ అవుట్ చేశారు.';

  @override
  String get sessionEndedAdminRevoked =>
      'మీ సంస్థ అడ్మిన్ హక్కు తీసివేయబడింది. మీ ఇతర పాత్రలు వాడటానికి మళ్ళీ సైన్ ఇన్ చేయండి.';

  @override
  String get sessionEndedEmailChanged => 'ఈ ఖాతా ఇమెయిల్ మార్చబడింది. కొత్త చిరునామాతో సైన్ ఇన్ చేయండి.';

  @override
  String get sessionEndedGeneric => 'మీ సెషన్ ముగిసింది. మళ్ళీ సైన్ ఇన్ చేయండి.';

  @override
  String get signOutIncomplete =>
      'మీరు సైన్ అవుట్ అయ్యారు, కానీ ఈ ఫోన్ మీ సైన్ ఇన్‌ను మర్చిపోలేకపోయింది. పూర్తి చేయడానికి సైన్ ఇన్ చేసి మళ్ళీ లాగ్ అవుట్ చేయండి.';

  @override
  String get updateRequiredTitle => 'అప్‌డేట్ అవసరం';

  @override
  String get updateRequiredBody => 'యాప్ ఈ వెర్షన్ ఇక పనిచేయదు. కొనసాగడానికి యాప్‌ను అప్‌డేట్ చేయండి.';

  @override
  String get updateRequiredAction => 'అప్‌డేట్ చేయండి';

  @override
  String get updateRequiredOpenFailed => 'డౌన్‌లోడ్ లింక్‌ను తెరవలేకపోయాం.';

  @override
  String get homeTitle => 'హోమ్';

  @override
  String get inboxTitle => 'నోటిఫికేషన్లు';

  @override
  String get inboxTabOnlyForYou => 'మీకు మాత్రమే';

  @override
  String get inboxTabAll => 'అన్నీ';

  @override
  String get inboxTabAllTeachers => 'ఉపాధ్యాయులందరికీ';

  @override
  String get inboxTabAllStudents => 'విద్యార్థులందరికీ';

  @override
  String get inboxMarkAllRead => 'అన్నీ చదివినట్లు గుర్తించండి';

  @override
  String get inboxClear => 'అన్నీ తొలగించండి';

  @override
  String get inboxClearTitle => 'నోటిఫికేషన్లు తొలగించాలా?';

  @override
  String inboxClearMessage(String tab) {
    return '\"$tab\"లోని ప్రతి నోటిఫికేషన్ శాశ్వతంగా తొలగిపోతుంది.';
  }

  @override
  String get inboxClearConfirm => 'ఖాళీ చేయండి';

  @override
  String get inboxEmptyTitle => 'ఇక్కడ ఇంకా ఏమీ లేదు';

  @override
  String get inboxEmptyMessage => 'మీ పాఠశాల కొత్త నోటిఫికేషన్లు ఇక్కడ కనబడతాయి.';

  @override
  String get inboxLoadMore => 'మరిన్ని చూపండి';

  @override
  String get inboxUnread => 'చదవనిది';

  @override
  String get noticeTitle => 'నోటిఫికేషన్';

  @override
  String get inboxSettings => 'నోటిఫికేషన్ సెట్టింగ్‌లు';

  @override
  String get notificationSettingsTitle => 'నోటిఫికేషన్ సెట్టింగ్‌లు';

  @override
  String get notificationSettingsIntro =>
      'ఏ నోటిఫికేషన్లు మీ ఫోన్‌కు రావాలో ఎంచుకోండి. మీరు ఆపినది మీ జాబితాలో కనబడుతూనే ఉంటుంది, అలర్ట్ మాత్రం రాదు.';

  @override
  String get notificationSettingsAlertsOff =>
      'మీ ఫోన్‌లో ఈ యాప్ నోటిఫికేషన్లు ఆపివేయబడ్డాయి. అలర్ట్‌లు పొందడానికి సెట్టింగ్‌లలో ఆన్ చేయండి.';

  @override
  String get notificationCategoryAttendance => 'హాజరు';

  @override
  String get notificationCategoryAttendanceDetail => 'మీ బిడ్డ గైర్హాజరైనట్లు నమోదైనప్పుడు';

  @override
  String get notificationCategoryDiary => 'డైరీ';

  @override
  String get notificationCategoryDiaryDetail => 'మీ బిడ్డ కొత్త డైరీ నమోదులు';

  @override
  String get notificationCategoryEvent => 'కార్యక్రమాలు, సెలవులు';

  @override
  String get notificationCategoryEventDetail => 'కొత్త లేదా మారిన కార్యక్రమాలు, సెలవులు';

  @override
  String get notificationCategoryExam => 'పరీక్ష డేట్‌షీట్‌లు, ఫలితాలు';

  @override
  String get notificationCategoryExamDetail => 'డేట్‌షీట్‌లు, వాటిలో మార్పులు, ప్రచురించిన ఫలితాలు';

  @override
  String get notificationCategoryFees => 'ఫీజులు';

  @override
  String get notificationCategoryFeesDetail => 'గుర్తుచేసే సందేశాలు, చెల్లింపులు, గడువు దాటిన ఫీజులు';

  @override
  String get notificationCategoryAdmission => 'ప్రవేశ ఫాలో-అప్‌లు';

  @override
  String get notificationCategoryAdmissionDetail => 'ఈ రోజు మీరు ఫాలో-అప్ చేయాల్సిన విచారణలు';

  @override
  String get notificationCategoryMarksSheet => 'మార్కుల జాబితాలు';

  @override
  String get notificationCategoryMarksSheetDetail => 'ఉపాధ్యాయులు సమర్పించిన లేదా మార్చిన మార్కులు';

  @override
  String get notificationCategoryAnnouncement => 'ప్రకటనలు';

  @override
  String get notificationCategoryAnnouncementDetail => 'మీ పాఠశాల పంపిన సందేశాలు';

  @override
  String get notificationCategoryAiReport => 'AI ఫిర్యాదులు';

  @override
  String get notificationCategoryAiReportDetail => 'మీ పాఠశాలకు కొత్త AI ఫిర్యాదు';

  @override
  String get notificationCategoryPlatformDue => 'ప్లాట్‌ఫారమ్ బకాయిలు';

  @override
  String get notificationCategoryPlatformDueDetail => 'BravyNix మీ సొసైటీపై బకాయి వేసినప్పుడు';

  @override
  String inboxFrom(String sender, String when) {
    return 'పంపినవారు: $sender · $when';
  }

  @override
  String get bellTooltip => 'నోటిఫికేషన్లు';

  @override
  String bellUnread(int count) {
    return '$count చదవనివి';
  }

  @override
  String get quickAccessTitle => 'త్వరిత లింకులు';

  @override
  String get auditTitle => 'ఆడిట్';

  @override
  String get auditFilterInstitution => 'సంస్థ';

  @override
  String get auditFilterAnyInstitution => 'అన్ని సంస్థలు';

  @override
  String get auditFilterFrom => 'ఈ తేదీ నుండి';

  @override
  String get auditFilterTo => 'ఈ తేదీ వరకు';

  @override
  String get auditEmptyTitle => 'ఏమీ నమోదు కాలేదు';

  @override
  String get auditEmptyMessage => 'ఈ ఫిల్టర్‌లకు సరిపోయే నమోదు లేదు.';

  @override
  String get auditOutcomeSuccess => 'పూర్తయింది';

  @override
  String get auditOutcomeDenied => 'నిరాకరించబడింది';

  @override
  String get auditOutcomeFailed => 'విఫలమైంది';

  @override
  String get auditViaSupport => 'సపోర్ట్ యాక్సెస్';

  @override
  String auditViaSupportBy(String actor) {
    return '$actor, సపోర్ట్ యాక్సెస్‌తో';
  }

  @override
  String auditByActor(String name, String role) {
    return '$name · $role';
  }

  @override
  String get auditSystemActor => 'సిస్టమ్';

  @override
  String get auditUnnamedActor => 'పేరు లేదు';

  @override
  String get auditDetailTitle => 'ఆడిట్ నమోదు';

  @override
  String get auditDetailAction => 'చర్య';

  @override
  String get auditDetailBy => 'ఎవరు';

  @override
  String get auditDetailWhen => 'ఎప్పుడు';

  @override
  String get auditDetailOutcome => 'ఫలితం';

  @override
  String get auditDetailRecord => 'రికార్డు';

  @override
  String get auditDetailReason => 'కారణం';

  @override
  String get auditDetailRequest => 'అభ్యర్థన';

  @override
  String get auditChanges => 'ఏం మారింది';

  @override
  String auditBefore(String value) {
    return 'ముందు: $value';
  }

  @override
  String auditAfter(String value) {
    return 'తర్వాత: $value';
  }

  @override
  String get auditNoValues => 'ఈ నమోదుకు ఏ విలువలూ నమోదు కాలేదు.';

  @override
  String get auditEmptyValue => 'ఖాళీ';

  @override
  String get homeGreetingMorning => 'శుభోదయం';

  @override
  String get homeGreetingAfternoon => 'శుభ మధ్యాహ్నం';

  @override
  String get homeGreetingEvening => 'శుభ సాయంత్రం';

  @override
  String get homeChildNotFound => 'ఈ బిడ్డ కనబడలేదు. వారిని చూసే అనుమతి మారి ఉండవచ్చు.';

  @override
  String get homeSomeMissing => 'ఈ పేజీలో కొంత సమాచారం లోడ్ కాలేదు.';

  @override
  String get homeRefreshFailed => 'రీఫ్రెష్ కాలేదు. ఇంతకు ముందు లోడ్ అయినది చూపిస్తున్నాం.';

  @override
  String homeBannerPicture(String title) {
    return 'వ్యాపార ప్రకటన: $title';
  }

  @override
  String get homeBannerOpenFailed => 'లింక్‌ను తెరవలేకపోయాం.';

  @override
  String get homeTileStudents => 'మొత్తం విద్యార్థులు';

  @override
  String get homeTileStaff => 'ఉపాధ్యాయులు, సిబ్బంది';

  @override
  String get homeTilePending => 'పెండింగ్ ప్రవేశాలు';

  @override
  String get homeTilePeriods => 'ఈ రోజు పీరియడ్లు';

  @override
  String get homeTileDiaryDue => 'రాయాల్సిన డైరీ నమోదులు';

  @override
  String homeClassTeacher(String section) {
    return 'తరగతి ఉపాధ్యాయులు · $section';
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
      other: 'వారం క్రితం కంటే $count మంది విద్యార్థులు ఎక్కువ',
      one: 'వారం క్రితం కంటే $count విద్యార్థి ఎక్కువ',
    );
    return '$_temp0';
  }

  @override
  String homeStudentsFewer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'వారం క్రితం కంటే $count మంది విద్యార్థులు తక్కువ',
      one: 'వారం క్రితం కంటే $count విద్యార్థి తక్కువ',
    );
    return '$_temp0';
  }

  @override
  String homeStudentsTrendNote(String from, String to) {
    return 'గత 8 వారాలు $from → $to';
  }

  @override
  String homeStudentsTrendLabel(String from, String to) {
    return 'గత 8 వారాల్లో విద్యార్థులు, $from నుండి $to';
  }

  @override
  String homeAdmissionsSplit(int newCount, int visited, int due) {
    return '$newCount కొత్త · $visited వచ్చారు · $due బాకీ';
  }

  @override
  String homeAdmissionsSplitLabel(int newCount, int visited, int due) {
    return '$newCount కొత్త విచారణలు, $visited వచ్చారు, $due ఫాలో-అప్‌లు చేయాలి';
  }

  @override
  String get homeWeekAttendanceTitle => 'ఈ వారం హాజరు';

  @override
  String homeAttendancePercent(String percent) {
    return '$percent%';
  }

  @override
  String get homeAttendanceNone => 'ఈ వారం హాజరు తీసుకోలేదు.';

  @override
  String homeAttendanceUp(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '▲ గత వారం కంటే $points పాయింట్లు',
      one: '▲ గత వారం కంటే $points పాయింట్',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceDown(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '▼ గత వారం కంటే $points పాయింట్లు',
      one: '▼ గత వారం కంటే $points పాయింట్',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceUpSpoken(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'గత వారం కంటే $points పాయింట్లు పెరిగింది',
      one: 'గత వారం కంటే $points పాయింట్ పెరిగింది',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceDownSpoken(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'గత వారం కంటే $points పాయింట్లు తగ్గింది',
      one: 'గత వారం కంటే $points పాయింట్ తగ్గింది',
    );
    return '$_temp0';
  }

  @override
  String get homeAttendanceSame => 'గత వారం లాగే';

  @override
  String homeAttendanceDayReading(String day, String percent) {
    return '$day · $percent%';
  }

  @override
  String homeAttendanceDayNone(String day) {
    return '$day · హాజరు తీసుకోలేదు';
  }

  @override
  String homeAttendanceDaySpoken(String day, String percent) {
    return '$day, $percent% హాజరు';
  }

  @override
  String homeAttendanceDayNoneSpoken(String day) {
    return '$day, హాజరు తీసుకోలేదు';
  }

  @override
  String get homeFeesCollected => 'వసూలైన ఫీజు';

  @override
  String get homeFeesDues => 'బకాయిలు';

  @override
  String feeTotalsOf(String total) {
    return 'మొత్తం $totalలో';
  }

  @override
  String feeTotalsPercent(String percent) {
    return '$percent%';
  }

  @override
  String feeTotalsPercentLabel(String percent) {
    return '$percent% వసూలైంది';
  }

  @override
  String feeTotalsProgressLabel(String percent, String total) {
    return 'వసూలైన ఫీజు, $totalలో $percent%';
  }

  @override
  String get homeActionRequired => 'చర్య అవసరం';

  @override
  String get homeActionNone => 'చేయాల్సిన ఫాలో-అప్‌లు లేవు.';

  @override
  String get homeViewAll => 'అన్నీ చూడండి';

  @override
  String get homeRecentAdmissions => 'ఇటీవలి ప్రవేశాలు';

  @override
  String get homeRecentAdmissionsNone => 'ఇంకా విచారణలు లేవు.';

  @override
  String homeEnquiryFollowUp(String date) {
    return '$dateన ఫాలో-అప్';
  }

  @override
  String get homeUpcomingEvents => 'రాబోయే కార్యక్రమాలు';

  @override
  String get homeEventsNone => 'రాబోయే కార్యక్రమాలు లేవు.';

  @override
  String get homeSeeAll => 'పూర్తిగా చూడండి';

  @override
  String get homeTimetableToday => 'ఈ రోజు టైమ్‌టేబుల్';

  @override
  String get homeTimetableNone => 'ఈ రోజు పీరియడ్లు లేవు.';

  @override
  String get homeFullWeek => 'పూర్తి వారం';

  @override
  String homePeriod(int number) {
    return 'పీరియడ్ $number';
  }

  @override
  String get homeBreak => 'విరామం';

  @override
  String get homeLessonNow => 'ఇప్పుడు';

  @override
  String get homeLessonNext => 'తదుపరి';

  @override
  String homeBreakMinutes(int minutes) {
    return '$minutes నిమి';
  }

  @override
  String homeLessonProgress(int percent) {
    return 'పీరియడ్‌లో $percent% గడిచింది';
  }

  @override
  String homeLessonTimes(String start, String end) {
    return '$start నుండి $end';
  }

  @override
  String get homeAttendanceTitle => 'హాజరు';

  @override
  String get homeMyClass => 'నా తరగతి';

  @override
  String homeClassOverline(String section, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులు',
      one: '$count విద్యార్థి',
    );
    return '$section · $_temp0';
  }

  @override
  String get homeClassAttendanceToday => 'ఈ రోజు హాజరు';

  @override
  String get homePresentToday => 'ఈ రోజు హాజరు';

  @override
  String homePresentTodaySpoken(int present, int total) {
    return 'ఈ రోజు $totalలో $present మంది హాజరు';
  }

  @override
  String homePresentRest(int present, int rest) {
    return '$present హాజరు · $rest హాజరు కాలేదు';
  }

  @override
  String get homeRegisterNotTaken => 'ఇంకా హాజరు తీసుకోలేదు';

  @override
  String homeResultPassed(int passed, int total) {
    return '$passed/$total ఉత్తీర్ణులు';
  }

  @override
  String get homeClassAverageShort => 'తరగతి సగటు';

  @override
  String get homeAttendanceNotSubmitted => 'సమర్పించలేదు';

  @override
  String get homeAttendanceSubmitted => 'సమర్పించారు';

  @override
  String homeAttendanceHoliday(String title) {
    return 'సెలవు: $title';
  }

  @override
  String get homeAttendanceMark => 'హాజరు వేయండి';

  @override
  String homeChildToday(String name) {
    return 'ఈ రోజు $name';
  }

  @override
  String get homeTodayTitle => 'ఈ రోజు';

  @override
  String homeStatusToday(String status) {
    return 'ఈ రోజు $status';
  }

  @override
  String get homeNotMarkedYet => 'ఇంకా హాజరు వేయలేదు';

  @override
  String homeAttendanceMonth(String percentage) {
    return 'ఈ నెల $percentage% హాజరు';
  }

  @override
  String get homeAttendanceMonthNone => 'ఈ నెలలో ఇంకా ఏ రోజుకూ హాజరు వేయలేదు.';

  @override
  String get homeAttendanceThisMonth => 'ఈ నెల';

  @override
  String homeLastDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'హాజరు వేసిన చివరి $count రోజులు',
      one: 'హాజరు వేసిన చివరి రోజు',
    );
    return '$_temp0';
  }

  @override
  String homeStripSpoken(int count, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'హాజరు వేసిన చివరి $count రోజులు: $parts',
      one: 'హాజరు వేసిన చివరి రోజు: $parts',
    );
    return '$_temp0';
  }

  @override
  String homeStripPart(int count, String status) {
    return '$count $status';
  }

  @override
  String get homeDiaryEntries => 'డైరీ నమోదులు';

  @override
  String get homeDiaryNotes => 'డైరీ, హోంవర్క్';

  @override
  String homeDiaryBy(String teacher) {
    return 'రాసినవారు: $teacher';
  }

  @override
  String get homeDiaryNone => 'ఇంకా ఏమీ రాయలేదు.';

  @override
  String get homeRecentResults => 'ఇటీవలి పరీక్ష ఫలితాలు';

  @override
  String get homeRecentResultsNone => 'ఇంకా ఫలితాలు ప్రచురించలేదు.';

  @override
  String get homeRecentMarks => 'ఇటీవలి మార్కులు';

  @override
  String get homeRecentMarksNone => 'ఇంకా మార్కులు ప్రచురించలేదు.';

  @override
  String homeMarksLine(String obtained, String total, String percentage) {
    return '$obtained / $total · $percentage%';
  }

  @override
  String get eventsTitle => 'కార్యక్రమాలు';

  @override
  String get eventsPreviousMonth => 'ముందటి నెల';

  @override
  String get eventsNextMonth => 'తదుపరి నెల';

  @override
  String get eventsFilterAll => 'అన్నీ';

  @override
  String get eventsFilterHolidays => 'సెలవులు';

  @override
  String get eventsEmptyTitle => 'ఈ నెలలో కార్యక్రమాలు లేవు';

  @override
  String get eventsEmptyMessage => 'మీ పాఠశాల చేర్చే కార్యక్రమాలు, సెలవులు ఇక్కడ కనబడతాయి.';

  @override
  String get eventsEmptyHolidaysTitle => 'ఈ నెలలో సెలవులు లేవు';

  @override
  String get eventHolidayTag => 'సెలవు';

  @override
  String get eventWhen => 'ఎప్పుడు';

  @override
  String eventOneDay(String date) {
    return '$date';
  }

  @override
  String eventDays(String start, String end) {
    return '$start నుండి $end';
  }

  @override
  String get eventVenue => 'స్థలం';

  @override
  String get eventAudience => 'ఎవరికి తెలిపారు';

  @override
  String get eventAudienceEveryone => 'అందరికీ';

  @override
  String get eventAudienceStudents => 'విద్యార్థులు, తల్లిదండ్రులు';

  @override
  String get eventAudienceStaff => 'సిబ్బంది';

  @override
  String get eventScope => 'ఎవరికి చెందినది';

  @override
  String get eventScopeSociety => 'మొత్తం సొసైటీ';

  @override
  String get eventScopeInstitution => 'ఒక సంస్థ';

  @override
  String get eventHolidayType => 'సెలవు రకం';

  @override
  String get eventHolidayPublic => 'ప్రభుత్వ సెలవు';

  @override
  String get eventHolidayVacation => 'సెలవులు (వెకేషన్)';

  @override
  String get eventHolidayEvent => 'కార్యక్రమ సెలవు';

  @override
  String get eventHolidayOptional => 'ఐచ్ఛికం';

  @override
  String get eventHolidayFor => 'సెలవు ఎవరికి';

  @override
  String get eventHolidayForStudents => 'విద్యార్థులు';

  @override
  String get eventHolidayForStaff => 'సిబ్బంది';

  @override
  String get eventHolidayForBoth => 'విద్యార్థులు, సిబ్బంది';

  @override
  String get eventHolidayClasses => 'తరగతులు';

  @override
  String get eventHolidayEveryClass => 'అన్ని తరగతులు';

  @override
  String eventHolidaySomeClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count తరగతులు',
      one: '$count తరగతి',
    );
    return '$_temp0';
  }

  @override
  String get errorEventNotFound => 'ఈ కార్యక్రమం ఇక అందుబాటులో లేదు.';

  @override
  String get errorChildAccessBlocked => 'ఈ బిడ్డ సమాచారం చూసే అనుమతి బ్లాక్ చేయబడింది. పాఠశాలను సంప్రదించండి.';

  @override
  String get logOut => 'లాగ్ అవుట్';

  @override
  String get back => 'వెనక్కి';

  @override
  String get roleSuperAdmin => 'సూపర్ అడ్మిన్';

  @override
  String get roleSocietyOwner => 'సొసైటీ యజమాని';

  @override
  String get roleInstitutionAdmin => 'సంస్థ అడ్మిన్';

  @override
  String get roleTeacherStaff => 'ఉపాధ్యాయులు / సిబ్బంది';

  @override
  String get roleStudentParent => 'తల్లిదండ్రులు / విద్యార్థి';

  @override
  String get roleTeacher => 'ఉపాధ్యాయులు';

  @override
  String get roleParent => 'తల్లిదండ్రులు';

  @override
  String get roleBlocked => 'బ్లాక్ అయింది';

  @override
  String get chooseRoleTitle => 'పాత్రను ఎంచుకోండి';

  @override
  String get chooseRoleSubtitle => 'తర్వాత ప్రొఫైల్ నుండి పాత్ర మార్చుకోవచ్చు.';

  @override
  String get roleCurrent => 'ప్రస్తుత పాత్ర';

  @override
  String get noRoleTitle => 'ఏ పాత్రా లేదు';

  @override
  String get noRoleBody =>
      'ఈ ఖాతాకు పనిచేస్తున్న పాత్ర లేదు. మిమ్మల్ని చేర్చమని మీ సొసైటీని అడిగి, మళ్ళీ సైన్ ఇన్ చేయండి.';

  @override
  String get errorContextNotAvailable => 'ఆ పాత్ర ఇక మీకు లేదు. వేరే పాత్ర ఎంచుకోండి లేదా మళ్ళీ సైన్ ఇన్ చేయండి.';

  @override
  String get errorAccessBlocked =>
      'ఆ పాత్రకు అనుమతి బ్లాక్ చేయబడింది. వేరే పాత్ర ఎంచుకోండి లేదా మీ సొసైటీని సంప్రదించండి.';

  @override
  String get errorSectionBlocked => 'మీ గ్రూపుకు అనుమతి బ్లాక్ చేయబడింది. మీ సొసైటీని సంప్రదించండి.';

  @override
  String get errorSectionBlockedOwners => 'మీ సొసైటీకి అనుమతి బ్లాక్ చేయబడింది. BravyNix సపోర్ట్‌ను సంప్రదించండి.';

  @override
  String blockedOwnersNotice(String society) {
    return '$societyకి అనుమతి బ్లాక్ చేయబడింది. BravyNix సపోర్ట్‌ను సంప్రదించండి.';
  }

  @override
  String blockedStaffNotice(String society) {
    return '$societyకి మీ అనుమతి బ్లాక్ చేయబడింది. మీ సొసైటీని సంప్రదించండి.';
  }

  @override
  String blockedChildNotice(String child) {
    return '$child సమాచారం చూసే అనుమతి బ్లాక్ చేయబడింది. పాఠశాలను సంప్రదించండి.';
  }

  @override
  String get childSwitchHint => 'వేరే బిడ్డను ఎంచుకోండి';

  @override
  String get childSwitchTitle => 'బిడ్డను ఎంచుకోండి';

  @override
  String childDetail(String classSection, String institution) {
    return '$classSection, $institution';
  }

  @override
  String get childNoClass => 'ఇంకా ఏ తరగతిలోనూ చేర్చలేదు';

  @override
  String get blockedParentNotice => 'మీ పిల్లల సమాచారం చూసే అనుమతి బ్లాక్ చేయబడింది. పాఠశాలను సంప్రదించండి.';

  @override
  String blocksTitle(String society) {
    return '$societyలో బ్లాక్ అయినవి';
  }

  @override
  String get blockTitleOwners => 'యజమానులు';

  @override
  String blockTitleStaff(String institution) {
    return '$institution సిబ్బంది';
  }

  @override
  String blockTitleStudents(String institution) {
    return '$institution తల్లిదండ్రులు';
  }

  @override
  String blockReason(String reason) {
    return 'కారణం: $reason';
  }

  @override
  String blockedOn(String date) {
    return '$dateన బ్లాక్ చేశారు';
  }

  @override
  String get retry => 'మళ్ళీ ప్రయత్నించండి';

  @override
  String get openSettings => 'సెట్టింగ్‌లు తెరవండి';

  @override
  String get profileTitle => 'ప్రొఫైల్';

  @override
  String get profileEmail => 'ఇమెయిల్';

  @override
  String get profileRole => 'పాత్ర';

  @override
  String get profileSociety => 'సొసైటీ';

  @override
  String get themeColour => 'థీమ్ రంగు';

  @override
  String get accentTeal => 'BravyNix టీల్';

  @override
  String get accentForestGreen => 'అడవి ఆకుపచ్చ';

  @override
  String get accentRoyalPurple => 'రాయల్ పర్పుల్';

  @override
  String get accentSteelBlue => 'స్టీల్ బ్లూ';

  @override
  String get accentRosePink => 'గులాబీ రంగు';

  @override
  String get accentSunsetOrange => 'సంధ్య నారింజ';

  @override
  String get accentDarkCyan => 'ముదురు సయాన్';

  @override
  String get switchRole => 'పాత్ర మార్చండి';

  @override
  String get switchRoleDetail => 'యాప్‌ను వేరే పాత్రలో వాడండి';

  @override
  String get platformDuesTitle => 'ప్లాట్‌ఫారమ్ బకాయిలు';

  @override
  String get platformDuesDetail => 'BravyNix మీ సొసైటీపై వేసిన ఛార్జీలు';

  @override
  String platformDuesBannerDue(String amount) {
    return 'మీ బకాయి $amount';
  }

  @override
  String get platformDuesBannerPaid => 'బకాయిలన్నీ చెల్లించారు';

  @override
  String get platformDuesBannerPaidDetail => 'చెల్లించాల్సినది ఏమీ లేదు.';

  @override
  String get platformDuesEmptyTitle => 'ఇంకా బకాయిలు లేవు';

  @override
  String get platformDuesEmptyMessage => 'BravyNix ఇంతవరకు మీ సొసైటీపై ఏ ఛార్జీ వేయలేదు.';

  @override
  String get platformDuesSection => 'బకాయిలు';

  @override
  String get platformPriceRatesTitle => 'ఒక్కో విద్యార్థికి ధర';

  @override
  String get platformPriceRatesFailed => 'ధరలు లోడ్ కాలేదు.';

  @override
  String platformPriceRatePerStudent(String amount) {
    return 'ఒక్కో విద్యార్థికి $amount';
  }

  @override
  String platformPriceRateSince(String date) {
    return '$date నుండి';
  }

  @override
  String platformPriceRateFrom(String amount, String date) {
    return '$date నుండి ఒక్కో విద్యార్థికి $amount';
  }

  @override
  String get platformPriceRateNotYet => 'ఇంకా ఛార్జీ లేదు';

  @override
  String get platformPriceRateNone => 'ఇంకా ధర నిర్ణయించలేదు';

  @override
  String get dueStatusDue => 'బకాయి';

  @override
  String get dueStatusPaid => 'చెల్లించారు';

  @override
  String get dueStatusCancelled => 'రద్దు చేశారు';

  @override
  String get dueStatusOverdue => 'గడువు దాటింది';

  @override
  String duePeriod(String start, String end) {
    return '$start నుండి $end';
  }

  @override
  String duePayBy(String date) {
    return '$dateలోపు చెల్లించండి';
  }

  @override
  String duePaidOn(String date) {
    return '$dateన చెల్లించారు';
  }

  @override
  String get dueDetailTitle => 'బకాయి';

  @override
  String get duePayByLabel => 'చెల్లించాల్సిన తేదీ';

  @override
  String get duePaidOnLabel => 'చెల్లించిన తేదీ';

  @override
  String get dueInvoiceNumber => 'ఇన్వాయిస్ నంబర్';

  @override
  String get duePeriodLabel => 'కాలం';

  @override
  String get dueTotal => 'మొత్తం';

  @override
  String dueStudentsTimesRate(int count, String rate) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString మంది విద్యార్థులు',
      one: '$countString విద్యార్థి',
    );
    return '$_temp0 × $rate';
  }

  @override
  String get dueAdjustment => 'సర్దుబాటు';

  @override
  String get dueHowReached => 'మొత్తం ఎలా లెక్కించారు';

  @override
  String get duePaymentTitle => 'చెల్లింపు';

  @override
  String get duePaidBy => 'చెల్లించిన విధానం';

  @override
  String get duePaymentReference => 'రిఫరెన్స్';

  @override
  String get dueReceipt => 'రసీదు';

  @override
  String get duePaymentProof => 'చెల్లింపు రుజువు';

  @override
  String get dueFileHint => 'చూడండి లేదా డౌన్‌లోడ్ చేయండి';

  @override
  String get dueCancelledNote => 'BravyNix రద్దు చేసింది. మీరు ఇది చెల్లించాల్సిన పని లేదు.';

  @override
  String get paymentModeCash => 'నగదు';

  @override
  String get paymentModeBankTransfer => 'బ్యాంక్ బదిలీ';

  @override
  String get paymentModeUpi => 'UPI';

  @override
  String get paymentModeCheque => 'చెక్కు';

  @override
  String get cancel => 'రద్దు చేయండి';

  @override
  String get schoolSetupTitle => 'పాఠశాల సెటప్';

  @override
  String get schoolSetupDetail => 'మీ సంస్థలు, వాటి ఏర్పాటు';

  @override
  String get institutionsTitle => 'సంస్థలు';

  @override
  String get institutionsDetail => 'మీరు పనిచేసే సంస్థలు';

  @override
  String get institutionsEmptyTitle => 'ఇంకా సంస్థలు లేవు';

  @override
  String get institutionsEmptyMessage => 'మీరు పనిచేయడానికి చురుకైన సంస్థ ఏదీ లేదు.';

  @override
  String get institutionTitle => 'సంస్థ';

  @override
  String get institutionSwitchHint => 'వేరే సంస్థ ఎంచుకోండి';

  @override
  String get institutionSwitchTitle => 'సంస్థను ఎంచుకోండి';

  @override
  String get institutionCode => 'కోడ్';

  @override
  String get institutionPlace => 'ఊరు';

  @override
  String get institutionBoard => 'బోర్డు';

  @override
  String get institutionAffiliation => 'అఫిలియేషన్ నంబర్';

  @override
  String get institutionGstin => 'GSTIN';

  @override
  String get institutionContact => 'సంప్రదింపు';

  @override
  String get addressSection => 'చిరునామా';

  @override
  String get institutionPhone => 'ఫోన్';

  @override
  String get institutionTelephone => 'టెలిఫోన్';

  @override
  String get institutionClassesOffered => 'ఉన్న తరగతులు';

  @override
  String get institutionNoClassesOffered => 'ఇంకా ఏ తరగతి విభాగాలూ లేవు.';

  @override
  String get institutionDeactivate => 'సంస్థను నిష్క్రియం చేయండి';

  @override
  String institutionDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get institutionDeactivateMessage =>
      'ఇది మీ జాబితా నుండి తొలగుతుంది, దాని సంస్థ అడ్మిన్‌లకు దానిపై అనుమతి పోతుంది. ఏదీ తొలగించబడదు.';

  @override
  String get institutionDeactivated => 'సంస్థ నిష్క్రియం అయింది';

  @override
  String get institutionAdd => 'సంస్థను జోడించండి';

  @override
  String get institutionAddTitle => 'సంస్థను జోడించండి';

  @override
  String get institutionEdit => 'మార్చండి';

  @override
  String get institutionEditTitle => 'సంస్థను మార్చండి';

  @override
  String get institutionSaved => 'సంస్థ సేవ్ అయింది';

  @override
  String get institutionSave => 'సేవ్ చేయండి';

  @override
  String get institutionFormBasics => 'వివరాలు';

  @override
  String get institutionName => 'పేరు';

  @override
  String get institutionCodeHelper => 'అక్షరాలు, అంకెలు. సేవ్ చేసిన తర్వాత మార్చలేరు.';

  @override
  String get institutionBoardNone => 'ఎంచుకోలేదు';

  @override
  String get addressLine1 => 'చిరునామా 1వ లైను';

  @override
  String get addressLine2 => 'చిరునామా 2వ లైను';

  @override
  String get addressPincode => 'పిన్‌కోడ్';

  @override
  String get placeCountry => 'దేశం';

  @override
  String get placeState => 'రాష్ట్రం';

  @override
  String get placeCity => 'నగరం';

  @override
  String get phoneCountryCode => 'దేశ కోడ్';

  @override
  String get phoneNumber => 'ఫోన్ నంబర్';

  @override
  String get institutionNoCategories => 'ఎంచుకోవడానికి తరగతి విభాగాలు లేవు.';

  @override
  String get fieldRequired => 'తప్పనిసరి';

  @override
  String get errorFieldRequired => 'ఈ గడి తప్పనిసరి.';

  @override
  String get errorInstitutionDuplicate => 'ఈ కోడ్ ఇప్పటికే మరో సంస్థ వాడుతోంది.';

  @override
  String get errorVersionConflict => 'దీన్ని మరొకరు మార్చారు. మీ మార్పులు సేవ్ కాలేదు.';

  @override
  String get institutionReload => 'మళ్ళీ లోడ్ చేయండి';

  @override
  String get errorCategoryInUse =>
      'మీరు టిక్ తీసేసిన విభాగాన్ని తరగతులు ఇప్పటికే వాడుతున్నాయి, కాబట్టి అది ఉండాల్సిందే. మళ్ళీ టిక్ చేసి సేవ్ చేయండి.';

  @override
  String get errorReferenceInactive => 'మీరు ఎంచుకున్నది ఇక అందుబాటులో లేదు. మళ్ళీ ఎంచుకోండి.';

  @override
  String get errorValidation => 'ఎరుపు రంగులో గుర్తించిన గడులు సరిచూడండి.';

  @override
  String get academicYearsTitle => 'విద్యా సంవత్సరాలు';

  @override
  String get academicYearsDetail => 'ప్రతి సంస్థ విద్యా సంవత్సరాలు';

  @override
  String get academicYearsEmptyTitle => 'ఇంకా విద్యా సంవత్సరాలు లేవు';

  @override
  String get academicYearsEmptyMessage => 'మొదటి సంవత్సరం జోడించండి. అదే ప్రస్తుత సంవత్సరం అవుతుంది.';

  @override
  String get academicYearAdd => 'విద్యా సంవత్సరం జోడించండి';

  @override
  String get academicYearAddTitle => 'విద్యా సంవత్సరం జోడించండి';

  @override
  String get academicYearEditTitle => 'విద్యా సంవత్సరం మార్చండి';

  @override
  String get academicYearEdit => 'మార్చండి';

  @override
  String get academicYearCurrent => 'ప్రస్తుతం';

  @override
  String get academicYearCurrentHint => 'ఈ సంవత్సరాన్ని నిష్క్రియం చేయాలంటే ముందు మరో సంవత్సరాన్ని ప్రస్తుతం చేయండి.';

  @override
  String get backToList => 'జాబితాకు వెనక్కి';

  @override
  String get academicYearMakeCurrent => 'ప్రస్తుతం చేయండి';

  @override
  String get academicYearDeactivate => 'నిష్క్రియం చేయండి';

  @override
  String academicYearDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get academicYearDeactivateMessage =>
      'ఇది జాబితా నుండి తొలగుతుంది, దీని తేదీలు మళ్ళీ ఖాళీ అవుతాయి. ఏదీ తొలగించబడదు.';

  @override
  String get academicYearDeactivated => 'విద్యా సంవత్సరం నిష్క్రియం అయింది';

  @override
  String academicYearMadeCurrent(String name) {
    return 'ఇప్పుడు $name ప్రస్తుత సంవత్సరం';
  }

  @override
  String get academicYearSaved => 'విద్యా సంవత్సరం సేవ్ అయింది';

  @override
  String get academicYearName => 'పేరు';

  @override
  String get academicYearNameHelper => 'ఉదాహరణకు 2026-2027';

  @override
  String get academicYearStart => 'ప్రారంభ తేదీ';

  @override
  String get academicYearEnd => 'ముగింపు తేదీ';

  @override
  String academicYearDates(String start, String end) {
    return '$start నుండి $end';
  }

  @override
  String get academicYearSave => 'సేవ్ చేయండి';

  @override
  String get errorYearOverlap => 'ఈ తేదీలు ఈ సంస్థలోని మరో విద్యా సంవత్సరంతో కలుస్తున్నాయి.';

  @override
  String get errorYearDuplicate => 'ఈ సంస్థలో ఈ పేరుతో మరో విద్యా సంవత్సరం ఉంది.';

  @override
  String get examsTitle => 'పరీక్షలు';

  @override
  String get examsDetail => 'విద్యా సంవత్సరంలోని పరీక్షల పేర్లు, రకం, తేదీలు';

  @override
  String get examsEmptyTitle => 'ఇంకా పరీక్షలు లేవు';

  @override
  String get examsEmptyMessage =>
      'ఈ విద్యా సంవత్సరం పరీక్షలను జోడించండి, ఉదాహరణకు టర్మ్ 1. వాటి డేట్‌షీట్‌లు, మార్కులు, ఫలితాలు వాటి ఆధారంగా తయారవుతాయి.';

  @override
  String get examsFilterYear => 'విద్యా సంవత్సరం';

  @override
  String get examsFilterClear => 'ఫిల్టర్‌లు తీసేయండి';

  @override
  String get examsFilterHint => 'ఎంపికలు తెరుస్తుంది';

  @override
  String get examAdd => 'పరీక్ష జోడించండి';

  @override
  String get examAddTitle => 'పరీక్ష జోడించండి';

  @override
  String get examEditTitle => 'పరీక్ష మార్చండి';

  @override
  String get examEdit => 'మార్చండి';

  @override
  String get examDeactivate => 'నిష్క్రియం చేయండి';

  @override
  String examDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get examDeactivateMessage =>
      'ఇది జాబితా నుండి తొలగుతుంది, దీని పేరు మళ్ళీ వాడవచ్చు. పేపర్లు ఉన్న పరీక్షను అవి తీసేసే వరకు నిష్క్రియం చేయలేరు.';

  @override
  String get examDeactivated => 'పరీక్ష నిష్క్రియం అయింది';

  @override
  String get examSaved => 'పరీక్ష సేవ్ అయింది';

  @override
  String examDates(String start, String end) {
    return '$start నుండి $end';
  }

  @override
  String get examDatesheetPublished => 'డేట్‌షీట్ ప్రచురించారు';

  @override
  String examYearNote(String year) {
    return 'విద్యా సంవత్సరం $year. పరీక్ష రోజులు ఇందులోనే ఉండాలి.';
  }

  @override
  String get examName => 'పరీక్ష పేరు';

  @override
  String get examNameHelper => 'ఉదాహరణకు టర్మ్ 1';

  @override
  String get examType => 'పరీక్ష రకం';

  @override
  String get examStart => 'మొదటి రోజు';

  @override
  String get examEnd => 'చివరి రోజు';

  @override
  String get examSave => 'సేవ్ చేయండి';

  @override
  String get examTypeUnitTest => 'యూనిట్ టెస్ట్';

  @override
  String get examTypeMidTerm => 'మిడ్ టర్మ్';

  @override
  String get examTypeFinal => 'ఫైనల్';

  @override
  String get examTypeQuarterly => 'త్రైమాసిక';

  @override
  String get examTypeHalfYearly => 'అర్ధ వార్షిక';

  @override
  String get examTypeAnnual => 'వార్షిక';

  @override
  String get errorExamDuplicate => 'ఈ విద్యా సంవత్సరంలో ఈ పేరుతో మరో పరీక్ష ఉంది.';

  @override
  String get errorExamStartOutside => 'విద్యా సంవత్సరంలోని రోజును ఎంచుకోండి.';

  @override
  String get errorExamEndOutside => 'విద్యా సంవత్సరంలోని రోజును ఎంచుకోండి, అది మొదటి రోజుకు ముందు కాకూడదు.';

  @override
  String get errorExamPaperOutside =>
      'ఈ పరీక్షలోని ఒక పేపర్ ఈ రోజులకు బయట పడుతోంది. ముందు ఆ పేపర్‌ను మార్చండి లేదా తీసేయండి.';

  @override
  String get errorExamInUse => 'ఈ పరీక్షకు పేపర్లు ఉన్నాయి. ముందు వాటిని తీసేయండి.';

  @override
  String get errorExamYearInactive => 'ఈ విద్యా సంవత్సరం నిష్క్రియం చేయబడింది.';

  @override
  String get errorExamNotFound => 'ఈ పరీక్ష కనబడలేదు. దీన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get examDatesheet => 'డేట్‌షీట్';

  @override
  String get datesheetTitle => 'డేట్‌షీట్';

  @override
  String datesheetExamLine(String exam, String start, String end) {
    return '$exam: $start నుండి $end';
  }

  @override
  String get datesheetEmptyTitle => 'ఇంకా పేపర్లు లేవు';

  @override
  String get datesheetEmptyMessage =>
      'ఈ పరీక్ష పేపర్లను సెక్షన్ వారీగా జోడించండి. డేట్‌షీట్ సిద్ధమైనాక ప్రచురించండి, అప్పుడు తల్లిదండ్రులు, ఉపాధ్యాయులు చదవగలరు.';

  @override
  String get datesheetNoMatchTitle => 'ఈ సెక్షన్‌కు పేపర్లు లేవు';

  @override
  String get datesheetNoMatchMessage => 'అన్ని సెక్షన్ల పేపర్లు చూడాలంటే ఫిల్టర్ తీసేయండి.';

  @override
  String get datesheetFilterSection => 'సెక్షన్';

  @override
  String get examScheduleTitle => 'పరీక్ష డేట్‌షీట్';

  @override
  String get myPapersTitle => 'నా పేపర్లు, ఇన్విజిలేషన్';

  @override
  String get myPapersEmptyTitle => 'మీకు పేపర్లు లేవు';

  @override
  String get myPapersEmptyMessage =>
      'ఈ సంవత్సరం మీరు దిద్దే లేదా ఇన్విజిలేట్ చేసే పేపర్లు, పాఠశాల వాటిని చేర్చగానే ఇక్కడ కనబడతాయి.';

  @override
  String get errorMyPapersNotFound => 'ఈ పాఠశాలలో మీకు సిబ్బంది రికార్డు లేదు, కాబట్టి చూపడానికి పేపర్లు లేవు.';

  @override
  String paperExamLine(String name) {
    return 'పరీక్ష: $name';
  }

  @override
  String get marksTitle => 'మార్కులు';

  @override
  String get paperMarksEnter => 'మార్కులు రాయండి';

  @override
  String get paperMarksOpen => 'మార్కులు';

  @override
  String marksSheetPaper(String subject, String exam) {
    return '$subject, $exam';
  }

  @override
  String get marksStatusNotStarted => 'మొదలుపెట్టలేదు';

  @override
  String get marksStatusDraft => 'డ్రాఫ్ట్';

  @override
  String get marksStatusSubmitted => 'సమర్పించారు';

  @override
  String get marksStatusLocked => 'లాక్ అయింది';

  @override
  String get marksStatusCancelled => 'రద్దు చేశారు';

  @override
  String marksVerifiedBy(String name) {
    return 'సరిచూసినవారు: $name';
  }

  @override
  String get marksSubmittedNote =>
      'ఈ జాబితా తనిఖీ కోసం సమర్పించబడింది. మీరు సేవ్ చేసే మార్పు అడ్మిన్‌లకు మళ్ళీ సరిచూడటానికి కనబడుతుంది.';

  @override
  String get marksLockedNote => 'ఈ జాబితా లాక్ అయింది. దీని మార్కులను ఇక మార్చలేరు.';

  @override
  String get marksCancelledNote => 'ఈ జాబితా రద్దయింది. దీని మార్కులను ఇక మార్చలేరు.';

  @override
  String get marksFieldLabel => 'మార్కులు';

  @override
  String marksOutOf(int max) {
    return '$maxకు';
  }

  @override
  String get marksAbsent => 'గైర్హాజరు';

  @override
  String get marksSaveDraft => 'డ్రాఫ్ట్ సేవ్ చేయండి';

  @override
  String get marksSubmit => 'సమర్పించండి';

  @override
  String get marksSaveChanges => 'మార్పులు సేవ్ చేయండి';

  @override
  String get marksSaved => 'మార్కులు సేవ్ అయ్యాయి';

  @override
  String get marksSubmitted => 'మార్కులు తనిఖీకి సమర్పించారు';

  @override
  String get marksEmptyTitle => 'జాబితాలో విద్యార్థులు లేరు';

  @override
  String get marksEmptyMessage => 'పేపర్ రోజున ఈ సెక్షన్‌లో ఏ విద్యార్థీ లేరు.';

  @override
  String get marksReload => 'మార్కులు మళ్ళీ చదవండి';

  @override
  String get marksVerifyTitle => 'సరిచూడాల్సిన మార్కులు';

  @override
  String get marksVerifyFilter => 'చూపండి';

  @override
  String get marksVerifyToVerify => 'సరిచూడాల్సినవి';

  @override
  String get marksNoticeCancelledTitle => 'ఈ మార్కుల జాబితా రద్దయింది';

  @override
  String get marksNoticeCancelledMessage =>
      'నోటిఫికేషన్ పంపిన తర్వాత ఇది రద్దయింది, దాని పేపర్‌కు కొత్త జాబితా మొదలుపెట్టవచ్చు.';

  @override
  String get marksVerifyEmptyTitle => 'ఇక్కడ జాబితాలు లేవు';

  @override
  String get marksVerifyEmptyMessage =>
      'ఈ స్థితిలో ఏ మార్కుల జాబితా లేదు. ఉపాధ్యాయులు తనిఖీకి సమర్పించిన జాబితాలు \"సరిచూడాల్సినవి\" కింద కనబడతాయి.';

  @override
  String marksVerifyPaperDay(String day) {
    return 'పేపర్ తేదీ: $day';
  }

  @override
  String marksVerifyStudents(int count, int absent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులు',
      one: '$count విద్యార్థి',
    );
    return '$_temp0, $absent గైర్హాజరు';
  }

  @override
  String marksVerifyEnteredBy(String name) {
    return 'రాసినవారు: $name';
  }

  @override
  String marksVerifySubmittedBy(String name, String when) {
    return '$whenన $name సమర్పించారు';
  }

  @override
  String get marksLock => 'సరిచూసి లాక్ చేయండి';

  @override
  String get marksLockTitle => 'ఈ జాబితాను లాక్ చేయాలా?';

  @override
  String get marksLockMessage =>
      'మార్కులు ఖరారవుతాయి, సరిచూసినవారిగా మీ పేరు కనబడుతుంది. ఈ జాబితాను సొసైటీ యజమాని మాత్రమే మళ్ళీ తెరవగలరు.';

  @override
  String get marksLockedDone => 'జాబితా లాక్ అయింది';

  @override
  String get marksSaveBeforeLock => 'జాబితాను లాక్ చేసే ముందు మీ మార్పులు సేవ్ చేయండి.';

  @override
  String get marksCancelSheet => 'జాబితా రద్దు చేయండి';

  @override
  String get marksCancelTitle => 'ఈ జాబితాను రద్దు చేయాలా?';

  @override
  String get marksCancelMessage =>
      'మార్కులు రికార్డులో ఉంటాయి, పేపర్‌కు ఖాళీ జాబితాతో మళ్ళీ మొదలవుతుంది. లాక్ అయిన జాబితాను రద్దు చేయలేరు.';

  @override
  String get marksCancelReason => 'ఎందుకు రద్దు చేస్తున్నారు?';

  @override
  String get marksCancelReasonShort => 'జాబితా ఎందుకు రద్దు చేస్తున్నారో చెప్పండి.';

  @override
  String get marksCancelConfirm => 'జాబితా రద్దు చేయండి';

  @override
  String get marksKeep => 'జాబితా ఉంచండి';

  @override
  String get marksCancelledDone => 'జాబితా రద్దయింది';

  @override
  String get marksUnlock => 'జాబితా అన్‌లాక్ చేయండి';

  @override
  String get marksUnlockTitle => 'ఈ జాబితాను అన్‌లాక్ చేయాలా?';

  @override
  String get marksUnlockMessage =>
      'మార్కులు సరిదిద్దడానికి జాబితా మళ్ళీ \"సమర్పించారు\" స్థితికి వెళుతుంది, అడ్మిన్ దాన్ని తిరిగి లాక్ చేస్తారు. సెక్షన్ ఫలితం ప్రచురించి ఉన్నప్పుడు అన్‌లాక్ చేయలేరు.';

  @override
  String get marksUnlockReason => 'ఎందుకు అన్‌లాక్ చేస్తున్నారు?';

  @override
  String get marksUnlockReasonShort => 'జాబితా ఎందుకు అన్‌లాక్ చేస్తున్నారో చెప్పండి.';

  @override
  String get marksUnlockConfirm => 'అన్‌లాక్ చేయండి';

  @override
  String get marksUnlockedDone => 'జాబితా అన్‌లాక్ అయింది';

  @override
  String get errorMarksNone => 'కనీసం ఒక విద్యార్థికి మార్కులు రాయండి, లేదా గైర్హాజరుగా గుర్తించండి.';

  @override
  String errorMarksIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఇంకా $count మంది విద్యార్థులకు',
      one: 'ఇంకా $count విద్యార్థికి',
    );
    return 'దయచేసి విద్యార్థులందరికీ మార్కులు రాయండి. $_temp0 మార్కులు లేవు.';
  }

  @override
  String errorMarksCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మార్కులను సరిచూడాలి',
      one: '$count మార్కును సరిచూడాలి',
    );
    return '$_temp0. అవి కింద చూపించాం.';
  }

  @override
  String get errorMarksAboveMax => 'ఒక మార్కు ఈ పేపర్ గరిష్ఠ మార్కుల కంటే ఎక్కువ ఉంది.';

  @override
  String get errorMarksStateChanged =>
      'మీరు తెరిచినప్పటి స్థితిలో ఈ జాబితా ఇప్పుడు లేదు. ప్రస్తుత స్థితి చూడటానికి మళ్ళీ చదవండి.';

  @override
  String get errorMarksResultPublished =>
      'ఈ సెక్షన్ ఫలితం ప్రచురించబడింది, కాబట్టి మార్కులను అన్‌లాక్ చేయలేరు. ముందు ప్రచురించిన ఫలితాన్ని వెనక్కి తీసుకోండి.';

  @override
  String get errorMarksNotEditable => 'ఈ జాబితా లాక్ అయింది లేదా రద్దయింది, ఇక మార్చలేరు.';

  @override
  String get errorMarksNotAssigned => 'ఈ పేపర్ సబ్జెక్టు ఉపాధ్యాయులు మాత్రమే మార్కులు రాయగలరు.';

  @override
  String get errorMarksPaperNotFound => 'ఈ పేపర్ కనబడలేదు. దీన్ని తీసేసి ఉండవచ్చు.';

  @override
  String get errorMarksNotInSection => 'పేపర్ రోజున ఒక విద్యార్థి ఈ సెక్షన్‌లో లేరు.';

  @override
  String get errorMarksFieldRequired => 'మార్కులు రాయండి, లేదా విద్యార్థిని గైర్హాజరుగా గుర్తించండి.';

  @override
  String errorMarksFieldAbove(int max) {
    return 'ఈ పేపర్ గరిష్ఠ మార్కుల ($max) కంటే ఎక్కువ.';
  }

  @override
  String get errorMarksFieldNotInSection => 'పేపర్ రోజున ఈ సెక్షన్‌లో లేరు.';

  @override
  String get paperDutyMarks => 'ఈ పేపర్ మీరు దిద్దుతారు';

  @override
  String get paperDutyInvigilate => 'మీరు ఇన్విజిలేట్ చేస్తారు';

  @override
  String get childExamsEmptyTitle => 'ఇంకా పరీక్షలు లేవు';

  @override
  String get childExamsEmptyMessage => 'పాఠశాల ఈ సంవత్సరానికి పరీక్ష చేర్చలేదు.';

  @override
  String get childExamFilter => 'పరీక్ష';

  @override
  String get childDatesheetNotOutTitle => 'డేట్‌షీట్ ఇంకా రాలేదు';

  @override
  String get childDatesheetNotOutMessage => 'పాఠశాల ప్రచురించినప్పుడు మీకు తెలియజేస్తాం.';

  @override
  String get childDatesheetNoPapersTitle => 'ఈ తరగతికి పేపర్లు లేవు';

  @override
  String get childDatesheetNoPapersMessage => 'డేట్‌షీట్ వచ్చింది, కానీ మీ బిడ్డ తరగతికి అందులో పేపర్ లేదు.';

  @override
  String datesheetDayDate(String day, String date) {
    return '$day, $date';
  }

  @override
  String datesheetDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పేపర్లు',
      one: '$count పేపర్',
    );
    return '$_temp0';
  }

  @override
  String get datesheetPublish => 'డేట్‌షీట్ ప్రచురించండి';

  @override
  String get datesheetPublishTitle => 'డేట్‌షీట్ ప్రచురించాలా?';

  @override
  String get datesheetPublishMessage =>
      'తల్లిదండ్రులకు, ఉపాధ్యాయులకు తెలియజేస్తాం, అప్పటి నుండి తల్లిదండ్రులు చదవగలరు. డేట్‌షీట్ ఒకసారే ప్రచురిస్తారు; తర్వాత పేపర్ మారితే దానంతట అదే వారికి తెలుస్తుంది.';

  @override
  String get paperAdd => 'పేపర్ జోడించండి';

  @override
  String get paperAddTitle => 'పేపర్ జోడించండి';

  @override
  String get paperEditTitle => 'పేపర్ మార్చండి';

  @override
  String get paperEdit => 'మార్చండి';

  @override
  String get paperRemove => 'తీసివేయండి';

  @override
  String paperRemoveTitle(String subject) {
    return '$subject పేపర్ తీసేయాలా?';
  }

  @override
  String get paperRemoveMessage =>
      'ఇది డేట్‌షీట్ నుండి తొలగుతుంది, దాని సెక్షన్, సమయం, గది మళ్ళీ ఖాళీ అవుతాయి. తనిఖీకి పంపిన లేదా సరిచూసిన మార్కులున్న పేపర్‌ను తీసేయలేరు.';

  @override
  String get paperRemoved => 'పేపర్ తీసేశారు';

  @override
  String get paperSaved => 'పేపర్ సేవ్ అయింది';

  @override
  String paperRoom(String room) {
    return 'గది: $room';
  }

  @override
  String paperMarks(int max, int passing) {
    return 'గరిష్ఠం $max, పాస్ మార్కులు $passing';
  }

  @override
  String paperTeacher(String name) {
    return 'సబ్జెక్టు ఉపాధ్యాయులు: $name';
  }

  @override
  String paperInvigilator(String name) {
    return 'ఇన్విజిలేటర్: $name';
  }

  @override
  String paperExamNote(String exam, String start, String end) {
    return '$exam $start నుండి $end వరకు జరుగుతుంది. పేపర్ ఈ రోజుల్లో ఒక రోజున ఉండాలి.';
  }

  @override
  String get paperSection => 'సెక్షన్';

  @override
  String get paperSubject => 'సబ్జెక్టు';

  @override
  String get paperFixedNote => 'సెక్షన్, సబ్జెక్టు మార్చలేరు. మార్చాలంటే పేపర్ తీసేసి మరొకటి జోడించండి.';

  @override
  String get paperDate => 'తేదీ';

  @override
  String get paperStart => 'మొదలు';

  @override
  String get paperEnd => 'ముగింపు';

  @override
  String get paperRoomLabel => 'గది (ఐచ్ఛికం)';

  @override
  String get paperMaxMarks => 'గరిష్ఠ మార్కులు';

  @override
  String get paperMaxMarksHelper => '1 నుండి 1,000 వరకు';

  @override
  String get paperPassingMarks => 'పాస్ మార్కులు';

  @override
  String get paperPassingMarksHelper => 'గరిష్ఠ మార్కుల కంటే ఎక్కువ కాకూడదు';

  @override
  String get paperTeacherLabel => 'సబ్జెక్టు ఉపాధ్యాయులు (ఐచ్ఛికం)';

  @override
  String get paperInvigilatorLabel => 'ఇన్విజిలేటర్ (ఐచ్ఛికం)';

  @override
  String get paperNone => 'ఎవరూ లేరు';

  @override
  String get paperSave => 'సేవ్ చేయండి';

  @override
  String get paperNoOptionsTitle => 'ఇంకా ఎంచుకోవడానికి ఏమీ లేదు';

  @override
  String get paperNoOptionsMessage =>
      'పేపర్‌కు సెక్షన్, సబ్జెక్టు కావాలి. ముందు ఈ సంస్థ తరగతులు, సెక్షన్లు, పాఠశాల సబ్జెక్టులు జోడించండి.';

  @override
  String get errorPaperDuplicate => 'ఈ పరీక్షలో ఈ సెక్షన్‌కు ఈ సబ్జెక్టు పేపర్ ఇప్పటికే ఉంది.';

  @override
  String get errorPaperOverlap =>
      'ఆ సమయంలో ఈ సెక్షన్‌కు మరో పేపర్ ఉంది. పేపర్లు ఒకదాని వెంట ఒకటి ఉండవచ్చు, కానీ కలవకూడదు.';

  @override
  String get errorPaperInvigilatorBusy => 'ఆ ఇన్విజిలేటర్ ఆ సమయంలో మరో పేపర్‌లో ఉన్నారు.';

  @override
  String get errorPaperRoomTaken => 'ఆ గది ఆ సమయంలో వాడుకలో ఉంది.';

  @override
  String get errorPaperHasMarks =>
      'ఈ పేపర్‌కు మార్కులు రాశారు. దాని తేదీ, గరిష్ఠ మార్కులు మార్చలేరు. తనిఖీకి పంపిన లేదా సరిచూసిన మార్కులున్న పేపర్‌ను తీసేయలేరు.';

  @override
  String get errorPaperStaffElsewhere => 'ఆ సిబ్బంది మరో సంస్థకు చెందినవారు.';

  @override
  String get errorPaperStaffBlocked => 'ఆ సిబ్బంది అనుమతి బ్లాక్ చేయబడింది.';

  @override
  String get errorPaperNotFound => 'ఈ పేపర్ కనబడలేదు. దీన్ని తీసేసి ఉండవచ్చు.';

  @override
  String get errorPaperMaxMarks => '1 నుండి 1,000 వరకు గరిష్ఠ మార్కులు రాయండి.';

  @override
  String get errorPaperPassingAboveMax => 'పాస్ మార్కులు గరిష్ఠ మార్కుల కంటే ఎక్కువ కాకూడదు.';

  @override
  String get errorPaperEndBeforeStart => 'ముగింపు సమయం ప్రారంభం తర్వాత ఉండాలి.';

  @override
  String get errorPaperDayOutside => 'పరీక్ష జరిగే ఒక రోజును ఎంచుకోండి.';

  @override
  String get errorDatesheetEmpty => 'డేట్‌షీట్ ప్రచురించే ముందు కనీసం ఒక పేపర్ జోడించండి.';

  @override
  String get errorDatesheetPublished => 'ఈ డేట్‌షీట్ ఇప్పటికే ప్రచురించబడింది.';

  @override
  String get gradeBandsTitle => 'గ్రేడ్ శ్రేణులు';

  @override
  String get gradeBandsDetail => 'శాతం ఆధారంగా రిపోర్ట్ కార్డులు ఇచ్చే గ్రేడ్‌లు';

  @override
  String get gradeBandsEmptyTitle => 'ఇంకా గ్రేడ్ శ్రేణులు లేవు';

  @override
  String get gradeBandsEmptyMessage => 'ఈ సంస్థ గ్రేడ్‌లు జోడించండి. కనీసం ఒకటి ఉండే వరకు ఫలితం ప్రచురించలేరు.';

  @override
  String get gradeBandsRule =>
      'ప్రతి శ్రేణికి ఒక శాతం పరిధి ఉంటుంది, రెండు చివరలూ అందులోకే వస్తాయి, ఏ రెండు శ్రేణులకూ ఒకే విలువ ఉండకూడదు. 81 నుండి 90.99, 91 నుండి 100 పక్కపక్కన ఉంటాయి; 81 నుండి 91, 91 నుండి 100 కలుస్తాయి.';

  @override
  String get gradeBandAdd => 'గ్రేడ్ శ్రేణి జోడించండి';

  @override
  String get gradeBandAddTitle => 'గ్రేడ్ శ్రేణి జోడించండి';

  @override
  String get gradeBandEditTitle => 'గ్రేడ్ శ్రేణి మార్చండి';

  @override
  String get gradeBandEdit => 'మార్చండి';

  @override
  String get gradeBandDeactivate => 'నిష్క్రియం చేయండి';

  @override
  String gradeBandDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get gradeBandDeactivateMessage =>
      'ఇది జాబితా నుండి తొలగుతుంది, దీని పేరు, పరిధి మళ్ళీ వాడవచ్చు. ఇప్పటికే ప్రచురించిన ఫలితాల గ్రేడ్ మారదు.';

  @override
  String get gradeBandDeactivated => 'గ్రేడ్ శ్రేణి నిష్క్రియం అయింది';

  @override
  String get gradeBandSaved => 'గ్రేడ్ శ్రేణి సేవ్ అయింది';

  @override
  String gradeBandRange(String min, String max) {
    return '$min% నుండి $max%';
  }

  @override
  String gradeBandPoint(String point) {
    return 'గ్రేడ్ పాయింట్ $point';
  }

  @override
  String get gradeBandName => 'గ్రేడ్';

  @override
  String get gradeBandNameHelper => 'ఉదాహరణకు A1';

  @override
  String get gradeBandMin => 'కనిష్ఠ శాతం';

  @override
  String get gradeBandRangeHelper => '0 నుండి 100';

  @override
  String get gradeBandMax => 'గరిష్ఠ శాతం';

  @override
  String get gradeBandPointLabel => 'గ్రేడ్ పాయింట్ (ఐచ్ఛికం)';

  @override
  String get gradeBandPointHelper => '0 నుండి 10';

  @override
  String get gradeBandDescription => 'వివరణ (ఐచ్ఛికం)';

  @override
  String get gradeBandDescriptionHelper => 'ఉదాహరణకు \"మంచిది\"';

  @override
  String get gradeBandSave => 'సేవ్ చేయండి';

  @override
  String get errorGradeBandDuplicate => 'ఈ సంస్థలో ఈ పేరుతో మరో గ్రేడ్ శ్రేణి ఉంది.';

  @override
  String get errorGradeBandOverlap =>
      'ఈ పరిధిలోని ఒక శాతం మరో గ్రేడ్ శ్రేణిలోనూ ఉంది. పరిధి రెండు చివరలూ శ్రేణిలోకే వస్తాయి.';

  @override
  String get errorGradeBandMinRange => '0 నుండి 100 మధ్య శాతం రాయండి.';

  @override
  String get errorGradeBandMaxRange => '0 నుండి 100 మధ్య శాతం రాయండి, అది కనిష్ఠం కంటే తక్కువ కాకూడదు.';

  @override
  String get errorGradeBandPointRange => '0 నుండి 10 మధ్య గ్రేడ్ పాయింట్ రాయండి.';

  @override
  String get errorGradeBandNotFound => 'ఈ గ్రేడ్ శ్రేణి కనబడలేదు. దీన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get errorNumberInvalid => 'సంఖ్య రాయండి, ఉదాహరణకు 90 లేదా 90.5.';

  @override
  String get timeSlotsTitle => 'పీరియడ్ సమయాలు';

  @override
  String get timeSlotsDetail => 'ప్రస్తుత విద్యా సంవత్సరానికి పాఠశాల రోజులోని పీరియడ్లు';

  @override
  String get timeSlotsEmptyTitle => 'ఇంకా పీరియడ్లు లేవు';

  @override
  String get timeSlotsEmptyMessage =>
      'పాఠశాల రోజులోని పీరియడ్లు, విరామాలు జోడించండి. తరగతి టైమ్‌టేబుల్ వాటి ఆధారంగా తయారవుతుంది.';

  @override
  String get timeSlotAdd => 'పీరియడ్ జోడించండి';

  @override
  String get timeSlotAddTitle => 'పీరియడ్ జోడించండి';

  @override
  String get timeSlotEditTitle => 'పీరియడ్ మార్చండి';

  @override
  String get timeSlotEdit => 'మార్చండి';

  @override
  String get timeSlotDeactivate => 'నిష్క్రియం చేయండి';

  @override
  String timeSlotDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get timeSlotDeactivateMessage =>
      'ఇది జాబితా నుండి తొలగుతుంది, దీని సంఖ్య, సమయాలు మళ్ళీ వాడవచ్చు. ఏదీ తొలగించబడదు.';

  @override
  String get timeSlotDeactivated => 'పీరియడ్ నిష్క్రియం అయింది';

  @override
  String get timeSlotSaved => 'పీరియడ్ సేవ్ అయింది';

  @override
  String timeSlotName(int number) {
    return 'పీరియడ్ $number';
  }

  @override
  String timeSlotTimes(String start, String end) {
    return '$start నుండి $end';
  }

  @override
  String get timeSlotBreakChip => 'విరామం';

  @override
  String get timeSlotNumber => 'పీరియడ్ సంఖ్య';

  @override
  String get timeSlotNumberHelper => '1 నుండి 30';

  @override
  String get timeSlotLabel => 'పేరు (ఐచ్ఛికం)';

  @override
  String get timeSlotLabelHelper => 'ఉదాహరణకు భోజనం';

  @override
  String get timeSlotStart => 'మొదలయ్యే సమయం';

  @override
  String get timeSlotEnd => 'ముగిసే సమయం';

  @override
  String get timeSlotBreak => 'ఇది విరామం';

  @override
  String get timeSlotBreakHelper => 'విరామంలో పాఠం ఉండదు. పీరియడ్ జోడించిన తర్వాత దీన్ని మార్చలేరు.';

  @override
  String get timeSlotSave => 'సేవ్ చేయండి';

  @override
  String get errorTimeSlotDuplicate => 'ఈ సంవత్సరంలో ఈ సంఖ్యతో మరో పీరియడ్ ఉంది.';

  @override
  String get errorTimeSlotOverlap =>
      'ఈ సమయాలు ఈ సంవత్సరంలోని మరో పీరియడ్‌తో కలుస్తున్నాయి. ఒక పీరియడ్ ముగిసే సమయానికే తదుపరిది మొదలు కావచ్చు.';

  @override
  String get errorTimeSlotInUse => 'ఈ పీరియడ్‌లో టైమ్‌టేబుల్ నమోదు ఉంది. ముందు దాన్ని టైమ్‌టేబుల్ నుండి తీసేయండి.';

  @override
  String get errorTimeSlotNotFound => 'ఈ పీరియడ్ కనబడలేదు. దీన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get timetableTitle => 'టైమ్‌టేబుల్';

  @override
  String get timetableEmptyTitle => 'ఇంకా టైమ్‌టేబుల్ లేదు';

  @override
  String get timetableEmptyMessage => 'ఈ వారానికి ఇంకా ఏ పాఠాలూ జోడించలేదు.';

  @override
  String timetableDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పీరియడ్లు',
      one: '$count పీరియడ్',
      zero: 'పీరియడ్లు లేవు',
    );
    return '$_temp0';
  }

  @override
  String get timetableDayEmpty => 'ఈ రోజుకు ఏమీ పెట్టలేదు.';

  @override
  String get timetableBreak => 'విరామం';

  @override
  String get errorTimetableNotAssigned => 'మీరు తరగతి ఉపాధ్యాయులుగా ఉన్న లేదా బోధించే సెక్షన్ టైమ్‌టేబుల్‌ను చూడవచ్చు.';

  @override
  String get errorTimetableNotFound => 'ఈ టైమ్‌టేబుల్ కనబడలేదు.';

  @override
  String get errorTimetableNoYear =>
      'ఇంకా ప్రస్తుత విద్యా సంవత్సరం ఏర్పాటు చేయలేదు, కాబట్టి చూపడానికి టైమ్‌టేబుల్ లేదు.';

  @override
  String get timetableEntryAdd => 'నమోదు జోడించండి';

  @override
  String get timetableEntryAddTitle => 'నమోదు జోడించండి';

  @override
  String get timetableEntryEditTitle => 'నమోదు మార్చండి';

  @override
  String get timetableEntryEdit => 'మార్చండి';

  @override
  String get timetableEntryDelete => 'తొలగించండి';

  @override
  String get timetableEntryDeleteTitle => 'ఈ నమోదును తొలగించాలా?';

  @override
  String get timetableEntryDeleteMessage =>
      'ఇది టైమ్‌టేబుల్ నుండి తొలగుతుంది, దీని పీరియడ్ సెక్షన్‌కు, ఉపాధ్యాయులకు మళ్ళీ ఖాళీ అవుతుంది.';

  @override
  String get timetableEntryDeleted => 'నమోదు తొలగించారు';

  @override
  String get timetableEntrySaved => 'నమోదు సేవ్ అయింది';

  @override
  String get timetableEntrySave => 'సేవ్ చేయండి';

  @override
  String get timetableEntryDay => 'రోజు';

  @override
  String get timetableEntryPeriod => 'పీరియడ్';

  @override
  String get timetableEntryBreak => 'ఇది విరామం';

  @override
  String get timetableEntryBreakHelper => 'విరామానికి సబ్జెక్టు, ఉపాధ్యాయులు ఉండరు.';

  @override
  String get timetableEntrySubject => 'సబ్జెక్టు';

  @override
  String get timetableEntryTeacher => 'ఉపాధ్యాయులు';

  @override
  String get timetableEntryNoPeriodsTitle => 'ఇంకా పీరియడ్లు లేవు';

  @override
  String get timetableEntryNoPeriodsMessage => 'ముందు \"పీరియడ్ సమయాలు\"లో పాఠశాల రోజు పీరియడ్లు జోడించండి.';

  @override
  String get errorTimetableSlotTaken => 'ఈ సెక్షన్‌కు ఆ రోజు ఆ పీరియడ్‌లో ఇప్పటికే నమోదు ఉంది.';

  @override
  String get errorTimetableTeacherBusy => 'ఆ ఉపాధ్యాయులకు ఆ రోజు ఆ పీరియడ్‌లో ఇప్పటికే పాఠం ఉంది.';

  @override
  String errorTimetableTeacherBusyIn(String section) {
    return 'ఆ ఉపాధ్యాయులు ఆ రోజు ఆ పీరియడ్‌లో ఇప్పటికే $sectionకు బోధిస్తున్నారు.';
  }

  @override
  String get errorTimetableInvalidSlot => 'ఆ పీరియడ్‌లో ఈ నమోదు పెట్టలేరు. విరామ పీరియడ్‌లో విరామం మాత్రమే పెట్టవచ్చు.';

  @override
  String get errorTimetableSubjectNotTaught =>
      'ఆ ఉపాధ్యాయులు ఈ సబ్జెక్టు బోధించరు. ముందు దాన్ని వారి సబ్జెక్టులకు జోడించండి.';

  @override
  String get errorTimetableTeacherElsewhere => 'ఆ ఉపాధ్యాయులు మరో సంస్థకు చెందినవారు.';

  @override
  String get errorTimetableTeacherBlocked => 'ఆ ఉపాధ్యాయుల అనుమతి బ్లాక్ చేయబడింది.';

  @override
  String get errorCurrentYearRequired =>
      'ఈ సంస్థకు ప్రస్తుత విద్యా సంవత్సరం లేదు. ముందు \"విద్యా సంవత్సరాలు\"లో ఒకదాన్ని ప్రస్తుతం చేయండి.';

  @override
  String get errorCurrentYearLocked =>
      'ప్రస్తుత సంవత్సరాన్ని నిష్క్రియం చేయలేరు. ముందు మరో సంవత్సరాన్ని ప్రస్తుతం చేయండి.';

  @override
  String get subjectsTitle => 'సబ్జెక్టులు';

  @override
  String get subjectsDetail => 'సొసైటీలోని ప్రతి సంస్థ బోధించే సబ్జెక్టులు';

  @override
  String get subjectsEmptyTitle => 'ఇంకా సబ్జెక్టులు లేవు';

  @override
  String get subjectsEmptyMessage => 'మీ సంస్థలు బోధించే సబ్జెక్టులు జోడించండి. ఇవి అన్ని సంస్థలకూ ఉమ్మడి.';

  @override
  String get subjectAdd => 'సబ్జెక్టు జోడించండి';

  @override
  String get subjectAddTitle => 'సబ్జెక్టు జోడించండి';

  @override
  String get subjectEditTitle => 'సబ్జెక్టు మార్చండి';

  @override
  String get subjectEdit => 'మార్చండి';

  @override
  String get subjectDeactivate => 'నిష్క్రియం చేయండి';

  @override
  String subjectDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get subjectDeactivateMessage =>
      'ఇది జాబితా నుండి తొలగుతుంది, దీని పేరు, కోడ్ మళ్ళీ వాడవచ్చు. ఏదీ తొలగించబడదు.';

  @override
  String subjectDeactivated(String name) {
    return '$name నిష్క్రియం అయింది';
  }

  @override
  String get subjectSaved => 'సబ్జెక్టు సేవ్ అయింది';

  @override
  String get subjectName => 'పేరు';

  @override
  String get subjectCode => 'కోడ్';

  @override
  String get subjectCodeHelper => 'ఐచ్ఛికం, MATH లాగా';

  @override
  String get subjectSave => 'సేవ్ చేయండి';

  @override
  String get errorSubjectDuplicate => 'ఈ పేరు లేదా కోడ్‌తో మరో సబ్జెక్టు ఉంది.';

  @override
  String get errorSubjectNameTaken => 'ఈ పేరుతో మరో సబ్జెక్టు ఉంది.';

  @override
  String get errorSubjectCodeTaken => 'ఈ కోడ్‌తో మరో సబ్జెక్టు ఉంది.';

  @override
  String get errorSubjectNotFound => 'ఈ సబ్జెక్టు కనబడలేదు. దీన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get classesTitle => 'తరగతులు';

  @override
  String get classesDetail => 'ప్రతి సంస్థ తరగతులు, వాటి సెక్షన్లు';

  @override
  String get classesEmptyTitle => 'ఇంకా తరగతులు లేవు';

  @override
  String get classesEmptyMessage => 'ఈ సంస్థ అందించే విభాగాల నుండి అది బోధించే తరగతులు జోడించండి.';

  @override
  String get classAdd => 'తరగతి జోడించండి';

  @override
  String get classAddSeveral => 'ఒకేసారి కొన్ని జోడించండి';

  @override
  String get classAddTitle => 'తరగతి జోడించండి';

  @override
  String get classEditTitle => 'తరగతి మార్చండి';

  @override
  String get classEdit => 'మార్చండి';

  @override
  String get classDeactivate => 'నిష్క్రియం చేయండి';

  @override
  String classDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get classDeactivateMessage => 'దీని సెక్షన్లు కూడా దీనితోపాటు నిష్క్రియం అవుతాయి. ఏదీ తొలగించబడదు.';

  @override
  String classDeactivated(String name) {
    return '$name నిష్క్రియం అయింది';
  }

  @override
  String get classSaved => 'తరగతి సేవ్ అయింది';

  @override
  String classesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count తరగతులు జోడించారు',
      one: '$count తరగతి జోడించారు',
    );
    return '$_temp0';
  }

  @override
  String classSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count సెక్షన్లు',
      one: '$count సెక్షన్',
      zero: 'సెక్షన్లు లేవు',
    );
    return '$_temp0';
  }

  @override
  String get classPredefined => 'తరగతి';

  @override
  String get classStream => 'స్ట్రీమ్';

  @override
  String get classStreamHelper => 'ఉదాహరణకు PCMC';

  @override
  String get classDisplayName => 'పేరు';

  @override
  String get classDisplayNameHint => 'తరగతి పేరు';

  @override
  String get classCode => 'కోడ్';

  @override
  String get classCodeHelper => 'ఐచ్ఛికం';

  @override
  String get classChooseOne => 'తరగతిని ఎంచుకోండి';

  @override
  String get classSave => 'సేవ్ చేయండి';

  @override
  String get classBulkTitle => 'ఒకేసారి కొన్ని తరగతులు జోడించండి';

  @override
  String get classBulkMessage =>
      'జోడించాల్సిన తరగతులకు టిక్ పెట్టండి. ప్రీ-యూనివర్సిటీ తరగతులకు స్ట్రీమ్‌లు ఉంటాయి, కాబట్టి వాటిని ఒక్కొక్కటిగా జోడించండి.';

  @override
  String get classBulkAlready => 'ఇప్పటికే ఉంది';

  @override
  String get classBulkNone => 'ఈ సంస్థ అందించే విభాగాల్లోని ప్రతి తరగతి ఇప్పటికే ఉంది, లేదా దానికి స్ట్రీమ్ కావాలి.';

  @override
  String classBulkAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count తరగతులు జోడించండి',
      one: '$count తరగతి జోడించండి',
      zero: 'తరగతులు జోడించండి',
    );
    return '$_temp0';
  }

  @override
  String get errorClassDuplicate => 'ఈ పేరు లేదా స్ట్రీమ్‌తో ఈ సంస్థలో ఇప్పటికే మరో తరగతి ఉంది.';

  @override
  String get errorClassNameTaken => 'ఈ సంస్థలో ఈ పేరుతో మరో తరగతి ఉంది.';

  @override
  String get errorClassTaken => 'ఈ తరగతి ఈ సంస్థకు ఇప్పటికే జోడించబడింది.';

  @override
  String get errorClassNotOffered => 'ఈ సంస్థ ఈ తరగతి విభాగాన్ని అందించదు. ముందు సంస్థలో ఆ విభాగానికి టిక్ పెట్టండి.';

  @override
  String get errorStreamNotAllowed => 'ప్రీ-యూనివర్సిటీ తరగతులకు మాత్రమే స్ట్రీమ్ ఉంటుంది.';

  @override
  String get errorClassHasStudents => 'ఈ తరగతిలో విద్యార్థులు ఉన్నారు. ముందు వారిని మార్చండి.';

  @override
  String classBulkItemRefused(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get errorClassNotFound => 'ఈ తరగతి కనబడలేదు. దీన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get errorSectionNotFound => 'ఈ సెక్షన్ కనబడలేదు. దీన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get classOpenSections => 'సెక్షన్లు';

  @override
  String get sectionsTitle => 'సెక్షన్లు';

  @override
  String get sectionsEmptyTitle => 'ఇంకా సెక్షన్లు లేవు';

  @override
  String sectionsEmptyMessage(String name) {
    return '$name సెక్షన్లు జోడించండి, ఉదాహరణకు A, B.';
  }

  @override
  String get sectionAdd => 'సెక్షన్ జోడించండి';

  @override
  String get sectionAddTitle => 'సెక్షన్ జోడించండి';

  @override
  String get sectionEditTitle => 'సెక్షన్ మార్చండి';

  @override
  String get sectionEdit => 'మార్చండి';

  @override
  String get sectionDeactivate => 'నిష్క్రియం చేయండి';

  @override
  String sectionDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get sectionDeactivateMessage => 'దీని పేరు మళ్ళీ వాడవచ్చు. ఏదీ తొలగించబడదు.';

  @override
  String sectionDeactivated(String name) {
    return '$name నిష్క్రియం అయింది';
  }

  @override
  String get sectionSaved => 'సెక్షన్ సేవ్ అయింది';

  @override
  String sectionCapacity(int count) {
    return 'సామర్థ్యం $count';
  }

  @override
  String get sectionNoCapacity => 'సామర్థ్యం నిర్ణయించలేదు';

  @override
  String sectionStudents(String count) {
    return 'విద్యార్థులు $count';
  }

  @override
  String get sectionPredefined => 'సెక్షన్';

  @override
  String get sectionDisplayName => 'పేరు';

  @override
  String get sectionDisplayNameHint => 'సెక్షన్ పేరు';

  @override
  String get sectionCapacityLabel => 'సామర్థ్యం';

  @override
  String get sectionCapacityHelper => 'ఐచ్ఛికం. ఇది హెచ్చరిక మాత్రమే, పరిమితి కాదు';

  @override
  String get sectionCapacityInvalid => '1 నుండి 32767 వరకు రాయండి.';

  @override
  String get sectionChooseOne => 'సెక్షన్ ఎంచుకోండి';

  @override
  String get sectionNoneLeft => 'ముందే ఉన్న ప్రతి సెక్షన్ ఈ తరగతికి ఇప్పటికే జోడించబడింది.';

  @override
  String get sectionSave => 'సేవ్ చేయండి';

  @override
  String get errorSectionDuplicate => 'ఈ తరగతిలో ఈ పేరుతో ఇప్పటికే మరో సెక్షన్ ఉంది.';

  @override
  String get errorSectionNameTaken => 'ఈ తరగతిలో ఈ పేరుతో మరో సెక్షన్ ఉంది.';

  @override
  String get errorSectionTaken => 'ఈ సెక్షన్ ఈ తరగతికి ఇప్పటికే జోడించబడింది.';

  @override
  String get errorSectionHasStudents => 'ఈ సెక్షన్‌లో విద్యార్థులు ఉన్నారు. ముందు వారిని మార్చండి.';

  @override
  String get errorYearNotFound => 'ఈ విద్యా సంవత్సరం కనబడలేదు. దీన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get errorInstitutionNotFound => 'ఈ సంస్థ కనబడలేదు. దీన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get boardCbse => 'CBSE';

  @override
  String get boardIcse => 'ICSE';

  @override
  String get boardState => 'స్టేట్ బోర్డు';

  @override
  String get boardIb => 'IB';

  @override
  String get boardIgcse => 'IGCSE';

  @override
  String get boardOther => 'ఇతరం';

  @override
  String get errorForbidden => 'మీకు దీనికి అనుమతి లేదు.';

  @override
  String get errorDueNotFound => 'ఈ బకాయి కనబడలేదు. ఇది మరో సొసైటీది కావచ్చు.';

  @override
  String get loading => 'లోడ్ అవుతోంది';

  @override
  String get filesAddPhoto => 'ఫోటో జోడించండి';

  @override
  String get filesChangePhoto => 'ఫోటో మార్చండి';

  @override
  String get filesRemovePhoto => 'ఫోటో తీసేయండి';

  @override
  String get filesPhotoSourceTitle => 'ఫోటో జోడించండి';

  @override
  String get filesTakePhoto => 'కెమెరాతో ఫోటో తీయండి';

  @override
  String get filesChooseFromGallery => 'గ్యాలరీ నుండి ఎంచుకోండి';

  @override
  String get filesUploadingPhoto => 'ఫోటో అప్‌లోడ్ అవుతోంది';

  @override
  String profilePhotoOf(String name) {
    return '$name ఫోటో';
  }

  @override
  String get profilePhotoOpen => 'ఫోటోను పూర్తి తెరపై చూడండి';

  @override
  String get photoViewerClose => 'ఫోటో మూసివేయండి';

  @override
  String get errorPhotoNotUsable => 'ఈ ఫోటోను వాడలేకపోయాం. వేరొకటి ఎంచుకోండి.';

  @override
  String get filesAddLogo => 'లోగో జోడించండి';

  @override
  String get filesChangeLogo => 'లోగో మార్చండి';

  @override
  String get filesRemoveLogo => 'లోగో తీసేయండి';

  @override
  String get filesUploadingLogo => 'లోగో అప్‌లోడ్ అవుతోంది';

  @override
  String logoOf(String name) {
    return '$name లోగో';
  }

  @override
  String get logoOpen => 'లోగోను పూర్తి తెరపై చూడండి';

  @override
  String get errorLogoNotUsable => 'ఈ బొమ్మను లోగోగా వాడలేకపోయాం. వేరొకటి ఎంచుకోండి.';

  @override
  String get homeSchoolLogo => 'పాఠశాల లోగో';

  @override
  String get institutionLogoHint => 'హోమ్ తెరపై, సంస్థ పేరు పక్కన కనబడుతుంది. చతురస్రాకార బొమ్మ బాగా కనబడుతుంది.';

  @override
  String get errorFileEmpty => 'ఈ ఫైల్ ఖాళీగా ఉంది. వేరొకటి ఎంచుకోండి.';

  @override
  String get errorFileTooLarge => 'ఈ ఫైల్ 5 MB కంటే పెద్దది. చిన్నది ఎంచుకోండి.';

  @override
  String get errorFileTypeNotAllowed => 'ఈ రకం ఫైల్‌ను ఇక్కడ వాడలేరు. వేరొకటి ఎంచుకోండి.';

  @override
  String get errorFileCheckFailed => 'ఫైల్ పాడైంది, లేదా అది చెప్పుకున్న రకం కాదు. మళ్ళీ ఎంచుకోండి.';

  @override
  String get errorFileNotArrived => 'ఫైల్ చేరలేదు. మళ్ళీ పంపండి.';

  @override
  String get errorFileRefused => 'ఫైల్ పంపలేకపోయాం. మళ్ళీ పంపండి.';

  @override
  String get errorFileSchoolNotFound => 'ఈ పాఠశాలకు మీరు ఫైల్‌లు జోడించలేరు.';

  @override
  String get errorFilePickCamera => 'కెమెరాను తెరవలేకపోయాం. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorFilePickGallery => 'మీ ఫోటోలను తెరవలేకపోయాం. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorCameraRefused => 'ఈ యాప్‌కు కెమెరా వాడే అనుమతి లేదు. సెట్టింగ్‌లలో అనుమతించి, మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorFilePickFiles => 'మీ ఫైల్‌లను తెరవలేకపోయాం. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorFileNotFound => 'ఈ ఫైల్ ఇక లేదు, లేదా మీరు దీన్ని తెరవలేరు.';

  @override
  String get errorFileNotReady => 'ఈ ఫైల్ ఇంకా సిద్ధమవుతోంది. కొన్ని సెకన్ల తర్వాత మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorFileLinkRefused => 'ఈ ఫైల్ లింక్ గడువు ముగిసింది. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorFileNoLongerAvailable => 'ఈ ఫైల్ ఇక అందుబాటులో లేదు. తాజాది చూడటానికి వెనక్కి వెళ్ళండి.';

  @override
  String get fileView => 'చూడండి';

  @override
  String get fileDownload => 'డౌన్‌లోడ్ చేయండి';

  @override
  String get fileViewerClose => 'మూసివేయండి';

  @override
  String get fileViewerNotShowable => 'ఈ ఫైల్‌ను ఇక్కడ చూపలేం';

  @override
  String get fileViewerNotShowableHint => 'మీ ఫోన్‌లోని మరో యాప్‌తో తెరవడానికి డౌన్‌లోడ్ చేయండి.';

  @override
  String staffDocumentViewLabel(String title) {
    return '$title చూడండి';
  }

  @override
  String staffDocumentDownloadLabel(String title) {
    return '$title డౌన్‌లోడ్ చేయండి';
  }

  @override
  String get staffTitle => 'ఉపాధ్యాయులు / సిబ్బంది';

  @override
  String get staffDetail => 'ప్రతి సంస్థ ఉపాధ్యాయులు, సిబ్బంది';

  @override
  String get staffSearchHint => 'పేరు లేదా ID వెతకండి';

  @override
  String get staffSearchClear => 'వెతుకులాట తీసేయండి';

  @override
  String get staffEmptyTitle => 'ఇంకా సిబ్బంది లేరు';

  @override
  String get staffEmptyMessage => 'ఈ సంస్థకు చేర్చిన ఉపాధ్యాయులు, సిబ్బంది ఇక్కడ కనబడతారు.';

  @override
  String staffNoMatchTitle(String query) {
    return '\"$query\"కు సరిపోయే సిబ్బంది లేరు';
  }

  @override
  String get staffNoMatchMessage => 'స్పెల్లింగ్ సరిచూడండి, లేదా ఉద్యోగి IDతో వెతకండి.';

  @override
  String get staffLoadMore => 'మరిన్ని చూపండి';

  @override
  String get staffBlocked => 'బ్లాక్ అయింది';

  @override
  String get staffDeactivate => 'నిష్క్రియం చేయండి';

  @override
  String staffDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get staffDeactivateMessage =>
      'వారు ఇక సిబ్బందిగా సైన్ ఇన్ చేయలేరు, వారికున్న అడ్మిన్ హక్కు తీసివేయబడుతుంది, వారి తరగతి, సబ్జెక్టు బాధ్యతలు ముగుస్తాయి. ఏదీ తొలగించబడదు.';

  @override
  String staffDeactivated(String name) {
    return '$name నిష్క్రియం అయ్యారు';
  }

  @override
  String get errorStaffNotFound => 'ఈ సిబ్బంది కనబడలేదు. వారిని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get errorCannotActOnSelf => 'మీ సొంత రికార్డుపై మీరు ఇది చేయలేరు.';

  @override
  String get staffProfileTitle => 'ఉపాధ్యాయుల ప్రొఫైల్';

  @override
  String get staffOwnTitle => 'నా వివరాలు';

  @override
  String get staffOwnDetail => 'మీ సిబ్బంది రికార్డు, పత్రాలు';

  @override
  String get personFormContact => 'సంప్రదింపు';

  @override
  String get staffSectionEmployment => 'ఉద్యోగం';

  @override
  String get staffSectionEducation => 'విద్యార్హత';

  @override
  String get staffSectionEmergency => 'అత్యవసర సంప్రదింపులు';

  @override
  String get staffEmployeeId => 'ఉద్యోగి ID';

  @override
  String get staffDesignation => 'హోదా';

  @override
  String get staffCategory => 'వర్గం';

  @override
  String get personGender => 'లింగం';

  @override
  String get genderMale => 'పురుషుడు';

  @override
  String get genderFemale => 'స్త్రీ';

  @override
  String get genderOther => 'ఇతరం';

  @override
  String get personDateOfBirth => 'పుట్టిన తేదీ';

  @override
  String get personBloodGroup => 'రక్త గ్రూపు';

  @override
  String get personNationality => 'జాతీయత';

  @override
  String get personMobile => 'మొబైల్';

  @override
  String get personAlternateNumber => 'ప్రత్యామ్నాయ నంబర్';

  @override
  String get staffAddress => 'చిరునామా';

  @override
  String get staffJoiningDate => 'చేరిన తేదీ';

  @override
  String get staffResignationDate => 'రాజీనామా తేదీ';

  @override
  String get staffEmploymentType => 'ఉద్యోగ రకం';

  @override
  String get employmentFullTime => 'పూర్తి సమయం';

  @override
  String get employmentPartTime => 'పార్ట్ టైమ్';

  @override
  String get employmentVisiting => 'విజిటింగ్';

  @override
  String get employmentContract => 'కాంట్రాక్ట్';

  @override
  String get staffPrimaryContact => 'ప్రధానం';

  @override
  String staffContactRelation(String name, String relation) {
    return '$name ($relation)';
  }

  @override
  String get staffAddTitle => 'సిబ్బందిని జోడించండి';

  @override
  String get staffEditTitle => 'సిబ్బంది వివరాలు మార్చండి';

  @override
  String get formSave => 'సేవ్ చేయండి';

  @override
  String get staffSaved => 'సిబ్బంది సేవ్ అయ్యారు';

  @override
  String get personFormPhoto => 'ఫోటో';

  @override
  String get personPhotoKept => 'ఒక ఫోటో సేవ్ అయి ఉంది. మార్చాలంటే వేరొకటి ఎంచుకోండి.';

  @override
  String get staffPhotoLabel => 'సిబ్బంది ఫోటో';

  @override
  String get personFormPersonal => 'వ్యక్తిగత వివరాలు';

  @override
  String get personFirstName => 'మొదటి పేరు';

  @override
  String get personLastName => 'ఇంటి పేరు';

  @override
  String get staffEmailAddHelper => 'ఈ ఇమెయిల్‌కు పంపే కోడ్‌తో వారు సైన్ ఇన్ చేస్తారు.';

  @override
  String get staffEmailEditHelper => 'లాగిన్ ఇమెయిల్‌ను ఇక్కడ మార్చలేరు.';

  @override
  String get personFormAddress => 'చిరునామా';

  @override
  String get staffFormEducation => 'విద్యార్హత';

  @override
  String get staffFormEmergency => 'అత్యవసర సంప్రదింపులు';

  @override
  String get choiceNone => 'ఎంచుకోలేదు';

  @override
  String get masterEntryKept => 'ఇక ఎంపికలో లేదు (ఉంచబడింది)';

  @override
  String get chooseDate => 'తేదీ ఎంచుకోండి';

  @override
  String clearDate(String label) {
    return '$label తీసేయండి';
  }

  @override
  String staffEducationRow(int number) {
    return 'విద్యార్హత $number';
  }

  @override
  String get staffEducationDegree => 'డిగ్రీ';

  @override
  String get staffEducationQualification => 'అర్హత';

  @override
  String get staffEducationSpecialization => 'స్పెషలైజేషన్';

  @override
  String get staffEducationSchool => 'పాఠశాల లేదా కళాశాల';

  @override
  String get staffEducationYear => 'ఉత్తీర్ణులైన సంవత్సరం';

  @override
  String get staffAddEducation => 'విద్యార్హత జోడించండి';

  @override
  String staffRemoveEducation(int number) {
    return 'విద్యార్హత $number తీసేయండి';
  }

  @override
  String staffContactRow(int number) {
    return 'సంప్రదింపు $number';
  }

  @override
  String get staffContactName => 'పేరు';

  @override
  String get staffContactRelationLabel => 'సంబంధం';

  @override
  String get staffAddContact => 'అత్యవసర సంప్రదింపు జోడించండి';

  @override
  String staffRemoveContact(int number) {
    return 'సంప్రదింపు $number తీసేయండి';
  }

  @override
  String get personUploadingWait => 'ఫోటో పంపడం పూర్తయ్యే వరకు ఆగండి.';

  @override
  String get staffTabPersonal => 'వ్యక్తిగతం';

  @override
  String get staffTabAccess => 'అనుమతి';

  @override
  String get staffTabSettings => 'సెట్టింగ్‌లు';

  @override
  String get staffAccessSubjects => 'వారు బోధించగల సబ్జెక్టులు';

  @override
  String get staffAccessSubjectsHelper => 'సెక్షన్‌లో వీటిని మాత్రమే వారికి కేటాయించవచ్చు.';

  @override
  String get staffAccessSubjectsEmpty => 'ఇంకా సబ్జెక్టులు లేవు. \"పాఠశాల సెటప్\"లోని \"సబ్జెక్టులు\"లో జోడించండి.';

  @override
  String get staffAccessInstitutions => 'ఇతర సంస్థలు';

  @override
  String get staffAccessInstitutionsHelper => 'తమ సంస్థతో పాటు వీటినీ వారు చూడగలరు. అక్కడ చూడటం మాత్రమే.';

  @override
  String get staffAccessInstitutionsEmpty => 'ఈ సొసైటీలో మరో సంస్థ లేదు.';

  @override
  String get staffAccessSaveSubjects => 'సబ్జెక్టులు సేవ్ చేయండి';

  @override
  String get staffAccessSaveInstitutions => 'సంస్థలు సేవ్ చేయండి';

  @override
  String get staffAccessSaved => 'అనుమతి సేవ్ అయింది';

  @override
  String get staffSettingsAccess => 'యాప్ అనుమతి';

  @override
  String get staffSettingsActive => 'వారు సిబ్బందిగా యాప్‌ను వాడగలరు.';

  @override
  String get staffSettingsBlockedMessage =>
      'వారు బ్లాక్ అయ్యారు. ఈ సొసైటీలో సిబ్బందిగా లేదా అడ్మిన్‌గా యాప్‌ను వాడలేరు.';

  @override
  String get staffBlockAction => 'అనుమతి బ్లాక్ చేయండి';

  @override
  String get staffUnblockAction => 'అనుమతి అన్‌బ్లాక్ చేయండి';

  @override
  String staffBlockTitle(String name) {
    return '$nameను బ్లాక్ చేయాలా?';
  }

  @override
  String get staffBlockMessage =>
      'వారు వెంటనే సైన్ అవుట్ అవుతారు, మీరు అన్‌బ్లాక్ చేసే వరకు ఈ సొసైటీలో సిబ్బందిగా లేదా అడ్మిన్‌గా యాప్‌ను వాడలేరు. వారి రికార్డు అలాగే ఉంటుంది.';

  @override
  String staffUnblockTitle(String name) {
    return '$nameను అన్‌బ్లాక్ చేయాలా?';
  }

  @override
  String get staffUnblockMessage => 'వారు మళ్ళీ సిబ్బందిగా యాప్‌ను వాడగలరు.';

  @override
  String staffBlockDone(String name) {
    return '$name బ్లాక్ అయ్యారు';
  }

  @override
  String staffUnblockDone(String name) {
    return '$name అన్‌బ్లాక్ అయ్యారు';
  }

  @override
  String get errorStaffAccessState => 'వారి అనుమతి ఇప్పటికే మీరు కోరినట్లే ఉంది. తెర ఇప్పుడు తాజాగా ఉంది.';

  @override
  String get errorStaffBlockForbidden => 'సంస్థ అడ్మిన్ అనుమతిని సొసైటీ యజమాని మాత్రమే మార్చగలరు.';

  @override
  String get errorSubjectAssigned =>
      'మీరు తీసేసిన ఒక సబ్జెక్టును బోధించే బాధ్యత వారికి ఉంది. ముందు ఆ బాధ్యతను ముగించండి.';

  @override
  String get errorAdminAccessHeld => 'మీరు తీసేసిన ఒక సంస్థలో వారు సంస్థ అడ్మిన్. ముందు ఆ అడ్మిన్ హక్కు తీసేయండి.';

  @override
  String get errorEmployeeIdTaken => 'ఈ సంస్థలో మరో సిబ్బందికి ఈ ఉద్యోగి ID ఉంది.';

  @override
  String get errorStaffDuplicate => 'ఈ వ్యక్తికి ఈ సొసైటీలో ఇప్పటికే సిబ్బంది రికార్డు ఉంది.';

  @override
  String get staffAdminTitle => 'అడ్మిన్ హక్కు';

  @override
  String get staffAdminHelper =>
      'అడ్మిన్ ఒక సంస్థను నడుపుతారు: దాని పాఠశాల సెటప్, సిబ్బంది, విద్యార్థులు. హక్కు ఇచ్చినప్పుడు వారికి ఇమెయిల్ ద్వారా తెలుస్తుంది.';

  @override
  String get staffAdminEmpty => 'అడ్మిన్ హక్కు ఇవ్వగల సంస్థలో వారు లేరు.';

  @override
  String get staffAdminIs => 'అడ్మిన్';

  @override
  String get staffAdminIsNot => 'ఇక్కడ అడ్మిన్ కాదు.';

  @override
  String get staffAdminGrantAction => 'అడ్మిన్ చేయండి';

  @override
  String get staffAdminRevokeAction => 'అడ్మిన్ హక్కు తీసేయండి';

  @override
  String staffAdminGrantTitle(String name, String institution) {
    return '$nameను $institution అడ్మిన్ చేయాలా?';
  }

  @override
  String get staffAdminGrantMessage => 'వారు ఈ సంస్థను నడపగలరు. వారికి ఇమెయిల్ ద్వారా తెలుస్తుంది.';

  @override
  String staffAdminRevokeTitle(String name, String institution) {
    return '$institutionలో $name అడ్మిన్ హక్కు తీసేయాలా?';
  }

  @override
  String get staffAdminRevokeMessage =>
      'ఈ సొసైటీ అడ్మిన్‌గా వారు వెంటనే సైన్ అవుట్ అవుతారు. వారి సిబ్బంది అనుమతి అలాగే ఉంటుంది.';

  @override
  String staffAdminGranted(String name, String institution) {
    return '$name ఇప్పుడు $institution అడ్మిన్';
  }

  @override
  String staffAdminRevoked(String name, String institution) {
    return '$name ఇక $institution అడ్మిన్ కాదు';
  }

  @override
  String get errorAdminAlready => 'వారు ఇప్పటికే ఈ సంస్థ అడ్మిన్. తెర ఇప్పుడు తాజాగా ఉంది.';

  @override
  String get errorAdminStaffBlocked =>
      'వారు బ్లాక్ అయ్యారు. అడ్మిన్ హక్కు ఇచ్చే ముందు \"సెట్టింగ్‌లు\"లో వారిని అన్‌బ్లాక్ చేయండి.';

  @override
  String get errorAdminNotAtInstitution => 'వారు ఈ సంస్థలో లేరు. ముందు \"ఇతర సంస్థలు\"లో దీన్ని జోడించి సేవ్ చేయండి.';

  @override
  String get errorAdminNotHeld => 'వారికి ఇక్కడ ఇక అడ్మిన్ హక్కు లేదు. తెర ఇప్పుడు తాజాగా ఉంది.';

  @override
  String get errorAdminAccountState => 'వారి ఖాతా ప్రస్తుతం ఈ పాత్రను పొందలేదు.';

  @override
  String get staffClassTeacherTitle => 'తరగతి ఉపాధ్యాయులు';

  @override
  String get staffClassTeacherHelper =>
      'ఒక విద్యా సంవత్సరంలో వారు తరగతి ఉపాధ్యాయులుగా ఉండే సెక్షన్. ఒక సెక్షన్‌కు ఒక తరగతి ఉపాధ్యాయులు ఉంటారు, ఒక ఉపాధ్యాయులు ఒక సెక్షన్‌కే తరగతి ఉపాధ్యాయులుగా ఉంటారు.';

  @override
  String get staffClassTeacherYear => 'విద్యా సంవత్సరం';

  @override
  String get staffClassTeacherSection => 'సెక్షన్';

  @override
  String get staffClassTeacherNone => 'ఏ సెక్షనూ లేదు';

  @override
  String get staffClassTeacherNoYears => 'ముందు \"పాఠశాల సెటప్\"లో విద్యా సంవత్సరం జోడించండి.';

  @override
  String get staffClassTeacherSave => 'తరగతి ఉపాధ్యాయులను సేవ్ చేయండి';

  @override
  String get staffClassTeacherSaved => 'తరగతి ఉపాధ్యాయులు సేవ్ అయ్యారు';

  @override
  String get errorClassTeacherTaken => 'ఈ సంవత్సరం ఈ సెక్షన్‌కు మరొకరు ఇప్పటికే తరగతి ఉపాధ్యాయులుగా ఉన్నారు.';

  @override
  String get errorClassTeacherNotFound => 'సిబ్బంది, సంవత్సరం లేదా సెక్షన్ కనబడలేదు. దాన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get errorStaffBlocked => 'వారు బ్లాక్ అయ్యారు. ముందు \"సెట్టింగ్‌లు\"లో వారిని అన్‌బ్లాక్ చేయండి.';

  @override
  String get staffTeachingTitle => 'బోధన';

  @override
  String get staffTeachingHelper =>
      'ఒక విద్యా సంవత్సరంలో ప్రతి సెక్షన్‌లో వారు బోధించే సబ్జెక్టులు. పై జాబితాలోని సబ్జెక్టు మాత్రమే వారికి ఇవ్వవచ్చు.';

  @override
  String get staffTeachingYear => 'విద్యా సంవత్సరం';

  @override
  String get staffTeachingNoYears => 'ముందు \"పాఠశాల సెటప్\"లో విద్యా సంవత్సరం జోడించండి.';

  @override
  String get staffTeachingNone => 'ఈ సంవత్సరం వారు ఏ సెక్షన్‌లోనూ బోధించరు.';

  @override
  String get staffTeachingNoSubjects => 'పైన వారి జాబితాకు సబ్జెక్టులు జోడించి సేవ్ చేసి, తర్వాత సెక్షన్ ఇవ్వండి.';

  @override
  String get staffTeachingNoSections => 'ముందు \"పాఠశాల సెటప్\"లో సెక్షన్ ఉన్న తరగతి జోడించండి.';

  @override
  String get staffTeachingChoose => 'ఎంచుకోండి';

  @override
  String get staffTeachingSection => 'సెక్షన్';

  @override
  String get staffTeachingSubject => 'సబ్జెక్టు';

  @override
  String get staffTeachingAssign => 'కేటాయించండి';

  @override
  String get staffTeachingEnd => 'ముగించండి';

  @override
  String staffTeachingEndTitle(String subject, String section) {
    return '$sectionలో $subject బాధ్యత ముగించాలా?';
  }

  @override
  String get staffTeachingEndMessage => 'వారు ఇక దీన్ని బోధించరు. రికార్డు చరిత్రగా ఉంటుంది.';

  @override
  String get staffTeachingEndAction => 'బాధ్యత ముగించండి';

  @override
  String staffTeachingAssigned(String subject, String section) {
    return '$sectionలో $subject కేటాయించారు';
  }

  @override
  String staffTeachingEnded(String subject, String section) {
    return '$sectionలో $subject బాధ్యత ముగిసింది';
  }

  @override
  String get errorTeachingDuplicate => 'ఈ సంవత్సరం ఈ సెక్షన్‌లో వారు ఇప్పటికే ఈ సబ్జెక్టు బోధిస్తున్నారు.';

  @override
  String get errorSubjectNotTaught => 'ఈ సబ్జెక్టు వారి జాబితాలో లేదు. ముందు వారి సబ్జెక్టులకు జోడించి సేవ్ చేయండి.';

  @override
  String get errorTeachingNotFound =>
      'బాధ్యత, సెక్షన్ లేదా సబ్జెక్టు కనబడలేదు. దాన్ని ముగించి లేదా నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get identityTitle => 'గుర్తింపు';

  @override
  String get aadhaar => 'ఆధార్ నంబర్';

  @override
  String get aadhaarNotSet => 'నమోదు చేయలేదు';

  @override
  String get aadhaarShow => 'పూర్తి నంబర్ చూపండి';

  @override
  String get aadhaarSet => 'నంబర్ నమోదు చేయండి';

  @override
  String get aadhaarChange => 'నంబర్ మార్చండి';

  @override
  String get aadhaarClear => 'నంబర్ తీసేయండి';

  @override
  String get aadhaarSetHelper => 'పన్నెండు అంకెలు, మొదటిది 2 నుండి 9. దీన్ని భద్రంగా ఉంచి, దాచి చూపిస్తాం.';

  @override
  String get aadhaarInvalid => 'పన్నెండు అంకెలు సరిచూడండి.';

  @override
  String get aadhaarSave => 'నంబర్ సేవ్ చేయండి';

  @override
  String get aadhaarSaved => 'ఆధార్ నంబర్ సేవ్ అయింది';

  @override
  String get aadhaarSavedElsewhere => 'ఆధార్ నంబర్ సేవ్ అయింది. సొసైటీలోని మరో సంస్థలోనూ ఈ నంబర్ ఉంది.';

  @override
  String get aadhaarCleared => 'ఆధార్ నంబర్ తీసేశారు';

  @override
  String aadhaarClearTitle(String name) {
    return '$name ఆధార్ నంబర్ తీసేయాలా?';
  }

  @override
  String get aadhaarClearMessage => 'నంబర్ తొలగుతుంది. తర్వాత మళ్ళీ నమోదు చేయవచ్చు.';

  @override
  String get aadhaarRevealTitle => 'ఆధార్ నంబర్ చూపండి';

  @override
  String get aadhaarReason => 'కారణం (కనీసం 10 అక్షరాలు)';

  @override
  String get aadhaarReasonHelper => 'ఇది మీ పేరుతో ఆడిట్ లాగ్‌లో ఉంటుంది.';

  @override
  String get aadhaarReasonShort => 'కనీసం 10 అక్షరాలు.';

  @override
  String get aadhaarRevealAction => 'నంబర్ చూపండి';

  @override
  String get aadhaarRevealed => 'మీరు మూసినప్పుడు ఇది మళ్ళీ దాగిపోతుంది.';

  @override
  String get aadhaarDone => 'పూర్తయింది';

  @override
  String get errorAadhaarInvalid => 'ఇది సరైన ఆధార్ నంబర్ కాదు. పన్నెండు అంకెలు సరిచూడండి.';

  @override
  String get errorAadhaarExists => 'ఈ ఆధార్ నంబర్ ఈ సొసైటీలో మరొకరికి ఇప్పటికే నమోదై ఉంది.';

  @override
  String get errorAadhaarNotSet => 'వారికి ఆధార్ నంబర్ నమోదు చేయలేదు.';

  @override
  String get errorRevealLimit => 'ఈ రోజు పది సార్లు చూపించే పరిమితి అయిపోయింది. రేపు మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorRoleConflict => 'ఈ ఇమెయిల్ ఒక ప్లాట్‌ఫారమ్ ఖాతాది, అది సిబ్బంది ఖాతా కూడా కాలేదు.';

  @override
  String get filesChooseDocument => 'ఫైల్ ఎంచుకోండి';

  @override
  String get filesChooseCsv => 'CSV ఫైల్ ఎంచుకోండి';

  @override
  String get filesChangeDocument => 'ఫైల్ మార్చండి';

  @override
  String get filesRemoveDocument => 'ఫైల్ తీసేయండి';

  @override
  String get filesUploadingDocument => 'ఫైల్ అప్‌లోడ్ అవుతోంది';

  @override
  String get filesDocumentHint => 'PDF, JPG, PNG లేదా WebP, 5 MB వరకు.';

  @override
  String get filesCsvHint => 'CSV ఫైల్, 5 MB వరకు.';

  @override
  String get staffTabDocuments => 'పత్రాలు';

  @override
  String get staffDocumentsHelper => 'నియామక పత్రాలు, సర్టిఫికెట్లు, ఈ రికార్డుతో ఉంచే ఇతర ఫైల్‌లు.';

  @override
  String get staffDocumentsNone => 'ఇంకా పత్రాలు లేవు.';

  @override
  String get staffDocumentAddTitle => 'పత్రం జోడించండి';

  @override
  String get staffDocumentTitle => 'శీర్షిక';

  @override
  String get staffDocumentAttach => 'పత్రం జోడించండి';

  @override
  String staffDocumentAdded(String title) {
    return '$title జోడించారు';
  }

  @override
  String filesNameAndSize(String name, String size) {
    return '$name · $size';
  }

  @override
  String staffDocumentOn(String date) {
    return '$dateన జోడించారు';
  }

  @override
  String get staffDocumentRemove => 'తీసివేయండి';

  @override
  String staffDocumentRemoveTitle(String title) {
    return '$titleను తీసేయాలా?';
  }

  @override
  String get staffDocumentRemoveMessage =>
      'ఇది ఇప్పుడే ఈ రికార్డు నుండి తొలగుతుంది. ఫైల్ 30 రోజుల తర్వాత తొలగించబడుతుంది.';

  @override
  String staffDocumentRemoved(String title) {
    return '$title తీసేశారు';
  }

  @override
  String get errorDocumentDuplicate => 'ఈ ఫైల్ ఇప్పటికే జతచేయబడింది.';

  @override
  String get errorDocumentInvalid => 'ఈ ఫైల్‌ను జతచేయలేరు. తీసేసి మళ్ళీ ఎంచుకోండి.';

  @override
  String get errorDocumentNotFound => 'పత్రం, ఫైల్ లేదా సిబ్బంది కనబడలేదు. దాన్ని తీసేసి ఉండవచ్చు.';

  @override
  String get errorDocumentOpen => 'ఈ ఫోన్ ఆ ఫైల్‌ను తెరవలేకపోయింది.';

  @override
  String get classroomTitle => 'నా విద్యార్థులు';

  @override
  String get classroomDetail => 'మీరు తరగతి ఉపాధ్యాయులుగా ఉన్న లేదా బోధించే సెక్షన్ల విద్యార్థులు';

  @override
  String get classroomSearchHint => 'పేరు లేదా రోల్ నంబర్ వెతకండి';

  @override
  String get classroomEmptyTitle => 'మీ సెక్షన్లలో ఇంకా విద్యార్థులు లేరు';

  @override
  String get classroomEmptyMessage =>
      'ఈ సంవత్సరం మీరు తరగతి ఉపాధ్యాయులుగా ఉన్న లేదా బోధించే సెక్షన్ల విద్యార్థులు ఇక్కడ కనబడతారు.';

  @override
  String get classroomNoMatchMessage => 'స్పెల్లింగ్ సరిచూడండి, లేదా రోల్ నంబర్‌తో వెతకండి.';

  @override
  String get studentsTitle => 'విద్యార్థులు';

  @override
  String get studentsDetail => 'ప్రతి సంస్థ విద్యార్థులు';

  @override
  String get studentsSearchHint => 'పేరు లేదా ID వెతకండి';

  @override
  String get studentsSearchClear => 'వెతుకులాట తీసేయండి';

  @override
  String get studentsEmptyTitle => 'ఇంకా విద్యార్థులు లేరు';

  @override
  String get studentsEmptyMessage => 'ఈ సంస్థకు చేర్చిన విద్యార్థులు ఇక్కడ కనబడతారు.';

  @override
  String studentsNoMatchTitle(String query) {
    return '\"$query\"కు సరిపోయే విద్యార్థులు లేరు';
  }

  @override
  String get studentsNoMatchMessage => 'స్పెల్లింగ్ సరిచూడండి, లేదా ప్రవేశ ID లేదా రోల్ నంబర్‌తో వెతకండి.';

  @override
  String get studentsNoFilterMatchTitle => 'ఈ ఎంపికలో విద్యార్థులు లేరు';

  @override
  String get studentsNoFilterMatchMessage =>
      'వేరే సంవత్సరం, తరగతి లేదా సెక్షన్ ప్రయత్నించండి, లేదా ఫిల్టర్‌లు తీసేయండి.';

  @override
  String get studentsLoadMore => 'మరిన్ని చూపండి';

  @override
  String get studentsBlocked => 'బ్లాక్ అయింది';

  @override
  String studentsRoll(String roll) {
    return 'రోల్ $roll';
  }

  @override
  String studentsAdmissionId(String id) {
    return 'ID $id';
  }

  @override
  String get studentsFilterYear => 'సంవత్సరం';

  @override
  String get studentsFilterClass => 'తరగతి';

  @override
  String get studentsFilterSection => 'సెక్షన్';

  @override
  String get studentsFilterAny => 'ఏదైనా';

  @override
  String get studentsFiltersClear => 'ఫిల్టర్‌లు తీసేయండి';

  @override
  String get studentsFilterHint => 'ఎంపికలు తెరుస్తుంది';

  @override
  String get studentsDeactivate => 'నిష్క్రియం చేయండి';

  @override
  String studentsDeactivateTitle(String name) {
    return '$nameను నిష్క్రియం చేయాలా?';
  }

  @override
  String get studentsDeactivateMessage =>
      'వారి సంరక్షకులకు ఈ బిడ్డపై అనుమతి పోతుంది, తరగతిలో స్థానం ఈ రోజుతో ముగుస్తుంది. ఏదీ తొలగించబడదు. ఎందుకు నిష్క్రియం చేస్తున్నారు?';

  @override
  String get studentsReasonLeft => 'సంస్థను విడిచి వెళ్ళారు';

  @override
  String get studentsReasonMistake => 'పొరపాటున చేర్చారు';

  @override
  String get studentsReasonOther => 'వేరే కారణం';

  @override
  String studentsDeactivated(String name) {
    return '$name నిష్క్రియం అయ్యారు';
  }

  @override
  String get errorStudentNotFound => 'ఈ విద్యార్థి కనబడలేదు. వారిని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get errorStudentProfileNotFound => 'ఈ విద్యార్థి కనబడలేదు.';

  @override
  String get studentsAddTitle => 'విద్యార్థిని జోడించండి';

  @override
  String get studentConvertTitle => 'విద్యార్థిగా మార్చండి';

  @override
  String get studentFromEnquiryNote =>
      'విచారణ నుండి నింపబడింది. వివరాలు సరిచూసి, లేని తల్లిదండ్రుల నంబర్లు జోడించి, సెక్షన్, రోల్ నంబర్ ఎంచుకోండి.';

  @override
  String get studentPhotoLabel => 'విద్యార్థి ఫోటో';

  @override
  String get studentFormAdmission => 'ప్రవేశం';

  @override
  String get studentAdmissionNo => 'ప్రవేశ ID';

  @override
  String get studentAdmissionDate => 'ప్రవేశ తేదీ';

  @override
  String get studentAdmissionDateHelper => 'తరగతిలో స్థానం మొదలయ్యే రోజు. ఖాళీగా వదిలితే ఈ రోజు.';

  @override
  String get studentContactEmail => 'విద్యార్థి ఇమెయిల్';

  @override
  String get studentContactEmailHelper => 'ఇది లాగిన్ కాదు. సంరక్షకులు తమ సొంత ఇమెయిల్‌తో సైన్ ఇన్ చేస్తారు.';

  @override
  String get studentFormPlacement => 'తరగతి, సెక్షన్';

  @override
  String get studentYear => 'విద్యా సంవత్సరం';

  @override
  String get studentClass => 'తరగతి';

  @override
  String get studentSection => 'సెక్షన్';

  @override
  String get studentRollNumber => 'రోల్ నంబర్';

  @override
  String get studentFormGuardians => 'తల్లిదండ్రులు, సంరక్షకులు';

  @override
  String get studentFormGuardiansHelper => 'ఒకటి నుండి ఐదుగురిని జోడించండి. సరిగ్గా ఒకరు ప్రధాన సంరక్షకులు.';

  @override
  String studentGuardianRow(int number) {
    return 'సంరక్షకులు $number';
  }

  @override
  String studentRemoveGuardian(int number) {
    return 'సంరక్షకులు $numberను తీసేయండి';
  }

  @override
  String get studentGuardianRelation => 'సంబంధం';

  @override
  String get relationFather => 'తండ్రి';

  @override
  String get relationMother => 'తల్లి';

  @override
  String get relationGuardian => 'సంరక్షకులు';

  @override
  String get relationGrandparent => 'తాత లేదా అవ్వ';

  @override
  String get relationSibling => 'తోబుట్టువు';

  @override
  String get relationOther => 'ఇతరం';

  @override
  String get studentGuardianEmail => 'ఇమెయిల్';

  @override
  String get studentGuardianEmailHelper => 'ఇది వారి లాగిన్. ఇప్పటికే ఖాతా ఉన్న తల్లిదండ్రులను ఈ ఇమెయిల్‌తో కలుపుతాం.';

  @override
  String get studentGuardianOccupation => 'వృత్తి';

  @override
  String get studentGuardianPrimary => 'ప్రధాన సంరక్షకులు';

  @override
  String get studentGuardianEmergency => 'అత్యవసర సంప్రదింపు';

  @override
  String get studentAddGuardian => 'సంరక్షకులను జోడించండి';

  @override
  String get guardianEditTitle => 'సంరక్షకుల వివరాలు మార్చండి';

  @override
  String get guardianEdit => 'మార్చండి';

  @override
  String get guardianRemove => 'తీసివేయండి';

  @override
  String get guardianNoLogin => 'ఇంకా ఇమెయిల్ లేదు, కాబట్టి వారు యాప్‌లో సైన్ ఇన్ చేయలేరు.';

  @override
  String get guardianKeepPrimary => 'ప్రధాన సంరక్షకులను తీసివేయాలంటే, ముందుగా మరొక సంరక్షకులను ప్రధానంగా చేయండి.';

  @override
  String guardianRemoveTitle(String name) {
    return '$nameను తీసివేయాలా?';
  }

  @override
  String get guardianRemoveMessage => 'వారు ఇకపై ఈ విద్యార్థి సంరక్షకులు కారు, యాప్‌లో ఈ విద్యార్థిని చూడలేరు.';

  @override
  String guardianRemoved(String name) {
    return '$nameను తీసివేశారు';
  }

  @override
  String guardianAdded(String name) {
    return '$nameను జోడించారు';
  }

  @override
  String get guardianLoginChangeTitle => 'వారి లాగిన్ ఇమెయిల్ మార్చాలా?';

  @override
  String guardianLoginChangeMessage(String email) {
    return 'ఇకపై ఈ విద్యార్థి కోసం వారు $emailతో సైన్ ఇన్ చేస్తారు. పాత చిరునామాతో కుదరదు, దానికి ఇమెయిల్ ద్వారా తెలియజేస్తాం.';
  }

  @override
  String get guardianLoginChangeConfirm => 'ఇమెయిల్ మార్చండి';

  @override
  String get guardianLoginRemoveTitle => 'వారి లాగిన్ తీసివేయాలా?';

  @override
  String get guardianLoginRemoveMessage =>
      'వారు ఇకపై ఈ విద్యార్థి కోసం సైన్ ఇన్ చేయలేరు. వారి చిరునామాకు ఇమెయిల్ ద్వారా తెలియజేస్తాం.';

  @override
  String get guardianLoginRemoveConfirm => 'లాగిన్ తీసివేయండి';

  @override
  String get errorGuardianAlready => 'ఈ వ్యక్తి ఇప్పటికే ఈ విద్యార్థి సంరక్షకులుగా ఉన్నారు.';

  @override
  String get errorGuardianLimit => 'ఒక విద్యార్థికి గరిష్ఠంగా ఐదుగురు సంరక్షకులు ఉండవచ్చు.';

  @override
  String get errorGuardianIsPrimary => 'వీరు ప్రధాన సంరక్షకులు. ముందుగా మరొక సంరక్షకులను ప్రధానంగా చేయండి.';

  @override
  String get errorGuardianLast => 'విద్యార్థికి కనీసం ఒక సంరక్షకులు ఉండాలి.';

  @override
  String get errorGuardianBlocked => 'ఈ ఇమెయిల్ బ్లాక్ అయిన ఖాతాది, కాబట్టి తల్లిదండ్రుల లాగిన్ కాలేదు.';

  @override
  String get errorGuardianInactive => 'ఈ ఇమెయిల్ క్రియారహిత ఖాతాది, కాబట్టి తల్లిదండ్రుల లాగిన్ కాలేదు.';

  @override
  String get errorGuardianEmailInUse => 'ఈ ఇమెయిల్‌ను ఇప్పుడే వేరొకరు తీసుకున్నారు. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorGuardianNotFound => 'ఈ సంరక్షకులు లేదా విద్యార్థి ఇకపై అందుబాటులో లేరు.';

  @override
  String get studentFormIdentity => 'గుర్తింపు';

  @override
  String get studentAadhaar => 'ఆధార్ నంబర్';

  @override
  String get studentAadhaarHelper => 'ఐచ్ఛికం. పన్నెండు అంకెలు, ఎన్‌క్రిప్ట్ చేసి ఉంచుతాం.';

  @override
  String get studentBirthCertificate => 'జనన ధృవీకరణ పత్రం నంబర్';

  @override
  String get studentCertificateSet => 'నంబర్ నమోదు చేయండి';

  @override
  String get studentCertificateChange => 'నంబర్ మార్చండి';

  @override
  String get studentCertificateClear => 'నంబర్ తీసేయండి';

  @override
  String get studentCertificateRequired => 'ధృవీకరణ పత్రంపై ఉన్నట్లే నంబర్ రాయండి.';

  @override
  String get studentCertificateSaved => 'జనన ధృవీకరణ పత్రం నంబర్ సేవ్ అయింది';

  @override
  String get studentCertificateCleared => 'జనన ధృవీకరణ పత్రం నంబర్ తీసేశారు';

  @override
  String studentCertificateClearTitle(String name) {
    return '$name జనన ధృవీకరణ పత్రం నంబర్ తీసేయాలా?';
  }

  @override
  String get studentCertificateClearMessage => 'నంబర్ తొలగుతుంది. తర్వాత మళ్ళీ నమోదు చేయవచ్చు.';

  @override
  String get studentAccessTitle => 'తల్లిదండ్రుల అనుమతి';

  @override
  String get studentManageTitle => 'విద్యార్థి నిర్వహణ';

  @override
  String get studentAccessActive => 'తల్లిదండ్రులు, సంరక్షకులు ఈ బిడ్డను చూడగలరు.';

  @override
  String get studentAccessBlockedMessage =>
      'తల్లిదండ్రుల అనుమతి బ్లాక్ చేయబడింది. తల్లిదండ్రులు, సంరక్షకులు ఈ బిడ్డను చూడలేరు. వారి ఇతర పిల్లలపై ప్రభావం లేదు.';

  @override
  String get studentBlockAction => 'తల్లిదండ్రుల అనుమతి బ్లాక్ చేయండి';

  @override
  String get studentUnblockAction => 'తల్లిదండ్రుల అనుమతి తిరిగి ఇవ్వండి';

  @override
  String studentBlockTitle(String name) {
    return '$nameపై తల్లిదండ్రుల అనుమతి బ్లాక్ చేయాలా?';
  }

  @override
  String get studentBlockMessage =>
      'మీరు అనుమతి తిరిగి ఇచ్చే వరకు తల్లిదండ్రులు, సంరక్షకులు ఈ బిడ్డను చూడలేరు. వారి ఇతర పిల్లలు, వారి ఖాతాలపై ప్రభావం లేదు.';

  @override
  String studentUnblockTitle(String name) {
    return '$nameపై తల్లిదండ్రుల అనుమతి తిరిగి ఇవ్వాలా?';
  }

  @override
  String get studentUnblockMessage => 'తల్లిదండ్రులు, సంరక్షకులు ఈ బిడ్డను మళ్ళీ చూడగలరు.';

  @override
  String studentBlockDone(String name) {
    return '$nameపై తల్లిదండ్రుల అనుమతి బ్లాక్ అయింది';
  }

  @override
  String studentUnblockDone(String name) {
    return '$nameపై తల్లిదండ్రుల అనుమతి తిరిగి ఇచ్చారు';
  }

  @override
  String get errorStudentAccessState =>
      'ఈ బిడ్డపై తల్లిదండ్రుల అనుమతిని మరొకరు ఇప్పటికే మార్చారు. తెర ఇప్పుడు ఉన్న స్థితిని చూపిస్తోంది.';

  @override
  String get studentEditTitle => 'విద్యార్థి వివరాలు మార్చండి';

  @override
  String studentSaved(String name) {
    return '$name సేవ్ అయ్యారు';
  }

  @override
  String studentAdded(String name) {
    return '$name చేర్చబడ్డారు';
  }

  @override
  String get studentWarnOverCapacity => 'సెక్షన్ ఇప్పుడు సామర్థ్యాన్ని మించింది.';

  @override
  String get studentWarnAadhaarElsewhere => 'సొసైటీలోని మరో సంస్థలో ఈ ఆధార్ నంబర్ ఉంది.';

  @override
  String get studentFormNoPlacesTitle => 'ముందు తరగతి ఏర్పాటు చేయండి';

  @override
  String get studentFormNoPlacesMessage => 'విద్యార్థులను జోడించే ముందు విద్యా సంవత్సరం, తరగతి, సెక్షన్ జోడించండి.';

  @override
  String get errorStudentFormNotFound =>
      'సంస్థ, సంవత్సరం, తరగతి, సెక్షన్ లేదా ఫోటో కనబడలేదు. దాన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get errorAdmissionNoTaken => 'ఈ సంస్థలో మరో విద్యార్థికి ఈ ప్రవేశ ID ఉంది.';

  @override
  String get errorRollNumberTaken => 'ఈ సెక్షన్‌లో మరో విద్యార్థికి ఈ రోల్ నంబర్ ఉంది.';

  @override
  String get errorAadhaarDuplicateInInstitution => 'ఈ సంస్థలోని ఒక విద్యార్థికి ఈ ఆధార్ నంబర్ ఇప్పటికే ఉంది.';

  @override
  String get errorTargetClassBelowSource => 'విద్యార్థిని వారు వచ్చిన తరగతి కంటే కింది తరగతిలో పెట్టలేరు.';

  @override
  String get errorClassUnchanged => 'విద్యార్థి ఇప్పటికే ఈ తరగతిలో ఉన్నారు. బదులుగా సెక్షన్ మార్చండి.';

  @override
  String get errorNoCurrentPlacement => 'ఈ సంవత్సరం విద్యార్థి ఏ తరగతిలోనూ లేరు.';

  @override
  String get errorSectionNotInClass => 'ఈ సెక్షన్ ఎంచుకున్న తరగతిలో లేదు.';

  @override
  String get errorStudentYearNotActive => 'ఈ విద్యా సంవత్సరం వాడుకలో లేదు.';

  @override
  String get errorInactiveSection => 'ఈ సెక్షన్ నిష్క్రియం చేయబడింది.';

  @override
  String get errorPrimaryGuardianRequired => 'సరిగ్గా ఒక ప్రధాన సంరక్షకులను ఎంచుకోండి.';

  @override
  String get errorGuardianRoleConflict =>
      'ఒక సంరక్షకుల ఇమెయిల్ ప్లాట్‌ఫారమ్ ఖాతాది, అది తల్లిదండ్రుల ఖాతా కూడా కాలేదు.';

  @override
  String get studentMoveTitle => 'తరగతి లేదా సెక్షన్ మార్చండి';

  @override
  String studentMoveSince(String date) {
    return '$date నుండి';
  }

  @override
  String get studentMoveFrom => 'ఈ తేదీ నుండి';

  @override
  String get studentMoveCorrectHelper =>
      'విద్యార్థి మొదటి నుండీ ఈ తరగతిలోనే ఉన్నట్లు, ఏడాది మొత్తానికి తరగతి సరిదిద్దబడుతుంది. ఒక రోజు నుండి మాత్రమే మార్చాలంటే తరగతిని అలాగే ఉంచి వేరే సెక్షన్ ఎంచుకోండి.';

  @override
  String get studentMoveFromHelper =>
      'కొత్త సెక్షన్‌లో లేదా కొత్త రోల్ నంబర్‌తో మొదటి రోజు. ఖాళీగా వదిలితే ఈ రోజు, లేదా తరగతిలో స్థానం తర్వాత మొదలైతే ఆ మొదటి రోజు.';

  @override
  String studentMoved(String name) {
    return '$name తరగతి స్థానం మార్చారు.';
  }

  @override
  String get studentProfileTitle => 'విద్యార్థి';

  @override
  String get studentProfileDeactivated => 'నిష్క్రియం చేయబడింది';

  @override
  String get studentProfileNotSet => 'నమోదు చేయలేదు';

  @override
  String get studentProfileNoContact =>
      'విద్యార్థికి సంప్రదింపు వివరాలు నమోదు చేయలేదు. వారి సంరక్షకుల వివరాలు కింద ఉన్నాయి.';

  @override
  String get studentsMove => 'తరగతి మార్చండి';

  @override
  String get studentsPromote => 'ప్రమోట్ చేయండి';

  @override
  String get studentsPromoteClass => 'తరగతిని ప్రమోట్ చేయండి';

  @override
  String get studentsMoreActions => 'మరిన్ని చర్యలు';

  @override
  String get promotionTitleOne => 'విద్యార్థిని ప్రమోట్ చేయండి';

  @override
  String get promotionTitleGroup => 'తరగతిని ప్రమోట్ చేయండి';

  @override
  String get promotionFrom => 'ఎక్కడి నుండి';

  @override
  String get promotionTo => 'ఎక్కడికి';

  @override
  String get promotionAllSections => 'అన్ని సెక్షన్లు';

  @override
  String get promotionCompletes => 'చివరి తరగతి పూర్తి చేస్తారు';

  @override
  String get promotionCompletesHelper =>
      'వారు పాఠశాలను విడిచి వెళతారు. ప్రతి ఒక్కరూ పూర్తి చేసినవారిగా నిష్క్రియం అవుతారు, వారి సంరక్షకులకు ఆ బిడ్డపై అనుమతి పోతుంది. సంస్థలోని చివరి తరగతికి మాత్రమే.';

  @override
  String get promotionKeepRollNumbers => 'రోల్ నంబర్లు అలాగే ఉంచండి';

  @override
  String get promotionKeepRollNumbersHelper =>
      'ఆపివేస్తే, కొత్త సెక్షన్‌లోని అత్యధిక సంఖ్య తర్వాత నుండి విద్యార్థులకు మళ్ళీ సంఖ్యలు ఇస్తారు.';

  @override
  String get promotionRollNumberHelper => 'రోల్ నంబర్ అలాగే ఉండాలంటే మార్చకండి.';

  @override
  String get promotionAction => 'ప్రమోట్ చేయండి';

  @override
  String get promotionDoneAction => 'పూర్తయింది';

  @override
  String promotionConfirmTitle(String target) {
    return '$targetకు ప్రమోట్ చేయాలా?';
  }

  @override
  String get promotionConfirmGroup =>
      'ఎంచుకున్న తరగతి లేదా సెక్షన్‌లోని ప్రతి చురుకైన విద్యార్థి కలిసి ప్రమోట్ అవుతారు, అందరూ లేదా ఎవరూ కాదు. కొత్త సంవత్సరంలో ఇప్పటికే స్థానం ఉన్న విద్యార్థి ఉన్నచోటే ఉంటారు.';

  @override
  String get promotionConfirmCompletesTitle => 'చివరి తరగతి పూర్తయినట్లు గుర్తించాలా?';

  @override
  String get promotionConfirmCompletes =>
      'ప్రతి విద్యార్థి పాఠశాలను విడిచి వెళతారు: పూర్తి చేసినవారిగా నిష్క్రియం అవుతారు, వారి సంరక్షకులకు ఆ బిడ్డపై అనుమతి పోతుంది. వారి రికార్డులు చదవడానికి ఉంటాయి.';

  @override
  String promotionDoneOne(String name, String target) {
    return '$name $targetకు ప్రమోట్ అయ్యారు';
  }

  @override
  String promotionDoneOneCompleted(String name) {
    return '$name చివరి తరగతి పూర్తి చేశారు';
  }

  @override
  String promotionDoneGroup(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులు $targetకు ప్రమోట్ అయ్యారు',
      one: '$count విద్యార్థి $targetకు ప్రమోట్ అయ్యారు',
      zero: 'ఏ విద్యార్థీ ప్రమోట్ కాలేదు',
    );
    return '$_temp0';
  }

  @override
  String promotionDoneCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులు చివరి తరగతి పూర్తి చేశారు',
      one: '$count విద్యార్థి చివరి తరగతి పూర్తి చేశారు',
      zero: 'ఏ విద్యార్థీ చివరి తరగతి పూర్తి చేయలేదు',
    );
    return '$_temp0';
  }

  @override
  String promotionSkippedNotInSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులు ఈ తరగతి లేదా సెక్షన్‌లో చురుకైన విద్యార్థులు కారు, వదిలేశాం.',
      one: '$count విద్యార్థి ఈ తరగతి లేదా సెక్షన్‌లో చురుకైన విద్యార్థి కారు, వదిలేశాం.',
    );
    return '$_temp0';
  }

  @override
  String promotionSkippedAlreadyEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులకు కొత్త సంవత్సరంలో ఇప్పటికే స్థానం ఉంది, ఉన్నచోటే ఉంచాం.',
      one: '$count విద్యార్థికి కొత్త సంవత్సరంలో ఇప్పటికే స్థానం ఉంది, ఉన్నచోటే ఉంచాం.',
    );
    return '$_temp0';
  }

  @override
  String get errorPromotionYearNotAfter => 'కొత్త సంవత్సరం విద్యార్థులు ఇప్పుడున్న సంవత్సరం తర్వాత మొదలవ్వాలి.';

  @override
  String get errorPromotionClassBelow =>
      'విద్యార్థులు తాము ఉన్న తరగతి కంటే కింది తరగతికి వెళ్ళలేరు. అదే తరగతి మళ్ళీ చదవాలంటే దాన్నే ఎంచుకోండి.';

  @override
  String get errorPromotionNotFinalClass => 'సంస్థలోని చివరి తరగతిని మాత్రమే పూర్తి చేయవచ్చు.';

  @override
  String get errorPromotionAlreadyEnrolled => 'విద్యార్థికి కొత్త సంవత్సరంలో ఇప్పటికే స్థానం ఉంది.';

  @override
  String get errorPromotionTooLarge =>
      'ఒకేసారి 500 మంది విద్యార్థుల కంటే ఎక్కువ. ఒక్కో సెక్షన్‌ను విడిగా ప్రమోట్ చేయండి.';

  @override
  String get errorPromotionNotFound =>
      'విద్యార్థి, తరగతి, సంవత్సరం లేదా సెక్షన్ కనబడలేదు. దాన్ని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get importStudentsTitle => 'విద్యార్థులను అప్‌లోడ్ చేయండి';

  @override
  String get importStaffTitle => 'సిబ్బందిని అప్‌లోడ్ చేయండి';

  @override
  String get importFromFile => 'ఫైల్ నుండి అప్‌లోడ్ చేయండి';

  @override
  String get importSampleStep => '1వ దశ. నమూనా ఫైల్ తీసుకోండి';

  @override
  String get importSampleHint =>
      'దాన్ని Excel లేదా Google Sheetsలో, ఉదాహరణ వరుసల స్థానంలో నింపి, CSV UTF-8గా సేవ్ చేయండి. మొదటి వరుసను అలాగే ఉంచండి.';

  @override
  String get importDownloadSample => 'నమూనా ఫైల్ డౌన్‌లోడ్ చేయండి';

  @override
  String get importSampleSaved => 'నమూనా ఫైల్ సేవ్ అయింది.';

  @override
  String get importGuideTitle => 'ఏ కాలమ్‌లో ఏం రాయాలి';

  @override
  String get importRequired => 'తప్పనిసరి';

  @override
  String get importOptional => 'ఐచ్ఛికం';

  @override
  String get importColStudentName => 'పూర్తి పేరు, ఉదాహరణకు Asha Rao';

  @override
  String get importColRollNumber => 'ఒక సెక్షన్‌లో రెండు ఒకేలా ఉండకూడదు';

  @override
  String get importColClass => 'మీ పాఠశాలలో పిలిచే పేరు, ఉదాహరణకు 5th';

  @override
  String get importColSection => 'ఉదాహరణకు A';

  @override
  String get importColGuardianName => 'తల్లి, తండ్రి లేదా సంరక్షకులు';

  @override
  String get importColGuardianPhone => '10 అంకెలు';

  @override
  String get importColGuardianEmail => 'తల్లిదండ్రులు దీనితో సైన్ ఇన్ చేస్తారు';

  @override
  String get importColStaffName => 'పూర్తి పేరు';

  @override
  String get importColEmail => 'వారు దీనితో సైన్ ఇన్ చేస్తారు';

  @override
  String get importColPhone => '10 అంకెలు';

  @override
  String get importColCategory => 'ఉదాహరణకు High School';

  @override
  String get importColDesignation => 'ఉదాహరణకు Teacher';

  @override
  String get importColEmployeeId => 'రెండు ఒకేలా ఉండకూడదు';

  @override
  String get importColGender => 'Male, Female లేదా Other';

  @override
  String get importColJoiningDate => 'DD-MM-YYYY';

  @override
  String get importColEmploymentType => 'Full time, Part time, Visiting లేదా Contract';

  @override
  String get importFileStep => '2వ దశ. నింపిన ఫైల్ ఎంచుకోండి';

  @override
  String get importYear => 'విద్యా సంవత్సరం';

  @override
  String get importCheck => 'ఫైల్ సరిచూడండి';

  @override
  String get importNothingSaved => 'ఇంకా ఏమీ సేవ్ కాలేదు.';

  @override
  String importFileNothingSaved(String file) {
    return '$file · ఇంకా ఏమీ సేవ్ కాలేదు.';
  }

  @override
  String get importCheckingTitle => 'ఫైల్ సరిచూస్తున్నాం';

  @override
  String get importAddingStudentsTitle => 'విద్యార్థులను చేరుస్తున్నాం';

  @override
  String get importAddingStaffTitle => 'సిబ్బందిని చేరుస్తున్నాం';

  @override
  String get importWaiting => 'మొదలవడానికి వేచి ఉంది.';

  @override
  String importReading(int done, int total) {
    return '$totalలో $done వరుసలు పూర్తయ్యాయి';
  }

  @override
  String get importCheckLeave => 'ఫైల్ సరిచూసేటప్పుడు ఏమీ సేవ్ కాదు. ఫలితం చూడటానికి ఇక్కడే ఉండండి.';

  @override
  String get importStudentsLeave =>
      'మీరు ఈ తెర నుండి వెళ్ళవచ్చు. అప్‌లోడ్ కొనసాగుతుంది, విద్యార్థులు జాబితాలో కనబడతారు.';

  @override
  String get importStaffLeave => 'మీరు ఈ తెర నుండి వెళ్ళవచ్చు. అప్‌లోడ్ కొనసాగుతుంది, సిబ్బంది జాబితాలో కనబడతారు.';

  @override
  String get importCheckAgain => 'మళ్ళీ సరిచూడండి';

  @override
  String importAllReady(int ready) {
    String _temp0 = intl.Intl.pluralLogic(
      ready,
      locale: localeName,
      other: '$ready వరుసలూ సిద్ధంగా ఉన్నాయి',
      one: '$ready వరుస సిద్ధంగా ఉంది',
      zero: 'ఫైల్‌లో వరుసలు లేవు',
    );
    return '$_temp0';
  }

  @override
  String importSomeReady(int ready, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      ready,
      locale: localeName,
      other: '$ready వరుసలు సిద్ధంగా ఉన్నాయి',
      one: '$ready వరుస సిద్ధంగా ఉంది',
      zero: 'ఏ వరుసా సిద్ధంగా లేదు',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes వరుసల్లో తప్పులు ఉన్నాయి',
      one: '$mistakes వరుసలో తప్పు ఉంది',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importMistakeColumn(int row, String column) {
    return 'వరుస $row · $column';
  }

  @override
  String importMistakeRow(int row) {
    return 'వరుస $row';
  }

  @override
  String importInYourFile(String value) {
    return 'మీ ఫైల్‌లో: $value';
  }

  @override
  String get importEmptyInFile => 'మీ ఫైల్‌లో: ఖాళీ';

  @override
  String importHowToFix(String fix) {
    return 'ఎలా సరిచేయాలి: $fix';
  }

  @override
  String importAddCorrect(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'సరైన $count వరుసలను చేర్చండి',
      one: 'సరైన $count వరుసను చేర్చండి',
    );
    return '$_temp0';
  }

  @override
  String importAddStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులను చేర్చండి',
      one: '$count విద్యార్థిని చేర్చండి',
    );
    return '$_temp0';
  }

  @override
  String importAddStaff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది సిబ్బందిని చేర్చండి',
      one: '$count సిబ్బందిని చేర్చండి',
    );
    return '$_temp0';
  }

  @override
  String get importChooseCorrected => 'సరిచేసిన ఫైల్ ఎంచుకోండి';

  @override
  String get importChooseAnother => 'వేరే ఫైల్ ఎంచుకోండి';

  @override
  String get importDoneTitle => 'అప్‌లోడ్ పూర్తయింది';

  @override
  String importStudentsDone(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported మంది విద్యార్థులు చేరారు',
      one: '$imported విద్యార్థి చేరారు',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped వరుసలు వదిలేశాం',
      one: '$skipped వరుస వదిలేశాం',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importStaffDone(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported మంది సిబ్బంది చేరారు',
      one: '$imported సిబ్బంది చేరారు',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped వరుసలు వదిలేశాం',
      one: '$skipped వరుస వదిలేశాం',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get importOverCapacity => 'కొన్ని సెక్షన్లలో ఇప్పుడు సామర్థ్యం కంటే ఎక్కువ విద్యార్థులు ఉన్నారు.';

  @override
  String importRowErrorsMore(int shown, int total) {
    return 'తప్పులున్న $total వరుసల్లో మొదటి $shown చూపిస్తున్నాం.';
  }

  @override
  String get importDoneAction => 'పూర్తయింది';

  @override
  String get importCheckFailedTitle => 'ఫైల్ సరిచూడలేకపోయాం';

  @override
  String get importFailedTitle => 'అప్‌లోడ్ జరగలేదు';

  @override
  String get importStoppedTitle => 'అప్‌లోడ్ మధ్యలో ఆగిపోయింది';

  @override
  String importStudentsStopped(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported మంది విద్యార్థులు చేరారు',
      one: '$imported విద్యార్థి చేరారు',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped వరుసలు వదిలేశాం',
      one: '$skipped వరుస వదిలేశాం',
    );
    return 'ఆగే ముందు $_temp0, $_temp1. ఫైల్‌లో చేరని వరుసలను మాత్రమే అప్‌లోడ్ చేయండి.';
  }

  @override
  String importStaffStopped(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported మంది సిబ్బంది చేరారు',
      one: '$imported సిబ్బంది చేరారు',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped వరుసలు వదిలేశాం',
      one: '$skipped వరుస వదిలేశాం',
    );
    return 'ఆగే ముందు $_temp0, $_temp1. ఫైల్‌లో చేరని వరుసలను మాత్రమే అప్‌లోడ్ చేయండి.';
  }

  @override
  String get errorImportSampleNotSaved => 'నమూనా ఫైల్‌ను ఈ ఫోన్‌లో సేవ్ చేయలేకపోయాం. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorImportHeaderInvalid =>
      'ఫైల్ మొదటి వరుసలో నమూనాలోని కాలమ్ పేర్లు లేవు. ఆ వరుసను అలాగే ఉంచి, ఫైల్ మళ్ళీ ఎంచుకోండి.';

  @override
  String get errorImportTooLarge =>
      'ఫైల్‌లో 5,000 కంటే ఎక్కువ వరుసలు ఉన్నాయి. దాన్ని భాగాలుగా విడదీసి ఒకదాని తర్వాత ఒకటి అప్‌లోడ్ చేయండి.';

  @override
  String get errorImportUnreadable => 'ఫైల్ చదవలేకపోయాం. దాన్ని UTF-8లో CSV ఫైల్‌గా సేవ్ చేసి మళ్ళీ ఎంచుకోండి.';

  @override
  String get errorImportFailed => 'మా వైపు ఏదో పొరపాటు జరిగింది, ఏమీ సేవ్ కాలేదు. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorImportFileNotReady => 'ఫైల్ సిద్ధంగా లేదు. మళ్ళీ ఎంచుకోండి.';

  @override
  String get errorImportAlreadyRunning => 'ఈ పాఠశాల మరో అప్‌లోడ్ ఇంకా జరుగుతోంది. అది పూర్తయ్యాక మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorImportNotFound => 'మీరు ఎంచుకున్నది కనబడలేదు. వెనక్కి వెళ్ళి మళ్ళీ మొదలుపెట్టండి.';

  @override
  String get starSilver => 'సిల్వర్';

  @override
  String get starGold => 'గోల్డ్';

  @override
  String get starPlatinum => 'ప్లాటినం';

  @override
  String get achievementsTitle => 'స్టార్లు';

  @override
  String achievementsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count స్టార్లు',
      one: '$count స్టార్',
      zero: 'ఇంకా స్టార్లు లేవు',
    );
    return '$_temp0';
  }

  @override
  String get achievementsGiveTitle => 'స్టార్ ఇవ్వండి';

  @override
  String get achievementsDescription => 'విద్యార్థి దీన్ని ఎందుకు సంపాదించారు';

  @override
  String get achievementsGive => 'స్టార్ ఇవ్వండి';

  @override
  String get achievementsRemove => 'వెనక్కి తీసుకోండి';

  @override
  String get achievementsRemoveTitle => 'ఈ స్టార్‌ను వెనక్కి తీసుకోవాలా?';

  @override
  String get achievementsRemoveMessage => 'విద్యార్థి జాబితా నుండి, లెక్క నుండి ఈ స్టార్ తొలగుతుంది.';

  @override
  String get errorNotAssigned => 'ఈ విద్యార్థి మీ సెక్షన్లలో లేరు.';

  @override
  String get errorAchievementNotFound => 'విద్యార్థి లేదా స్టార్ కనబడలేదు. విద్యార్థిని నిష్క్రియం చేసి ఉండవచ్చు.';

  @override
  String get errorImportRunGone =>
      'ఈ అప్‌లోడ్ ఇక అందుబాటులో లేదు. అప్‌లోడ్‌లను 7 రోజులు ఉంచుతాం. ఏమి చేరాయో జాబితాలో చూడండి.';

  @override
  String get attendanceTitle => 'హాజరు';

  @override
  String get attendanceDate => 'తేదీ';

  @override
  String get attendanceNoSectionsTitle => 'హాజరు వేయడానికి ఇంకా తరగతులు లేవు';

  @override
  String get attendanceNoSectionsMessage =>
      '\"పాఠశాల సెటప్\"లో తరగతులు, సెక్షన్లు జోడించండి. వాటి విద్యార్థులు హాజరు వేయడానికి ఇక్కడ కనబడతారు.';

  @override
  String get attendancePickTitle => 'తరగతి, సెక్షన్ ఎంచుకోండి';

  @override
  String get attendancePickMessage => 'మీరు హాజరు వేయడానికి సెక్షన్ విద్యార్థులు ఇక్కడ కనబడతారు.';

  @override
  String get attendanceNoStudentsTitle => 'ఈ రోజున విద్యార్థులు లేరు';

  @override
  String get attendanceNoStudentsMessage => 'ఈ రోజున ఈ సెక్షన్‌లో ఏ విద్యార్థీ లేరు.';

  @override
  String attendanceSummaryTitle(int present, int total) {
    return '$totalలో $present మంది హాజరు';
  }

  @override
  String get attendanceSummaryRing => 'హాజరు';

  @override
  String attendanceMarkCount(String mark, int count) {
    return '$mark: $count';
  }

  @override
  String get attendanceMarkPresent => 'హాజరు';

  @override
  String get attendanceMarkPresentShort => 'హా';

  @override
  String get attendanceMarkAbsent => 'గైర్హాజరు';

  @override
  String get attendanceMarkAbsentShort => 'గై';

  @override
  String get attendanceMarkLate => 'ఆలస్యం';

  @override
  String get attendanceMarkLateShort => 'ఆ';

  @override
  String get attendanceMarkHalfDay => 'సగం రోజు';

  @override
  String get attendanceMarkHalfDayShort => 'స.రో';

  @override
  String get attendanceMarkLeave => 'లీవ్';

  @override
  String get attendanceMarkLeaveShort => 'లీ';

  @override
  String get attendanceSubmit => 'హాజరు నిర్ధారించి సమర్పించండి';

  @override
  String get attendanceSaveCorrections => 'సవరణలు సేవ్ చేయండి';

  @override
  String get attendanceVoid => 'ఈ హాజరు పట్టిక రద్దు చేయండి';

  @override
  String attendanceTakenBy(String name, String time) {
    return '$timeకు $name హాజరు వేశారు';
  }

  @override
  String attendanceHoliday(String title) {
    return 'సెలవు: $title';
  }

  @override
  String get attendanceHolidayUntitled => 'సెలవు';

  @override
  String get attendanceViewOnly => 'మీ సొంత సంస్థలో మాత్రమే మీరు హాజరు వేయగలరు.';

  @override
  String get attendanceClosed => 'ఈ రోజుకు హాజరు వేయలేరు. ఇది ప్రస్తుత విద్యా సంవత్సరానికి బయట ఉండవచ్చు.';

  @override
  String attendanceSubmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థుల హాజరు సమర్పించారు',
      one: '$count విద్యార్థి హాజరు సమర్పించారు',
      zero: 'హాజరు సమర్పించారు',
    );
    return '$_temp0';
  }

  @override
  String get attendanceCorrected => 'హాజరు సవరించారు';

  @override
  String get attendanceVoided => 'హాజరు పట్టిక రద్దయింది. ఆ రోజుకు మళ్ళీ హాజరు వేయవచ్చు.';

  @override
  String get attendanceVoidTitle => 'ఈ హాజరు పట్టిక రద్దు చేయాలా?';

  @override
  String get attendanceVoidMessage =>
      'తర్వాత ఆ రోజుకు మళ్ళీ హాజరు వేయవచ్చు. గైర్హాజరు గురించి తెలిసిన తల్లిదండ్రులకు ఆ నోటిఫికేషన్ అలాగే ఉంటుంది.';

  @override
  String get attendanceVoidReason => 'కారణం (కనీసం 5 అక్షరాలు)';

  @override
  String get attendanceVoidReasonShort => 'కనీసం 5 అక్షరాలు.';

  @override
  String get attendanceVoidConfirm => 'పట్టిక రద్దు చేయండి';

  @override
  String get errorAttendanceNotFound => 'ఈ సెక్షన్ కనబడలేదు. దీన్ని మూసివేసి ఉండవచ్చు.';

  @override
  String get errorAttendanceNotAssigned => 'మీ సొంత సంస్థలో మాత్రమే మీరు హాజరు వేయగలరు.';

  @override
  String get errorAttendanceNoYear => 'ఇంకా ప్రస్తుత విద్యా సంవత్సరం ఏర్పాటు చేయలేదు, కాబట్టి హాజరు వేయలేరు.';

  @override
  String get errorAttendanceFuture => 'ఈ రోజు ఇంకా రాలేదు, కాబట్టి హాజరు వేయలేరు.';

  @override
  String get errorAttendanceOutsideYear => 'ఈ రోజు ప్రస్తుత విద్యా సంవత్సరానికి బయట ఉంది.';

  @override
  String get errorAttendanceHoliday => 'ఈ రోజు ఈ తరగతికి సెలవు, కాబట్టి హాజరు వేయలేరు.';

  @override
  String get errorAttendanceTaken => 'ఈలోగా ఈ రోజు హాజరు వేశారు. ఆ పట్టిక చూపిస్తున్నాం.';

  @override
  String get errorAttendanceRosterChanged =>
      'ఈలోగా ఒక విద్యార్థి సెక్షన్‌లో చేరారు లేదా వెళ్ళారు. జాబితా మళ్ళీ చదివాం: గుర్తులు సరిచూసి మరోసారి సమర్పించండి.';

  @override
  String get errorAttendanceNotInSection => 'ఒక విద్యార్థి ఇక ఈ సెక్షన్‌లో లేరు. జాబితా మళ్ళీ చదివాం.';

  @override
  String get errorAttendanceVersion =>
      'ఈలోగా మరొకరు ఈ పట్టికను మార్చారు. తాజాది చూపిస్తున్నాం: సరిచూసి మళ్ళీ సవరించండి.';

  @override
  String get errorAttendanceVoided => 'ఈలోగా ఈ పట్టిక రద్దయింది. ఆ రోజును ఇప్పుడు ఉన్నట్లు చూపిస్తున్నాం.';

  @override
  String get errorAttendanceOlderYear => 'ముందటి సంవత్సరం పట్టికను యజమాని లేదా అడ్మిన్ మాత్రమే సవరించగలరు.';

  @override
  String errorStudentMoveAttendanceTaken(String date) {
    return '$dateన పాత సెక్షన్‌లో ఈ విద్యార్థితో సహా హాజరు వేశారు. తర్వాతి రోజును ఎంచుకోండి, లేదా ఆ పట్టిక రద్దు చేసి మళ్ళీ హాజరు వేయండి.';
  }

  @override
  String get errorStudentMoveAttendanceTakenNoDay =>
      'పాత సెక్షన్‌లో ఈ విద్యార్థితో సహా ఇప్పటికే హాజరు వేశారు. తర్వాతి రోజును ఎంచుకోండి, లేదా ఆ పట్టిక రద్దు చేసి మళ్ళీ హాజరు వేయండి.';

  @override
  String get attendanceCalendarPartial => 'పాక్షిక హాజరు';

  @override
  String get attendanceCalendarHolidayShort => 'సె';

  @override
  String get attendanceCalendarNotMarked => 'హాజరు వేయలేదు';

  @override
  String get attendanceCalendarNotEnrolled => 'చేరలేదు';

  @override
  String get attendanceCalendarWeeklyOff => 'వారాంతపు సెలవు';

  @override
  String attendanceCalendarLegend(String status, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days రోజులు',
      one: '$days రోజు',
    );
    return '$status: $_temp0';
  }

  @override
  String attendanceCalendarDay(String date, String status) {
    return '$date, $status';
  }

  @override
  String get attendanceCalendarMonthRate => 'ఈ నెల';

  @override
  String get attendanceCalendarYearRate => 'ఈ సంవత్సరం ఇప్పటివరకు';

  @override
  String get attendanceCalendarNoRate => 'ఇంకా ఏ రోజుకూ హాజరు వేయలేదు';

  @override
  String attendanceCalendarRate(String percent) {
    return '$percent%';
  }

  @override
  String get attendanceCalendarNoChildTitle => 'చూపడానికి బిడ్డ లేరు';

  @override
  String get attendanceCalendarNoChildMessage => 'మీతో అనుసంధానమైన బిడ్డ, వారి హాజరుతో ఇక్కడ కనబడతారు.';

  @override
  String get attendanceDayTitle => 'రోజు';

  @override
  String get attendanceDayMarkedBy => 'హాజరు వేసినవారు';

  @override
  String get attendanceDayMarkedAt => 'హాజరు వేసిన సమయం';

  @override
  String get attendanceDayCorrectedAt => 'చివరి సవరణ';

  @override
  String get attendanceDaySection => 'సెక్షన్';

  @override
  String get attendanceDayNoRegister => 'ఈ రోజుకు హాజరు వేయలేదు.';

  @override
  String get attendanceDayCorrect => 'ఈ పట్టికను సవరించండి';

  @override
  String get errorAttendanceCalendarOutsideYear => 'ఈ నెల ఏ విద్యా సంవత్సరంలోనూ లేదు.';

  @override
  String get errorAttendanceCalendarNotAssigned =>
      'మీరు తరగతి ఉపాధ్యాయులుగా ఉన్న లేదా బోధించే సెక్షన్ల విద్యార్థుల హాజరు చూడవచ్చు.';

  @override
  String get errorAttendanceCalendarNotFound => 'ఈ విద్యార్థి కనబడలేదు.';

  @override
  String get diaryTitle => 'డైరీ';

  @override
  String get diaryDate => 'తేదీ';

  @override
  String get diarySubject => 'సబ్జెక్టు';

  @override
  String get diaryDescription => 'వివరణ';

  @override
  String diaryBy(String teacher) {
    return 'రాసినవారు: $teacher';
  }

  @override
  String get diaryAdd => 'నమోదు జోడించండి';

  @override
  String get diaryAddTitle => 'డైరీ నమోదు జోడించండి';

  @override
  String get diaryEditTitle => 'డైరీ నమోదు మార్చండి';

  @override
  String get diarySave => 'సేవ్ చేయండి';

  @override
  String get diarySaved => 'డైరీ నమోదు సేవ్ అయింది';

  @override
  String get diaryEdit => 'నమోదు మార్చండి';

  @override
  String get diaryDelete => 'నమోదు తొలగించండి';

  @override
  String get diaryDeleteTitle => 'ఈ నమోదును తొలగించాలా?';

  @override
  String get diaryDeleteMessage => 'ఈ నమోదు సెక్షన్ డైరీ నుండి తొలగుతుంది, ఆ సెక్షన్ తల్లిదండ్రులకు ఇక కనబడదు.';

  @override
  String get diaryDeleteConfirm => 'తొలగించండి';

  @override
  String get diaryDeleted => 'డైరీ నమోదు తొలగించారు';

  @override
  String get diaryChooseSectionTitle => 'సెక్షన్ ఎంచుకోండి';

  @override
  String get diaryChooseSectionMessage => 'డైరీ చదవడానికి తరగతి, సెక్షన్ ఎంచుకోండి.';

  @override
  String get diaryEmptyTitle => 'డైరీ నమోదులు లేవు';

  @override
  String get diaryEmptyMessage => 'ఈ రోజుకు డైరీలో ఏమీ రాయలేదు.';

  @override
  String get diaryNoSectionsTitle => 'ఇంకా తరగతులు లేవు';

  @override
  String get diaryNoSectionsMessage => '\"పాఠశాల సెటప్\"లో తరగతులు, సెక్షన్లు జోడించండి. వాటి డైరీ ఇక్కడ కనబడుతుంది.';

  @override
  String get diaryNoSubjects =>
      'ఈ సెక్షన్‌లో మీరు రాయగల సబ్జెక్టు ఏదీ తెరిచి లేదు, కాబట్టి డైరీ రాయడానికి ఏమీ లేదు. ఈ సెక్షన్ సబ్జెక్టులు సరిచూడమని పాఠశాలను అడగండి.';

  @override
  String get diaryNoChildMessage => 'మీతో అనుసంధానమైన బిడ్డ, వారి డైరీతో ఇక్కడ కనబడతారు.';

  @override
  String get errorDiaryNotAssigned => 'మీరు తరగతి ఉపాధ్యాయులుగా ఉన్న లేదా బోధించే సెక్షన్ డైరీని చదవవచ్చు.';

  @override
  String get errorDiaryNotAssignedAdd =>
      'మీరు ఒక సెక్షన్‌లో బోధించే సబ్జెక్టుకు, లేదా మీరు తరగతి ఉపాధ్యాయులుగా ఉన్న సెక్షన్‌లో ఏ సబ్జెక్టుకైనా డైరీ రాయవచ్చు.';

  @override
  String get errorDiaryNotAssignedChange => 'ఈ నమోదు రాసిన ఉపాధ్యాయులు, యజమాని లేదా అడ్మిన్ మాత్రమే దీన్ని మార్చగలరు.';

  @override
  String get errorDiaryNoYear => 'ఇంకా ప్రస్తుత విద్యా సంవత్సరం ఏర్పాటు చేయలేదు, కాబట్టి డైరీ లేదు.';

  @override
  String get errorDiaryNotFound => 'డైరీ కనబడలేదు. సెక్షన్‌ను మూసివేసి ఉండవచ్చు, లేదా ఆ బిడ్డ ఇక మీతో అనుసంధానమై లేరు.';

  @override
  String get errorDiaryEntryGone => 'ఈ నమోదు కనబడలేదు. దీన్ని తొలగించి ఉండవచ్చు.';

  @override
  String get errorDiaryFuture => 'ఈ తేదీ ఇంకా రాలేదు.';

  @override
  String get errorDiaryTooOld => 'నమోదు తేదీ గరిష్ఠంగా 7 రోజుల వెనక్కి ఉండవచ్చు.';

  @override
  String get errorDiaryOutsideYear => 'ఈ తేదీ ప్రస్తుత విద్యా సంవత్సరానికి బయట ఉంది.';

  @override
  String get eventAdd => 'కార్యక్రమం జోడించండి';

  @override
  String get eventAddTitle => 'కార్యక్రమం జోడించండి';

  @override
  String get eventEditTitle => 'కార్యక్రమం మార్చండి';

  @override
  String get eventEdit => 'కార్యక్రమం మార్చండి';

  @override
  String get eventDelete => 'కార్యక్రమం తొలగించండి';

  @override
  String get eventDeleteTitle => 'ఈ కార్యక్రమాన్ని తొలగించాలా?';

  @override
  String get eventDeleteMessage => 'తెలియజేసిన అందరి క్యాలెండర్ నుండి ఇది తొలగుతుంది, సెలవు అయితే ఇక హాజరును ఆపదు.';

  @override
  String get eventDeleteConfirm => 'తొలగించండి';

  @override
  String get eventDeleted => 'కార్యక్రమం తొలగించారు';

  @override
  String get eventSave => 'సేవ్ చేయండి';

  @override
  String get eventScopeChange => 'ఎవరికి చెందినదో మార్చండి';

  @override
  String get eventScopeTitle => 'ఈ కార్యక్రమం ఎవరికి చెందినది?';

  @override
  String get eventScopeReload => 'కార్యక్రమాన్ని మళ్ళీ చదవండి';

  @override
  String get eventSaved => 'కార్యక్రమం సేవ్ అయింది';

  @override
  String get eventFieldTitle => 'శీర్షిక';

  @override
  String get eventFieldDuration => 'వ్యవధి';

  @override
  String get eventFieldDurationHint => 'ఉదాహరణకు, 3 రోజుల సెలవు';

  @override
  String get eventFieldStart => 'మొదలు';

  @override
  String get eventFieldEnd => 'ముగింపు';

  @override
  String get eventFieldDescription => 'వివరణ';

  @override
  String get eventFieldVenue => 'స్థలం';

  @override
  String get eventFieldPicture => 'బొమ్మ';

  @override
  String get eventPictureOwn => 'లేదా మీ సొంత బొమ్మ వాడండి';

  @override
  String get eventPictureChooseInstitution => 'మీ సొంత బొమ్మ జోడించాలంటే ముందు సంస్థను ఎంచుకోండి.';

  @override
  String get eventPictureLabel => 'కార్యక్రమం బొమ్మ';

  @override
  String get eventUploadingWait => 'బొమ్మ పంపడం పూర్తయ్యే వరకు ఆగండి.';

  @override
  String get eventFieldInstitution => 'సంస్థ';

  @override
  String get eventPictureNone => 'ఏదీ లేదు';

  @override
  String get eventPictureAssembly => 'అసెంబ్లీ';

  @override
  String get eventPictureCelebration => 'వేడుక';

  @override
  String get eventPictureCultural => 'సాంస్కృతికం';

  @override
  String get eventPictureExam => 'పరీక్ష';

  @override
  String get eventPictureFestival => 'పండుగ';

  @override
  String get eventPictureHoliday => 'సెలవు';

  @override
  String get eventPictureMeeting => 'సమావేశం';

  @override
  String get eventPictureScience => 'సైన్స్';

  @override
  String get eventPictureSports => 'క్రీడలు';

  @override
  String get eventPictureTrip => 'విహారయాత్ర';

  @override
  String get eventIsHoliday => 'ఇది సెలవు';

  @override
  String get eventIsHolidayHelper => 'సెలవు, అది వర్తించే తరగతులకు ఆ రోజుల్లో హాజరు వేయకుండా ఆపుతుంది.';

  @override
  String get eventHolidayClassesHelper => 'అన్ని తరగతులకూ అయితే ఏ తరగతికీ టిక్ పెట్టకండి.';

  @override
  String get errorEventPictureInstitution => 'ఈ కార్యక్రమం బొమ్మ మరో సంస్థది. ముందు బొమ్మ మార్చండి లేదా తీసేయండి.';

  @override
  String get errorEventEndBeforeStart => 'ముగింపు ప్రారంభానికి ముందు ఉండకూడదు.';

  @override
  String get errorEventHolidayWho => 'సెలవు ఎవరికో ఎంచుకోండి.';

  @override
  String get errorEventScopeNotAllowed =>
      'మొత్తం సొసైటీ కార్యక్రమాన్ని యజమాని మాత్రమే జోడించగలరు లేదా మార్చగలరు. అడ్మిన్ తమ సంస్థ కార్యక్రమాలతో పనిచేస్తారు.';

  @override
  String get errorEventNoInstitutions => 'కార్యక్రమం జోడించడానికి ఏ సంస్థా లేదు.';

  @override
  String get examResults => 'ఫలితాలు';

  @override
  String get resultsTitle => 'పరీక్ష ఫలితాలు';

  @override
  String get resultsChooseTitle => 'సెక్షన్ ఎంచుకోండి';

  @override
  String get resultsChooseMessage =>
      'ఫలితాలను ఒక్కో సెక్షన్‌కు విడిగా ప్రచురిస్తారు. విద్యార్థులను చూడటానికి సెక్షన్ ఎంచుకోండి.';

  @override
  String get resultsEmptyTitle => 'చూపడానికి విద్యార్థులు లేరు';

  @override
  String get resultsEmptyMessage => 'ఈ సెక్షన్ పేపర్ల రోజుల్లో ఏ విద్యార్థీ అందులో లేరు.';

  @override
  String get studentMarksTitle => 'మార్కులు మార్చండి';

  @override
  String get studentMarksSave => 'మార్కులు సేవ్ చేయండి';

  @override
  String get studentMarksEdit => 'మార్కులు మార్చండి';

  @override
  String get studentMarksLockedNote => 'సరిచూసి లాక్ చేశారు, కాబట్టి దీని మార్కులు ఇక్కడ మార్చరు.';

  @override
  String get resultsNoPapersMessage => 'ముందు డేట్‌షీట్‌లో దీని పేపర్లు జోడించి, తర్వాత ఫలితాల కోసం తిరిగి రండి.';

  @override
  String resultsSummary(int passed, int total) {
    return '$total విద్యార్థుల్లో $passed మంది ఉత్తీర్ణులు';
  }

  @override
  String resultsAverage(String percentage) {
    return 'తరగతి సగటు: $percentage%';
  }

  @override
  String resultsStudentMarks(String obtained, String total, String percentage) {
    return 'మార్కులు: $obtained/$total, శాతం: $percentage%';
  }

  @override
  String get resultsNoMarks => 'ఇంకా మార్కులు లేవు';

  @override
  String get resultsPassed => 'ఉత్తీర్ణులు';

  @override
  String get resultsFailed => 'అనుత్తీర్ణులు';

  @override
  String resultsGrade(String grade) {
    return 'గ్రేడ్ $grade';
  }

  @override
  String resultsPublishedOn(String date) {
    return '$dateన ప్రచురించారు';
  }

  @override
  String get resultsPublishedNote => 'ఈ సెక్షన్ తల్లిదండ్రులు తమ బిడ్డ ఫలితం చూడగలరు.';

  @override
  String get resultsBlockerNoPapers => 'ఈ పరీక్షలో ఈ సెక్షన్‌కు పేపర్ లేదు. ముందు డేట్‌షీట్‌లో దీని పేపర్లు జోడించండి.';

  @override
  String get resultsBlockerNoGradeBands =>
      'పాఠశాలలో గ్రేడ్ శ్రేణులు లేవు, కాబట్టి ఫలితానికి గ్రేడ్ ఉండదు. \"పాఠశాల సెటప్\"లోని \"గ్రేడ్ శ్రేణులు\"లో జోడించండి.';

  @override
  String get resultsBlockerSheets => 'ఈ పేపర్లు ఇంకా సరిచూడలేదు:';

  @override
  String resultsBlockerPaper(String subject, String status) {
    return '$subject: $status';
  }

  @override
  String get resultsPublish => 'ఫలితం ప్రచురించండి';

  @override
  String get resultsPublishTitle => 'ఈ ఫలితం ప్రచురించాలా?';

  @override
  String get resultsPublishMessage =>
      'మార్కులు ఇప్పుడున్నట్లే ఖరారవుతాయి, ఈ సెక్షన్ తల్లిదండ్రులకు తెలియజేస్తాం. పొరపాటు ఉంటే తర్వాత ఫలితం వెనక్కి తీసుకోవచ్చు.';

  @override
  String get resultsWithdraw => 'ఫలితం వెనక్కి తీసుకోండి';

  @override
  String get resultsWithdrawTitle => 'ఈ ఫలితం వెనక్కి తీసుకోవాలా?';

  @override
  String get resultsWithdrawMessage =>
      'తల్లిదండ్రులకు ఇది వెంటనే కనబడటం ఆగుతుంది, వారికి తెలియజేయం. కారణం ఆడిట్ లాగ్‌లో ఉంటుంది.';

  @override
  String get resultsWithdrawReason => 'కారణం';

  @override
  String get resultsWithdrawTooShort => 'ఫలితం ఎందుకు వెనక్కి తీసుకుంటున్నారో చెప్పండి.';

  @override
  String get resultsPublishedDone => 'ఫలితం ప్రచురించారు';

  @override
  String get resultsWithdrawnDone => 'ఫలితం వెనక్కి తీసుకున్నారు';

  @override
  String get errorResultsNotFound => 'ఈ పరీక్ష లేదా సెక్షన్ కనబడలేదు. దాన్ని తీసేసి ఉండవచ్చు.';

  @override
  String get errorResultsAlreadyPublished => 'ఈ సెక్షన్ ఫలితం ఇప్పటికే ప్రచురించబడింది.';

  @override
  String get errorResultsNoPapers => 'ఈ పరీక్షలో ఈ సెక్షన్‌కు పేపర్ లేదు.';

  @override
  String get errorResultsSheetsNotLocked => 'కొన్ని పేపర్లు ఇంకా సరిచూడలేదు, కాబట్టి ఫలితం ప్రచురించలేరు.';

  @override
  String get errorResultsNoGradeBands => 'పాఠశాలలో గ్రేడ్ శ్రేణులు లేవు, కాబట్టి ఫలితం ప్రచురించలేరు.';

  @override
  String get errorResultsWithdrawn => 'ఈ ఫలితం ఇప్పటికే వెనక్కి తీసుకోబడింది.';

  @override
  String get studentResultsNotPublished => 'ఇంకా ప్రచురించలేదు';

  @override
  String get studentResultsEmptyTitle => 'ఇంకా ఫలితాలు లేవు';

  @override
  String get studentResultsEmptyMessage => 'పాఠశాల ప్రచురించినప్పుడు ఫలితం ఇక్కడ కనబడుతుంది.';

  @override
  String studentResultsSubjectMarks(String obtained, int max) {
    return '$obtained/$max';
  }

  @override
  String get studentResultsAbsent => 'గైర్హాజరు';

  @override
  String studentResultsVerifiedBy(String name) {
    return 'సరిచూసినవారు: $name';
  }

  @override
  String get errorStudentResultsNotFound => 'ఈ విద్యార్థి కనబడలేదు.';

  @override
  String get errorStudentResultsNotAssigned => 'మీ సెక్షన్లలోని విద్యార్థుల ఫలితాలు మాత్రమే చదవగలరు.';

  @override
  String get errorStudentResultsNoYear =>
      'పాఠశాల ఇంకా ప్రస్తుత విద్యా సంవత్సరం నిర్ణయించలేదు, కాబట్టి చూపడానికి ఫలితాలు లేవు.';

  @override
  String get feesTitle => 'ఫీజుల నిర్వహణ';

  @override
  String get feesDetail => 'తరగతి వారీ ఫీజు నిర్మాణాలు, ప్రతి విద్యార్థి చెల్లించినది';

  @override
  String get feeReceiptTitle => 'ఫీజు రసీదు';

  @override
  String get feeReceiptDetail => 'ఫీజు రసీదులపై లోగో, చిరునామా, ఫోన్ నంబర్';

  @override
  String get feeReceiptLogo => 'పాఠశాల లోగో';

  @override
  String get feeReceiptLogoSubtitle => 'పాఠశాల ప్రొఫైల్ నుండి';

  @override
  String get feeReceiptNoLogo => 'పాఠశాల ప్రొఫైల్‌లో లోగో లేదు. ముద్రించాలంటే అక్కడ జోడించండి.';

  @override
  String get feeReceiptLogoNotPrintable =>
      'రసీదుపై ఈ లోగోను ముద్రించలేం. పాఠశాల ప్రొఫైల్‌లో JPG లేదా PNGగా అప్‌లోడ్ చేయండి.';

  @override
  String get feeReceiptAddress => 'చిరునామా';

  @override
  String get feeReceiptAddressField => 'రసీదుపై చిరునామా';

  @override
  String get feeReceiptAddressFromProfile => 'ఖాళీగా ఉంచితే ప్రొఫైల్ చిరునామా వాడతాం.';

  @override
  String get feeReceiptNotInProfile => 'ప్రొఫైల్‌లో లేదు. ఇక్కడ రాయండి.';

  @override
  String get feeReceiptPhone => 'ఫోన్ నంబర్';

  @override
  String get feeReceiptPhoneField => 'రసీదుపై ఫోన్';

  @override
  String get feeReceiptPhoneFromProfile => 'ఖాళీగా ఉంచితే ప్రొఫైల్ నంబర్ వాడతాం.';

  @override
  String get errorFeeReceiptAddress => 'ఎమోజీ వంటి కొన్ని గుర్తులను రసీదుపై ముద్రించలేం.';

  @override
  String get errorFeeReceiptPhone => '6 నుండి 20 అంకెలు వాడండి. ఖాళీలు, బ్రాకెట్లు, హైఫన్లు, మొదట + గుర్తు ఉండవచ్చు.';

  @override
  String get feeReceiptPreview => 'రసీదు ప్రివ్యూ';

  @override
  String get feeReceiptSave => 'సేవ్ చేయండి';

  @override
  String get feeReceiptSaved => 'సేవ్ అయింది. కొత్త రసీదులు ఈ ఎంపిక ప్రకారం వస్తాయి.';

  @override
  String get feeReceiptPreviewTitle => 'రసీదు ప్రివ్యూ';

  @override
  String get feeReceiptPreviewNote => 'నమూనా విద్యార్థి, చెల్లింపు. ఏ రసీదూ తయారు కాదు.';

  @override
  String get feeReceiptPreviewFailed => 'ఈ ఫోన్‌లో ప్రివ్యూ చూపలేకపోయాం.';

  @override
  String get feesFilterYear => 'విద్యా సంవత్సరం';

  @override
  String get feesFilterClass => 'తరగతి';

  @override
  String get feesFilterSection => 'సెక్షన్';

  @override
  String get feesFilterAny => 'ఏదైనా';

  @override
  String get feesFiltersClear => 'ఫిల్టర్‌లు తీసేయండి';

  @override
  String get feesFilterHint => 'ఎంపికలు తెరుస్తుంది';

  @override
  String get feesAdd => 'ఫీజు జోడించండి';

  @override
  String get feesChooseClassTitle => 'తరగతిని ఎంచుకోండి';

  @override
  String get feesChooseClassMessage => 'ఫీజు నిర్మాణం, విద్యార్థులు చెల్లించినది చూడటానికి తరగతి ఎంచుకోండి.';

  @override
  String get feesBreakdownTitle => 'ఫీజు వివరాలు';

  @override
  String get feesAppliesToClass => 'మొత్తం తరగతి';

  @override
  String get feesAppliesToSection => 'మొత్తం సెక్షన్';

  @override
  String get feesTotalFees => 'మొత్తం ఫీజు';

  @override
  String feesCategoryDiscount(String amount) {
    return 'రాయితీ $amount';
  }

  @override
  String get feesEdit => 'మార్చండి';

  @override
  String get feesDelete => 'తొలగించండి';

  @override
  String get feesDeleteTitle => 'ఈ ఫీజు నిర్మాణం తొలగించాలా?';

  @override
  String get feesDeleteMessage =>
      'తరగతికి వేరే ఫీజు నిర్మాణం లేకపోతే, ఈ విద్యార్థులకు ఫీజు నిర్మాణం ఉండదు. ఇప్పటికే ఇచ్చిన రసీదులు అలాగే ఉంటాయి.';

  @override
  String get feesDeleteConfirm => 'తొలగించండి';

  @override
  String get feesDeleted => 'ఫీజు నిర్మాణం తొలగించారు';

  @override
  String get feesTileCollected => 'వసూలైంది';

  @override
  String feesOwing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులు చెల్లించాలి',
      one: '$count విద్యార్థి చెల్లించాలి',
    );
    return '$_temp0';
  }

  @override
  String get feesStatusFilterAll => 'అన్నీ';

  @override
  String get feesStatusFilterPaid => 'చెల్లించారు';

  @override
  String get feesStatusFilterPartial => 'కొంత';

  @override
  String get feesStatusFilterDue => 'చెల్లించనివి';

  @override
  String get feesStatusFilterNoneTitle => 'ఇక్కడ విద్యార్థులు లేరు';

  @override
  String get feesStatusFilterNoneMessage =>
      'ఈ తరగతిలో ఈ స్థితి ఉన్న విద్యార్థి లేరు. అందరినీ చూడటానికి \"అన్నీ\" ఎంచుకోండి.';

  @override
  String feesStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులు',
      one: '$count విద్యార్థి',
    );
    return '$_temp0';
  }

  @override
  String get feesTilePending => 'బకాయి';

  @override
  String get feesNoStructureTitle => 'ఇంకా ఫీజు నిర్మాణం లేదు';

  @override
  String get feesNoStructureMessage => 'ఫీజు నిర్మాణం జోడించి, ఫిల్టర్‌లు ఎంచుకోండి.';

  @override
  String get feesNoStudentsTitle => 'ఈ తరగతిలో విద్యార్థులు లేరు';

  @override
  String get feesNoStudentsMessage => 'ఈ తరగతి లేదా సెక్షన్‌లో చేర్చిన విద్యార్థులు ఇక్కడ కనబడతారు.';

  @override
  String get feesLoadMore => 'మరిన్ని చూపండి';

  @override
  String feesAdmissionId(String id) {
    return 'ప్రవేశ ID $id';
  }

  @override
  String feesStudentPaid(String amount) {
    return 'చెల్లించినది $amount';
  }

  @override
  String feesStudentPending(String amount) {
    return 'బకాయి $amount';
  }

  @override
  String get feesStudentNoStructure => 'ఫీజు నిర్మాణం లేదు';

  @override
  String get feesStatusNotPaid => 'చెల్లించలేదు';

  @override
  String get feesStatusPartiallyPaid => 'కొంత చెల్లించారు';

  @override
  String get feesStatusFullyPaid => 'పూర్తిగా చెల్లించారు';

  @override
  String get feesFormAddTitle => 'ఫీజు జోడించండి';

  @override
  String get feesFormEditTitle => 'ఫీజు మార్చండి';

  @override
  String get feesFormScopeNote => 'నిర్మాణం సంవత్సరం, తరగతి, సెక్షన్ మార్చలేరు. వాటికి మరో నిర్మాణం జోడించండి.';

  @override
  String get feesFormYear => 'విద్యా సంవత్సరం';

  @override
  String get feesFormClass => 'తరగతి';

  @override
  String get feesFormApplyTo => 'ఎవరికి వర్తిస్తుంది';

  @override
  String get feesFormSection => 'సెక్షన్';

  @override
  String get feesFormChoose => 'ఎంచుకోండి';

  @override
  String get feesFormCategories => 'ఫీజు విభాగాలు';

  @override
  String feesFormCategoryTitle(int number) {
    return 'విభాగం $number';
  }

  @override
  String get feesFormCategoryName => 'విభాగం పేరు';

  @override
  String get feesFormCategoryNameHint => 'ట్యూషన్, పుస్తకాలు, రవాణా';

  @override
  String get feesFormCategoryAmount => 'మొత్తం (₹)';

  @override
  String get feesFormCategoryDiscount => 'రాయితీ (₹)';

  @override
  String get feesFormAddCategory => 'విభాగం జోడించండి';

  @override
  String feesFormRemoveCategory(int number) {
    return 'విభాగం $number తీసేయండి';
  }

  @override
  String get feesFormInstalments => 'వాయిదాలు';

  @override
  String get feesFormInstalmentCount => 'వాయిదాల సంఖ్య';

  @override
  String feesFormInstalmentDue(int number) {
    return 'వాయిదా $number గడువు తేదీ';
  }

  @override
  String get feesFormInstalmentFewer => 'వాయిదాలు తగ్గించండి';

  @override
  String get feesFormInstalmentMore => 'వాయిదాలు పెంచండి';

  @override
  String get feesFormTotal => 'మొత్తం ఫీజు';

  @override
  String get feesFormSave => 'సేవ్ చేయండి';

  @override
  String get feesAdded => 'ఫీజు నిర్మాణం జోడించారు';

  @override
  String get feesUpdated => 'ఫీజు నిర్మాణం మార్చారు';

  @override
  String get feesProblemYear => 'విద్యా సంవత్సరం ఎంచుకోండి';

  @override
  String get feesProblemClass => 'తరగతి ఎంచుకోండి';

  @override
  String get feesProblemSection => 'సెక్షన్ ఎంచుకోండి';

  @override
  String get feesProblemName => 'విభాగం పేరు రాయండి';

  @override
  String get feesProblemAmount => 'సరైన మొత్తం రాయండి';

  @override
  String get feesProblemDiscount => 'విభాగం మొత్తం కంటే ఎక్కువ కాని మొత్తం రాయండి';

  @override
  String get feesProblemDuplicate => 'ఈ పేరుతో మరో విభాగం ఉంది';

  @override
  String get feesProblemDate => 'గడువు తేదీ ఎంచుకోండి';

  @override
  String get feesProblemNotAscending => 'ప్రతి గడువు తేదీ ముందటి దాని తర్వాత ఉండాలి';

  @override
  String get feesProblemOutsideYear => 'గడువు తేదీ విద్యా సంవత్సరంలోనే ఉండాలి';

  @override
  String get feesConfirmPaidTitle => 'ఈ నిర్మాణం కింద విద్యార్థులు చెల్లించారు';

  @override
  String feesConfirmPaidMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది విద్యార్థులు',
      one: '$count విద్యార్థి',
    );
    return '$_temp0 ఈ నిర్మాణం కింద చెల్లించారు. సేవ్ చేస్తే వారి ఫీజు మళ్ళీ లెక్కిస్తారు; ఇప్పటికే ఇచ్చిన రసీదులు ఎప్పటికీ మారవు. అయినా సేవ్ చేయాలా?';
  }

  @override
  String get feesConfirmPaidSave => 'అయినా సేవ్ చేయండి';

  @override
  String get errorFeeStructureExists =>
      'ఈ సంవత్సరం ఈ తరగతి లేదా సెక్షన్‌కు ఫీజు నిర్మాణం ఇప్పటికే ఉంది. బదులుగా దాన్ని మార్చండి.';

  @override
  String get errorFeeDuplicateCategory => 'రెండు విభాగాలకు ఒకే పేరు ఉంది.';

  @override
  String get errorFeeInstalmentOutsideYear => 'ఒక గడువు తేదీ విద్యా సంవత్సరానికి బయట ఉంది.';

  @override
  String get errorFeeInstalmentsNotAscending => 'గడువు తేదీలు వరుసగా, ఒకదాని తర్వాత ఒకటి ఉండాలి.';

  @override
  String get errorFeeWouldOverpay =>
      'ఒక విద్యార్థి ఇప్పటికే కొత్త మొత్తం కంటే ఎక్కువ చెల్లించారు. ముందు ఫీజు పెంచండి, లేదా రసీదు రద్దు చేయండి.';

  @override
  String get errorFeeStructureInUse =>
      'ఈ నిర్మాణం కింద ఒక విద్యార్థికి చెల్లుబాటులో ఉన్న రసీదు ఉంది. ముందు ఆ రసీదులు రద్దు చేయండి.';

  @override
  String get errorFeeNotFound => 'ఈ ఫీజు నిర్మాణం, తరగతి లేదా సంవత్సరం కనబడలేదు.';

  @override
  String get feesTabTitle => 'ఫీజులు';

  @override
  String get feesTabNotAuthorized => 'ఈ పేజీ చూసే అనుమతి మీకు లేదు';

  @override
  String get feesTabNoStructureTitle => 'ఈ సంవత్సరానికి ఫీజు లేదు';

  @override
  String get feesTabNoStructureMessage => 'ఎంచుకున్న సంవత్సరంలో ఈ విద్యార్థికి ఏ ఫీజు నిర్మాణమూ వర్తించదు.';

  @override
  String get feesSummaryTitle => 'ఫీజు సారాంశం';

  @override
  String get feesTotalPayable => 'చెల్లించాల్సిన మొత్తం';

  @override
  String get feesPaidLabel => 'చెల్లించినది';

  @override
  String get feesBalance => 'బకాయి';

  @override
  String get feesInstalmentsTitle => 'వాయిదాలు';

  @override
  String feesInstalmentNumber(int number) {
    return 'వాయిదా $number';
  }

  @override
  String get feesInstalmentAmount => 'మొత్తం';

  @override
  String feesInstalmentDue(String date) {
    return 'గడువు $date';
  }

  @override
  String feesInstalmentPaidOf(String paid, String due) {
    return '$dueలో $paid చెల్లించారు';
  }

  @override
  String get feesInstalmentPaid => 'చెల్లించారు';

  @override
  String get feesInstalmentPartiallyPaid => 'కొంత చెల్లించారు';

  @override
  String get feesInstalmentOverdue => 'గడువు దాటింది';

  @override
  String get feesInstalmentDueSoon => 'చెల్లించాలి';

  @override
  String get feesInstalmentUpcoming => 'రాబోయేది';

  @override
  String get feesReceiptsTitle => 'చెల్లింపు రసీదులు';

  @override
  String get feesReceiptsEmpty => 'ఇంకా చెల్లింపులు నమోదు కాలేదు.';

  @override
  String get feesReceiptCancelled => 'రద్దు చేశారు';

  @override
  String feesReceiptTitle(String number) {
    return 'రసీదు $number';
  }

  @override
  String feesReceiptViewLabel(String number) {
    return 'రసీదు $number చూడండి';
  }

  @override
  String feesReceiptDownloadLabel(String number) {
    return 'రసీదు $number డౌన్‌లోడ్ చేయండి';
  }

  @override
  String get feesReceiptPreparing => 'రసీదు సిద్ధమవుతోంది.';

  @override
  String feesReceiptReference(String number) {
    return 'రిఫరెన్స్ $number';
  }

  @override
  String feesReceiptNote(String note) {
    return 'గమనిక: $note';
  }

  @override
  String feesReceiptCancelReason(String reason) {
    return 'రద్దు చేశారు: $reason';
  }

  @override
  String feesReceiptMeta(String mode, String date) {
    return '$mode · $date';
  }

  @override
  String get feesModeCash => 'నగదు';

  @override
  String get feesModeBankTransfer => 'బ్యాంక్ బదిలీ';

  @override
  String get feesModeUpi => 'UPI';

  @override
  String get feesModeCheque => 'చెక్కు';

  @override
  String get feesModeOnline => 'ఆన్‌లైన్';

  @override
  String get feesBreakdownFullTitle => 'పూర్తి వివరాలు';

  @override
  String get feesBaseFee => 'మొత్తం మూల ఫీజు';

  @override
  String get feesCategoryDiscounts => 'విభాగాల రాయితీలు';

  @override
  String get feesAdditionalDiscount => 'అదనపు రాయితీ';

  @override
  String feesConcessionNote(String note) {
    return 'గమనిక: $note';
  }

  @override
  String feesLineBase(String amount) {
    return 'మూల మొత్తం $amount';
  }

  @override
  String feesLineStructureDiscount(String amount) {
    return 'విభాగ రాయితీ $amount';
  }

  @override
  String feesLineStudentDiscount(String amount) {
    return 'ఈ విద్యార్థికి రాయితీ $amount';
  }

  @override
  String get feesTotalPaid => 'చెల్లించిన మొత్తం';

  @override
  String get errorFeeStudentNotFound => 'ఈ విద్యార్థి ఫీజు వివరాలు కనబడలేదు.';

  @override
  String get errorFeeReceiptNotReady => 'రసీదు ఇంకా సిద్ధమవుతోంది. కొన్ని సెకన్ల తర్వాత మళ్ళీ ప్రయత్నించండి.';

  @override
  String get feesModify => 'ఫీజు సవరించండి';

  @override
  String get feesModifyHint => 'ఈ విద్యార్థికి అదనపు రాయితీ ఇవ్వండి.';

  @override
  String get feesAdditionalDiscountField => 'అదనపు రాయితీ (₹)';

  @override
  String get feesConcessionNoteField => 'గమనిక (ఐచ్ఛికం)';

  @override
  String get feesNewTotalPayable => 'చెల్లించాల్సిన కొత్త మొత్తం';

  @override
  String get feesAdjustSave => 'సేవ్ చేయండి';

  @override
  String get feesProblemExceedsTotal => 'రాయితీ మొత్తం ఫీజు కంటే ఎక్కువ కాకూడదు';

  @override
  String get feesRevert => 'వెనక్కి తీసుకోండి';

  @override
  String get feesRevertTitle => 'అదనపు రాయితీ వెనక్కి తీసుకోవాలా?';

  @override
  String get feesRevertMessage =>
      'అదనపు రాయితీ, దాని గమనిక తొలగుతాయి, చెల్లించాల్సిన మొత్తం మళ్ళీ పెరుగుతుంది. ఇప్పటికే ఇచ్చిన రసీదులు అలాగే ఉంటాయి.';

  @override
  String get feesRevertConfirm => 'రాయితీ వెనక్కి తీసుకోండి';

  @override
  String get feesLineDiscountEdit => 'రాయితీ మార్చండి';

  @override
  String feesLineDiscountEditLabel(String category) {
    return '$category రాయితీ మార్చండి';
  }

  @override
  String feesLineDiscountTitle(String category) {
    return '$categoryకు రాయితీ';
  }

  @override
  String get feesLineDiscountField => 'ఈ విద్యార్థికి రాయితీ (₹)';

  @override
  String feesLineDiscountMost(String amount) {
    return 'మీరు ఇవ్వగల గరిష్ఠం: $amount';
  }

  @override
  String get feesInstalmentsEdit => 'మొత్తాలు మార్చండి';

  @override
  String get feesInstalmentsEditTitle => 'వాయిదాలు మార్చండి';

  @override
  String get feesInstalmentsEditMessage =>
      'చెల్లించాల్సిన మొత్తాన్ని వాయిదాల మధ్య పంచండి. గడువు తేదీలు నిర్మాణంలో ఉన్నట్లే ఉంటాయి.';

  @override
  String feesInstalmentAmountField(int number) {
    return 'వాయిదా $number మొత్తం (₹)';
  }

  @override
  String get feesInstalmentsAddUp => 'వాయిదాలు చెల్లించాల్సిన మొత్తానికి సరిపోతున్నాయి.';

  @override
  String feesInstalmentsLeft(String amount) {
    return 'పంచాల్సినది ఇంకా: $amount';
  }

  @override
  String feesInstalmentsOver(String amount) {
    return '$amount ఎక్కువైంది';
  }

  @override
  String get feesAdjustSaved => 'ఫీజు మార్చారు';

  @override
  String get feesRevertSaved => 'అదనపు రాయితీ వెనక్కి తీసుకున్నారు';

  @override
  String get feesAdjustOutdated => 'ఈ ఫీజును మరొకరు మార్చారు. మళ్ళీ చదివాం.';

  @override
  String get errorFeeDiscountExceedsTotal => 'రాయితీ మొత్తం ఫీజు కంటే ఎక్కువ కాకూడదు';

  @override
  String get errorFeeInstalmentsDontAdd => 'వాయిదాల మొత్తం చెల్లించాల్సిన మొత్తానికి సమానంగా ఉండాలి.';

  @override
  String get errorFeeAccountWouldOverpay =>
      'ఈ విద్యార్థి ఇప్పటికే కొత్తగా చెల్లించాల్సిన మొత్తం కంటే ఎక్కువ చెల్లించారు. రసీదు రద్దు చేయండి, లేదా తక్కువ రాయితీ ఇవ్వండి.';

  @override
  String get errorFeeYearClosed => 'ఈ విద్యా సంవత్సరం మూసివేయబడింది, కాబట్టి దీని ఫీజు మార్చలేరు.';

  @override
  String get feesRecordPayment => 'చెల్లింపు నమోదు చేయండి';

  @override
  String feesPaymentHint(String amount) {
    return 'బకాయి $amount. రసీదుకు ఒక సంఖ్య వస్తుంది, తల్లిదండ్రులు దాన్ని డౌన్‌లోడ్ చేసుకోవచ్చు.';
  }

  @override
  String get feesPaymentAmountField => 'అందిన మొత్తం (₹)';

  @override
  String get feesPaymentDateField => 'చెల్లింపు తేదీ';

  @override
  String get feesPaymentModeField => 'చెల్లింపు విధానం';

  @override
  String get feesPaymentReferenceField => 'రిఫరెన్స్ నంబర్';

  @override
  String get feesPaymentNoteField => 'గమనిక (ఐచ్ఛికం)';

  @override
  String get feesPaymentProofTitle => 'రుజువు (ఐచ్ఛికం)';

  @override
  String get feesPaymentSave => 'చెల్లింపు నమోదు చేయండి';

  @override
  String feesPaymentRecorded(String number) {
    return 'చెల్లింపు నమోదైంది. రసీదు $number.';
  }

  @override
  String get feesProblemExceedsBalance => 'ఇది బకాయి కంటే ఎక్కువ';

  @override
  String get feesProblemFutureDate => 'తేదీ భవిష్యత్తులో ఉండకూడదు';

  @override
  String get feesProblemReference => 'రిఫరెన్స్ నంబర్ రాయండి';

  @override
  String get feesReceiptCancel => 'రసీదు రద్దు చేయండి';

  @override
  String feesReceiptCancelLabel(String number) {
    return 'రసీదు $number రద్దు చేయండి';
  }

  @override
  String feesCancelTitle(String number) {
    return 'రసీదు $number రద్దు చేయండి';
  }

  @override
  String get feesCancelMessage =>
      'రసీదు చరిత్రలో \"రద్దు చేశారు\"గా ఉంటుంది, బకాయి మళ్ళీ పెరుగుతుంది. కారణం ఆడిట్ లాగ్‌లో ఉంటుంది.';

  @override
  String get feesCancelReasonField => 'కారణం';

  @override
  String get feesCancelReasonTooShort => 'కనీసం 5 అక్షరాల కారణం రాయండి';

  @override
  String get feesCancelKeep => 'రసీదు ఉంచండి';

  @override
  String feesCancelDone(String number) {
    return 'రసీదు $number రద్దయింది.';
  }

  @override
  String get feesCancelAlready => 'ఈ రసీదు ఇప్పటికే రద్దయింది. ఫీజు మళ్ళీ చదివాం.';

  @override
  String get errorFeeAmountExceedsBalance => 'ఇది ఇంకా చెల్లించాల్సిన బకాయి కంటే ఎక్కువ.';

  @override
  String get errorFeeAccountClosed => 'ఈ ఖాతా మూసివేయబడింది, కాబట్టి చెల్లింపు నమోదు చేయలేరు.';

  @override
  String get errorFeeDateInFuture => 'చెల్లింపు తేదీ భవిష్యత్తులో ఉండకూడదు.';

  @override
  String get errorFeeDateBeforeYear => 'చెల్లింపు తేదీ విద్యా సంవత్సరం మొదలవ్వడానికి ముందుంది.';

  @override
  String get errorFeeProofInvalid => 'రుజువు ఫైల్‌ను వాడలేకపోయాం. తీసేయండి లేదా వేరొకటి ఎంచుకోండి.';

  @override
  String get errorFeeKeyReused => 'ఒకసారి ప్రయత్నించిన తర్వాత ఈ చెల్లింపు మారింది. సరిచూసి మళ్ళీ నమోదు చేయండి.';

  @override
  String get errorFeeKeyRequired => 'చెల్లింపు పంపలేకపోయాం. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get errorFeePaymentInProgress =>
      'మొదటి ప్రయత్నం ఇంకా నమోదవుతోంది. కాసేపు ఆగి, మళ్ళీ \"చెల్లింపు నమోదు చేయండి\" నొక్కండి.';

  @override
  String get errorFeeAlreadyCancelled => 'ఈ రసీదు ఇప్పటికే రద్దయింది.';

  @override
  String get admissionsTitle => 'ప్రవేశాలు';

  @override
  String get admissionsSearchHint => 'పేరు లేదా ఫోన్ వెతకండి';

  @override
  String get admissionsSearchClear => 'వెతుకులాట తీసేయండి';

  @override
  String get admissionsLoadMore => 'మరిన్ని చూపండి';

  @override
  String get admissionsAdd => 'విచారణ జోడించండి';

  @override
  String get admissionsFilterYear => 'సంవత్సరం';

  @override
  String get admissionsFilterAnyYear => 'అన్ని సంవత్సరాలు';

  @override
  String get admissionsFiltersHint => 'ఎంపికలు తెరుస్తుంది';

  @override
  String get admissionsGroupAll => 'అన్నీ';

  @override
  String get admissionsGroupPending => 'పెండింగ్';

  @override
  String get admissionsGroupJoined => 'చేరారు';

  @override
  String get admissionsGroupEnded => 'ముగిసినవి';

  @override
  String get admissionsEmptyTitle => 'ఇంకా విచారణలు లేవు';

  @override
  String get admissionsEmptyMessage => 'మొదటిది నమోదు చేయడానికి \"విచారణ జోడించండి\" నొక్కండి.';

  @override
  String admissionsNoMatchTitle(String query) {
    return '\"$query\"కు సరిపోయే విచారణలు లేవు';
  }

  @override
  String get admissionsNoMatchMessage => 'స్పెల్లింగ్ సరిచూడండి, లేదా ఫోన్ నంబర్ లేదా విచారణ నంబర్‌తో వెతకండి.';

  @override
  String get admissionsEmptyTeacherMessage => 'మీకు ఇంకా ఏ విచారణా ఇవ్వలేదు.';

  @override
  String get admissionsNoFilterMatchTitle => 'ఈ ఎంపికలో విచారణలు లేవు';

  @override
  String get admissionsNoFilterMatchMessage => 'వేరే సంవత్సరం లేదా స్థితి ప్రయత్నించండి.';

  @override
  String get admissionsCall => 'కాల్ చేయండి';

  @override
  String get admissionsWhatsApp => 'WhatsApp';

  @override
  String get admissionsEdit => 'మార్చండి';

  @override
  String get admissionsDelete => 'తొలగించండి';

  @override
  String admissionsCannotOpen(String number) {
    return 'ఈ ఫోన్ దాన్ని తెరవలేకపోయింది. నంబర్ $number.';
  }

  @override
  String admissionsWhatsAppMessage(String institution, String name, String className) {
    return 'నమస్కారం, మేము $institution నుండి. $className తరగతిలో $name విషయమై ఫాలో-అప్ కోసం సంప్రదిస్తున్నాం.';
  }

  @override
  String admissionsClassAndNumber(String className, String number) {
    return '$className · $number';
  }

  @override
  String admissionsFollowUpOn(String date) {
    return '$dateన ఫాలో-అప్';
  }

  @override
  String admissionsAssignedTo(String name) {
    return 'బాధ్యత: $name';
  }

  @override
  String get admissionsDeleteTitle => 'ఈ విచారణను తొలగించాలా?';

  @override
  String admissionsDeleteMessage(String name) {
    return '$name ఇక జాబితాలో ఉండరు.';
  }

  @override
  String get admissionsDeleteConfirm => 'తొలగించండి';

  @override
  String admissionsDeleted(String name) {
    return '$name విచారణ తొలగించారు';
  }

  @override
  String get enquiryStatusNew => 'కొత్తది';

  @override
  String get enquiryStatusFollowUp => 'ఫాలో-అప్';

  @override
  String get enquiryStatusVisited => 'వచ్చారు';

  @override
  String get enquiryStatusInterested => 'ఆసక్తి ఉంది';

  @override
  String get enquiryStatusAdmitted => 'ప్రవేశం పొందారు';

  @override
  String get enquiryStatusNotInterested => 'ఆసక్తి లేదు';

  @override
  String get enquiryStatusClosed => 'ముగిసింది';

  @override
  String get enquirySourceWalkIn => 'నేరుగా వచ్చారు';

  @override
  String get enquirySourcePhoneCall => 'ఫోన్ కాల్';

  @override
  String get enquirySourceReference => 'ఒకరి ద్వారా';

  @override
  String get enquirySourceNewspaper => 'వార్తాపత్రిక';

  @override
  String get enquirySourcePamphlet => 'కరపత్రం';

  @override
  String get enquirySourceHoarding => 'హోర్డింగ్';

  @override
  String get enquirySourceWebsite => 'వెబ్‌సైట్';

  @override
  String get enquirySourceSocialMedia => 'సోషల్ మీడియా';

  @override
  String get enquirySourceOther => 'ఇతరం';

  @override
  String get enquiryAddTitle => 'విచారణ జోడించండి';

  @override
  String get enquiryEditTitle => 'విచారణ మార్చండి';

  @override
  String get enquirySave => 'సేవ్ చేయండి';

  @override
  String enquirySaved(String name) {
    return '$name విచారణ సేవ్ అయింది';
  }

  @override
  String get enquiryDetailTitle => 'విచారణ';

  @override
  String get enquiryDetailPhone => 'ఫోన్';

  @override
  String get enquiryDetailAlternate => 'ప్రత్యామ్నాయ నంబర్';

  @override
  String get enquiryFollowUpAction => 'ఫాలో-అప్ నమోదు చేయండి';

  @override
  String get enquiryFollowUpTitle => 'ఫాలో-అప్ నమోదు చేయండి';

  @override
  String get enquiryFollowUpStatus => 'స్థితి';

  @override
  String get enquiryFollowUpSave => 'ఫాలో-అప్ సేవ్ చేయండి';

  @override
  String enquiryFollowUpSaved(String name) {
    return '$name ఫాలో-అప్ సేవ్ అయింది';
  }

  @override
  String get enquiryFollowUpNoDate =>
      'విచారణ \"ప్రవేశం పొందారు\", \"ఆసక్తి లేదు\" లేదా \"ముగిసింది\" అయితే తేదీ అవసరం లేదు.';

  @override
  String get enquiryConvert => 'విద్యార్థిగా మార్చండి';

  @override
  String get enquiryConvertedNote => 'ఈ విచారణ విద్యార్థిగా మారింది.';

  @override
  String get enquirySectionQuick => 'బిడ్డ';

  @override
  String get enquirySectionMore => 'మరిన్ని వివరాలు';

  @override
  String get enquirySectionParents => 'తల్లిదండ్రులు';

  @override
  String get enquirySectionFollowUp => 'ఫాలో-అప్';

  @override
  String get enquiryFieldStudent => 'విద్యార్థి పేరు';

  @override
  String get enquiryFieldClass => 'తరగతి';

  @override
  String get enquiryFieldEmail => 'ఇమెయిల్';

  @override
  String get enquiryFieldFatherName => 'తండ్రి పేరు';

  @override
  String get enquiryFieldMotherName => 'తల్లి పేరు';

  @override
  String get enquiryFieldFatherPhone => 'తండ్రి ఫోన్';

  @override
  String get enquiryFieldMotherPhone => 'తల్లి ఫోన్';

  @override
  String get enquiryFieldFatherOccupation => 'తండ్రి వృత్తి';

  @override
  String get enquiryFieldMotherOccupation => 'తల్లి వృత్తి';

  @override
  String get enquiryFieldAddress => 'నివాస చిరునామా';

  @override
  String get enquiryFieldPreviousSchool => 'ముందటి పాఠశాల';

  @override
  String get enquiryFieldSource => 'మా గురించి ఎలా తెలిసింది';

  @override
  String get enquiryFieldSourceDetail => 'ఆ వివరాలు';

  @override
  String get enquiryFieldFollowUpDate => 'ఫాలో-అప్ తేదీ';

  @override
  String get enquiryFieldRemarks => 'వ్యాఖ్యలు';

  @override
  String get enquiryFieldAssignedTo => 'బాధ్యత ఎవరికి';

  @override
  String get enquiryUnassigned => 'ఎవరికీ ఇవ్వలేదు';

  @override
  String get errorEnquiryNotFound => 'ఈ విచారణ కనబడలేదు. దీన్ని తొలగించి ఉండవచ్చు.';

  @override
  String get errorStudentEnquiryAlreadyConverted => 'ఈ విచారణ ఇప్పటికే విద్యార్థిగా మారింది, కాబట్టి మళ్ళీ మార్చలేరు.';

  @override
  String get errorStudentEnquiryNotAdmitted =>
      '\"ప్రవేశం పొందారు\"గా గుర్తించిన విచారణను మాత్రమే విద్యార్థిగా మార్చవచ్చు.';

  @override
  String get errorEnquiryAlreadyConverted => 'ఈ విచారణ ఇప్పటికే విద్యార్థిగా మారింది, కాబట్టి దీన్ని మార్చలేరు.';

  @override
  String get errorEnquiryFollowUpPast => 'ఫాలో-అప్ తేదీ గడిచిన రోజు కాకూడదు.';

  @override
  String get errorEnquiryYearNotActive =>
      'ఈ పాఠశాలకు ప్రస్తుత విద్యా సంవత్సరం లేదు. \"పాఠశాల సెటప్\"లో ఒకదాన్ని ప్రస్తుతం చేయండి.';

  @override
  String get errorEnquiryNoClasses => 'విచారణ జోడించే ముందు ఈ పాఠశాలకు తరగతి జోడించండి.';

  @override
  String get adsManageTitle => 'ప్రకటనల నిర్వహణ';

  @override
  String get adsTitle => 'వ్యాపార ప్రకటనలు';

  @override
  String get adsAdd => 'బ్యానర్ జోడించండి';

  @override
  String get adsEmptyTitle => 'ఇంకా బ్యానర్లు జోడించలేదు';

  @override
  String get adsEmptyMessage => 'హోమ్ తెరకు వ్యాపార ప్రకటన బ్యానర్ జోడించడానికి \"బ్యానర్ జోడించండి\" నొక్కండి.';

  @override
  String get adLive => 'ఇప్పుడు కనబడుతోంది';

  @override
  String get adNotLive => 'కనబడటం లేదు';

  @override
  String adDates(String start, String end) {
    return '$start నుండి $end';
  }

  @override
  String get adAudienceEveryone => 'అందరూ';

  @override
  String get adAudienceParents => 'తల్లిదండ్రులు, విద్యార్థులు';

  @override
  String get adAudienceStaff => 'సిబ్బంది';

  @override
  String adPictureLabel(String title) {
    return 'బ్యానర్ బొమ్మ: $title';
  }

  @override
  String get adEdit => 'బ్యానర్ మార్చండి';

  @override
  String get adDelete => 'బ్యానర్ తీసేయండి';

  @override
  String get adCopyLink => 'బొమ్మ లింక్ కాపీ చేయండి';

  @override
  String get adLinkCopied => 'బొమ్మ లింక్ కాపీ అయింది';

  @override
  String get adDeleteTitle => 'ఈ బ్యానర్ తీసేయాలా?';

  @override
  String get adDeleteMessage => 'ఈ వ్యాపార ప్రకటన బ్యానర్‌ను ఖచ్చితంగా తీసేయాలనుకుంటున్నారా?';

  @override
  String get adDeleteConfirm => 'తీసివేయండి';

  @override
  String get adDeleted => 'బ్యానర్ తీసేశారు';

  @override
  String get adAddTitle => 'కొత్త బ్యానర్';

  @override
  String get adEditTitle => 'బ్యానర్ మార్చండి';

  @override
  String get adFieldTitle => 'శీర్షిక';

  @override
  String get adFieldLink => 'లింక్ (ఐచ్ఛికం)';

  @override
  String get adFieldLinkHelper => 'https://తో మొదలవుతుంది';

  @override
  String get adFieldStart => 'ప్రారంభ తేదీ';

  @override
  String get adFieldEnd => 'ముగింపు తేదీ';

  @override
  String get adFieldAudience => 'ఎవరికి కనబడుతుంది';

  @override
  String get adFieldOrder => 'కనబడే క్రమం';

  @override
  String get adFieldOrderHelper => 'చిన్న సంఖ్యలు ముందు వస్తాయి. 0 నుండి 999.';

  @override
  String get adFieldPicture => 'బ్యానర్ బొమ్మ';

  @override
  String get adPictureChooseInstitution => 'ముందు సంస్థను ఎంచుకుని, తర్వాత బొమ్మ జోడించండి.';

  @override
  String get adPictureFromLink => 'లేదా లింక్ నుండి బొమ్మ కాపీ చేయండి';

  @override
  String get adPictureLinkField => 'బొమ్మ లింక్';

  @override
  String get adPictureUseLink => 'ఈ లింక్ వాడండి';

  @override
  String adPictureCopied(String url) {
    return '$url నుండి బొమ్మ కాపీ అయింది';
  }

  @override
  String get adPictureRemove => 'బొమ్మ తీసేయండి';

  @override
  String get adSave => 'సేవ్ చేయండి';

  @override
  String get adSaved => 'బ్యానర్ సేవ్ అయింది';

  @override
  String get adUploadingWait => 'సేవ్ చేసే ముందు బొమ్మ పంపడం పూర్తయ్యే వరకు ఆగండి.';

  @override
  String get errorAdNotFound => 'ఈ బ్యానర్ ఇక లేదు.';

  @override
  String get errorAdScopeNotAllowed =>
      'మొత్తం సొసైటీ బ్యానర్‌ను యజమాని మాత్రమే జోడించగలరు లేదా మార్చగలరు. అడ్మిన్ తమ సంస్థ బ్యానర్లతో పనిచేస్తారు.';

  @override
  String get errorAdEndBeforeStart => 'ముగింపు తేదీ ప్రారంభ తేదీకి ముందుంది.';

  @override
  String get errorAdUrlInvalid => 'https://తో మొదలయ్యే చిరునామా రాయండి';

  @override
  String get errorAdPictureRequired => 'బ్యానర్ బొమ్మ జోడించండి.';

  @override
  String get errorAdPictureInvalid => 'ఈ బొమ్మను వాడలేరు. వేరొకటి ఎంచుకోండి.';

  @override
  String get errorAdNoInstitutions => 'బ్యానర్ జోడించడానికి ఏ సంస్థా లేదు.';

  @override
  String get errorAdUrlNotAllowed => 'ఈ చిరునామాను వాడలేరు. బొమ్మకు పబ్లిక్ https చిరునామా వాడండి.';

  @override
  String get errorAdUrlFetchFailed => 'ఈ చిరునామా నుండి బొమ్మ చదవలేకపోయాం. సరిచూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get notesTitle => 'నా నోట్స్';

  @override
  String get notesAdd => 'నోట్ జోడించండి';

  @override
  String get notesEmptyTitle => 'ఇంకా నోట్స్ లేవు';

  @override
  String get notesEmptyMessage => 'మీరు రాసే నోట్స్ మీకు మాత్రమే. మరెవరూ చదవలేరు.';

  @override
  String get notesPinned => 'పిన్ చేసినవి';

  @override
  String get noteTitle => 'నోట్';

  @override
  String get noteAddTitle => 'కొత్త నోట్';

  @override
  String get noteEditTitle => 'నోట్ మార్చండి';

  @override
  String get noteFieldTitle => 'శీర్షిక (ఐచ్ఛికం)';

  @override
  String get noteFieldContent => 'నోట్';

  @override
  String get noteSave => 'సేవ్ చేయండి';

  @override
  String get noteSaved => 'నోట్ సేవ్ అయింది';

  @override
  String get notePin => 'నోట్ పిన్ చేయండి';

  @override
  String get noteUnpin => 'నోట్ అన్‌పిన్ చేయండి';

  @override
  String get noteEdit => 'నోట్ మార్చండి';

  @override
  String get noteDelete => 'నోట్ తొలగించండి';

  @override
  String get noteDeleteTitle => 'ఈ నోట్ తొలగించాలా?';

  @override
  String get noteDeleteMessage => 'నోట్ శాశ్వతంగా తొలగిపోతుంది.';

  @override
  String get noteDeleteConfirm => 'తొలగించండి';

  @override
  String get noteDeleted => 'నోట్ తొలగించారు';

  @override
  String noteUpdated(String when) {
    return '$whenన మార్చారు';
  }

  @override
  String get errorNoteNotFound => 'ఈ నోట్ ఇక లేదు.';

  @override
  String get checklistsTitle => 'నా చెక్‌లిస్ట్‌లు';

  @override
  String get checklistsAdd => 'చెక్‌లిస్ట్ జోడించండి';

  @override
  String get checklistsEmptyTitle => 'ఇంకా చెక్‌లిస్ట్‌లు లేవు';

  @override
  String get checklistsEmptyMessage => 'మీరు చేసే చెక్‌లిస్ట్‌లు మీకు మాత్రమే. మరెవరూ చదవలేరు.';

  @override
  String checklistProgress(int done, int total) {
    return '$totalలో $done పూర్తయ్యాయి';
  }

  @override
  String checklistProgressLabel(String title, int done, int total) {
    return '$title, $total అంశాల్లో $done పూర్తయ్యాయి';
  }

  @override
  String get checklistStatusCompleted => 'పూర్తయింది';

  @override
  String get checklistStatusInProgress => 'జరుగుతోంది';

  @override
  String get checklistTitle => 'చెక్‌లిస్ట్';

  @override
  String get checklistNoPoints => 'ఈ చెక్‌లిస్ట్‌లో అంశాలు లేవు.';

  @override
  String get checklistAddPoint => 'అంశం జోడించండి';

  @override
  String get checklistAddPointTitle => 'కొత్త అంశం';

  @override
  String get checklistAddPointMessage => 'ఏం చేయాలి?';

  @override
  String get checklistPointLabel => 'అంశం';

  @override
  String get checklistPointTooShort => 'అంశం రాయండి.';

  @override
  String get checklistPointAdd => 'జోడించండి';

  @override
  String get checklistRemovePoint => 'అంశం తీసేయండి';

  @override
  String get checklistMarkAllDone => 'అన్నీ పూర్తయినట్లు గుర్తించండి';

  @override
  String get checklistRename => 'చెక్‌లిస్ట్ పేరు మార్చండి';

  @override
  String get checklistRenameMessage => 'చెక్‌లిస్ట్‌కు కొత్త పేరు ఇవ్వండి.';

  @override
  String get checklistNameLabel => 'పేరు';

  @override
  String get checklistNameTooShort => 'పేరు రాయండి.';

  @override
  String get checklistRenameConfirm => 'సేవ్ చేయండి';

  @override
  String get checklistDelete => 'చెక్‌లిస్ట్ తొలగించండి';

  @override
  String get checklistDeleteTitle => 'ఈ చెక్‌లిస్ట్ తొలగించాలా?';

  @override
  String get checklistDeleteMessage => 'చెక్‌లిస్ట్, దాని అంశాలు శాశ్వతంగా తొలగిపోతాయి.';

  @override
  String get checklistDeleteConfirm => 'తొలగించండి';

  @override
  String get checklistDeleted => 'చెక్‌లిస్ట్ తొలగించారు';

  @override
  String get checklistAddTitle => 'కొత్త చెక్‌లిస్ట్';

  @override
  String get checklistFieldTitle => 'శీర్షిక';

  @override
  String checklistPointN(int number) {
    return 'అంశం $number';
  }

  @override
  String get checklistAddAnotherPoint => 'మరో అంశం జోడించండి';

  @override
  String get checklistSave => 'సేవ్ చేయండి';

  @override
  String get checklistSaved => 'చెక్‌లిస్ట్ సేవ్ అయింది';

  @override
  String get checklistNeedsPoint => 'కనీసం ఒక అంశం జోడించండి.';

  @override
  String get checklistTooManyPoints => 'ఒక చెక్‌లిస్ట్‌లో గరిష్ఠంగా 100 అంశాలు ఉంటాయి.';

  @override
  String get errorChecklistNotFound => 'ఈ చెక్‌లిస్ట్ ఇక లేదు.';

  @override
  String get inboxSend => 'నోటిఫికేషన్ పంపండి';

  @override
  String get sendNotificationTitle => 'నోటిఫికేషన్ పంపండి';

  @override
  String sendNotifyTitle(String name) {
    return '$nameకు తెలియజేయండి';
  }

  @override
  String get sendTo => 'ఎవరికి పంపాలి';

  @override
  String get sendToHint => 'ఎవరికి వెళ్ళాలో ఎంచుకోండి';

  @override
  String get sendToPerson => 'ఎవరికి';

  @override
  String get sendAudienceAll => 'అందరికీ';

  @override
  String get sendAudienceTeachers => 'ఉపాధ్యాయులకు మాత్రమే';

  @override
  String get sendAudienceStudents => 'విద్యార్థులు, తల్లిదండ్రులకు మాత్రమే';

  @override
  String get sendAudienceSection => 'ఒక సెక్షన్ విద్యార్థులకు';

  @override
  String get sendInstitution => 'సంస్థ';

  @override
  String get sendAllInstitutions => 'నా సంస్థలన్నీ';

  @override
  String get sendSection => 'సెక్షన్';

  @override
  String get sendSectionHint => 'సెక్షన్ ఎంచుకోండి';

  @override
  String get sendNoSections => 'మీరు పంపగల సెక్షన్ లేదు.';

  @override
  String get sendNoAudiences => 'మీరు నోటిఫికేషన్లు పంపలేరు.';

  @override
  String get sendFieldTitle => 'శీర్షిక';

  @override
  String get sendFieldBody => 'వివరణ';

  @override
  String get sendAction => 'పంపండి';

  @override
  String sendSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మందికి పంపాం.',
      one: '$count వ్యక్తికి పంపాం.',
      zero: 'పంపాం, కానీ తెలియజేయడానికి ఎవరూ లేరు.',
    );
    return '$_temp0';
  }

  @override
  String get errorAudienceNotAllowed => 'ఈ గ్రూపుకు మీరు పంపలేరు.';

  @override
  String get errorSendNotFound => 'ఆ సెక్షన్ లేదా వ్యక్తి ఇక అందుబాటులో లేరు.';

  @override
  String get aiChatTitle => 'Chat Buddy';

  @override
  String get aiChatOpen => 'Chat Buddy';

  @override
  String aiChatGreeting(String name) {
    return 'హాయ్ $name! ఈ రోజు మీరు ఏం తెలుసుకోవాలని అనుకుంటున్నారు?';
  }

  @override
  String get aiChatInputLabel => 'మీ ప్రశ్న';

  @override
  String get aiChatInputHint => 'టైప్ చేయండి లేదా మైక్ నొక్కండి';

  @override
  String get aiChatSend => 'పంపండి';

  @override
  String get aiChatThinking => 'ఆలోచిస్తోంది';

  @override
  String get aiChatYouSaid => 'మీరు అన్నారు';

  @override
  String get aiChatBuddySaid => 'Chat Buddy అంది';

  @override
  String aiChatQuestionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఈ రోజుకు $count ప్రశ్నలు మిగిలాయి',
      one: 'ఈ రోజుకు $count ప్రశ్న మిగిలింది',
      zero: 'ఈ రోజుకు ప్రశ్నలు మిగలలేదు',
    );
    return '$_temp0';
  }

  @override
  String get errorAiDisabled => 'ఈ పాఠశాలకు సహాయకుడు అందుబాటులో లేదు.';

  @override
  String get errorAiDailyLimit => 'రోజువారీ ప్రశ్నల పరిమితి అయిపోయింది.';

  @override
  String get errorAiMonthlyLimit => 'ఈ పాఠశాల నెలవారీ AI పరిమితి అయిపోయింది.';

  @override
  String get errorAiPaused => 'సహాయకుడు ప్రస్తుతానికి ఆపివేయబడింది. తర్వాత ప్రయత్నించండి.';

  @override
  String get errorAiUnavailable => 'సహాయకుడు బిజీగా ఉంది, మళ్ళీ ప్రయత్నించండి.';

  @override
  String get aiVoiceListening => 'వింటున్నాను\nమామూలుగా మాట్లాడండి';

  @override
  String get aiVoiceMicStart => 'మీ ప్రశ్న అడగండి';

  @override
  String get aiVoiceMicStop => 'వినడం ఆపండి';

  @override
  String get aiVoiceSpeakerOn => 'సమాధానాలు చదివి వినిపించండి';

  @override
  String get aiVoiceSpeakerOff => 'సమాధానాలు చదవడం ఆపండి';

  @override
  String get errorVoicePermission => 'మాటతో అడగాలంటే మైక్ అనుమతి కావాలి';

  @override
  String get errorVoiceUnavailable => 'ఈ పరికరంలో మాటతో అడిగే సౌకర్యం లేదు';

  @override
  String get errorVoiceNoSpeech => 'మాట వినబడలేదు. మళ్ళీ ప్రయత్నించండి.';

  @override
  String get aiLessonExample => 'ఇలా ఆలోచించండి';

  @override
  String get aiLessonPicture => 'బొమ్మ';

  @override
  String get aiLessonFormula => 'ఇలా రాస్తాం';

  @override
  String get aiLessonSteps => 'దశలవారీగా';

  @override
  String get aiLessonTurn => 'ఇప్పుడు మీ వంతు';

  @override
  String get aiFollowSimpler => 'ఇంకా సులభంగా వివరించండి';

  @override
  String get aiFollowExample => 'ఒక ఉదాహరణ చూపించండి';

  @override
  String get aiFollowQuiz => 'నన్ను ప్రశ్న అడగండి';

  @override
  String get aiReport => 'ఫిర్యాదు చేయండి';

  @override
  String get aiReportedLabel => 'ఫిర్యాదు చేశారు';

  @override
  String get aiReportTitle => 'ఈ సమాధానంపై ఫిర్యాదు';

  @override
  String get aiReportQuestion => 'ఈ సమాధానంలో ఏం తప్పుంది?';

  @override
  String get aiReportWrong => 'తప్పు సమాధానం';

  @override
  String get aiReportUnsafe => 'అనుమానాస్పదం లేదా సురక్షితం కాదు';

  @override
  String get aiReportOther => 'ఇతరం';

  @override
  String get aiReportComment => 'వ్యాఖ్య';

  @override
  String get aiReportCommentMissing => 'ఏం తప్పుందో చెప్పండి.';

  @override
  String get aiReportSend => 'ఫిర్యాదు పంపండి';

  @override
  String get aiReportSent => 'ధన్యవాదాలు. BravyNix ఈ సమాధానాన్ని పరిశీలిస్తుంది.';

  @override
  String get aiReportAlready => 'ఈ సమాధానంపై మీరు ఇప్పటికే ఫిర్యాదు చేశారు.';

  @override
  String get errorAiReportNotFound => 'ఈ సమాధానం ఈ రోజు చాట్‌లో ఇక లేదు.';

  @override
  String get aiReportsTitle => 'AI ఫిర్యాదులు';

  @override
  String get aiReportsIntro =>
      'విద్యార్థులు లేదా తల్లిదండ్రులు ఫిర్యాదు చేసిన AI సహాయకుడి సమాధానాలు. ఎందుకో, BravyNix ఏం చేసిందో మీరు చూడగలరు, చాట్ మాత్రం ఎప్పటికీ కాదు.';

  @override
  String get aiReportsEmptyTitle => 'AI ఫిర్యాదులు లేవు';

  @override
  String get aiReportsEmptyMessage => 'ఏ విద్యార్థీ, తల్లిదండ్రులూ సమాధానంపై ఫిర్యాదు చేయలేదు.';

  @override
  String get aiReportsEmptyFiltered => 'ఈ స్థితిలో ఏ ఫిర్యాదూ లేదు.';

  @override
  String get aiReportsStatusAll => 'అన్నీ';

  @override
  String get aiReportStatusNew => 'కొత్తది';

  @override
  String get aiReportStatusInReview => 'పరిశీలనలో';

  @override
  String get aiReportStatusResolved => 'పరిష్కరించారు';

  @override
  String get aiReportDetailTitle => 'AI ఫిర్యాదు';

  @override
  String get aiReportReasonLabel => 'కారణం';

  @override
  String get aiReportReportedOnLabel => 'ఫిర్యాదు చేసిన తేదీ';

  @override
  String get aiReportsCommentLabel => 'విద్యార్థి లేదా తల్లిదండ్రుల వ్యాఖ్య';

  @override
  String get aiReportAnswerTitle => 'ఫిర్యాదు చేసిన సమాధానం';

  @override
  String get aiReportWhatWasDone => 'BravyNix ఏం చేసింది';

  @override
  String get aiReportResolvedOnLabel => 'పరిష్కరించిన తేదీ';

  @override
  String get aiReportChatDeleted => 'ఫిర్యాదు పరిష్కరించినప్పుడు ఆ సమాధానం, చాట్ తొలగించబడ్డాయి.';

  @override
  String get aiReportWaiting => 'BravyNix ఇంకా ఈ ఫిర్యాదును చూడలేదు.';

  @override
  String get aiReportInReviewNote => 'BravyNix ఈ ఫిర్యాదును పరిశీలిస్తోంది.';

  @override
  String get errorAiReportMissing => 'ఈ ఫిర్యాదు కనబడలేదు. ఇది మరో పాఠశాలది కావచ్చు.';
}
