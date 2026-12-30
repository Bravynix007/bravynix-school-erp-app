// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Bravynix ERP';

  @override
  String get languageName => 'English';

  @override
  String get languageTitle => 'Language';

  @override
  String get authSplashTitle => 'Bravynix ERP';

  @override
  String get authTagline => 'Everything your school needs, in one place';

  @override
  String get authEmailExample => 'you@example.com';

  @override
  String get authSignInHelp => 'Need help? Contact your school office.';

  @override
  String get authCheckingSession => 'Checking your sign-in…';

  @override
  String get authRestoreTitle => 'Couldn\'t open the app';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Enter your email. We will send a 6-digit code.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailRequired => 'Enter your email address.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get sendCode => 'Send code';

  @override
  String get codeTitle => 'Enter the code';

  @override
  String get codeSubtitle => 'If this email is registered, a code has been sent.';

  @override
  String get codeLabel => '6-digit code';

  @override
  String get codeRequired => 'Enter all six digits.';

  @override
  String get verify => 'Verify';

  @override
  String resendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String get useDifferentEmail => 'Use a different email';

  @override
  String errorOtpInvalid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '$count attempt',
    );
    return 'Incorrect code. $_temp0 left.';
  }

  @override
  String get errorOtpInvalidNoCount => 'Incorrect code.';

  @override
  String get errorOtpExpired => 'This code has expired. Request a new one.';

  @override
  String get errorOtpAttemptsExceeded => 'Too many incorrect codes. Request a new one.';

  @override
  String errorOtpAttemptsLocked(String duration) {
    return 'Too many incorrect codes. Try again in $duration.';
  }

  @override
  String get errorOtpResendTooSoon => 'Wait a minute before asking for another code.';

  @override
  String get errorOtpRequestLimit => 'Too many codes requested. Try again later.';

  @override
  String get errorAuthLocked => 'Too many failed sign-ins. This email is locked for 30 minutes.';

  @override
  String errorAuthLockedFor(String duration) {
    return 'Too many failed sign-ins. Try again in $duration.';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '$count hour',
    );
    return '$_temp0';
  }

  @override
  String get startAgain => 'Start again';

  @override
  String get errorRateLimited => 'Too many attempts. Try again shortly.';

  @override
  String get errorAccountBlocked => 'This account is blocked and can\'t access the app.';

  @override
  String get errorNetwork => 'Can\'t reach the server. Check your connection and try again.';

  @override
  String get errorOffline => 'No internet. Turn on Wi-Fi or mobile data and try again.';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get errorDeviceStorage => 'Couldn\'t read or save your sign-in on this phone. Try again.';

  @override
  String errorWithRequestId(String requestId) {
    return 'Something went wrong. Reference: $requestId';
  }

  @override
  String get sessionEndedExpired => 'Your session expired. Sign in again.';

  @override
  String get sessionEndedBlocked => 'This account is blocked.';

  @override
  String get sessionEndedElsewhere => 'You were signed out from another device.';

  @override
  String get sessionEndedAdminRevoked =>
      'Your Institution Admin access was removed. Sign in again to use your other roles.';

  @override
  String get sessionEndedEmailChanged => 'The email for this account was changed. Sign in with the new address.';

  @override
  String get sessionEndedGeneric => 'Your session has ended. Sign in again.';

  @override
  String get signOutIncomplete =>
      'You\'re signed out, but this phone couldn\'t forget your sign-in. Sign in and log out again to finish.';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredBody => 'This version of the app is no longer supported. Update the app to continue.';

  @override
  String get updateRequiredAction => 'Update';

  @override
  String get updateRequiredOpenFailed => 'Could not open the download link.';

  @override
  String get homeTitle => 'Home';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get inboxTabOnlyForYou => 'Only for you';

  @override
  String get inboxTabAll => 'All';

  @override
  String get inboxTabAllTeachers => 'All teachers';

  @override
  String get inboxTabAllStudents => 'All students';

  @override
  String get inboxMarkAllRead => 'Mark all as read';

  @override
  String get inboxClear => 'Clear all';

  @override
  String get inboxClearTitle => 'Clear notifications?';

  @override
  String inboxClearMessage(String tab) {
    return 'Every notification in \"$tab\" is deleted for good.';
  }

  @override
  String get inboxClearConfirm => 'Clear';

  @override
  String get inboxEmptyTitle => 'Nothing here yet';

  @override
  String get inboxEmptyMessage => 'New notifications about your school show up here.';

  @override
  String get inboxLoadMore => 'Load more';

  @override
  String get inboxUnread => 'Unread';

  @override
  String get noticeTitle => 'Notification';

  @override
  String get inboxSettings => 'Notification settings';

  @override
  String get notificationSettingsTitle => 'Notification settings';

  @override
  String get notificationSettingsIntro =>
      'Choose which notifications reach your phone. One you switch off still appears in your list, it just does not send an alert.';

  @override
  String get notificationSettingsAlertsOff =>
      'Notifications are turned off for this app on your phone. Turn them on in Settings to get alerts.';

  @override
  String get notificationCategoryAttendance => 'Attendance';

  @override
  String get notificationCategoryAttendanceDetail => 'When your child is marked absent';

  @override
  String get notificationCategoryDiary => 'Diary';

  @override
  String get notificationCategoryDiaryDetail => 'New diary entries for your child';

  @override
  String get notificationCategoryEvent => 'Events and holidays';

  @override
  String get notificationCategoryEventDetail => 'New or changed events and holidays';

  @override
  String get notificationCategoryExam => 'Exam datesheets and results';

  @override
  String get notificationCategoryExamDetail => 'Datesheets, changes to them and published results';

  @override
  String get notificationCategoryFees => 'Fees';

  @override
  String get notificationCategoryFeesDetail => 'Reminders, payments and overdue fees';

  @override
  String get notificationCategoryAdmission => 'Admission follow-ups';

  @override
  String get notificationCategoryAdmissionDetail => 'Enquiries you are to follow up today';

  @override
  String get notificationCategoryMarksSheet => 'Marks sheets';

  @override
  String get notificationCategoryMarksSheetDetail => 'Marks submitted or changed by teachers';

  @override
  String get notificationCategoryAnnouncement => 'Announcements';

  @override
  String get notificationCategoryAnnouncementDetail => 'Messages sent by your school';

  @override
  String get notificationCategoryAiReport => 'AI reports';

  @override
  String get notificationCategoryAiReportDetail => 'A new AI report for your school';

  @override
  String get notificationCategoryPlatformDue => 'Platform dues';

  @override
  String get notificationCategoryPlatformDueDetail => 'When BravyNix raises a due for your Society';

  @override
  String inboxFrom(String sender, String when) {
    return 'From: $sender · $when';
  }

  @override
  String get bellTooltip => 'Notifications';

  @override
  String bellUnread(int count) {
    return '$count unread';
  }

  @override
  String get quickAccessTitle => 'Quick Access';

  @override
  String get auditTitle => 'Audit';

  @override
  String get auditFilterInstitution => 'Institution';

  @override
  String get auditFilterAnyInstitution => 'All Institutions';

  @override
  String get auditFilterFrom => 'From';

  @override
  String get auditFilterTo => 'To';

  @override
  String get auditEmptyTitle => 'Nothing logged';

  @override
  String get auditEmptyMessage => 'No entry matches these filters.';

  @override
  String get auditOutcomeSuccess => 'Done';

  @override
  String get auditOutcomeDenied => 'Denied';

  @override
  String get auditOutcomeFailed => 'Failed';

  @override
  String get auditViaSupport => 'Support access';

  @override
  String auditViaSupportBy(String actor) {
    return '$actor, with support access';
  }

  @override
  String auditByActor(String name, String role) {
    return '$name · $role';
  }

  @override
  String get auditSystemActor => 'System';

  @override
  String get auditUnnamedActor => 'Unnamed';

  @override
  String get auditDetailTitle => 'Audit entry';

  @override
  String get auditDetailAction => 'Action';

  @override
  String get auditDetailBy => 'By';

  @override
  String get auditDetailWhen => 'When';

  @override
  String get auditDetailOutcome => 'Result';

  @override
  String get auditDetailRecord => 'Record';

  @override
  String get auditDetailReason => 'Reason';

  @override
  String get auditDetailRequest => 'Request';

  @override
  String get auditChanges => 'What changed';

  @override
  String auditBefore(String value) {
    return 'Before: $value';
  }

  @override
  String auditAfter(String value) {
    return 'After: $value';
  }

  @override
  String get auditNoValues => 'No values were recorded for this entry.';

  @override
  String get auditEmptyValue => 'empty';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeChildNotFound => 'This child could not be found. Their access may have changed.';

  @override
  String get homeSomeMissing => 'Some of this page could not be loaded.';

  @override
  String get homeRefreshFailed => 'Could not refresh. Showing what was loaded before.';

  @override
  String homeBannerPicture(String title) {
    return 'Advertisement: $title';
  }

  @override
  String get homeBannerOpenFailed => 'Could not open the link.';

  @override
  String get homeTileStudents => 'Total Students';

  @override
  String get homeTileStaff => 'Teachers & Staff';

  @override
  String get homeTilePending => 'Pending Admissions';

  @override
  String get homeTilePeriods => 'Periods today';

  @override
  String get homeTileDiaryDue => 'Diary entries due';

  @override
  String homeClassTeacher(String section) {
    return 'Class teacher · $section';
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
      other: '$count more students than a week ago',
      one: '$count more student than a week ago',
    );
    return '$_temp0';
  }

  @override
  String homeStudentsFewer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fewer students than a week ago',
      one: '$count fewer student than a week ago',
    );
    return '$_temp0';
  }

  @override
  String homeStudentsTrendNote(String from, String to) {
    return 'Last 8 weeks $from → $to';
  }

  @override
  String homeStudentsTrendLabel(String from, String to) {
    return 'Students over the last 8 weeks, $from to $to';
  }

  @override
  String homeAdmissionsSplit(int newCount, int visited, int due) {
    return '$newCount new · $visited visited · $due due';
  }

  @override
  String homeAdmissionsSplitLabel(int newCount, int visited, int due) {
    return '$newCount new enquiries, $visited visited, $due follow-ups due';
  }

  @override
  String get homeWeekAttendanceTitle => 'Attendance this week';

  @override
  String homeAttendancePercent(String percent) {
    return '$percent%';
  }

  @override
  String get homeAttendanceNone => 'No register was taken this week.';

  @override
  String homeAttendanceUp(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '▲ $points points vs last week',
      one: '▲ $points point vs last week',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceDown(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '▼ $points points vs last week',
      one: '▼ $points point vs last week',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceUpSpoken(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Up $points points from last week',
      one: 'Up $points point from last week',
    );
    return '$_temp0';
  }

  @override
  String homeAttendanceDownSpoken(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Down $points points from last week',
      one: 'Down $points point from last week',
    );
    return '$_temp0';
  }

  @override
  String get homeAttendanceSame => 'Same as last week';

  @override
  String homeAttendanceDayReading(String day, String percent) {
    return '$day · $percent%';
  }

  @override
  String homeAttendanceDayNone(String day) {
    return '$day · no register';
  }

  @override
  String homeAttendanceDaySpoken(String day, String percent) {
    return '$day, $percent% present';
  }

  @override
  String homeAttendanceDayNoneSpoken(String day) {
    return '$day, no register';
  }

  @override
  String get homeFeesCollected => 'Fees collected';

  @override
  String get homeFeesDues => 'Dues pending';

  @override
  String feeTotalsOf(String total) {
    return 'of $total';
  }

  @override
  String feeTotalsPercent(String percent) {
    return '$percent%';
  }

  @override
  String feeTotalsPercentLabel(String percent) {
    return '$percent% collected';
  }

  @override
  String feeTotalsProgressLabel(String percent, String total) {
    return 'Fees collected, $percent% of $total';
  }

  @override
  String get homeActionRequired => 'Action Required';

  @override
  String get homeActionNone => 'No follow-ups are due.';

  @override
  String get homeViewAll => 'View all';

  @override
  String get homeRecentAdmissions => 'Recent Admissions';

  @override
  String get homeRecentAdmissionsNone => 'No enquiries yet.';

  @override
  String homeEnquiryFollowUp(String date) {
    return 'Follow up $date';
  }

  @override
  String get homeUpcomingEvents => 'Upcoming Events';

  @override
  String get homeEventsNone => 'No events are coming up.';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeTimetableToday => 'Today\'s timetable';

  @override
  String get homeTimetableNone => 'No periods today.';

  @override
  String get homeFullWeek => 'Full week';

  @override
  String homePeriod(int number) {
    return 'Period $number';
  }

  @override
  String get homeBreak => 'Break';

  @override
  String get homeLessonNow => 'Now';

  @override
  String get homeLessonNext => 'Next';

  @override
  String homeBreakMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String homeLessonProgress(int percent) {
    return '$percent% of the period gone';
  }

  @override
  String homeLessonTimes(String start, String end) {
    return '$start to $end';
  }

  @override
  String get homeAttendanceTitle => 'Attendance';

  @override
  String get homeMyClass => 'My class';

  @override
  String homeClassOverline(String section, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '$count student',
    );
    return '$section · $_temp0';
  }

  @override
  String get homeClassAttendanceToday => 'Attendance today';

  @override
  String get homePresentToday => 'present today';

  @override
  String homePresentTodaySpoken(int present, int total) {
    return '$present of $total present today';
  }

  @override
  String homePresentRest(int present, int rest) {
    return '$present present · $rest not present';
  }

  @override
  String get homeRegisterNotTaken => 'Register not taken yet';

  @override
  String homeResultPassed(int passed, int total) {
    return '$passed/$total passed';
  }

  @override
  String get homeClassAverageShort => 'class avg';

  @override
  String get homeAttendanceNotSubmitted => 'Not submitted';

  @override
  String get homeAttendanceSubmitted => 'Submitted';

  @override
  String homeAttendanceHoliday(String title) {
    return 'Holiday: $title';
  }

  @override
  String get homeAttendanceMark => 'Mark attendance';

  @override
  String homeChildToday(String name) {
    return '$name today';
  }

  @override
  String get homeTodayTitle => 'Today';

  @override
  String homeStatusToday(String status) {
    return '$status today';
  }

  @override
  String get homeNotMarkedYet => 'Not marked yet';

  @override
  String homeAttendanceMonth(String percentage) {
    return '$percentage% attended this month';
  }

  @override
  String get homeAttendanceMonthNone => 'No day is marked this month yet.';

  @override
  String get homeAttendanceThisMonth => 'This month';

  @override
  String homeLastDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count days marked',
      one: 'Last day marked',
    );
    return '$_temp0';
  }

  @override
  String homeStripSpoken(int count, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count days marked: $parts',
      one: 'Last day marked: $parts',
    );
    return '$_temp0';
  }

  @override
  String homeStripPart(int count, String status) {
    return '$count $status';
  }

  @override
  String get homeDiaryEntries => 'Diary entries';

  @override
  String get homeDiaryNotes => 'Diary & homework';

  @override
  String homeDiaryBy(String teacher) {
    return 'By $teacher';
  }

  @override
  String get homeDiaryNone => 'Nothing written yet.';

  @override
  String get homeRecentResults => 'Recent exam results';

  @override
  String get homeRecentResultsNone => 'No results are published yet.';

  @override
  String get homeRecentMarks => 'Recent marks';

  @override
  String get homeRecentMarksNone => 'No marks are published yet.';

  @override
  String homeMarksLine(String obtained, String total, String percentage) {
    return '$obtained / $total · $percentage%';
  }

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventsPreviousMonth => 'Previous month';

  @override
  String get eventsNextMonth => 'Next month';

  @override
  String get eventsFilterAll => 'All';

  @override
  String get eventsFilterHolidays => 'Holidays';

  @override
  String get eventsEmptyTitle => 'No events this month';

  @override
  String get eventsEmptyMessage => 'Events and holidays your school adds show up here.';

  @override
  String get eventsEmptyHolidaysTitle => 'No holidays this month';

  @override
  String get eventHolidayTag => 'Holiday';

  @override
  String get eventWhen => 'When';

  @override
  String eventOneDay(String date) {
    return '$date';
  }

  @override
  String eventDays(String start, String end) {
    return '$start to $end';
  }

  @override
  String get eventVenue => 'Venue';

  @override
  String get eventAudience => 'Told to';

  @override
  String get eventAudienceEveryone => 'Everyone';

  @override
  String get eventAudienceStudents => 'Students and parents';

  @override
  String get eventAudienceStaff => 'Staff';

  @override
  String get eventScope => 'Belongs to';

  @override
  String get eventScopeSociety => 'The whole Society';

  @override
  String get eventScopeInstitution => 'One Institution';

  @override
  String get eventHolidayType => 'Kind of holiday';

  @override
  String get eventHolidayPublic => 'Public holiday';

  @override
  String get eventHolidayVacation => 'Vacation';

  @override
  String get eventHolidayEvent => 'Event holiday';

  @override
  String get eventHolidayOptional => 'Optional';

  @override
  String get eventHolidayFor => 'Holiday for';

  @override
  String get eventHolidayForStudents => 'Students';

  @override
  String get eventHolidayForStaff => 'Staff';

  @override
  String get eventHolidayForBoth => 'Students and staff';

  @override
  String get eventHolidayClasses => 'Classes';

  @override
  String get eventHolidayEveryClass => 'Every class';

  @override
  String eventHolidaySomeClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '$count class',
    );
    return '$_temp0';
  }

  @override
  String get errorEventNotFound => 'This event is no longer available.';

  @override
  String get errorChildAccessBlocked => 'Access to this child\'s information is blocked. Contact the school.';

  @override
  String get logOut => 'Log out';

  @override
  String get back => 'Back';

  @override
  String get roleSuperAdmin => 'Super Admin';

  @override
  String get roleSocietyOwner => 'Society Owner';

  @override
  String get roleInstitutionAdmin => 'Institution Admin';

  @override
  String get roleTeacherStaff => 'Teacher / Staff';

  @override
  String get roleStudentParent => 'Parent / Student';

  @override
  String get roleTeacher => 'Teacher';

  @override
  String get roleParent => 'Parent';

  @override
  String get roleBlocked => 'Blocked';

  @override
  String get chooseRoleTitle => 'Choose a role';

  @override
  String get chooseRoleSubtitle => 'You can switch roles later from Profile.';

  @override
  String get roleCurrent => 'Current role';

  @override
  String get noRoleTitle => 'No role available';

  @override
  String get noRoleBody => 'This account has no active role. Ask your Society to add you, then sign in again.';

  @override
  String get errorContextNotAvailable => 'You no longer have that role. Choose another one or sign in again.';

  @override
  String get errorAccessBlocked => 'Access is blocked for that role. Choose another one or contact your Society.';

  @override
  String get errorSectionBlocked => 'Access is blocked for your group. Contact your Society.';

  @override
  String get errorSectionBlockedOwners => 'Access to your Society is blocked. Contact BravyNix support.';

  @override
  String blockedOwnersNotice(String society) {
    return 'Access to $society is blocked. Contact BravyNix support.';
  }

  @override
  String blockedStaffNotice(String society) {
    return 'Your access to $society is blocked. Contact your Society.';
  }

  @override
  String blockedChildNotice(String child) {
    return 'Access to $child\'s information is blocked. Contact the school.';
  }

  @override
  String get childSwitchHint => 'Change child';

  @override
  String get childSwitchTitle => 'Choose a child';

  @override
  String childDetail(String classSection, String institution) {
    return '$classSection, $institution';
  }

  @override
  String get childNoClass => 'Not placed in a class yet';

  @override
  String get blockedParentNotice => 'Access to your children\'s information is blocked. Contact the school.';

  @override
  String blocksTitle(String society) {
    return 'Blocked in $society';
  }

  @override
  String get blockTitleOwners => 'Owners';

  @override
  String blockTitleStaff(String institution) {
    return 'Staff of $institution';
  }

  @override
  String blockTitleStudents(String institution) {
    return 'Parents of $institution';
  }

  @override
  String blockReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String blockedOn(String date) {
    return 'Blocked on $date';
  }

  @override
  String get retry => 'Try again';

  @override
  String get openSettings => 'Open settings';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileRole => 'Role';

  @override
  String get profileSociety => 'Society';

  @override
  String get themeColour => 'Theme colour';

  @override
  String get accentTeal => 'BravyNix Teal';

  @override
  String get accentForestGreen => 'Forest Green';

  @override
  String get accentRoyalPurple => 'Royal Purple';

  @override
  String get accentSteelBlue => 'Steel Blue';

  @override
  String get accentRosePink => 'Rose Pink';

  @override
  String get accentSunsetOrange => 'Sunset Orange';

  @override
  String get accentDarkCyan => 'Dark Cyan';

  @override
  String get switchRole => 'Switch role';

  @override
  String get switchRoleDetail => 'Use the app as another role';

  @override
  String get platformDuesTitle => 'Platform dues';

  @override
  String get platformDuesDetail => 'What BravyNix has charged your Society';

  @override
  String platformDuesBannerDue(String amount) {
    return 'You are due $amount';
  }

  @override
  String get platformDuesBannerPaid => 'All dues are paid';

  @override
  String get platformDuesBannerPaidDetail => 'Nothing is waiting for payment.';

  @override
  String get platformDuesEmptyTitle => 'No dues yet';

  @override
  String get platformDuesEmptyMessage => 'BravyNix has not charged your Society anything so far.';

  @override
  String get platformDuesSection => 'Dues';

  @override
  String get platformPriceRatesTitle => 'Price per student';

  @override
  String get platformPriceRatesFailed => 'The prices could not be loaded.';

  @override
  String platformPriceRatePerStudent(String amount) {
    return '$amount per student';
  }

  @override
  String platformPriceRateSince(String date) {
    return 'Since $date';
  }

  @override
  String platformPriceRateFrom(String amount, String date) {
    return '$amount per student from $date';
  }

  @override
  String get platformPriceRateNotYet => 'No charge yet';

  @override
  String get platformPriceRateNone => 'No price set yet';

  @override
  String get dueStatusDue => 'Due';

  @override
  String get dueStatusPaid => 'Paid';

  @override
  String get dueStatusCancelled => 'Cancelled';

  @override
  String get dueStatusOverdue => 'Overdue';

  @override
  String duePeriod(String start, String end) {
    return '$start to $end';
  }

  @override
  String duePayBy(String date) {
    return 'Pay by $date';
  }

  @override
  String duePaidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String get dueDetailTitle => 'Due';

  @override
  String get duePayByLabel => 'Pay by';

  @override
  String get duePaidOnLabel => 'Paid on';

  @override
  String get dueInvoiceNumber => 'Invoice number';

  @override
  String get duePeriodLabel => 'Period';

  @override
  String get dueTotal => 'Total';

  @override
  String dueStudentsTimesRate(int count, String rate) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString students',
      one: '$countString student',
    );
    return '$_temp0 × $rate';
  }

  @override
  String get dueAdjustment => 'Adjustment';

  @override
  String get dueHowReached => 'How the total was reached';

  @override
  String get duePaymentTitle => 'Payment';

  @override
  String get duePaidBy => 'Paid by';

  @override
  String get duePaymentReference => 'Reference';

  @override
  String get dueReceipt => 'Receipt';

  @override
  String get duePaymentProof => 'Payment proof';

  @override
  String get dueFileHint => 'View or download';

  @override
  String get dueCancelledNote => 'Cancelled by BravyNix. You do not owe this.';

  @override
  String get paymentModeCash => 'Cash';

  @override
  String get paymentModeBankTransfer => 'Bank transfer';

  @override
  String get paymentModeUpi => 'UPI';

  @override
  String get paymentModeCheque => 'Cheque';

  @override
  String get cancel => 'Cancel';

  @override
  String get schoolSetupTitle => 'School setup';

  @override
  String get schoolSetupDetail => 'Your Institutions and how they are set up';

  @override
  String get institutionsTitle => 'Institutions';

  @override
  String get institutionsDetail => 'The Institutions you work in';

  @override
  String get institutionsEmptyTitle => 'No Institutions yet';

  @override
  String get institutionsEmptyMessage => 'There is no active Institution for you to work in.';

  @override
  String get institutionTitle => 'Institution';

  @override
  String get institutionSwitchHint => 'Change Institution';

  @override
  String get institutionSwitchTitle => 'Choose an Institution';

  @override
  String get institutionCode => 'Code';

  @override
  String get institutionPlace => 'Place';

  @override
  String get institutionBoard => 'Board';

  @override
  String get institutionAffiliation => 'Affiliation number';

  @override
  String get institutionGstin => 'GSTIN';

  @override
  String get institutionContact => 'Contact';

  @override
  String get addressSection => 'Address';

  @override
  String get institutionPhone => 'Phone';

  @override
  String get institutionTelephone => 'Telephone';

  @override
  String get institutionClassesOffered => 'Classes offered';

  @override
  String get institutionNoClassesOffered => 'No class categories are offered yet.';

  @override
  String get institutionDeactivate => 'Deactivate Institution';

  @override
  String institutionDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get institutionDeactivateMessage =>
      'It leaves your list, and the Institution Admins of it lose access to it. Nothing is deleted.';

  @override
  String get institutionDeactivated => 'Institution deactivated';

  @override
  String get institutionAdd => 'Add Institution';

  @override
  String get institutionAddTitle => 'Add Institution';

  @override
  String get institutionEdit => 'Edit';

  @override
  String get institutionEditTitle => 'Edit Institution';

  @override
  String get institutionSaved => 'Institution saved';

  @override
  String get institutionSave => 'Save';

  @override
  String get institutionFormBasics => 'Details';

  @override
  String get institutionName => 'Name';

  @override
  String get institutionCodeHelper => 'Letters and digits. It can\'t be changed after saving.';

  @override
  String get institutionBoardNone => 'Not set';

  @override
  String get addressLine1 => 'Address line 1';

  @override
  String get addressLine2 => 'Address line 2';

  @override
  String get addressPincode => 'Pincode';

  @override
  String get placeCountry => 'Country';

  @override
  String get placeState => 'State';

  @override
  String get placeCity => 'City';

  @override
  String get phoneCountryCode => 'Country code';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get institutionNoCategories => 'There are no class categories to choose from.';

  @override
  String get fieldRequired => 'Required';

  @override
  String get errorFieldRequired => 'This field is required.';

  @override
  String get errorInstitutionDuplicate => 'Another Institution already uses this code.';

  @override
  String get errorVersionConflict => 'Someone else changed this. Your changes were not saved.';

  @override
  String get institutionReload => 'Reload';

  @override
  String get errorCategoryInUse =>
      'Classes already use a category you unticked, so it has to stay offered. Tick it again to save.';

  @override
  String get errorReferenceInactive => 'Something you chose is no longer available. Choose again.';

  @override
  String get errorValidation => 'Check the fields marked in red.';

  @override
  String get academicYearsTitle => 'Academic years';

  @override
  String get academicYearsDetail => 'The school years of each Institution';

  @override
  String get academicYearsEmptyTitle => 'No academic years yet';

  @override
  String get academicYearsEmptyMessage => 'Add the first year. It becomes the current year.';

  @override
  String get academicYearAdd => 'Add academic year';

  @override
  String get academicYearAddTitle => 'Add academic year';

  @override
  String get academicYearEditTitle => 'Edit academic year';

  @override
  String get academicYearEdit => 'Edit';

  @override
  String get academicYearCurrent => 'Current';

  @override
  String get academicYearCurrentHint => 'To deactivate this year, make another year current first.';

  @override
  String get backToList => 'Back to the list';

  @override
  String get academicYearMakeCurrent => 'Make current';

  @override
  String get academicYearDeactivate => 'Deactivate';

  @override
  String academicYearDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get academicYearDeactivateMessage => 'It leaves the list and its dates are free again. Nothing is deleted.';

  @override
  String get academicYearDeactivated => 'Academic year deactivated';

  @override
  String academicYearMadeCurrent(String name) {
    return '$name is now the current year';
  }

  @override
  String get academicYearSaved => 'Academic year saved';

  @override
  String get academicYearName => 'Name';

  @override
  String get academicYearNameHelper => 'For example 2026-2027';

  @override
  String get academicYearStart => 'Starts on';

  @override
  String get academicYearEnd => 'Ends on';

  @override
  String academicYearDates(String start, String end) {
    return '$start to $end';
  }

  @override
  String get academicYearSave => 'Save';

  @override
  String get errorYearOverlap => 'These dates overlap another academic year of this Institution.';

  @override
  String get errorYearDuplicate => 'Another academic year of this Institution has this name.';

  @override
  String get examsTitle => 'Exams';

  @override
  String get examsDetail => 'The exam names of an academic year, with their kind and dates';

  @override
  String get examsEmptyTitle => 'No exams yet';

  @override
  String get examsEmptyMessage =>
      'Add the exams of this academic year, such as Term 1. Their datesheets, marks and results are built from them.';

  @override
  String get examsFilterYear => 'Academic year';

  @override
  String get examsFilterClear => 'Clear filters';

  @override
  String get examsFilterHint => 'Opens choices';

  @override
  String get examAdd => 'Add exam';

  @override
  String get examAddTitle => 'Add exam';

  @override
  String get examEditTitle => 'Edit exam';

  @override
  String get examEdit => 'Edit';

  @override
  String get examDeactivate => 'Deactivate';

  @override
  String examDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get examDeactivateMessage =>
      'It leaves the list and its name is free again. An exam with papers cannot be deactivated until they are removed.';

  @override
  String get examDeactivated => 'Exam deactivated';

  @override
  String get examSaved => 'Exam saved';

  @override
  String examDates(String start, String end) {
    return '$start to $end';
  }

  @override
  String get examDatesheetPublished => 'Datesheet published';

  @override
  String examYearNote(String year) {
    return 'Academic year $year. The exam days must fall inside it.';
  }

  @override
  String get examName => 'Exam name';

  @override
  String get examNameHelper => 'For example Term 1';

  @override
  String get examType => 'Kind of exam';

  @override
  String get examStart => 'First day';

  @override
  String get examEnd => 'Last day';

  @override
  String get examSave => 'Save';

  @override
  String get examTypeUnitTest => 'Unit test';

  @override
  String get examTypeMidTerm => 'Mid term';

  @override
  String get examTypeFinal => 'Final';

  @override
  String get examTypeQuarterly => 'Quarterly';

  @override
  String get examTypeHalfYearly => 'Half yearly';

  @override
  String get examTypeAnnual => 'Annual';

  @override
  String get errorExamDuplicate => 'Another exam of this academic year has this name.';

  @override
  String get errorExamStartOutside => 'Pick a day inside the academic year.';

  @override
  String get errorExamEndOutside => 'Pick a day inside the academic year, not before the first day.';

  @override
  String get errorExamPaperOutside => 'A paper of this exam falls outside these days. Move or remove the paper first.';

  @override
  String get errorExamInUse => 'This exam has papers. Remove them first.';

  @override
  String get errorExamYearInactive => 'This academic year has been deactivated.';

  @override
  String get errorExamNotFound => 'This exam could not be found. It may have been deactivated.';

  @override
  String get examDatesheet => 'Datesheet';

  @override
  String get datesheetTitle => 'Datesheet';

  @override
  String datesheetExamLine(String exam, String start, String end) {
    return '$exam: $start to $end';
  }

  @override
  String get datesheetEmptyTitle => 'No papers yet';

  @override
  String get datesheetEmptyMessage =>
      'Add the papers of this exam, section by section. Publish the datesheet when it is ready, so parents and teachers can read it.';

  @override
  String get datesheetNoMatchTitle => 'No papers for this section';

  @override
  String get datesheetNoMatchMessage => 'Clear the filter to see the papers of every section.';

  @override
  String get datesheetFilterSection => 'Section';

  @override
  String get examScheduleTitle => 'Exam datesheet';

  @override
  String get myPapersTitle => 'My papers and invigilation';

  @override
  String get myPapersEmptyTitle => 'No papers for you';

  @override
  String get myPapersEmptyMessage =>
      'The papers you mark or invigilate this year show here as soon as the school adds them.';

  @override
  String get errorMyPapersNotFound => 'You have no staff record at this school, so there are no papers to show.';

  @override
  String paperExamLine(String name) {
    return 'Exam: $name';
  }

  @override
  String get marksTitle => 'Marks';

  @override
  String get paperMarksEnter => 'Enter marks';

  @override
  String get paperMarksOpen => 'Marks';

  @override
  String marksSheetPaper(String subject, String exam) {
    return '$subject, $exam';
  }

  @override
  String get marksStatusNotStarted => 'Not started';

  @override
  String get marksStatusDraft => 'Draft';

  @override
  String get marksStatusSubmitted => 'Submitted';

  @override
  String get marksStatusLocked => 'Locked';

  @override
  String get marksStatusCancelled => 'Cancelled';

  @override
  String marksVerifiedBy(String name) {
    return 'Verified by $name';
  }

  @override
  String get marksSubmittedNote =>
      'This sheet is submitted for checking. A change you save is shown to the admins to check again.';

  @override
  String get marksLockedNote => 'This sheet is locked. Its marks can no longer be changed.';

  @override
  String get marksCancelledNote => 'This sheet was cancelled. Its marks can no longer be changed.';

  @override
  String get marksFieldLabel => 'Marks';

  @override
  String marksOutOf(int max) {
    return 'out of $max';
  }

  @override
  String get marksAbsent => 'Absent';

  @override
  String get marksSaveDraft => 'Save draft';

  @override
  String get marksSubmit => 'Submit';

  @override
  String get marksSaveChanges => 'Save changes';

  @override
  String get marksSaved => 'Marks saved';

  @override
  String get marksSubmitted => 'Marks submitted for checking';

  @override
  String get marksEmptyTitle => 'No students on the roll';

  @override
  String get marksEmptyMessage => 'No student is placed in this section on the day of the paper.';

  @override
  String get marksReload => 'Read the marks again';

  @override
  String get marksVerifyTitle => 'Marks to verify';

  @override
  String get marksVerifyFilter => 'Show';

  @override
  String get marksVerifyToVerify => 'To verify';

  @override
  String get marksNoticeCancelledTitle => 'This marks sheet was cancelled';

  @override
  String get marksNoticeCancelledMessage =>
      'It was cancelled after the notice was sent, and its paper is free for a new sheet.';

  @override
  String get marksVerifyEmptyTitle => 'No sheets here';

  @override
  String get marksVerifyEmptyMessage =>
      'No marks sheet is in this state. Sheets teachers submit for checking appear under To verify.';

  @override
  String marksVerifyPaperDay(String day) {
    return 'Paper on $day';
  }

  @override
  String marksVerifyStudents(int count, int absent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '$count student',
    );
    return '$_temp0, $absent absent';
  }

  @override
  String marksVerifyEnteredBy(String name) {
    return 'Entered by $name';
  }

  @override
  String marksVerifySubmittedBy(String name, String when) {
    return 'Submitted by $name on $when';
  }

  @override
  String get marksLock => 'Verify and lock';

  @override
  String get marksLockTitle => 'Lock this sheet?';

  @override
  String get marksLockMessage =>
      'The marks become final and your name is shown as the one who verified them. Only the Society Owner can open the sheet again.';

  @override
  String get marksLockedDone => 'Sheet locked';

  @override
  String get marksSaveBeforeLock => 'Save your changes before you lock the sheet.';

  @override
  String get marksCancelSheet => 'Cancel sheet';

  @override
  String get marksCancelTitle => 'Cancel this sheet?';

  @override
  String get marksCancelMessage =>
      'The marks are kept in the record, and the paper starts again with a blank sheet. A sheet that is locked cannot be cancelled.';

  @override
  String get marksCancelReason => 'Why is it cancelled?';

  @override
  String get marksCancelReasonShort => 'Say why the sheet is cancelled.';

  @override
  String get marksCancelConfirm => 'Cancel sheet';

  @override
  String get marksKeep => 'Keep sheet';

  @override
  String get marksCancelledDone => 'Sheet cancelled';

  @override
  String get marksUnlock => 'Unlock sheet';

  @override
  String get marksUnlockTitle => 'Unlock this sheet?';

  @override
  String get marksUnlockMessage =>
      'The sheet goes back to Submitted so the marks can be corrected, and an admin locks it again. It cannot be unlocked while the section\'s result is published.';

  @override
  String get marksUnlockReason => 'Why is it unlocked?';

  @override
  String get marksUnlockReasonShort => 'Say why the sheet is unlocked.';

  @override
  String get marksUnlockConfirm => 'Unlock';

  @override
  String get marksUnlockedDone => 'Sheet unlocked';

  @override
  String get errorMarksNone => 'Enter marks for at least one student, or mark a student Absent.';

  @override
  String errorMarksIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students are',
      one: '$count student is',
    );
    return 'Please enter marks for all students. $_temp0 still without marks.';
  }

  @override
  String errorMarksCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marks need',
      one: '$count mark needs',
    );
    return '$_temp0 a look. They are shown below.';
  }

  @override
  String get errorMarksAboveMax => 'A mark is above the most this paper is marked out of.';

  @override
  String get errorMarksStateChanged =>
      'This sheet is not where it was when you opened it. Read it again to see where it stands.';

  @override
  String get errorMarksResultPublished =>
      'The result of this section is published, so its marks cannot be unlocked. Withdraw the published result first.';

  @override
  String get errorMarksNotEditable => 'This sheet is locked or cancelled and can no longer be changed.';

  @override
  String get errorMarksNotAssigned => 'Only the subject teacher of this paper can enter its marks.';

  @override
  String get errorMarksPaperNotFound => 'This paper could not be found. It may have been removed.';

  @override
  String get errorMarksNotInSection => 'A student is not in this section on the day of the paper.';

  @override
  String get errorMarksFieldRequired => 'Enter marks, or mark the student Absent.';

  @override
  String errorMarksFieldAbove(int max) {
    return 'Above the most this paper is marked out of ($max).';
  }

  @override
  String get errorMarksFieldNotInSection => 'Not in this section on the day of the paper.';

  @override
  String get paperDutyMarks => 'You mark this paper';

  @override
  String get paperDutyInvigilate => 'You invigilate';

  @override
  String get childExamsEmptyTitle => 'No exams yet';

  @override
  String get childExamsEmptyMessage => 'The school has not added an exam for this year.';

  @override
  String get childExamFilter => 'Exam';

  @override
  String get childDatesheetNotOutTitle => 'Datesheet not out yet';

  @override
  String get childDatesheetNotOutMessage => 'You are told when the school publishes it.';

  @override
  String get childDatesheetNoPapersTitle => 'No papers for this class';

  @override
  String get childDatesheetNoPapersMessage => 'The datesheet is out but has no paper for this child\'s class.';

  @override
  String datesheetDayDate(String day, String date) {
    return '$day, $date';
  }

  @override
  String datesheetDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count papers',
      one: '$count paper',
    );
    return '$_temp0';
  }

  @override
  String get datesheetPublish => 'Publish datesheet';

  @override
  String get datesheetPublishTitle => 'Publish the datesheet?';

  @override
  String get datesheetPublishMessage =>
      'Parents and teachers are told, and parents can read it from then on. A datesheet is published once; a paper changed later tells them by itself.';

  @override
  String get paperAdd => 'Add paper';

  @override
  String get paperAddTitle => 'Add paper';

  @override
  String get paperEditTitle => 'Edit paper';

  @override
  String get paperEdit => 'Edit';

  @override
  String get paperRemove => 'Remove';

  @override
  String paperRemoveTitle(String subject) {
    return 'Remove the $subject paper?';
  }

  @override
  String get paperRemoveMessage =>
      'It leaves the datesheet, and its section, time and room are free again. A paper with marks sent for checking or verified cannot be removed.';

  @override
  String get paperRemoved => 'Paper removed';

  @override
  String get paperSaved => 'Paper saved';

  @override
  String paperRoom(String room) {
    return 'Room: $room';
  }

  @override
  String paperMarks(int max, int passing) {
    return 'Maximum $max, passing $passing';
  }

  @override
  String paperTeacher(String name) {
    return 'Subject teacher: $name';
  }

  @override
  String paperInvigilator(String name) {
    return 'Invigilator: $name';
  }

  @override
  String paperExamNote(String exam, String start, String end) {
    return '$exam runs from $start to $end. A paper must be on one of these days.';
  }

  @override
  String get paperSection => 'Section';

  @override
  String get paperSubject => 'Subject';

  @override
  String get paperFixedNote =>
      'The section and the subject cannot be changed. To change one, remove the paper and add another.';

  @override
  String get paperDate => 'Day';

  @override
  String get paperStart => 'Starts';

  @override
  String get paperEnd => 'Ends';

  @override
  String get paperRoomLabel => 'Room (optional)';

  @override
  String get paperMaxMarks => 'Maximum marks';

  @override
  String get paperMaxMarksHelper => '1 to 1,000';

  @override
  String get paperPassingMarks => 'Passing marks';

  @override
  String get paperPassingMarksHelper => 'Not above the maximum';

  @override
  String get paperTeacherLabel => 'Subject teacher (optional)';

  @override
  String get paperInvigilatorLabel => 'Invigilator (optional)';

  @override
  String get paperNone => 'None';

  @override
  String get paperSave => 'Save';

  @override
  String get paperNoOptionsTitle => 'Nothing to choose from yet';

  @override
  String get paperNoOptionsMessage =>
      'A paper needs a section and a subject. Add the classes and sections of this Institution and the subjects of the school first.';

  @override
  String get errorPaperDuplicate => 'This section already has a paper for this subject in this exam.';

  @override
  String get errorPaperOverlap => 'This section has another paper at that time. Papers may touch but not overlap.';

  @override
  String get errorPaperInvigilatorBusy => 'That invigilator is on another paper at that time.';

  @override
  String get errorPaperRoomTaken => 'That room is in use at that time.';

  @override
  String get errorPaperHasMarks =>
      'Marks are entered for this paper. Its day and maximum cannot change. A paper with marks sent for checking or verified cannot be removed.';

  @override
  String get errorPaperStaffElsewhere => 'That staff member is based at another Institution.';

  @override
  String get errorPaperStaffBlocked => 'That staff member\'s access is blocked.';

  @override
  String get errorPaperNotFound => 'This paper could not be found. It may have been removed.';

  @override
  String get errorPaperMaxMarks => 'Enter a maximum from 1 to 1,000.';

  @override
  String get errorPaperPassingAboveMax => 'Passing marks cannot be above the maximum.';

  @override
  String get errorPaperEndBeforeStart => 'The end must be after the start.';

  @override
  String get errorPaperDayOutside => 'Choose a day the exam runs.';

  @override
  String get errorDatesheetEmpty => 'Add at least one paper before publishing the datesheet.';

  @override
  String get errorDatesheetPublished => 'This datesheet is already published.';

  @override
  String get gradeBandsTitle => 'Grade bands';

  @override
  String get gradeBandsDetail => 'The grades report cards give, by percentage';

  @override
  String get gradeBandsEmptyTitle => 'No grade bands yet';

  @override
  String get gradeBandsEmptyMessage =>
      'Add the grades of this Institution. A result cannot be published until it has at least one.';

  @override
  String get gradeBandsRule =>
      'Each band covers a range of percent, both ends included, and no two bands may share a value. 81 to 90.99 and 91 to 100 sit side by side; 81 to 91 and 91 to 100 overlap.';

  @override
  String get gradeBandAdd => 'Add grade band';

  @override
  String get gradeBandAddTitle => 'Add grade band';

  @override
  String get gradeBandEditTitle => 'Edit grade band';

  @override
  String get gradeBandEdit => 'Edit';

  @override
  String get gradeBandDeactivate => 'Deactivate';

  @override
  String gradeBandDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get gradeBandDeactivateMessage =>
      'It leaves the list and its name and range are free again. Results already published keep their grade.';

  @override
  String get gradeBandDeactivated => 'Grade band deactivated';

  @override
  String get gradeBandSaved => 'Grade band saved';

  @override
  String gradeBandRange(String min, String max) {
    return '$min% to $max%';
  }

  @override
  String gradeBandPoint(String point) {
    return 'Grade point $point';
  }

  @override
  String get gradeBandName => 'Grade';

  @override
  String get gradeBandNameHelper => 'For example A1';

  @override
  String get gradeBandMin => 'Lowest percentage';

  @override
  String get gradeBandRangeHelper => '0 to 100';

  @override
  String get gradeBandMax => 'Highest percentage';

  @override
  String get gradeBandPointLabel => 'Grade point (optional)';

  @override
  String get gradeBandPointHelper => '0 to 10';

  @override
  String get gradeBandDescription => 'Description (optional)';

  @override
  String get gradeBandDescriptionHelper => 'For example Good';

  @override
  String get gradeBandSave => 'Save';

  @override
  String get errorGradeBandDuplicate => 'Another grade band of this Institution has this name.';

  @override
  String get errorGradeBandOverlap =>
      'This range shares a percentage with another grade band. Both ends of a range are in the band.';

  @override
  String get errorGradeBandMinRange => 'Enter a percentage from 0 to 100.';

  @override
  String get errorGradeBandMaxRange => 'Enter a percentage from 0 to 100, not below the lowest.';

  @override
  String get errorGradeBandPointRange => 'Enter a grade point from 0 to 10.';

  @override
  String get errorGradeBandNotFound => 'This grade band could not be found. It may have been deactivated.';

  @override
  String get errorNumberInvalid => 'Enter a number, such as 90 or 90.5.';

  @override
  String get timeSlotsTitle => 'Period timings';

  @override
  String get timeSlotsDetail => 'The periods of the school day, for the current academic year';

  @override
  String get timeSlotsEmptyTitle => 'No periods yet';

  @override
  String get timeSlotsEmptyMessage =>
      'Add the periods and breaks of the school day. The class timetable is built from them.';

  @override
  String get timeSlotAdd => 'Add period';

  @override
  String get timeSlotAddTitle => 'Add period';

  @override
  String get timeSlotEditTitle => 'Edit period';

  @override
  String get timeSlotEdit => 'Edit';

  @override
  String get timeSlotDeactivate => 'Deactivate';

  @override
  String timeSlotDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get timeSlotDeactivateMessage =>
      'It leaves the list and its number and times are free again. Nothing is deleted.';

  @override
  String get timeSlotDeactivated => 'Period deactivated';

  @override
  String get timeSlotSaved => 'Period saved';

  @override
  String timeSlotName(int number) {
    return 'Period $number';
  }

  @override
  String timeSlotTimes(String start, String end) {
    return '$start to $end';
  }

  @override
  String get timeSlotBreakChip => 'Break';

  @override
  String get timeSlotNumber => 'Period number';

  @override
  String get timeSlotNumberHelper => '1 to 30';

  @override
  String get timeSlotLabel => 'Name (optional)';

  @override
  String get timeSlotLabelHelper => 'For example Lunch';

  @override
  String get timeSlotStart => 'Starts at';

  @override
  String get timeSlotEnd => 'Ends at';

  @override
  String get timeSlotBreak => 'This is a break';

  @override
  String get timeSlotBreakHelper => 'No lesson is given in a break. It cannot be changed once the period is added.';

  @override
  String get timeSlotSave => 'Save';

  @override
  String get errorTimeSlotDuplicate => 'Another period of this year has this number.';

  @override
  String get errorTimeSlotOverlap =>
      'These times overlap another period of this year. A period may end when the next begins.';

  @override
  String get errorTimeSlotInUse => 'A timetable entry sits in this period. Remove it from the timetable first.';

  @override
  String get errorTimeSlotNotFound => 'This period could not be found. It may have been deactivated.';

  @override
  String get timetableTitle => 'Timetable';

  @override
  String get timetableEmptyTitle => 'No timetable yet';

  @override
  String get timetableEmptyMessage => 'No lessons have been added to the week yet.';

  @override
  String timetableDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count periods',
      one: '$count period',
      zero: 'No periods',
    );
    return '$_temp0';
  }

  @override
  String get timetableDayEmpty => 'Nothing is planned for this day.';

  @override
  String get timetableBreak => 'Break';

  @override
  String get errorTimetableNotAssigned => 'You can see the timetable of a section you lead or teach.';

  @override
  String get errorTimetableNotFound => 'This timetable could not be found.';

  @override
  String get errorTimetableNoYear => 'No current academic year has been set up yet, so there is no timetable to show.';

  @override
  String get timetableEntryAdd => 'Add entry';

  @override
  String get timetableEntryAddTitle => 'Add entry';

  @override
  String get timetableEntryEditTitle => 'Edit entry';

  @override
  String get timetableEntryEdit => 'Edit';

  @override
  String get timetableEntryDelete => 'Delete';

  @override
  String get timetableEntryDeleteTitle => 'Delete this entry?';

  @override
  String get timetableEntryDeleteMessage =>
      'It leaves the timetable, and its period is free again for the section and the teacher.';

  @override
  String get timetableEntryDeleted => 'Entry deleted';

  @override
  String get timetableEntrySaved => 'Entry saved';

  @override
  String get timetableEntrySave => 'Save';

  @override
  String get timetableEntryDay => 'Day';

  @override
  String get timetableEntryPeriod => 'Period';

  @override
  String get timetableEntryBreak => 'This is a break';

  @override
  String get timetableEntryBreakHelper => 'A break has no subject or teacher.';

  @override
  String get timetableEntrySubject => 'Subject';

  @override
  String get timetableEntryTeacher => 'Teacher';

  @override
  String get timetableEntryNoPeriodsTitle => 'No periods yet';

  @override
  String get timetableEntryNoPeriodsMessage => 'Add the periods of the school day under Period timings first.';

  @override
  String get errorTimetableSlotTaken => 'This section already has an entry in that period on that day.';

  @override
  String get errorTimetableTeacherBusy => 'That teacher already has a lesson in that period on that day.';

  @override
  String errorTimetableTeacherBusyIn(String section) {
    return 'That teacher is already teaching $section in that period on that day.';
  }

  @override
  String get errorTimetableInvalidSlot => 'That period cannot take this entry. A break period takes only a break.';

  @override
  String get errorTimetableSubjectNotTaught =>
      'That teacher does not teach this subject. Add it to their subjects first.';

  @override
  String get errorTimetableTeacherElsewhere => 'That teacher is based at another Institution.';

  @override
  String get errorTimetableTeacherBlocked => 'That teacher\'s access is blocked.';

  @override
  String get errorCurrentYearRequired =>
      'This Institution has no current academic year. Make one current under Academic years first.';

  @override
  String get errorCurrentYearLocked => 'The current year can\'t be deactivated. Make another year current first.';

  @override
  String get subjectsTitle => 'Subjects';

  @override
  String get subjectsDetail => 'The subjects every Institution of the Society teaches';

  @override
  String get subjectsEmptyTitle => 'No subjects yet';

  @override
  String get subjectsEmptyMessage => 'Add the subjects your Institutions teach. They are shared by all of them.';

  @override
  String get subjectAdd => 'Add subject';

  @override
  String get subjectAddTitle => 'Add subject';

  @override
  String get subjectEditTitle => 'Edit subject';

  @override
  String get subjectEdit => 'Edit';

  @override
  String get subjectDeactivate => 'Deactivate';

  @override
  String subjectDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get subjectDeactivateMessage => 'It leaves the list and its name and code are free again. Nothing is deleted.';

  @override
  String subjectDeactivated(String name) {
    return '$name deactivated';
  }

  @override
  String get subjectSaved => 'Subject saved';

  @override
  String get subjectName => 'Name';

  @override
  String get subjectCode => 'Code';

  @override
  String get subjectCodeHelper => 'Optional, like MATH';

  @override
  String get subjectSave => 'Save';

  @override
  String get errorSubjectDuplicate => 'Another subject has this name or code.';

  @override
  String get errorSubjectNameTaken => 'Another subject has this name.';

  @override
  String get errorSubjectCodeTaken => 'Another subject has this code.';

  @override
  String get errorSubjectNotFound => 'This subject could not be found. It may have been deactivated.';

  @override
  String get classesTitle => 'Classes';

  @override
  String get classesDetail => 'The classes of each Institution and their sections';

  @override
  String get classesEmptyTitle => 'No classes yet';

  @override
  String get classesEmptyMessage => 'Add the classes this Institution teaches, from the categories it offers.';

  @override
  String get classAdd => 'Add class';

  @override
  String get classAddSeveral => 'Add several';

  @override
  String get classAddTitle => 'Add class';

  @override
  String get classEditTitle => 'Edit class';

  @override
  String get classEdit => 'Edit';

  @override
  String get classDeactivate => 'Deactivate';

  @override
  String classDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get classDeactivateMessage => 'Its sections are deactivated with it. Nothing is deleted.';

  @override
  String classDeactivated(String name) {
    return '$name deactivated';
  }

  @override
  String get classSaved => 'Class saved';

  @override
  String classesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes added',
      one: '$count class added',
    );
    return '$_temp0';
  }

  @override
  String classSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sections',
      one: '$count section',
      zero: 'No sections',
    );
    return '$_temp0';
  }

  @override
  String get classPredefined => 'Class';

  @override
  String get classStream => 'Stream';

  @override
  String get classStreamHelper => 'For example PCMC';

  @override
  String get classDisplayName => 'Name';

  @override
  String get classDisplayNameHint => 'Class name';

  @override
  String get classCode => 'Code';

  @override
  String get classCodeHelper => 'Optional';

  @override
  String get classChooseOne => 'Choose a class';

  @override
  String get classSave => 'Save';

  @override
  String get classBulkTitle => 'Add several classes';

  @override
  String get classBulkMessage =>
      'Tick the classes to add. Pre-University classes have streams, so add them one at a time.';

  @override
  String get classBulkAlready => 'Already added';

  @override
  String get classBulkNone =>
      'Every class of the categories this Institution offers is already added, or needs a stream.';

  @override
  String classBulkAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count classes',
      one: 'Add $count class',
      zero: 'Add classes',
    );
    return '$_temp0';
  }

  @override
  String get errorClassDuplicate => 'Another class of this Institution already has this name or stream.';

  @override
  String get errorClassNameTaken => 'Another class of this Institution has this name.';

  @override
  String get errorClassTaken => 'This class is already added to this Institution.';

  @override
  String get errorClassNotOffered =>
      'This Institution does not offer this class\'s category. Tick the category on the Institution first.';

  @override
  String get errorStreamNotAllowed => 'Only Pre-University classes have a stream.';

  @override
  String get errorClassHasStudents => 'Students are placed in this class. Move them first.';

  @override
  String classBulkItemRefused(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get errorClassNotFound => 'This class could not be found. It may have been deactivated.';

  @override
  String get errorSectionNotFound => 'This section could not be found. It may have been deactivated.';

  @override
  String get classOpenSections => 'Sections';

  @override
  String get sectionsTitle => 'Sections';

  @override
  String get sectionsEmptyTitle => 'No sections yet';

  @override
  String sectionsEmptyMessage(String name) {
    return 'Add the sections of $name, such as A and B.';
  }

  @override
  String get sectionAdd => 'Add section';

  @override
  String get sectionAddTitle => 'Add section';

  @override
  String get sectionEditTitle => 'Edit section';

  @override
  String get sectionEdit => 'Edit';

  @override
  String get sectionDeactivate => 'Deactivate';

  @override
  String sectionDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get sectionDeactivateMessage => 'Its name can be used again. Nothing is deleted.';

  @override
  String sectionDeactivated(String name) {
    return '$name deactivated';
  }

  @override
  String get sectionSaved => 'Section saved';

  @override
  String sectionCapacity(int count) {
    return 'Capacity $count';
  }

  @override
  String get sectionNoCapacity => 'No capacity set';

  @override
  String sectionStudents(String count) {
    return 'Students $count';
  }

  @override
  String get sectionPredefined => 'Section';

  @override
  String get sectionDisplayName => 'Name';

  @override
  String get sectionDisplayNameHint => 'Section name';

  @override
  String get sectionCapacityLabel => 'Capacity';

  @override
  String get sectionCapacityHelper => 'Optional. A warning, not a limit';

  @override
  String get sectionCapacityInvalid => 'Use 1 to 32767.';

  @override
  String get sectionChooseOne => 'Choose a section';

  @override
  String get sectionNoneLeft => 'Every predefined section is already added to this class.';

  @override
  String get sectionSave => 'Save';

  @override
  String get errorSectionDuplicate => 'Another section of this class already has this name.';

  @override
  String get errorSectionNameTaken => 'Another section of this class has this name.';

  @override
  String get errorSectionTaken => 'This section is already added to this class.';

  @override
  String get errorSectionHasStudents => 'Students are placed in this section. Move them first.';

  @override
  String get errorYearNotFound => 'This academic year could not be found. It may have been deactivated.';

  @override
  String get errorInstitutionNotFound => 'This Institution could not be found. It may have been deactivated.';

  @override
  String get boardCbse => 'CBSE';

  @override
  String get boardIcse => 'ICSE';

  @override
  String get boardState => 'State Board';

  @override
  String get boardIb => 'IB';

  @override
  String get boardIgcse => 'IGCSE';

  @override
  String get boardOther => 'Other';

  @override
  String get errorForbidden => 'You don\'t have access to this.';

  @override
  String get errorDueNotFound => 'This due could not be found. It may belong to another Society.';

  @override
  String get loading => 'Loading';

  @override
  String get filesAddPhoto => 'Add photo';

  @override
  String get filesChangePhoto => 'Change photo';

  @override
  String get filesRemovePhoto => 'Remove photo';

  @override
  String get filesPhotoSourceTitle => 'Add a photo';

  @override
  String get filesTakePhoto => 'Take a photo';

  @override
  String get filesChooseFromGallery => 'Choose from gallery';

  @override
  String get filesUploadingPhoto => 'Uploading photo';

  @override
  String profilePhotoOf(String name) {
    return 'Photo of $name';
  }

  @override
  String get profilePhotoOpen => 'Open the photo full screen';

  @override
  String get photoViewerClose => 'Close photo';

  @override
  String get errorPhotoNotUsable => 'This photo could not be used. Choose another one.';

  @override
  String get filesAddLogo => 'Add logo';

  @override
  String get filesChangeLogo => 'Change logo';

  @override
  String get filesRemoveLogo => 'Remove logo';

  @override
  String get filesUploadingLogo => 'Uploading logo';

  @override
  String logoOf(String name) {
    return 'Logo of $name';
  }

  @override
  String get logoOpen => 'Open the logo full screen';

  @override
  String get errorLogoNotUsable => 'This picture could not be used as the logo. Choose another one.';

  @override
  String get homeSchoolLogo => 'School logo';

  @override
  String get institutionLogoHint =>
      'Shown on the home screen and beside the Institution\'s name. A square picture looks best.';

  @override
  String get errorFileEmpty => 'This file is empty. Choose another one.';

  @override
  String get errorFileTooLarge => 'This file is larger than 5 MB. Choose a smaller one.';

  @override
  String get errorFileTypeNotAllowed => 'This kind of file can\'t be used here. Choose a different one.';

  @override
  String get errorFileCheckFailed => 'The file is damaged or is not what it says it is. Choose it again.';

  @override
  String get errorFileNotArrived => 'The file did not arrive. Send it again.';

  @override
  String get errorFileRefused => 'The file could not be sent. Send it again.';

  @override
  String get errorFileSchoolNotFound => 'You can\'t add files for this school.';

  @override
  String get errorFilePickCamera => 'Couldn\'t open the camera. Try again.';

  @override
  String get errorFilePickGallery => 'Couldn\'t open your photos. Try again.';

  @override
  String get errorCameraRefused => 'This app isn\'t allowed to use the camera. Allow it in Settings, then try again.';

  @override
  String get errorFilePickFiles => 'Couldn\'t open your files. Try again.';

  @override
  String get errorFileNotFound => 'This file is no longer there, or you can\'t open it.';

  @override
  String get errorFileNotReady => 'This file is still being prepared. Try again in a few seconds.';

  @override
  String get errorFileLinkRefused => 'The link to this file ran out. Try again.';

  @override
  String get errorFileNoLongerAvailable => 'This file is no longer available. Go back to see the latest.';

  @override
  String get fileView => 'View';

  @override
  String get fileDownload => 'Download';

  @override
  String get fileViewerClose => 'Close';

  @override
  String get fileViewerNotShowable => 'This file can\'t be shown here';

  @override
  String get fileViewerNotShowableHint => 'Download it to open it with another app on your phone.';

  @override
  String staffDocumentViewLabel(String title) {
    return 'View $title';
  }

  @override
  String staffDocumentDownloadLabel(String title) {
    return 'Download $title';
  }

  @override
  String get staffTitle => 'Teachers / Staff';

  @override
  String get staffDetail => 'The teachers and staff of each Institution';

  @override
  String get staffSearchHint => 'Search name or ID';

  @override
  String get staffSearchClear => 'Clear search';

  @override
  String get staffEmptyTitle => 'No staff yet';

  @override
  String get staffEmptyMessage => 'Teachers and staff added to this Institution appear here.';

  @override
  String staffNoMatchTitle(String query) {
    return 'No staff match \"$query\"';
  }

  @override
  String get staffNoMatchMessage => 'Check the spelling, or search by Employee ID.';

  @override
  String get staffLoadMore => 'Load more';

  @override
  String get staffBlocked => 'Blocked';

  @override
  String get staffDeactivate => 'Deactivate';

  @override
  String staffDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get staffDeactivateMessage =>
      'They can no longer sign in as staff, any Admin Access they hold is taken away, and their class and subject assignments end. Nothing is deleted.';

  @override
  String staffDeactivated(String name) {
    return '$name deactivated';
  }

  @override
  String get errorStaffNotFound => 'This staff member could not be found. They may have been deactivated.';

  @override
  String get errorCannotActOnSelf => 'You can\'t do this to your own record.';

  @override
  String get staffProfileTitle => 'Teacher profile';

  @override
  String get staffOwnTitle => 'My details';

  @override
  String get staffOwnDetail => 'Your staff record and documents';

  @override
  String get personFormContact => 'Contact';

  @override
  String get staffSectionEmployment => 'Employment';

  @override
  String get staffSectionEducation => 'Education';

  @override
  String get staffSectionEmergency => 'Emergency contacts';

  @override
  String get staffEmployeeId => 'Employee ID';

  @override
  String get staffDesignation => 'Designation';

  @override
  String get staffCategory => 'Category';

  @override
  String get personGender => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get personDateOfBirth => 'Date of birth';

  @override
  String get personBloodGroup => 'Blood group';

  @override
  String get personNationality => 'Nationality';

  @override
  String get personMobile => 'Mobile';

  @override
  String get personAlternateNumber => 'Alternate number';

  @override
  String get staffAddress => 'Address';

  @override
  String get staffJoiningDate => 'Joining date';

  @override
  String get staffResignationDate => 'Resignation date';

  @override
  String get staffEmploymentType => 'Employment type';

  @override
  String get employmentFullTime => 'Full time';

  @override
  String get employmentPartTime => 'Part time';

  @override
  String get employmentVisiting => 'Visiting';

  @override
  String get employmentContract => 'Contract';

  @override
  String get staffPrimaryContact => 'Primary';

  @override
  String staffContactRelation(String name, String relation) {
    return '$name ($relation)';
  }

  @override
  String get staffAddTitle => 'Add staff';

  @override
  String get staffEditTitle => 'Edit staff';

  @override
  String get formSave => 'Save';

  @override
  String get staffSaved => 'Staff saved';

  @override
  String get personFormPhoto => 'Photo';

  @override
  String get personPhotoKept => 'A photo is saved. Choose another to replace it.';

  @override
  String get staffPhotoLabel => 'Staff photo';

  @override
  String get personFormPersonal => 'Personal details';

  @override
  String get personFirstName => 'First name';

  @override
  String get personLastName => 'Last name';

  @override
  String get staffEmailAddHelper => 'They sign in with a code sent to this email.';

  @override
  String get staffEmailEditHelper => 'The login email can\'t be changed here.';

  @override
  String get personFormAddress => 'Address';

  @override
  String get staffFormEducation => 'Education';

  @override
  String get staffFormEmergency => 'Emergency contacts';

  @override
  String get choiceNone => 'Not set';

  @override
  String get masterEntryKept => 'No longer offered (kept)';

  @override
  String get chooseDate => 'Choose a date';

  @override
  String clearDate(String label) {
    return 'Clear $label';
  }

  @override
  String staffEducationRow(int number) {
    return 'Education $number';
  }

  @override
  String get staffEducationDegree => 'Degree';

  @override
  String get staffEducationQualification => 'Qualification';

  @override
  String get staffEducationSpecialization => 'Specialization';

  @override
  String get staffEducationSchool => 'School or college';

  @override
  String get staffEducationYear => 'Year of passing';

  @override
  String get staffAddEducation => 'Add education';

  @override
  String staffRemoveEducation(int number) {
    return 'Remove education $number';
  }

  @override
  String staffContactRow(int number) {
    return 'Contact $number';
  }

  @override
  String get staffContactName => 'Name';

  @override
  String get staffContactRelationLabel => 'Relation';

  @override
  String get staffAddContact => 'Add emergency contact';

  @override
  String staffRemoveContact(int number) {
    return 'Remove contact $number';
  }

  @override
  String get personUploadingWait => 'Wait for the photo to finish sending.';

  @override
  String get staffTabPersonal => 'Personal';

  @override
  String get staffTabAccess => 'Access';

  @override
  String get staffTabSettings => 'Settings';

  @override
  String get staffAccessSubjects => 'Subjects they can teach';

  @override
  String get staffAccessSubjectsHelper => 'Only these can be assigned to them in a section.';

  @override
  String get staffAccessSubjectsEmpty => 'No subjects yet. Add them under School setup, Subjects.';

  @override
  String get staffAccessInstitutions => 'Other Institutions';

  @override
  String get staffAccessInstitutionsHelper =>
      'They can see these Institutions besides their own. They only view there.';

  @override
  String get staffAccessInstitutionsEmpty => 'There is no other Institution in this Society.';

  @override
  String get staffAccessSaveSubjects => 'Save subjects';

  @override
  String get staffAccessSaveInstitutions => 'Save Institutions';

  @override
  String get staffAccessSaved => 'Access saved';

  @override
  String get staffSettingsAccess => 'Access to the app';

  @override
  String get staffSettingsActive => 'They can use the app as staff.';

  @override
  String get staffSettingsBlockedMessage =>
      'They are blocked. They cannot use the app as staff or Admin of this Society.';

  @override
  String get staffBlockAction => 'Block access';

  @override
  String get staffUnblockAction => 'Unblock access';

  @override
  String staffBlockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get staffBlockMessage =>
      'They are signed out at once and cannot use the app as staff or Admin of this Society until you unblock them. Their record is kept.';

  @override
  String staffUnblockTitle(String name) {
    return 'Unblock $name?';
  }

  @override
  String get staffUnblockMessage => 'They can use the app as staff again.';

  @override
  String staffBlockDone(String name) {
    return '$name blocked';
  }

  @override
  String staffUnblockDone(String name) {
    return '$name unblocked';
  }

  @override
  String get errorStaffAccessState => 'Their access is already as you asked. The screen is up to date now.';

  @override
  String get errorStaffBlockForbidden => 'Only the Society Owner can change the access of an Institution Admin.';

  @override
  String get errorSubjectAssigned =>
      'They are assigned to teach one of the subjects you removed. End that assignment first.';

  @override
  String get errorAdminAccessHeld =>
      'They are an Institution Admin at one of the Institutions you removed. Take that Admin Access away first.';

  @override
  String get errorEmployeeIdTaken => 'Another staff member of this Institution has this Employee ID.';

  @override
  String get errorStaffDuplicate => 'This person already has a staff record in this Society.';

  @override
  String get staffAdminTitle => 'Admin access';

  @override
  String get staffAdminHelper =>
      'An Admin runs an Institution: its school setup, staff and students. They are told by email when it is given.';

  @override
  String get staffAdminEmpty => 'They are not at an Institution that can be given Admin access.';

  @override
  String get staffAdminIs => 'Admin';

  @override
  String get staffAdminIsNot => 'Not an Admin here.';

  @override
  String get staffAdminGrantAction => 'Make Admin';

  @override
  String get staffAdminRevokeAction => 'Take away Admin access';

  @override
  String staffAdminGrantTitle(String name, String institution) {
    return 'Make $name an Admin of $institution?';
  }

  @override
  String get staffAdminGrantMessage => 'They can run this Institution. They are told by email.';

  @override
  String staffAdminRevokeTitle(String name, String institution) {
    return 'Take away Admin access of $name to $institution?';
  }

  @override
  String get staffAdminRevokeMessage =>
      'They are signed out as Admin of this Society at once. Their staff access stays.';

  @override
  String staffAdminGranted(String name, String institution) {
    return '$name is now an Admin of $institution';
  }

  @override
  String staffAdminRevoked(String name, String institution) {
    return '$name is no longer an Admin of $institution';
  }

  @override
  String get errorAdminAlready => 'They are already an Admin of this Institution. The screen is up to date now.';

  @override
  String get errorAdminStaffBlocked => 'They are blocked. Unblock them under Settings before giving Admin access.';

  @override
  String get errorAdminNotAtInstitution =>
      'They are not at this Institution. Add it under Other Institutions and save first.';

  @override
  String get errorAdminNotHeld => 'They no longer hold Admin access here. The screen is up to date now.';

  @override
  String get errorAdminAccountState => 'Their account cannot hold this role right now.';

  @override
  String get staffClassTeacherTitle => 'Class teacher';

  @override
  String get staffClassTeacherHelper =>
      'The section they lead in an academic year. A section has one class teacher, and a teacher leads one section.';

  @override
  String get staffClassTeacherYear => 'Academic year';

  @override
  String get staffClassTeacherSection => 'Section';

  @override
  String get staffClassTeacherNone => 'No section';

  @override
  String get staffClassTeacherNoYears => 'Add an academic year under School setup first.';

  @override
  String get staffClassTeacherSave => 'Save class teacher';

  @override
  String get staffClassTeacherSaved => 'Class teacher saved';

  @override
  String get errorClassTeacherTaken => 'Another teacher is already the class teacher of this section for this year.';

  @override
  String get errorClassTeacherNotFound =>
      'The staff member, the year or the section could not be found. It may have been deactivated.';

  @override
  String get errorStaffBlocked => 'They are blocked. Unblock them under Settings first.';

  @override
  String get staffTeachingTitle => 'Teaching';

  @override
  String get staffTeachingHelper =>
      'The subjects they teach in each section of an academic year. Only a subject on their list above can be given to them.';

  @override
  String get staffTeachingYear => 'Academic year';

  @override
  String get staffTeachingNoYears => 'Add an academic year under School setup first.';

  @override
  String get staffTeachingNone => 'They do not teach in any section this year.';

  @override
  String get staffTeachingNoSubjects => 'Add subjects to their list above and save, then give them a section.';

  @override
  String get staffTeachingNoSections => 'Add a class with a section under School setup first.';

  @override
  String get staffTeachingChoose => 'Choose';

  @override
  String get staffTeachingSection => 'Section';

  @override
  String get staffTeachingSubject => 'Subject';

  @override
  String get staffTeachingAssign => 'Assign';

  @override
  String get staffTeachingEnd => 'End';

  @override
  String staffTeachingEndTitle(String subject, String section) {
    return 'End $subject in $section?';
  }

  @override
  String get staffTeachingEndMessage => 'They stop teaching it. The record stays as history.';

  @override
  String get staffTeachingEndAction => 'End assignment';

  @override
  String staffTeachingAssigned(String subject, String section) {
    return '$subject in $section assigned';
  }

  @override
  String staffTeachingEnded(String subject, String section) {
    return '$subject in $section ended';
  }

  @override
  String get errorTeachingDuplicate => 'They already teach this subject in this section this year.';

  @override
  String get errorSubjectNotTaught => 'This subject is not on their list. Add it to their subjects and save first.';

  @override
  String get errorTeachingNotFound =>
      'The assignment, the section or the subject could not be found. It may have been ended or deactivated.';

  @override
  String get identityTitle => 'Identity';

  @override
  String get aadhaar => 'Aadhaar number';

  @override
  String get aadhaarNotSet => 'Not set';

  @override
  String get aadhaarShow => 'Show full number';

  @override
  String get aadhaarSet => 'Set number';

  @override
  String get aadhaarChange => 'Change number';

  @override
  String get aadhaarClear => 'Clear number';

  @override
  String get aadhaarSetHelper => 'Twelve digits, the first one from 2 to 9. It is kept sealed and shown masked.';

  @override
  String get aadhaarInvalid => 'Check the twelve digits.';

  @override
  String get aadhaarSave => 'Save number';

  @override
  String get aadhaarSaved => 'Aadhaar number saved';

  @override
  String get aadhaarSavedElsewhere => 'Aadhaar number saved. Another Institution of the Society holds this number too.';

  @override
  String get aadhaarCleared => 'Aadhaar number cleared';

  @override
  String aadhaarClearTitle(String name) {
    return 'Clear the Aadhaar number of $name?';
  }

  @override
  String get aadhaarClearMessage => 'The number is removed. You can set it again later.';

  @override
  String get aadhaarRevealTitle => 'Show Aadhaar number';

  @override
  String get aadhaarReason => 'Reason (at least 10 characters)';

  @override
  String get aadhaarReasonHelper => 'It is kept in the audit log with your name.';

  @override
  String get aadhaarReasonShort => 'At least 10 characters.';

  @override
  String get aadhaarRevealAction => 'Show number';

  @override
  String get aadhaarRevealed => 'This is hidden again when you close it.';

  @override
  String get aadhaarDone => 'Done';

  @override
  String get errorAadhaarInvalid => 'This is not a valid Aadhaar number. Check the twelve digits.';

  @override
  String get errorAadhaarExists => 'This Aadhaar number is already recorded for someone in this Society.';

  @override
  String get errorAadhaarNotSet => 'No Aadhaar number is set for them.';

  @override
  String get errorRevealLimit => 'You have reached today\'s limit of ten reveals. Try again tomorrow.';

  @override
  String get errorRoleConflict => 'This email belongs to a platform account, which can\'t also be staff.';

  @override
  String get filesChooseDocument => 'Choose a file';

  @override
  String get filesChooseCsv => 'Choose CSV file';

  @override
  String get filesChangeDocument => 'Change file';

  @override
  String get filesRemoveDocument => 'Remove file';

  @override
  String get filesUploadingDocument => 'Uploading file';

  @override
  String get filesDocumentHint => 'PDF, JPG, PNG or WebP, up to 5 MB.';

  @override
  String get filesCsvHint => 'A CSV file, up to 5 MB.';

  @override
  String get staffTabDocuments => 'Documents';

  @override
  String get staffDocumentsHelper => 'Appointment letters, certificates and other files kept with this record.';

  @override
  String get staffDocumentsNone => 'No documents yet.';

  @override
  String get staffDocumentAddTitle => 'Add a document';

  @override
  String get staffDocumentTitle => 'Title';

  @override
  String get staffDocumentAttach => 'Add document';

  @override
  String staffDocumentAdded(String title) {
    return '$title added';
  }

  @override
  String filesNameAndSize(String name, String size) {
    return '$name · $size';
  }

  @override
  String staffDocumentOn(String date) {
    return 'Added $date';
  }

  @override
  String get staffDocumentRemove => 'Remove';

  @override
  String staffDocumentRemoveTitle(String title) {
    return 'Remove $title?';
  }

  @override
  String get staffDocumentRemoveMessage => 'It leaves this record now. The file itself is deleted after 30 days.';

  @override
  String staffDocumentRemoved(String title) {
    return '$title removed';
  }

  @override
  String get errorDocumentDuplicate => 'This file is attached already.';

  @override
  String get errorDocumentInvalid => 'This file cannot be attached. Remove it and choose it again.';

  @override
  String get errorDocumentNotFound =>
      'The document, the file or the staff member could not be found. It may have been removed.';

  @override
  String get errorDocumentOpen => 'This phone could not open the file.';

  @override
  String get classroomTitle => 'My students';

  @override
  String get classroomDetail => 'The students of the sections you lead or teach';

  @override
  String get classroomSearchHint => 'Search name or roll';

  @override
  String get classroomEmptyTitle => 'No students in your sections yet';

  @override
  String get classroomEmptyMessage => 'Students of the sections you lead or teach this year appear here.';

  @override
  String get classroomNoMatchMessage => 'Check the spelling, or search by roll number.';

  @override
  String get studentsTitle => 'Students';

  @override
  String get studentsDetail => 'The students of each Institution';

  @override
  String get studentsSearchHint => 'Search name or ID';

  @override
  String get studentsSearchClear => 'Clear search';

  @override
  String get studentsEmptyTitle => 'No students yet';

  @override
  String get studentsEmptyMessage => 'Students added to this Institution appear here.';

  @override
  String studentsNoMatchTitle(String query) {
    return 'No students match \"$query\"';
  }

  @override
  String get studentsNoMatchMessage => 'Check the spelling, or search by Admission ID or roll number.';

  @override
  String get studentsNoFilterMatchTitle => 'No students in this selection';

  @override
  String get studentsNoFilterMatchMessage => 'Try another year, class or section, or clear the filters.';

  @override
  String get studentsLoadMore => 'Load more';

  @override
  String get studentsBlocked => 'Blocked';

  @override
  String studentsRoll(String roll) {
    return 'Roll $roll';
  }

  @override
  String studentsAdmissionId(String id) {
    return 'ID $id';
  }

  @override
  String get studentsFilterYear => 'Year';

  @override
  String get studentsFilterClass => 'Class';

  @override
  String get studentsFilterSection => 'Section';

  @override
  String get studentsFilterAny => 'Any';

  @override
  String get studentsFiltersClear => 'Clear filters';

  @override
  String get studentsFilterHint => 'Opens choices';

  @override
  String get studentsDeactivate => 'Deactivate';

  @override
  String studentsDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get studentsDeactivateMessage =>
      'Their guardians lose access to this child, and their class placement ends today. Nothing is deleted. Why are you deactivating?';

  @override
  String get studentsReasonLeft => 'Left the Institution';

  @override
  String get studentsReasonMistake => 'Added by mistake';

  @override
  String get studentsReasonOther => 'Another reason';

  @override
  String studentsDeactivated(String name) {
    return '$name deactivated';
  }

  @override
  String get errorStudentNotFound => 'This student could not be found. They may have been deactivated.';

  @override
  String get errorStudentProfileNotFound => 'This student could not be found.';

  @override
  String get studentsAddTitle => 'Add student';

  @override
  String get studentConvertTitle => 'Convert to student';

  @override
  String get studentFromEnquiryNote =>
      'Filled in from the enquiry. Check the details, add the parents\' numbers that are missing, and choose the section and roll number.';

  @override
  String get studentPhotoLabel => 'Student photo';

  @override
  String get studentFormAdmission => 'Admission';

  @override
  String get studentAdmissionNo => 'Admission ID';

  @override
  String get studentAdmissionDate => 'Admission date';

  @override
  String get studentAdmissionDateHelper => 'The day the class placement starts. Today when left empty.';

  @override
  String get studentContactEmail => 'Student\'s email';

  @override
  String get studentContactEmailHelper => 'Not a login. Guardians sign in with their own email.';

  @override
  String get studentFormPlacement => 'Class and section';

  @override
  String get studentYear => 'Academic year';

  @override
  String get studentClass => 'Class';

  @override
  String get studentSection => 'Section';

  @override
  String get studentRollNumber => 'Roll number';

  @override
  String get studentFormGuardians => 'Parents and guardians';

  @override
  String get studentFormGuardiansHelper => 'Add one to five. Exactly one is the primary guardian.';

  @override
  String studentGuardianRow(int number) {
    return 'Guardian $number';
  }

  @override
  String studentRemoveGuardian(int number) {
    return 'Remove guardian $number';
  }

  @override
  String get studentGuardianRelation => 'Relation';

  @override
  String get relationFather => 'Father';

  @override
  String get relationMother => 'Mother';

  @override
  String get relationGuardian => 'Guardian';

  @override
  String get relationGrandparent => 'Grandparent';

  @override
  String get relationSibling => 'Sibling';

  @override
  String get relationOther => 'Other';

  @override
  String get studentGuardianEmail => 'Email';

  @override
  String get studentGuardianEmailHelper => 'Their login. A parent who already has an account is linked by this email.';

  @override
  String get studentGuardianOccupation => 'Occupation';

  @override
  String get studentGuardianPrimary => 'Primary guardian';

  @override
  String get studentGuardianEmergency => 'Emergency contact';

  @override
  String get studentAddGuardian => 'Add guardian';

  @override
  String get guardianEditTitle => 'Edit guardian';

  @override
  String get guardianEdit => 'Edit';

  @override
  String get guardianRemove => 'Remove';

  @override
  String get guardianNoLogin => 'No email yet, so they cannot sign in to the app.';

  @override
  String get guardianKeepPrimary => 'To remove the primary guardian, first make another guardian the primary.';

  @override
  String guardianRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get guardianRemoveMessage =>
      'They will no longer be a guardian of this student, and will lose access to them in the app.';

  @override
  String guardianRemoved(String name) {
    return '$name removed';
  }

  @override
  String guardianAdded(String name) {
    return '$name added';
  }

  @override
  String get guardianLoginChangeTitle => 'Change their login email?';

  @override
  String guardianLoginChangeMessage(String email) {
    return 'From now on $email is their sign-in for this student. The old address no longer is, and is told by email.';
  }

  @override
  String get guardianLoginChangeConfirm => 'Change email';

  @override
  String get guardianLoginRemoveTitle => 'Remove their login?';

  @override
  String get guardianLoginRemoveMessage =>
      'They will no longer be able to sign in for this student. Their address is told by email.';

  @override
  String get guardianLoginRemoveConfirm => 'Remove login';

  @override
  String get errorGuardianAlready => 'This person is already a guardian of this student.';

  @override
  String get errorGuardianLimit => 'A student can have at most five guardians.';

  @override
  String get errorGuardianIsPrimary => 'This is the primary guardian. Make another guardian the primary first.';

  @override
  String get errorGuardianLast => 'A student must keep at least one guardian.';

  @override
  String get errorGuardianBlocked => 'This email belongs to a blocked account, so it can\'t be a parent\'s login.';

  @override
  String get errorGuardianInactive => 'This email belongs to an inactive account, so it can\'t be a parent\'s login.';

  @override
  String get errorGuardianEmailInUse => 'This email was taken a moment ago. Try again.';

  @override
  String get errorGuardianNotFound => 'This guardian or student is no longer available.';

  @override
  String get studentFormIdentity => 'Identity';

  @override
  String get studentAadhaar => 'Aadhaar number';

  @override
  String get studentAadhaarHelper => 'Optional. Twelve digits, kept encrypted.';

  @override
  String get studentBirthCertificate => 'Birth certificate number';

  @override
  String get studentCertificateSet => 'Set number';

  @override
  String get studentCertificateChange => 'Change number';

  @override
  String get studentCertificateClear => 'Clear number';

  @override
  String get studentCertificateRequired => 'Enter the number as it is written on the certificate.';

  @override
  String get studentCertificateSaved => 'Birth certificate number saved';

  @override
  String get studentCertificateCleared => 'Birth certificate number cleared';

  @override
  String studentCertificateClearTitle(String name) {
    return 'Clear the birth certificate number of $name?';
  }

  @override
  String get studentCertificateClearMessage => 'The number is removed. You can set it again later.';

  @override
  String get studentAccessTitle => 'Parent access';

  @override
  String get studentManageTitle => 'Manage student';

  @override
  String get studentAccessActive => 'Parents and guardians can see this child.';

  @override
  String get studentAccessBlockedMessage =>
      'Parent access is blocked. Parents and guardians cannot see this child. Their other children are not affected.';

  @override
  String get studentBlockAction => 'Block parent access';

  @override
  String get studentUnblockAction => 'Restore parent access';

  @override
  String studentBlockTitle(String name) {
    return 'Block parent access to $name?';
  }

  @override
  String get studentBlockMessage =>
      'Parents and guardians will not see this child until you restore access. Their other children and their accounts are not affected.';

  @override
  String studentUnblockTitle(String name) {
    return 'Restore parent access to $name?';
  }

  @override
  String get studentUnblockMessage => 'Parents and guardians will see this child again.';

  @override
  String studentBlockDone(String name) {
    return 'Parent access to $name blocked';
  }

  @override
  String studentUnblockDone(String name) {
    return 'Parent access to $name restored';
  }

  @override
  String get errorStudentAccessState =>
      'Someone else already changed this child\'s parent access. The screen now shows how it is.';

  @override
  String get studentEditTitle => 'Edit student';

  @override
  String studentSaved(String name) {
    return '$name saved';
  }

  @override
  String studentAdded(String name) {
    return '$name added';
  }

  @override
  String get studentWarnOverCapacity => 'The section is now over its capacity.';

  @override
  String get studentWarnAadhaarElsewhere => 'Another Institution of the Society holds this Aadhaar number.';

  @override
  String get studentFormNoPlacesTitle => 'Set up a class first';

  @override
  String get studentFormNoPlacesMessage => 'Add an academic year, a class and a section before adding students.';

  @override
  String get errorStudentFormNotFound =>
      'The Institution, year, class, section or photo could not be found. It may have been deactivated.';

  @override
  String get errorAdmissionNoTaken => 'Another student of this Institution has this Admission ID.';

  @override
  String get errorRollNumberTaken => 'Another student in this section has this roll number.';

  @override
  String get errorAadhaarDuplicateInInstitution => 'A student of this Institution already has this Aadhaar number.';

  @override
  String get errorTargetClassBelowSource => 'The student cannot be put in a class below the one they came from.';

  @override
  String get errorClassUnchanged => 'The student is in this class already. Change the section instead.';

  @override
  String get errorNoCurrentPlacement => 'The student is not in a class this year.';

  @override
  String get errorSectionNotInClass => 'This section is not in the class chosen.';

  @override
  String get errorStudentYearNotActive => 'This academic year is not active.';

  @override
  String get errorInactiveSection => 'This section is deactivated.';

  @override
  String get errorPrimaryGuardianRequired => 'Choose exactly one primary guardian.';

  @override
  String get errorGuardianRoleConflict =>
      'A guardian\'s email belongs to a platform account, which can\'t also be a parent.';

  @override
  String get studentMoveTitle => 'Change class or section';

  @override
  String studentMoveSince(String date) {
    return 'since $date';
  }

  @override
  String get studentMoveFrom => 'From';

  @override
  String get studentMoveCorrectHelper =>
      'The class is corrected for the whole year, as if the student had been in it from the start. To change only from a day, keep the class and choose another section.';

  @override
  String get studentMoveFromHelper =>
      'The first day in the new section or with the new roll number. Today when left empty, or the first day of the placement when that comes later.';

  @override
  String studentMoved(String name) {
    return '$name\'s placement was changed.';
  }

  @override
  String get studentProfileTitle => 'Student';

  @override
  String get studentProfileDeactivated => 'Deactivated';

  @override
  String get studentProfileNotSet => 'Not set';

  @override
  String get studentProfileNoContact => 'No contact details are recorded for the student. Their guardians\' are below.';

  @override
  String get studentsMove => 'Move';

  @override
  String get studentsPromote => 'Promote';

  @override
  String get studentsPromoteClass => 'Promote a class';

  @override
  String get studentsMoreActions => 'More actions';

  @override
  String get promotionTitleOne => 'Promote student';

  @override
  String get promotionTitleGroup => 'Promote a class';

  @override
  String get promotionFrom => 'Promote from';

  @override
  String get promotionTo => 'Promote to';

  @override
  String get promotionAllSections => 'Every section';

  @override
  String get promotionCompletes => 'Completes the final class';

  @override
  String get promotionCompletesHelper =>
      'They leave the school. Each is deactivated as completed, and their guardians lose the child. Only for the last class of the Institution.';

  @override
  String get promotionKeepRollNumbers => 'Keep roll numbers';

  @override
  String get promotionKeepRollNumbersHelper =>
      'When off, the students are numbered again in the new section, after the highest number there.';

  @override
  String get promotionRollNumberHelper => 'Leave it as it is to keep the roll number.';

  @override
  String get promotionAction => 'Promote';

  @override
  String get promotionDoneAction => 'Done';

  @override
  String promotionConfirmTitle(String target) {
    return 'Promote to $target?';
  }

  @override
  String get promotionConfirmGroup =>
      'Every active student of the class or section chosen is promoted together, all or none. A student who already has a place in the new year is left where they are.';

  @override
  String get promotionConfirmCompletesTitle => 'Complete the final class?';

  @override
  String get promotionConfirmCompletes =>
      'Each student leaves the school: they are deactivated as completed, and their guardians lose the child. Their records stay readable.';

  @override
  String promotionDoneOne(String name, String target) {
    return '$name promoted to $target';
  }

  @override
  String promotionDoneOneCompleted(String name) {
    return '$name completed the final class';
  }

  @override
  String promotionDoneGroup(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students promoted to $target',
      one: '$count student promoted to $target',
      zero: 'No student was promoted',
    );
    return '$_temp0';
  }

  @override
  String promotionDoneCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students completed the final class',
      one: '$count student completed the final class',
      zero: 'No student completed the final class',
    );
    return '$_temp0';
  }

  @override
  String promotionSkippedNotInSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students are not active students of this class or section, and were left.',
      one: '$count student is not an active student of this class or section, and was left.',
    );
    return '$_temp0';
  }

  @override
  String promotionSkippedAlreadyEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students already have a place in the new year, and were left where they are.',
      one: '$count student already has a place in the new year, and was left where they are.',
    );
    return '$_temp0';
  }

  @override
  String get errorPromotionYearNotAfter => 'The new year must begin after the year the students are in now.';

  @override
  String get errorPromotionClassBelow =>
      'Students cannot go to a class below the one they are in. Choose the same class to repeat it.';

  @override
  String get errorPromotionNotFinalClass => 'Only the last class of the Institution can be completed.';

  @override
  String get errorPromotionAlreadyEnrolled => 'The student already has a place in the new year.';

  @override
  String get errorPromotionTooLarge => 'That is more than 500 students at once. Promote one section at a time.';

  @override
  String get errorPromotionNotFound =>
      'The student, class, year or section could not be found. It may have been deactivated.';

  @override
  String get importStudentsTitle => 'Upload students';

  @override
  String get importStaffTitle => 'Upload staff';

  @override
  String get importFromFile => 'Upload from a file';

  @override
  String get importSampleStep => 'Step 1. Get the sample file';

  @override
  String get importSampleHint =>
      'Fill it in Excel or Google Sheets, replacing the example rows, and save it as CSV UTF-8. Keep the first row as it is.';

  @override
  String get importDownloadSample => 'Download sample file';

  @override
  String get importSampleSaved => 'Sample file saved.';

  @override
  String get importGuideTitle => 'What goes in each column';

  @override
  String get importRequired => 'Required';

  @override
  String get importOptional => 'Optional';

  @override
  String get importColStudentName => 'Full name, such as Asha Rao';

  @override
  String get importColRollNumber => 'No two the same in a section';

  @override
  String get importColClass => 'As named in your school, such as 5th';

  @override
  String get importColSection => 'Such as A';

  @override
  String get importColGuardianName => 'Parent or guardian';

  @override
  String get importColGuardianPhone => '10 digits';

  @override
  String get importColGuardianEmail => 'The parent signs in with it';

  @override
  String get importColStaffName => 'Full name';

  @override
  String get importColEmail => 'They sign in with it';

  @override
  String get importColPhone => '10 digits';

  @override
  String get importColCategory => 'Such as High School';

  @override
  String get importColDesignation => 'Such as Teacher';

  @override
  String get importColEmployeeId => 'No two the same';

  @override
  String get importColGender => 'Male, Female or Other';

  @override
  String get importColJoiningDate => 'DD-MM-YYYY';

  @override
  String get importColEmploymentType => 'Full time, Part time, Visiting or Contract';

  @override
  String get importFileStep => 'Step 2. Choose your filled file';

  @override
  String get importYear => 'Academic year';

  @override
  String get importCheck => 'Check file';

  @override
  String get importNothingSaved => 'Nothing is saved yet.';

  @override
  String importFileNothingSaved(String file) {
    return '$file · Nothing is saved yet.';
  }

  @override
  String get importCheckingTitle => 'Checking the file';

  @override
  String get importAddingStudentsTitle => 'Adding students';

  @override
  String get importAddingStaffTitle => 'Adding staff';

  @override
  String get importWaiting => 'Waiting to start.';

  @override
  String importReading(int done, int total) {
    return '$done of $total rows done';
  }

  @override
  String get importCheckLeave => 'Nothing is saved while the file is checked. Stay here to see what the check finds.';

  @override
  String get importStudentsLeave =>
      'You can leave this screen. The upload carries on, and the students appear in the list.';

  @override
  String get importStaffLeave => 'You can leave this screen. The upload carries on, and the staff appear in the list.';

  @override
  String get importCheckAgain => 'Check again';

  @override
  String importAllReady(int ready) {
    String _temp0 = intl.Intl.pluralLogic(
      ready,
      locale: localeName,
      other: 'All $ready rows are ready',
      one: 'The $ready row is ready',
      zero: 'The file has no rows',
    );
    return '$_temp0';
  }

  @override
  String importSomeReady(int ready, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      ready,
      locale: localeName,
      other: '$ready rows are ready',
      one: '$ready row is ready',
      zero: 'No row is ready',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes have mistakes',
      one: '$mistakes has a mistake',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importMistakeColumn(int row, String column) {
    return 'Row $row · $column';
  }

  @override
  String importMistakeRow(int row) {
    return 'Row $row';
  }

  @override
  String importInYourFile(String value) {
    return 'In your file: $value';
  }

  @override
  String get importEmptyInFile => 'In your file: empty';

  @override
  String importHowToFix(String fix) {
    return 'How to fix: $fix';
  }

  @override
  String importAddCorrect(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add the $count correct rows',
      one: 'Add the $count correct row',
    );
    return '$_temp0';
  }

  @override
  String importAddStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count students',
      one: 'Add $count student',
    );
    return '$_temp0';
  }

  @override
  String importAddStaff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count staff',
      one: 'Add $count staff member',
    );
    return '$_temp0';
  }

  @override
  String get importChooseCorrected => 'Choose a corrected file';

  @override
  String get importChooseAnother => 'Choose another file';

  @override
  String get importDoneTitle => 'Upload finished';

  @override
  String importStudentsDone(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported students added',
      one: '$imported student added',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped rows skipped',
      one: '$skipped row skipped',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importStaffDone(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported staff added',
      one: '$imported staff member added',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped rows skipped',
      one: '$skipped row skipped',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get importOverCapacity => 'Some sections now hold more students than their capacity.';

  @override
  String importRowErrorsMore(int shown, int total) {
    return 'Showing the first $shown of $total rows with mistakes.';
  }

  @override
  String get importDoneAction => 'Done';

  @override
  String get importCheckFailedTitle => 'The file could not be checked';

  @override
  String get importFailedTitle => 'The upload could not run';

  @override
  String get importStoppedTitle => 'The upload stopped part-way';

  @override
  String importStudentsStopped(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported students were added',
      one: '$imported student was added',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped rows were skipped',
      one: '$skipped row was skipped',
    );
    return '$_temp0 and $_temp1 before it stopped. Upload only the rows of the file that were not added.';
  }

  @override
  String importStaffStopped(int imported, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported staff were added',
      one: '$imported staff member was added',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped rows were skipped',
      one: '$skipped row was skipped',
    );
    return '$_temp0 and $_temp1 before it stopped. Upload only the rows of the file that were not added.';
  }

  @override
  String get errorImportSampleNotSaved => 'The sample file could not be saved on this phone. Try again.';

  @override
  String get errorImportHeaderInvalid =>
      'The first row of the file is not the column names of the sample. Keep that row as it is, and choose the file again.';

  @override
  String get errorImportTooLarge =>
      'The file has more than 5,000 rows. Split it into parts and upload them one after the other.';

  @override
  String get errorImportUnreadable => 'The file could not be read. Save it as a CSV file in UTF-8 and choose it again.';

  @override
  String get errorImportFailed => 'Something went wrong on our side and nothing was saved. Try again.';

  @override
  String get errorImportFileNotReady => 'The file is not ready. Choose it again.';

  @override
  String get errorImportAlreadyRunning =>
      'Another upload of this school is still running. Try again when it has finished.';

  @override
  String get errorImportNotFound => 'What you chose could not be found. Go back and start again.';

  @override
  String get starSilver => 'Silver';

  @override
  String get starGold => 'Gold';

  @override
  String get starPlatinum => 'Platinum';

  @override
  String get achievementsTitle => 'Stars';

  @override
  String achievementsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '$count star',
      zero: 'No stars yet',
    );
    return '$_temp0';
  }

  @override
  String get achievementsGiveTitle => 'Give a star';

  @override
  String get achievementsDescription => 'Why the student earned it';

  @override
  String get achievementsGive => 'Give star';

  @override
  String get achievementsRemove => 'Take back';

  @override
  String get achievementsRemoveTitle => 'Take back this star?';

  @override
  String get achievementsRemoveMessage => 'The star leaves the student\'s list and their count.';

  @override
  String get errorNotAssigned => 'This student is not in one of your sections.';

  @override
  String get errorAchievementNotFound =>
      'The student or the star could not be found. The student may have been deactivated.';

  @override
  String get errorImportRunGone =>
      'This upload is no longer available. Uploads are kept for 7 days. Check the list for what was added.';

  @override
  String get attendanceTitle => 'Attendance';

  @override
  String get attendanceDate => 'Date';

  @override
  String get attendanceNoSectionsTitle => 'No classes to mark yet';

  @override
  String get attendanceNoSectionsMessage =>
      'Add classes and sections in School setup, and their students appear here to be marked.';

  @override
  String get attendancePickTitle => 'Choose a class and a section';

  @override
  String get attendancePickMessage => 'The students of the section appear here for you to mark.';

  @override
  String get attendanceNoStudentsTitle => 'No students on this day';

  @override
  String get attendanceNoStudentsMessage => 'No student is placed in this section on this day.';

  @override
  String attendanceSummaryTitle(int present, int total) {
    return '$present of $total present';
  }

  @override
  String get attendanceSummaryRing => 'Present';

  @override
  String attendanceMarkCount(String mark, int count) {
    return '$mark: $count';
  }

  @override
  String get attendanceMarkPresent => 'Present';

  @override
  String get attendanceMarkPresentShort => 'P';

  @override
  String get attendanceMarkAbsent => 'Absent';

  @override
  String get attendanceMarkAbsentShort => 'A';

  @override
  String get attendanceMarkLate => 'Late';

  @override
  String get attendanceMarkLateShort => 'L';

  @override
  String get attendanceMarkHalfDay => 'Half day';

  @override
  String get attendanceMarkHalfDayShort => 'HD';

  @override
  String get attendanceMarkLeave => 'Leave';

  @override
  String get attendanceMarkLeaveShort => 'LV';

  @override
  String get attendanceSubmit => 'Confirm & Submit Attendance';

  @override
  String get attendanceSaveCorrections => 'Save corrections';

  @override
  String get attendanceVoid => 'Void this register';

  @override
  String attendanceTakenBy(String name, String time) {
    return 'Taken by $name on $time';
  }

  @override
  String attendanceHoliday(String title) {
    return 'Holiday: $title';
  }

  @override
  String get attendanceHolidayUntitled => 'Holiday';

  @override
  String get attendanceViewOnly => 'You mark attendance only at your own Institution.';

  @override
  String get attendanceClosed =>
      'Attendance cannot be taken for this day. It may be outside the current academic year.';

  @override
  String attendanceSubmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Attendance submitted for $count students',
      one: 'Attendance submitted for $count student',
      zero: 'Attendance submitted',
    );
    return '$_temp0';
  }

  @override
  String get attendanceCorrected => 'Attendance corrected';

  @override
  String get attendanceVoided => 'Register voided. The day can be marked again.';

  @override
  String get attendanceVoidTitle => 'Void this register?';

  @override
  String get attendanceVoidMessage =>
      'The day can then be marked again. Parents who were told about an absence keep that alert.';

  @override
  String get attendanceVoidReason => 'Reason (at least 5 characters)';

  @override
  String get attendanceVoidReasonShort => 'At least 5 characters.';

  @override
  String get attendanceVoidConfirm => 'Void register';

  @override
  String get errorAttendanceNotFound => 'This section could not be found. It may have been closed.';

  @override
  String get errorAttendanceNotAssigned => 'You mark attendance only at your own Institution.';

  @override
  String get errorAttendanceNoYear => 'No current academic year has been set up yet, so attendance cannot be taken.';

  @override
  String get errorAttendanceFuture => 'This day has not come yet, so it cannot be marked.';

  @override
  String get errorAttendanceOutsideYear => 'This day is outside the current academic year.';

  @override
  String get errorAttendanceHoliday => 'This day is a holiday for the class, so it cannot be marked.';

  @override
  String get errorAttendanceTaken => 'Attendance for this day was taken meanwhile. The register is shown.';

  @override
  String get errorAttendanceRosterChanged =>
      'A student joined or left the section meanwhile. The list is read again: check the marks and submit once more.';

  @override
  String get errorAttendanceNotInSection => 'A student is no longer in this section. The list is read again.';

  @override
  String get errorAttendanceVersion =>
      'Someone else changed this register meanwhile. The latest is shown: check it and correct again.';

  @override
  String get errorAttendanceVoided => 'This register was voided meanwhile. The day is shown as it is now.';

  @override
  String get errorAttendanceOlderYear => 'Only an Owner or an Admin can correct a register of an earlier year.';

  @override
  String errorStudentMoveAttendanceTaken(String date) {
    return 'Attendance was taken for the old section on $date with this student in it. Choose a later day, or void that register and take it again.';
  }

  @override
  String get errorStudentMoveAttendanceTakenNoDay =>
      'Attendance was already taken for the old section with this student in it. Choose a later day, or void that register and take it again.';

  @override
  String get attendanceCalendarPartial => 'Partially present';

  @override
  String get attendanceCalendarHolidayShort => 'H';

  @override
  String get attendanceCalendarNotMarked => 'Not marked';

  @override
  String get attendanceCalendarNotEnrolled => 'Not enrolled';

  @override
  String get attendanceCalendarWeeklyOff => 'Weekly off';

  @override
  String attendanceCalendarLegend(String status, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return '$status: $_temp0';
  }

  @override
  String attendanceCalendarDay(String date, String status) {
    return '$date, $status';
  }

  @override
  String get attendanceCalendarMonthRate => 'This month';

  @override
  String get attendanceCalendarYearRate => 'This year so far';

  @override
  String get attendanceCalendarNoRate => 'No day marked yet';

  @override
  String attendanceCalendarRate(String percent) {
    return '$percent%';
  }

  @override
  String get attendanceCalendarNoChildTitle => 'No child to show';

  @override
  String get attendanceCalendarNoChildMessage => 'A child linked to you appears here, with their attendance.';

  @override
  String get attendanceDayTitle => 'Day';

  @override
  String get attendanceDayMarkedBy => 'Marked by';

  @override
  String get attendanceDayMarkedAt => 'Marked on';

  @override
  String get attendanceDayCorrectedAt => 'Last corrected';

  @override
  String get attendanceDaySection => 'Section';

  @override
  String get attendanceDayNoRegister => 'No register was taken for this day.';

  @override
  String get attendanceDayCorrect => 'Correct this register';

  @override
  String get errorAttendanceCalendarOutsideYear => 'No academic year covers this month.';

  @override
  String get errorAttendanceCalendarNotAssigned =>
      'You can see the attendance of the students of the sections you lead or teach.';

  @override
  String get errorAttendanceCalendarNotFound => 'This student could not be found.';

  @override
  String get diaryTitle => 'Diary';

  @override
  String get diaryDate => 'Date';

  @override
  String get diarySubject => 'Subject';

  @override
  String get diaryDescription => 'Description';

  @override
  String diaryBy(String teacher) {
    return 'By: $teacher';
  }

  @override
  String get diaryAdd => 'Add entry';

  @override
  String get diaryAddTitle => 'Add diary entry';

  @override
  String get diaryEditTitle => 'Edit diary entry';

  @override
  String get diarySave => 'Save';

  @override
  String get diarySaved => 'Diary entry saved';

  @override
  String get diaryEdit => 'Edit entry';

  @override
  String get diaryDelete => 'Delete entry';

  @override
  String get diaryDeleteTitle => 'Delete this entry?';

  @override
  String get diaryDeleteMessage => 'The entry leaves the diary of the section, and its parents no longer see it.';

  @override
  String get diaryDeleteConfirm => 'Delete';

  @override
  String get diaryDeleted => 'Diary entry deleted';

  @override
  String get diaryChooseSectionTitle => 'Choose a section';

  @override
  String get diaryChooseSectionMessage => 'Choose a class and a section to read its diary.';

  @override
  String get diaryEmptyTitle => 'No diary entries';

  @override
  String get diaryEmptyMessage => 'Nothing was written in the diary for this day.';

  @override
  String get diaryNoSectionsTitle => 'No classes yet';

  @override
  String get diaryNoSectionsMessage => 'Add classes and sections in School setup, and their diary appears here.';

  @override
  String get diaryNoSubjects =>
      'None of the subjects you can write for in this section is open, so there is nothing to write the diary for. Ask the school to check the subjects of this section.';

  @override
  String get diaryNoChildMessage => 'A child linked to you appears here, with their diary.';

  @override
  String get errorDiaryNotAssigned => 'You can read the diary of a section you lead or teach.';

  @override
  String get errorDiaryNotAssignedAdd =>
      'You can write the diary for a subject you teach in a section, or any subject of a section you lead.';

  @override
  String get errorDiaryNotAssignedChange =>
      'Only the teacher who wrote this entry, an Owner or an Admin can change it.';

  @override
  String get errorDiaryNoYear => 'No current academic year has been set up yet, so there is no diary.';

  @override
  String get errorDiaryNotFound =>
      'The diary could not be found. The section may have been closed, or the child is no longer linked to you.';

  @override
  String get errorDiaryEntryGone => 'This entry could not be found. It may have been deleted.';

  @override
  String get errorDiaryFuture => 'This date has not come yet.';

  @override
  String get errorDiaryTooOld => 'An entry can be dated at most 7 days back.';

  @override
  String get errorDiaryOutsideYear => 'This date is outside the current academic year.';

  @override
  String get eventAdd => 'Add event';

  @override
  String get eventAddTitle => 'Add event';

  @override
  String get eventEditTitle => 'Edit event';

  @override
  String get eventEdit => 'Edit event';

  @override
  String get eventDelete => 'Delete event';

  @override
  String get eventDeleteTitle => 'Delete this event?';

  @override
  String get eventDeleteMessage =>
      'It leaves the calendar for everyone it was told to, and a holiday no longer blocks attendance.';

  @override
  String get eventDeleteConfirm => 'Delete';

  @override
  String get eventDeleted => 'Event deleted';

  @override
  String get eventSave => 'Save';

  @override
  String get eventScopeChange => 'Change where it belongs';

  @override
  String get eventScopeTitle => 'Where does this event belong?';

  @override
  String get eventScopeReload => 'Read the event again';

  @override
  String get eventSaved => 'Event saved';

  @override
  String get eventFieldTitle => 'Title';

  @override
  String get eventFieldDuration => 'Duration';

  @override
  String get eventFieldDurationHint => 'For example, 3 Days Holiday';

  @override
  String get eventFieldStart => 'Starts';

  @override
  String get eventFieldEnd => 'Ends';

  @override
  String get eventFieldDescription => 'Description';

  @override
  String get eventFieldVenue => 'Venue';

  @override
  String get eventFieldPicture => 'Picture';

  @override
  String get eventPictureOwn => 'Or use your own picture';

  @override
  String get eventPictureChooseInstitution => 'Choose the Institution first, to add your own picture.';

  @override
  String get eventPictureLabel => 'Picture of the event';

  @override
  String get eventUploadingWait => 'Wait for the picture to finish sending.';

  @override
  String get eventFieldInstitution => 'Institution';

  @override
  String get eventPictureNone => 'None';

  @override
  String get eventPictureAssembly => 'Assembly';

  @override
  String get eventPictureCelebration => 'Celebration';

  @override
  String get eventPictureCultural => 'Cultural';

  @override
  String get eventPictureExam => 'Exam';

  @override
  String get eventPictureFestival => 'Festival';

  @override
  String get eventPictureHoliday => 'Holiday';

  @override
  String get eventPictureMeeting => 'Meeting';

  @override
  String get eventPictureScience => 'Science';

  @override
  String get eventPictureSports => 'Sports';

  @override
  String get eventPictureTrip => 'Trip';

  @override
  String get eventIsHoliday => 'This is a holiday';

  @override
  String get eventIsHolidayHelper => 'A holiday blocks attendance on its days for the classes it covers.';

  @override
  String get eventHolidayClassesHelper => 'Leave every class unticked for all classes.';

  @override
  String get errorEventPictureInstitution =>
      'This event\'s picture belongs to another Institution. Change or remove the picture first.';

  @override
  String get errorEventEndBeforeStart => 'The end cannot be before the start.';

  @override
  String get errorEventHolidayWho => 'Choose who the holiday is for.';

  @override
  String get errorEventScopeNotAllowed =>
      'Only an Owner can add or change an event of the whole Society. An Admin works with the events of their Institution.';

  @override
  String get errorEventNoInstitutions => 'There is no Institution to add an event to.';

  @override
  String get examResults => 'Results';

  @override
  String get resultsTitle => 'Exam results';

  @override
  String get resultsChooseTitle => 'Choose a section';

  @override
  String get resultsChooseMessage =>
      'A result is published one section at a time. Choose a section to see its students.';

  @override
  String get resultsEmptyTitle => 'No students to show';

  @override
  String get resultsEmptyMessage => 'No student is placed in this section on the days of its papers.';

  @override
  String get studentMarksTitle => 'Edit marks';

  @override
  String get studentMarksSave => 'Save marks';

  @override
  String get studentMarksEdit => 'Edit marks';

  @override
  String get studentMarksLockedNote => 'Verified and locked, so its marks are not changed here.';

  @override
  String get resultsNoPapersMessage => 'Add its papers on the datesheet first, then come back for its results.';

  @override
  String resultsSummary(int passed, int total) {
    return '$passed of $total students passed';
  }

  @override
  String resultsAverage(String percentage) {
    return 'Class average: $percentage%';
  }

  @override
  String resultsStudentMarks(String obtained, String total, String percentage) {
    return 'Marks: $obtained/$total, Percentage: $percentage%';
  }

  @override
  String get resultsNoMarks => 'No marks yet';

  @override
  String get resultsPassed => 'Passed';

  @override
  String get resultsFailed => 'Failed';

  @override
  String resultsGrade(String grade) {
    return 'Grade $grade';
  }

  @override
  String resultsPublishedOn(String date) {
    return 'Published on $date';
  }

  @override
  String get resultsPublishedNote => 'Parents of this section can see their child\'s result.';

  @override
  String get resultsBlockerNoPapers => 'This section has no paper in this exam. Add its papers on the datesheet first.';

  @override
  String get resultsBlockerNoGradeBands =>
      'The school has no grade bands, so a result would carry no grade. Add them under Grade bands in School setup.';

  @override
  String get resultsBlockerSheets => 'These papers are not verified yet:';

  @override
  String resultsBlockerPaper(String subject, String status) {
    return '$subject: $status';
  }

  @override
  String get resultsPublish => 'Publish result';

  @override
  String get resultsPublishTitle => 'Publish this result?';

  @override
  String get resultsPublishMessage =>
      'The marks are frozen as they are now, and the parents of this section are told. You can withdraw the result later if there is a mistake.';

  @override
  String get resultsWithdraw => 'Withdraw result';

  @override
  String get resultsWithdrawTitle => 'Withdraw this result?';

  @override
  String get resultsWithdrawMessage =>
      'Parents stop seeing it at once and are not told. The reason is kept in the audit log.';

  @override
  String get resultsWithdrawReason => 'Reason';

  @override
  String get resultsWithdrawTooShort => 'Say why the result is withdrawn.';

  @override
  String get resultsPublishedDone => 'Result published';

  @override
  String get resultsWithdrawnDone => 'Result withdrawn';

  @override
  String get errorResultsNotFound => 'This exam or section could not be found. It may have been removed.';

  @override
  String get errorResultsAlreadyPublished => 'This section\'s result is already published.';

  @override
  String get errorResultsNoPapers => 'This section has no paper in this exam.';

  @override
  String get errorResultsSheetsNotLocked => 'Some papers are not verified yet, so the result cannot be published.';

  @override
  String get errorResultsNoGradeBands => 'The school has no grade bands, so the result cannot be published.';

  @override
  String get errorResultsWithdrawn => 'This result was already withdrawn.';

  @override
  String get studentResultsNotPublished => 'Not published yet';

  @override
  String get studentResultsEmptyTitle => 'No results yet';

  @override
  String get studentResultsEmptyMessage => 'A result shows here once the school publishes it.';

  @override
  String studentResultsSubjectMarks(String obtained, int max) {
    return '$obtained/$max';
  }

  @override
  String get studentResultsAbsent => 'Absent';

  @override
  String studentResultsVerifiedBy(String name) {
    return 'Verified by $name';
  }

  @override
  String get errorStudentResultsNotFound => 'This student could not be found.';

  @override
  String get errorStudentResultsNotAssigned => 'You can read the results only of students in your sections.';

  @override
  String get errorStudentResultsNoYear =>
      'The school has not set a current academic year yet, so there are no results to show.';

  @override
  String get feesTitle => 'Manage Fees';

  @override
  String get feesDetail => 'Class-wise fee structures, and what each student has paid';

  @override
  String get feeReceiptTitle => 'Fee receipt';

  @override
  String get feeReceiptDetail => 'Logo, address and phone number on fee receipts';

  @override
  String get feeReceiptLogo => 'School logo';

  @override
  String get feeReceiptLogoSubtitle => 'From the school profile';

  @override
  String get feeReceiptNoLogo => 'The school profile has no logo. Add one there to print it.';

  @override
  String get feeReceiptLogoNotPrintable =>
      'A receipt can\'t print this logo. Upload it as a JPG or PNG in the school profile.';

  @override
  String get feeReceiptAddress => 'Address';

  @override
  String get feeReceiptAddressField => 'Address on the receipt';

  @override
  String get feeReceiptAddressFromProfile => 'Empty uses the profile\'s address.';

  @override
  String get feeReceiptNotInProfile => 'None in the profile. Type one here.';

  @override
  String get feeReceiptPhone => 'Phone number';

  @override
  String get feeReceiptPhoneField => 'Phone on the receipt';

  @override
  String get feeReceiptPhoneFromProfile => 'Empty uses the profile\'s number.';

  @override
  String get errorFeeReceiptAddress => 'A receipt can\'t print some of these characters, such as emoji.';

  @override
  String get errorFeeReceiptPhone => 'Use 6 to 20 digits. Spaces, brackets, hyphens and a + at the start are fine.';

  @override
  String get feeReceiptPreview => 'Preview receipt';

  @override
  String get feeReceiptSave => 'Save';

  @override
  String get feeReceiptSaved => 'Saved. New receipts will follow this choice.';

  @override
  String get feeReceiptPreviewTitle => 'Receipt preview';

  @override
  String get feeReceiptPreviewNote => 'A sample student and payment. No receipt is made.';

  @override
  String get feeReceiptPreviewFailed => 'This preview couldn\'t be shown on this phone.';

  @override
  String get feesFilterYear => 'Academic year';

  @override
  String get feesFilterClass => 'Class';

  @override
  String get feesFilterSection => 'Section';

  @override
  String get feesFilterAny => 'Any';

  @override
  String get feesFiltersClear => 'Clear filters';

  @override
  String get feesFilterHint => 'Opens choices';

  @override
  String get feesAdd => 'Add Fees';

  @override
  String get feesChooseClassTitle => 'Choose a class';

  @override
  String get feesChooseClassMessage => 'Choose a class to see its fees structure and what its students have paid.';

  @override
  String get feesBreakdownTitle => 'Fees Breakdown';

  @override
  String get feesAppliesToClass => 'Whole class';

  @override
  String get feesAppliesToSection => 'Whole section';

  @override
  String get feesTotalFees => 'Total Fees';

  @override
  String feesCategoryDiscount(String amount) {
    return 'Discount $amount';
  }

  @override
  String get feesEdit => 'Edit';

  @override
  String get feesDelete => 'Delete';

  @override
  String get feesDeleteTitle => 'Delete this fees structure?';

  @override
  String get feesDeleteMessage =>
      'Its students will have no fees structure, unless the class has one. Receipts already issued stay as they are.';

  @override
  String get feesDeleteConfirm => 'Delete';

  @override
  String get feesDeleted => 'Fees structure deleted successfully';

  @override
  String get feesTileCollected => 'Collected';

  @override
  String feesOwing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students owe',
      one: '$count student owes',
    );
    return '$_temp0';
  }

  @override
  String get feesStatusFilterAll => 'All';

  @override
  String get feesStatusFilterPaid => 'Paid';

  @override
  String get feesStatusFilterPartial => 'Partial';

  @override
  String get feesStatusFilterDue => 'Due';

  @override
  String get feesStatusFilterNoneTitle => 'No students here';

  @override
  String get feesStatusFilterNoneMessage => 'No student of this class has this status. Choose All to see everyone.';

  @override
  String feesStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '$count student',
    );
    return '$_temp0';
  }

  @override
  String get feesTilePending => 'Pending';

  @override
  String get feesNoStructureTitle => 'No fees structure yet';

  @override
  String get feesNoStructureMessage => 'Please add fees structure and select filters.';

  @override
  String get feesNoStudentsTitle => 'No students found in this class';

  @override
  String get feesNoStudentsMessage => 'Students placed in this class or section appear here once they are added.';

  @override
  String get feesLoadMore => 'Load more';

  @override
  String feesAdmissionId(String id) {
    return 'Admission ID $id';
  }

  @override
  String feesStudentPaid(String amount) {
    return 'Paid $amount';
  }

  @override
  String feesStudentPending(String amount) {
    return 'Pending $amount';
  }

  @override
  String get feesStudentNoStructure => 'No fees structure';

  @override
  String get feesStatusNotPaid => 'Not paid';

  @override
  String get feesStatusPartiallyPaid => 'Partially paid';

  @override
  String get feesStatusFullyPaid => 'Fully paid';

  @override
  String get feesFormAddTitle => 'Add Fees';

  @override
  String get feesFormEditTitle => 'Edit Fees';

  @override
  String get feesFormScopeNote =>
      'The year, class and section of a structure cannot be changed. Add another structure for them instead.';

  @override
  String get feesFormYear => 'Academic year';

  @override
  String get feesFormClass => 'Class';

  @override
  String get feesFormApplyTo => 'Apply to';

  @override
  String get feesFormSection => 'Section';

  @override
  String get feesFormChoose => 'Choose';

  @override
  String get feesFormCategories => 'Fee categories';

  @override
  String feesFormCategoryTitle(int number) {
    return 'Category $number';
  }

  @override
  String get feesFormCategoryName => 'Category name';

  @override
  String get feesFormCategoryNameHint => 'Tuition, Books, Transport';

  @override
  String get feesFormCategoryAmount => 'Amount (₹)';

  @override
  String get feesFormCategoryDiscount => 'Discount (₹)';

  @override
  String get feesFormAddCategory => 'Add category';

  @override
  String feesFormRemoveCategory(int number) {
    return 'Remove category $number';
  }

  @override
  String get feesFormInstalments => 'Instalments';

  @override
  String get feesFormInstalmentCount => 'Number of instalments';

  @override
  String feesFormInstalmentDue(int number) {
    return 'Instalment $number due date';
  }

  @override
  String get feesFormInstalmentFewer => 'Fewer instalments';

  @override
  String get feesFormInstalmentMore => 'More instalments';

  @override
  String get feesFormTotal => 'Total fees';

  @override
  String get feesFormSave => 'Save';

  @override
  String get feesAdded => 'Fees structure added successfully';

  @override
  String get feesUpdated => 'Fees structure updated successfully';

  @override
  String get feesProblemYear => 'Please select academic year';

  @override
  String get feesProblemClass => 'Please select a class';

  @override
  String get feesProblemSection => 'Please select a section';

  @override
  String get feesProblemName => 'Please enter category name';

  @override
  String get feesProblemAmount => 'Please enter a valid amount';

  @override
  String get feesProblemDiscount => 'Enter an amount, no more than the category\'s amount';

  @override
  String get feesProblemDuplicate => 'Another category has this name';

  @override
  String get feesProblemDate => 'Please choose a due date';

  @override
  String get feesProblemNotAscending => 'Each due date must be after the one before';

  @override
  String get feesProblemOutsideYear => 'The due date must be inside the academic year';

  @override
  String get feesConfirmPaidTitle => 'Students have paid under this structure';

  @override
  String feesConfirmPaidMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students have',
      one: '$count student has',
    );
    return '$_temp0 paid under this structure. Saving recalculates their fees; receipts already issued never change. Save anyway?';
  }

  @override
  String get feesConfirmPaidSave => 'Save anyway';

  @override
  String get errorFeeStructureExists =>
      'There is already a fees structure for this class or section in this year. Edit that one instead.';

  @override
  String get errorFeeDuplicateCategory => 'Two categories have the same name.';

  @override
  String get errorFeeInstalmentOutsideYear => 'A due date is outside the academic year.';

  @override
  String get errorFeeInstalmentsNotAscending => 'The due dates must go in order, each after the one before.';

  @override
  String get errorFeeWouldOverpay =>
      'A student has already paid more than the new total. Raise the fees, or cancel the receipt, first.';

  @override
  String get errorFeeStructureInUse =>
      'A student under this structure has an active receipt. Cancel those receipts first.';

  @override
  String get errorFeeNotFound => 'This fees structure, class or year could not be found.';

  @override
  String get feesTabTitle => 'Fees';

  @override
  String get feesTabNotAuthorized => 'You are not authorized to view this page';

  @override
  String get feesTabNoStructureTitle => 'No fees for this year';

  @override
  String get feesTabNoStructureMessage => 'No fees structure applies to this student in the chosen year.';

  @override
  String get feesSummaryTitle => 'Fees summary';

  @override
  String get feesTotalPayable => 'Total Payable';

  @override
  String get feesPaidLabel => 'Paid';

  @override
  String get feesBalance => 'Balance';

  @override
  String get feesInstalmentsTitle => 'Instalments';

  @override
  String feesInstalmentNumber(int number) {
    return 'Instalment $number';
  }

  @override
  String get feesInstalmentAmount => 'Amount';

  @override
  String feesInstalmentDue(String date) {
    return 'Due $date';
  }

  @override
  String feesInstalmentPaidOf(String paid, String due) {
    return '$paid paid of $due';
  }

  @override
  String get feesInstalmentPaid => 'Paid';

  @override
  String get feesInstalmentPartiallyPaid => 'Partially paid';

  @override
  String get feesInstalmentOverdue => 'Overdue';

  @override
  String get feesInstalmentDueSoon => 'Due';

  @override
  String get feesInstalmentUpcoming => 'Upcoming';

  @override
  String get feesReceiptsTitle => 'Paid receipts';

  @override
  String get feesReceiptsEmpty => 'No payments have been recorded yet.';

  @override
  String get feesReceiptCancelled => 'Cancelled';

  @override
  String feesReceiptTitle(String number) {
    return 'Receipt $number';
  }

  @override
  String feesReceiptViewLabel(String number) {
    return 'View receipt $number';
  }

  @override
  String feesReceiptDownloadLabel(String number) {
    return 'Download receipt $number';
  }

  @override
  String get feesReceiptPreparing => 'The receipt is being prepared.';

  @override
  String feesReceiptReference(String number) {
    return 'Reference $number';
  }

  @override
  String feesReceiptNote(String note) {
    return 'Note: $note';
  }

  @override
  String feesReceiptCancelReason(String reason) {
    return 'Cancelled: $reason';
  }

  @override
  String feesReceiptMeta(String mode, String date) {
    return '$mode · $date';
  }

  @override
  String get feesModeCash => 'Cash';

  @override
  String get feesModeBankTransfer => 'Bank transfer';

  @override
  String get feesModeUpi => 'UPI';

  @override
  String get feesModeCheque => 'Cheque';

  @override
  String get feesModeOnline => 'Online';

  @override
  String get feesBreakdownFullTitle => 'Full breakdown';

  @override
  String get feesBaseFee => 'Total Base Fee';

  @override
  String get feesCategoryDiscounts => 'Category Discounts';

  @override
  String get feesAdditionalDiscount => 'Additional Discount';

  @override
  String feesConcessionNote(String note) {
    return 'Note: $note';
  }

  @override
  String feesLineBase(String amount) {
    return 'Base amount $amount';
  }

  @override
  String feesLineStructureDiscount(String amount) {
    return 'Category discount $amount';
  }

  @override
  String feesLineStudentDiscount(String amount) {
    return 'Discount for this student $amount';
  }

  @override
  String get feesTotalPaid => 'Total Paid';

  @override
  String get errorFeeStudentNotFound => 'This student\'s fees could not be found.';

  @override
  String get errorFeeReceiptNotReady => 'The receipt is still being prepared. Try again in a few seconds.';

  @override
  String get feesModify => 'Modify Fees';

  @override
  String get feesModifyHint => 'Give this student an additional discount.';

  @override
  String get feesAdditionalDiscountField => 'Additional discount (₹)';

  @override
  String get feesConcessionNoteField => 'Note (optional)';

  @override
  String get feesNewTotalPayable => 'New Total Payable';

  @override
  String get feesAdjustSave => 'Save';

  @override
  String get feesProblemExceedsTotal => 'Discount cannot exceed total fee';

  @override
  String get feesRevert => 'Revert';

  @override
  String get feesRevertTitle => 'Revert the additional discount?';

  @override
  String get feesRevertMessage =>
      'The additional discount and its note are removed, and the Total Payable goes back up. Receipts already issued stay as they are.';

  @override
  String get feesRevertConfirm => 'Revert discount';

  @override
  String get feesLineDiscountEdit => 'Edit discount';

  @override
  String feesLineDiscountEditLabel(String category) {
    return 'Edit discount for $category';
  }

  @override
  String feesLineDiscountTitle(String category) {
    return 'Discount for $category';
  }

  @override
  String get feesLineDiscountField => 'Discount for this student (₹)';

  @override
  String feesLineDiscountMost(String amount) {
    return 'The most you can give: $amount';
  }

  @override
  String get feesInstalmentsEdit => 'Edit amounts';

  @override
  String get feesInstalmentsEditTitle => 'Edit instalments';

  @override
  String get feesInstalmentsEditMessage =>
      'Share the Total Payable between the instalments. The due dates stay as the structure has them.';

  @override
  String feesInstalmentAmountField(int number) {
    return 'Instalment $number amount (₹)';
  }

  @override
  String get feesInstalmentsAddUp => 'The instalments add up to the Total Payable.';

  @override
  String feesInstalmentsLeft(String amount) {
    return 'Left to share: $amount';
  }

  @override
  String feesInstalmentsOver(String amount) {
    return 'Over by $amount';
  }

  @override
  String get feesAdjustSaved => 'Fees updated successfully';

  @override
  String get feesRevertSaved => 'Additional discount reverted successfully';

  @override
  String get feesAdjustOutdated => 'Someone else changed these fees. They were read again.';

  @override
  String get errorFeeDiscountExceedsTotal => 'Discount cannot exceed total fee';

  @override
  String get errorFeeInstalmentsDontAdd => 'The instalments must add up to the Total Payable.';

  @override
  String get errorFeeAccountWouldOverpay =>
      'This student has already paid more than the new Total Payable. Cancel a receipt, or give a smaller discount.';

  @override
  String get errorFeeYearClosed => 'This academic year is closed, so its fees cannot be changed.';

  @override
  String get feesRecordPayment => 'Record payment';

  @override
  String feesPaymentHint(String amount) {
    return 'Balance $amount. The receipt gets a number and the parent can download it.';
  }

  @override
  String get feesPaymentAmountField => 'Amount received (₹)';

  @override
  String get feesPaymentDateField => 'Payment date';

  @override
  String get feesPaymentModeField => 'Payment mode';

  @override
  String get feesPaymentReferenceField => 'Reference number';

  @override
  String get feesPaymentNoteField => 'Note (optional)';

  @override
  String get feesPaymentProofTitle => 'Proof (optional)';

  @override
  String get feesPaymentSave => 'Record payment';

  @override
  String feesPaymentRecorded(String number) {
    return 'Payment recorded. Receipt $number.';
  }

  @override
  String get feesProblemExceedsBalance => 'That is more than the balance';

  @override
  String get feesProblemFutureDate => 'The date cannot be in the future';

  @override
  String get feesProblemReference => 'Enter the reference number';

  @override
  String get feesReceiptCancel => 'Cancel receipt';

  @override
  String feesReceiptCancelLabel(String number) {
    return 'Cancel receipt $number';
  }

  @override
  String feesCancelTitle(String number) {
    return 'Cancel receipt $number';
  }

  @override
  String get feesCancelMessage =>
      'The receipt stays in the history as Cancelled and the balance goes back up. The reason is kept in the audit log.';

  @override
  String get feesCancelReasonField => 'Reason';

  @override
  String get feesCancelReasonTooShort => 'Give a reason of at least 5 characters';

  @override
  String get feesCancelKeep => 'Keep receipt';

  @override
  String feesCancelDone(String number) {
    return 'Receipt $number cancelled.';
  }

  @override
  String get feesCancelAlready => 'This receipt was already cancelled. The fees were read again.';

  @override
  String get errorFeeAmountExceedsBalance => 'That is more than the balance still to pay.';

  @override
  String get errorFeeAccountClosed => 'This account is closed, so no payment can be recorded.';

  @override
  String get errorFeeDateInFuture => 'The payment date cannot be in the future.';

  @override
  String get errorFeeDateBeforeYear => 'The payment date is before the academic year starts.';

  @override
  String get errorFeeProofInvalid => 'The proof file could not be used. Remove it or choose another.';

  @override
  String get errorFeeKeyReused => 'This payment was changed after it was tried. Check it and record it again.';

  @override
  String get errorFeeKeyRequired => 'The payment could not be sent. Try again.';

  @override
  String get errorFeePaymentInProgress =>
      'The first try is still being recorded. Wait a moment, then tap Record payment again.';

  @override
  String get errorFeeAlreadyCancelled => 'This receipt is already cancelled.';

  @override
  String get admissionsTitle => 'Admissions';

  @override
  String get admissionsSearchHint => 'Search name or phone';

  @override
  String get admissionsSearchClear => 'Clear search';

  @override
  String get admissionsLoadMore => 'Load more';

  @override
  String get admissionsAdd => 'Add enquiry';

  @override
  String get admissionsFilterYear => 'Year';

  @override
  String get admissionsFilterAnyYear => 'Every year';

  @override
  String get admissionsFiltersHint => 'Opens choices';

  @override
  String get admissionsGroupAll => 'All';

  @override
  String get admissionsGroupPending => 'Pending';

  @override
  String get admissionsGroupJoined => 'Joined';

  @override
  String get admissionsGroupEnded => 'Closed';

  @override
  String get admissionsEmptyTitle => 'No enquiries yet';

  @override
  String get admissionsEmptyMessage => 'Tap Add enquiry to record the first one.';

  @override
  String admissionsNoMatchTitle(String query) {
    return 'No enquiries match \"$query\"';
  }

  @override
  String get admissionsNoMatchMessage => 'Check the spelling, or search by phone number or enquiry number.';

  @override
  String get admissionsEmptyTeacherMessage => 'No enquiry has been given to you yet.';

  @override
  String get admissionsNoFilterMatchTitle => 'No enquiries in this selection';

  @override
  String get admissionsNoFilterMatchMessage => 'Try another year or status.';

  @override
  String get admissionsCall => 'Call';

  @override
  String get admissionsWhatsApp => 'WhatsApp';

  @override
  String get admissionsEdit => 'Edit';

  @override
  String get admissionsDelete => 'Delete';

  @override
  String admissionsCannotOpen(String number) {
    return 'This phone could not open that. The number is $number.';
  }

  @override
  String admissionsWhatsAppMessage(String institution, String name, String className) {
    return 'Hello, we are from $institution. This is a follow up for $name in $className class.';
  }

  @override
  String admissionsClassAndNumber(String className, String number) {
    return '$className · $number';
  }

  @override
  String admissionsFollowUpOn(String date) {
    return 'Follow up on $date';
  }

  @override
  String admissionsAssignedTo(String name) {
    return 'Assigned to $name';
  }

  @override
  String get admissionsDeleteTitle => 'Delete this enquiry?';

  @override
  String admissionsDeleteMessage(String name) {
    return '$name will no longer be on the list.';
  }

  @override
  String get admissionsDeleteConfirm => 'Delete';

  @override
  String admissionsDeleted(String name) {
    return 'Enquiry for $name deleted';
  }

  @override
  String get enquiryStatusNew => 'New';

  @override
  String get enquiryStatusFollowUp => 'Follow up';

  @override
  String get enquiryStatusVisited => 'Visited';

  @override
  String get enquiryStatusInterested => 'Interested';

  @override
  String get enquiryStatusAdmitted => 'Admitted';

  @override
  String get enquiryStatusNotInterested => 'Not interested';

  @override
  String get enquiryStatusClosed => 'Closed';

  @override
  String get enquirySourceWalkIn => 'Walk-in';

  @override
  String get enquirySourcePhoneCall => 'Phone call';

  @override
  String get enquirySourceReference => 'Reference';

  @override
  String get enquirySourceNewspaper => 'Newspaper';

  @override
  String get enquirySourcePamphlet => 'Pamphlet';

  @override
  String get enquirySourceHoarding => 'Hoarding';

  @override
  String get enquirySourceWebsite => 'Website';

  @override
  String get enquirySourceSocialMedia => 'Social media';

  @override
  String get enquirySourceOther => 'Other';

  @override
  String get enquiryAddTitle => 'Add enquiry';

  @override
  String get enquiryEditTitle => 'Edit enquiry';

  @override
  String get enquirySave => 'Save';

  @override
  String enquirySaved(String name) {
    return 'Enquiry for $name saved';
  }

  @override
  String get enquiryDetailTitle => 'Enquiry';

  @override
  String get enquiryDetailPhone => 'Phone';

  @override
  String get enquiryDetailAlternate => 'Alternate number';

  @override
  String get enquiryFollowUpAction => 'Record follow-up';

  @override
  String get enquiryFollowUpTitle => 'Record follow-up';

  @override
  String get enquiryFollowUpStatus => 'Status';

  @override
  String get enquiryFollowUpSave => 'Save follow-up';

  @override
  String enquiryFollowUpSaved(String name) {
    return 'Follow-up saved for $name';
  }

  @override
  String get enquiryFollowUpNoDate => 'No date is needed once the enquiry is Admitted, Not interested or Closed.';

  @override
  String get enquiryConvert => 'Convert to student';

  @override
  String get enquiryConvertedNote => 'This enquiry became a student.';

  @override
  String get enquirySectionQuick => 'The child';

  @override
  String get enquirySectionMore => 'More details';

  @override
  String get enquirySectionParents => 'Parents';

  @override
  String get enquirySectionFollowUp => 'Follow-up';

  @override
  String get enquiryFieldStudent => 'Student name';

  @override
  String get enquiryFieldClass => 'Class';

  @override
  String get enquiryFieldEmail => 'Email';

  @override
  String get enquiryFieldFatherName => 'Father\'s name';

  @override
  String get enquiryFieldMotherName => 'Mother\'s name';

  @override
  String get enquiryFieldFatherPhone => 'Father\'s phone';

  @override
  String get enquiryFieldMotherPhone => 'Mother\'s phone';

  @override
  String get enquiryFieldFatherOccupation => 'Father\'s occupation';

  @override
  String get enquiryFieldMotherOccupation => 'Mother\'s occupation';

  @override
  String get enquiryFieldAddress => 'Residential address';

  @override
  String get enquiryFieldPreviousSchool => 'Previous school';

  @override
  String get enquiryFieldSource => 'How they heard of us';

  @override
  String get enquiryFieldSourceDetail => 'Source details';

  @override
  String get enquiryFieldFollowUpDate => 'Follow-up date';

  @override
  String get enquiryFieldRemarks => 'Remarks';

  @override
  String get enquiryFieldAssignedTo => 'Assigned to';

  @override
  String get enquiryUnassigned => 'Not assigned';

  @override
  String get errorEnquiryNotFound => 'This enquiry could not be found. It may have been deleted.';

  @override
  String get errorStudentEnquiryAlreadyConverted =>
      'This enquiry already became a student, so it cannot be converted again.';

  @override
  String get errorStudentEnquiryNotAdmitted => 'Only an enquiry marked Admitted can be converted to a student.';

  @override
  String get errorEnquiryAlreadyConverted => 'This enquiry already became a student, so it cannot be changed.';

  @override
  String get errorEnquiryFollowUpPast => 'The follow-up date cannot be in the past.';

  @override
  String get errorEnquiryYearNotActive => 'This school has no current academic year. Make one current in School setup.';

  @override
  String get errorEnquiryNoClasses => 'Add a class to this school before adding an enquiry.';

  @override
  String get adsManageTitle => 'Ads management';

  @override
  String get adsTitle => 'Advertisements';

  @override
  String get adsAdd => 'Add banner';

  @override
  String get adsEmptyTitle => 'No banners added yet';

  @override
  String get adsEmptyMessage => 'Tap Add banner to add an advertisement banner for the home screen.';

  @override
  String get adLive => 'Showing now';

  @override
  String get adNotLive => 'Not showing';

  @override
  String adDates(String start, String end) {
    return '$start to $end';
  }

  @override
  String get adAudienceEveryone => 'Everyone';

  @override
  String get adAudienceParents => 'Parents and students';

  @override
  String get adAudienceStaff => 'Staff';

  @override
  String adPictureLabel(String title) {
    return 'Banner picture: $title';
  }

  @override
  String get adEdit => 'Edit banner';

  @override
  String get adDelete => 'Remove banner';

  @override
  String get adCopyLink => 'Copy image link';

  @override
  String get adLinkCopied => 'Image link copied';

  @override
  String get adDeleteTitle => 'Remove this banner?';

  @override
  String get adDeleteMessage => 'Are you sure you want to remove this advertisement banner?';

  @override
  String get adDeleteConfirm => 'Remove';

  @override
  String get adDeleted => 'Banner removed';

  @override
  String get adAddTitle => 'New banner';

  @override
  String get adEditTitle => 'Edit banner';

  @override
  String get adFieldTitle => 'Title';

  @override
  String get adFieldLink => 'Link (optional)';

  @override
  String get adFieldLinkHelper => 'Starts with https://';

  @override
  String get adFieldStart => 'Starts on';

  @override
  String get adFieldEnd => 'Ends on';

  @override
  String get adFieldAudience => 'Shown to';

  @override
  String get adFieldOrder => 'Display order';

  @override
  String get adFieldOrderHelper => 'Lower numbers come first. 0 to 999.';

  @override
  String get adFieldPicture => 'Banner picture';

  @override
  String get adPictureChooseInstitution => 'Choose an Institution first, then add the picture.';

  @override
  String get adPictureFromLink => 'Or copy a picture from a link';

  @override
  String get adPictureLinkField => 'Image link';

  @override
  String get adPictureUseLink => 'Use this link';

  @override
  String adPictureCopied(String url) {
    return 'Picture copied from $url';
  }

  @override
  String get adPictureRemove => 'Remove picture';

  @override
  String get adSave => 'Save';

  @override
  String get adSaved => 'Banner saved';

  @override
  String get adUploadingWait => 'Wait for the picture to finish before saving.';

  @override
  String get errorAdNotFound => 'This banner no longer exists.';

  @override
  String get errorAdScopeNotAllowed =>
      'Only an Owner can add or change a banner of the whole Society. An Admin works with the banners of their Institution.';

  @override
  String get errorAdEndBeforeStart => 'The end date is before the start date.';

  @override
  String get errorAdUrlInvalid => 'Enter an address that starts with https://';

  @override
  String get errorAdPictureRequired => 'Add a banner picture.';

  @override
  String get errorAdPictureInvalid => 'This picture can\'t be used. Choose another.';

  @override
  String get errorAdNoInstitutions => 'There is no Institution to add a banner for.';

  @override
  String get errorAdUrlNotAllowed => 'This address can\'t be used. Use a public https address of a picture.';

  @override
  String get errorAdUrlFetchFailed => 'The picture could not be read from this address. Check it and try again.';

  @override
  String get notesTitle => 'My Notes';

  @override
  String get notesAdd => 'Add note';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptyMessage => 'Notes you write are private. No one else can read them.';

  @override
  String get notesPinned => 'Pinned';

  @override
  String get noteTitle => 'Note';

  @override
  String get noteAddTitle => 'New note';

  @override
  String get noteEditTitle => 'Edit note';

  @override
  String get noteFieldTitle => 'Title (optional)';

  @override
  String get noteFieldContent => 'Note';

  @override
  String get noteSave => 'Save';

  @override
  String get noteSaved => 'Note saved';

  @override
  String get notePin => 'Pin note';

  @override
  String get noteUnpin => 'Unpin note';

  @override
  String get noteEdit => 'Edit note';

  @override
  String get noteDelete => 'Delete note';

  @override
  String get noteDeleteTitle => 'Delete this note?';

  @override
  String get noteDeleteMessage => 'The note is deleted for good.';

  @override
  String get noteDeleteConfirm => 'Delete';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String noteUpdated(String when) {
    return 'Updated $when';
  }

  @override
  String get errorNoteNotFound => 'This note no longer exists.';

  @override
  String get checklistsTitle => 'My Checklists';

  @override
  String get checklistsAdd => 'Add checklist';

  @override
  String get checklistsEmptyTitle => 'No checklists yet';

  @override
  String get checklistsEmptyMessage => 'Checklists you make are private. No one else can read them.';

  @override
  String checklistProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String checklistProgressLabel(String title, int done, int total) {
    return '$title, $done of $total points done';
  }

  @override
  String get checklistStatusCompleted => 'Completed';

  @override
  String get checklistStatusInProgress => 'In progress';

  @override
  String get checklistTitle => 'Checklist';

  @override
  String get checklistNoPoints => 'This checklist has no points.';

  @override
  String get checklistAddPoint => 'Add point';

  @override
  String get checklistAddPointTitle => 'New point';

  @override
  String get checklistAddPointMessage => 'What needs doing?';

  @override
  String get checklistPointLabel => 'Point';

  @override
  String get checklistPointTooShort => 'Write the point.';

  @override
  String get checklistPointAdd => 'Add';

  @override
  String get checklistRemovePoint => 'Remove point';

  @override
  String get checklistMarkAllDone => 'Mark all done';

  @override
  String get checklistRename => 'Rename checklist';

  @override
  String get checklistRenameMessage => 'Give the checklist a new name.';

  @override
  String get checklistNameLabel => 'Name';

  @override
  String get checklistNameTooShort => 'Write a name.';

  @override
  String get checklistRenameConfirm => 'Save';

  @override
  String get checklistDelete => 'Delete checklist';

  @override
  String get checklistDeleteTitle => 'Delete this checklist?';

  @override
  String get checklistDeleteMessage => 'The checklist and its points are deleted for good.';

  @override
  String get checklistDeleteConfirm => 'Delete';

  @override
  String get checklistDeleted => 'Checklist deleted';

  @override
  String get checklistAddTitle => 'New checklist';

  @override
  String get checklistFieldTitle => 'Title';

  @override
  String checklistPointN(int number) {
    return 'Point $number';
  }

  @override
  String get checklistAddAnotherPoint => 'Add another point';

  @override
  String get checklistSave => 'Save';

  @override
  String get checklistSaved => 'Checklist saved';

  @override
  String get checklistNeedsPoint => 'Add at least one point.';

  @override
  String get checklistTooManyPoints => 'A checklist holds up to 100 points.';

  @override
  String get errorChecklistNotFound => 'This checklist no longer exists.';

  @override
  String get inboxSend => 'Send notification';

  @override
  String get sendNotificationTitle => 'Send notification';

  @override
  String sendNotifyTitle(String name) {
    return 'Notify $name';
  }

  @override
  String get sendTo => 'Send to';

  @override
  String get sendToHint => 'Choose who gets it';

  @override
  String get sendToPerson => 'To';

  @override
  String get sendAudienceAll => 'Everyone';

  @override
  String get sendAudienceTeachers => 'Only teachers';

  @override
  String get sendAudienceStudents => 'Only students and parents';

  @override
  String get sendAudienceSection => 'Students of one section';

  @override
  String get sendInstitution => 'Institution';

  @override
  String get sendAllInstitutions => 'All my institutions';

  @override
  String get sendSection => 'Section';

  @override
  String get sendSectionHint => 'Choose a section';

  @override
  String get sendNoSections => 'You have no section to send to.';

  @override
  String get sendNoAudiences => 'You cannot send notifications.';

  @override
  String get sendFieldTitle => 'Title';

  @override
  String get sendFieldBody => 'Description';

  @override
  String get sendAction => 'Send';

  @override
  String sendSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sent to $count people.',
      one: 'Sent to $count person.',
      zero: 'Sent, but there was nobody to tell.',
    );
    return '$_temp0';
  }

  @override
  String get errorAudienceNotAllowed => 'You can\'t send to this audience.';

  @override
  String get errorSendNotFound => 'That section or person is no longer available.';

  @override
  String get aiChatTitle => 'Chat Buddy';

  @override
  String get aiChatOpen => 'Chat Buddy';

  @override
  String aiChatGreeting(String name) {
    return 'Hey $name! What would you like to explore today?';
  }

  @override
  String get aiChatInputLabel => 'Your question';

  @override
  String get aiChatInputHint => 'Type or tap the mic';

  @override
  String get aiChatSend => 'Send';

  @override
  String get aiChatThinking => 'Thinking';

  @override
  String get aiChatYouSaid => 'You said';

  @override
  String get aiChatBuddySaid => 'Chat Buddy said';

  @override
  String aiChatQuestionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions left today',
      one: '$count question left today',
      zero: 'No questions left today',
    );
    return '$_temp0';
  }

  @override
  String get errorAiDisabled => 'The assistant is not available for this school.';

  @override
  String get errorAiDailyLimit => 'Daily query limit reached.';

  @override
  String get errorAiMonthlyLimit => 'Monthly AI limit reached for this school.';

  @override
  String get errorAiPaused => 'The assistant is paused for now. Try again later.';

  @override
  String get errorAiUnavailable => 'The assistant is busy, please try again.';

  @override
  String get aiVoiceListening => 'I\'m listening\nSpeak naturally';

  @override
  String get aiVoiceMicStart => 'Speak your question';

  @override
  String get aiVoiceMicStop => 'Stop listening';

  @override
  String get aiVoiceSpeakerOn => 'Read answers aloud';

  @override
  String get aiVoiceSpeakerOff => 'Stop reading answers aloud';

  @override
  String get errorVoicePermission => 'Mic permission is needed to use voice input';

  @override
  String get errorVoiceUnavailable => 'Voice input is not available on this device';

  @override
  String get errorVoiceNoSpeech => 'No speech detected. Please try again.';

  @override
  String get aiLessonExample => 'Think of it like this';

  @override
  String get aiLessonPicture => 'Picture';

  @override
  String get aiLessonFormula => 'Written as';

  @override
  String get aiLessonSteps => 'Step by step';

  @override
  String get aiLessonTurn => 'Your turn';

  @override
  String get aiFollowSimpler => 'Explain more simply';

  @override
  String get aiFollowExample => 'Show an example';

  @override
  String get aiFollowQuiz => 'Quiz me';

  @override
  String get aiReport => 'Report';

  @override
  String get aiReportedLabel => 'Reported';

  @override
  String get aiReportTitle => 'Report this answer';

  @override
  String get aiReportQuestion => 'What was wrong with this answer?';

  @override
  String get aiReportWrong => 'Wrong answer';

  @override
  String get aiReportUnsafe => 'Suspicious or unsafe';

  @override
  String get aiReportOther => 'Other';

  @override
  String get aiReportComment => 'Comment';

  @override
  String get aiReportCommentMissing => 'Tell us what was wrong.';

  @override
  String get aiReportSend => 'Send report';

  @override
  String get aiReportSent => 'Thanks. BravyNix will look at this answer.';

  @override
  String get aiReportAlready => 'You have already reported this answer.';

  @override
  String get errorAiReportNotFound => 'This answer is no longer in today\'s chat.';

  @override
  String get aiReportsTitle => 'AI reports';

  @override
  String get aiReportsIntro =>
      'Answers of the AI assistant that students or parents reported. You see why and what BravyNix did, never the chat.';

  @override
  String get aiReportsEmptyTitle => 'No AI reports';

  @override
  String get aiReportsEmptyMessage => 'No student or parent has reported an answer.';

  @override
  String get aiReportsEmptyFiltered => 'No report has this status.';

  @override
  String get aiReportsStatusAll => 'All';

  @override
  String get aiReportStatusNew => 'New';

  @override
  String get aiReportStatusInReview => 'In review';

  @override
  String get aiReportStatusResolved => 'Resolved';

  @override
  String get aiReportDetailTitle => 'AI report';

  @override
  String get aiReportReasonLabel => 'Reason';

  @override
  String get aiReportReportedOnLabel => 'Reported on';

  @override
  String get aiReportsCommentLabel => 'Comment from the student or parent';

  @override
  String get aiReportAnswerTitle => 'The reported answer';

  @override
  String get aiReportWhatWasDone => 'What BravyNix did';

  @override
  String get aiReportResolvedOnLabel => 'Resolved on';

  @override
  String get aiReportChatDeleted => 'The reported answer and the chat were deleted when the report was resolved.';

  @override
  String get aiReportWaiting => 'BravyNix has not looked at this report yet.';

  @override
  String get aiReportInReviewNote => 'BravyNix is looking at this report.';

  @override
  String get errorAiReportMissing => 'This report could not be found. It may belong to another school.';
}
