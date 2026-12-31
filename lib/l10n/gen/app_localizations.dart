import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('hi'), Locale('kn'), Locale('te')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Bravynix ERP'**
  String get appName;

  /// No description provided for @languageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @authSplashTitle.
  ///
  /// In en, this message translates to:
  /// **'Bravynix ERP'**
  String get authSplashTitle;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'Everything your school needs, in one place'**
  String get authTagline;

  /// No description provided for @authEmailExample.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get authEmailExample;

  /// No description provided for @authSignInHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help? Contact your school office.'**
  String get authSignInHelp;

  /// No description provided for @authCheckingSession.
  ///
  /// In en, this message translates to:
  /// **'Checking your sign-in…'**
  String get authCheckingSession;

  /// No description provided for @authRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the app'**
  String get authRestoreTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email. We will send a 6-digit code.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get codeTitle;

  /// No description provided for @codeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'If this email is registered, a code has been sent.'**
  String get codeSubtitle;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeLabel;

  /// No description provided for @codeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter all six digits.'**
  String get codeRequired;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String resendIn(String time);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @useDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get useDifferentEmail;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Incorrect code. {count, plural, =1{{count} attempt} other{{count} attempts}} left.'**
  String errorOtpInvalid(int count);

  /// No description provided for @errorOtpInvalidNoCount.
  ///
  /// In en, this message translates to:
  /// **'Incorrect code.'**
  String get errorOtpInvalidNoCount;

  /// No description provided for @errorOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Request a new one.'**
  String get errorOtpExpired;

  /// No description provided for @errorOtpAttemptsExceeded.
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect codes. Request a new one.'**
  String get errorOtpAttemptsExceeded;

  /// No description provided for @errorOtpAttemptsLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect codes. Try again in {duration}.'**
  String errorOtpAttemptsLocked(String duration);

  /// No description provided for @errorOtpResendTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Wait a minute before asking for another code.'**
  String get errorOtpResendTooSoon;

  /// No description provided for @errorOtpRequestLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many codes requested. Try again later.'**
  String get errorOtpRequestLimit;

  /// No description provided for @errorAuthLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many failed sign-ins. This email is locked for 30 minutes.'**
  String get errorAuthLocked;

  /// No description provided for @errorAuthLockedFor.
  ///
  /// In en, this message translates to:
  /// **'Too many failed sign-ins. Try again in {duration}.'**
  String errorAuthLockedFor(String duration);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} minute} other{{count} minutes}}'**
  String durationMinutes(int count);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} hour} other{{count} hours}}'**
  String durationHours(int count);

  /// No description provided for @startAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get startAgain;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again shortly.'**
  String get errorRateLimited;

  /// No description provided for @errorAccountBlocked.
  ///
  /// In en, this message translates to:
  /// **'This account is blocked and can\'t access the app.'**
  String get errorAccountBlocked;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet. Turn on Wi-Fi or mobile data and try again.'**
  String get errorOffline;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @errorDeviceStorage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read or save your sign-in on this phone. Try again.'**
  String get errorDeviceStorage;

  /// No description provided for @errorWithRequestId.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Reference: {requestId}'**
  String errorWithRequestId(String requestId);

  /// No description provided for @sessionEndedExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again.'**
  String get sessionEndedExpired;

  /// No description provided for @sessionEndedBlocked.
  ///
  /// In en, this message translates to:
  /// **'This account is blocked.'**
  String get sessionEndedBlocked;

  /// No description provided for @sessionEndedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'You were signed out from another device.'**
  String get sessionEndedElsewhere;

  /// No description provided for @sessionEndedAdminRevoked.
  ///
  /// In en, this message translates to:
  /// **'Your Institution Admin access was removed. Sign in again to use your other roles.'**
  String get sessionEndedAdminRevoked;

  /// No description provided for @sessionEndedEmailChanged.
  ///
  /// In en, this message translates to:
  /// **'The email for this account was changed. Sign in with the new address.'**
  String get sessionEndedEmailChanged;

  /// No description provided for @sessionEndedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again.'**
  String get sessionEndedGeneric;

  /// No description provided for @signOutIncomplete.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed out, but this phone couldn\'t forget your sign-in. Sign in and log out again to finish.'**
  String get signOutIncomplete;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This version of the app is no longer supported. Update the app to continue.'**
  String get updateRequiredBody;

  /// No description provided for @updateRequiredAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateRequiredAction;

  /// No description provided for @updateRequiredOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the download link.'**
  String get updateRequiredOpenFailed;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get inboxTitle;

  /// No description provided for @inboxTabOnlyForYou.
  ///
  /// In en, this message translates to:
  /// **'Only for you'**
  String get inboxTabOnlyForYou;

  /// No description provided for @inboxTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inboxTabAll;

  /// No description provided for @inboxTabAllTeachers.
  ///
  /// In en, this message translates to:
  /// **'All teachers'**
  String get inboxTabAllTeachers;

  /// No description provided for @inboxTabAllStudents.
  ///
  /// In en, this message translates to:
  /// **'All students'**
  String get inboxTabAllStudents;

  /// No description provided for @inboxMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get inboxMarkAllRead;

  /// No description provided for @inboxClear.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get inboxClear;

  /// No description provided for @inboxClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear notifications?'**
  String get inboxClearTitle;

  /// No description provided for @inboxClearMessage.
  ///
  /// In en, this message translates to:
  /// **'Every notification in \"{tab}\" is deleted for good.'**
  String inboxClearMessage(String tab);

  /// No description provided for @inboxClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get inboxClearConfirm;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'New notifications about your school show up here.'**
  String get inboxEmptyMessage;

  /// No description provided for @inboxLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get inboxLoadMore;

  /// No description provided for @inboxUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get inboxUnread;

  /// No description provided for @noticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get noticeTitle;

  /// No description provided for @inboxSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get inboxSettings;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettingsTitle;

  /// No description provided for @notificationSettingsIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose which notifications reach your phone. One you switch off still appears in your list, it just does not send an alert.'**
  String get notificationSettingsIntro;

  /// No description provided for @notificationSettingsAlertsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for this app on your phone. Turn them on in Settings to get alerts.'**
  String get notificationSettingsAlertsOff;

  /// No description provided for @notificationCategoryAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get notificationCategoryAttendance;

  /// No description provided for @notificationCategoryAttendanceDetail.
  ///
  /// In en, this message translates to:
  /// **'When your child is marked absent'**
  String get notificationCategoryAttendanceDetail;

  /// No description provided for @notificationCategoryDiary.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get notificationCategoryDiary;

  /// No description provided for @notificationCategoryDiaryDetail.
  ///
  /// In en, this message translates to:
  /// **'New diary entries for your child'**
  String get notificationCategoryDiaryDetail;

  /// No description provided for @notificationCategoryEvent.
  ///
  /// In en, this message translates to:
  /// **'Events and holidays'**
  String get notificationCategoryEvent;

  /// No description provided for @notificationCategoryEventDetail.
  ///
  /// In en, this message translates to:
  /// **'New or changed events and holidays'**
  String get notificationCategoryEventDetail;

  /// No description provided for @notificationCategoryExam.
  ///
  /// In en, this message translates to:
  /// **'Exam datesheets and results'**
  String get notificationCategoryExam;

  /// No description provided for @notificationCategoryExamDetail.
  ///
  /// In en, this message translates to:
  /// **'Datesheets, changes to them and published results'**
  String get notificationCategoryExamDetail;

  /// No description provided for @notificationCategoryFees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get notificationCategoryFees;

  /// No description provided for @notificationCategoryFeesDetail.
  ///
  /// In en, this message translates to:
  /// **'Reminders, payments and overdue fees'**
  String get notificationCategoryFeesDetail;

  /// No description provided for @notificationCategoryAdmission.
  ///
  /// In en, this message translates to:
  /// **'Admission follow-ups'**
  String get notificationCategoryAdmission;

  /// No description provided for @notificationCategoryAdmissionDetail.
  ///
  /// In en, this message translates to:
  /// **'Enquiries you are to follow up today'**
  String get notificationCategoryAdmissionDetail;

  /// No description provided for @notificationCategoryMarksSheet.
  ///
  /// In en, this message translates to:
  /// **'Marks sheets'**
  String get notificationCategoryMarksSheet;

  /// No description provided for @notificationCategoryMarksSheetDetail.
  ///
  /// In en, this message translates to:
  /// **'Marks submitted or changed by teachers'**
  String get notificationCategoryMarksSheetDetail;

  /// No description provided for @notificationCategoryAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get notificationCategoryAnnouncement;

  /// No description provided for @notificationCategoryAnnouncementDetail.
  ///
  /// In en, this message translates to:
  /// **'Messages sent by your school'**
  String get notificationCategoryAnnouncementDetail;

  /// No description provided for @notificationCategoryAiReport.
  ///
  /// In en, this message translates to:
  /// **'AI reports'**
  String get notificationCategoryAiReport;

  /// No description provided for @notificationCategoryAiReportDetail.
  ///
  /// In en, this message translates to:
  /// **'A new AI report for your school'**
  String get notificationCategoryAiReportDetail;

  /// No description provided for @notificationCategoryPlatformDue.
  ///
  /// In en, this message translates to:
  /// **'Platform dues'**
  String get notificationCategoryPlatformDue;

  /// No description provided for @notificationCategoryPlatformDueDetail.
  ///
  /// In en, this message translates to:
  /// **'When BravyNix raises a due for your Society'**
  String get notificationCategoryPlatformDueDetail;

  /// No description provided for @inboxFrom.
  ///
  /// In en, this message translates to:
  /// **'From: {sender} · {when}'**
  String inboxFrom(String sender, String when);

  /// No description provided for @bellTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get bellTooltip;

  /// No description provided for @bellUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String bellUnread(int count);

  /// No description provided for @quickAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccessTitle;

  /// No description provided for @auditTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit'**
  String get auditTitle;

  /// No description provided for @auditFilterInstitution.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get auditFilterInstitution;

  /// No description provided for @auditFilterAnyInstitution.
  ///
  /// In en, this message translates to:
  /// **'All Institutions'**
  String get auditFilterAnyInstitution;

  /// No description provided for @auditFilterFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get auditFilterFrom;

  /// No description provided for @auditFilterTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get auditFilterTo;

  /// No description provided for @auditEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged'**
  String get auditEmptyTitle;

  /// No description provided for @auditEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No entry matches these filters.'**
  String get auditEmptyMessage;

  /// No description provided for @auditOutcomeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get auditOutcomeSuccess;

  /// No description provided for @auditOutcomeDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get auditOutcomeDenied;

  /// No description provided for @auditOutcomeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get auditOutcomeFailed;

  /// No description provided for @auditViaSupport.
  ///
  /// In en, this message translates to:
  /// **'Support access'**
  String get auditViaSupport;

  /// No description provided for @auditViaSupportBy.
  ///
  /// In en, this message translates to:
  /// **'{actor}, with support access'**
  String auditViaSupportBy(String actor);

  /// No description provided for @auditByActor.
  ///
  /// In en, this message translates to:
  /// **'{name} · {role}'**
  String auditByActor(String name, String role);

  /// No description provided for @auditSystemActor.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get auditSystemActor;

  /// No description provided for @auditUnnamedActor.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get auditUnnamedActor;

  /// No description provided for @auditDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit entry'**
  String get auditDetailTitle;

  /// No description provided for @auditDetailAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get auditDetailAction;

  /// No description provided for @auditDetailBy.
  ///
  /// In en, this message translates to:
  /// **'By'**
  String get auditDetailBy;

  /// No description provided for @auditDetailWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get auditDetailWhen;

  /// No description provided for @auditDetailOutcome.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get auditDetailOutcome;

  /// No description provided for @auditDetailRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get auditDetailRecord;

  /// No description provided for @auditDetailReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get auditDetailReason;

  /// No description provided for @auditDetailRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get auditDetailRequest;

  /// No description provided for @auditChanges.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get auditChanges;

  /// No description provided for @auditBefore.
  ///
  /// In en, this message translates to:
  /// **'Before: {value}'**
  String auditBefore(String value);

  /// No description provided for @auditAfter.
  ///
  /// In en, this message translates to:
  /// **'After: {value}'**
  String auditAfter(String value);

  /// No description provided for @auditNoValues.
  ///
  /// In en, this message translates to:
  /// **'No values were recorded for this entry.'**
  String get auditNoValues;

  /// No description provided for @auditEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get auditEmptyValue;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeChildNotFound.
  ///
  /// In en, this message translates to:
  /// **'This child could not be found. Their access may have changed.'**
  String get homeChildNotFound;

  /// No description provided for @homeSomeMissing.
  ///
  /// In en, this message translates to:
  /// **'Some of this page could not be loaded.'**
  String get homeSomeMissing;

  /// No description provided for @homeRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. Showing what was loaded before.'**
  String get homeRefreshFailed;

  /// No description provided for @homeBannerPicture.
  ///
  /// In en, this message translates to:
  /// **'Advertisement: {title}'**
  String homeBannerPicture(String title);

  /// No description provided for @homeBannerOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get homeBannerOpenFailed;

  /// No description provided for @homeTileStudents.
  ///
  /// In en, this message translates to:
  /// **'Total Students'**
  String get homeTileStudents;

  /// No description provided for @homeTileStaff.
  ///
  /// In en, this message translates to:
  /// **'Teachers & Staff'**
  String get homeTileStaff;

  /// No description provided for @homeTilePending.
  ///
  /// In en, this message translates to:
  /// **'Pending Admissions'**
  String get homeTilePending;

  /// No description provided for @homeTilePeriods.
  ///
  /// In en, this message translates to:
  /// **'Periods today'**
  String get homeTilePeriods;

  /// No description provided for @homeTileDiaryDue.
  ///
  /// In en, this message translates to:
  /// **'Diary entries due'**
  String get homeTileDiaryDue;

  /// No description provided for @homeClassTeacher.
  ///
  /// In en, this message translates to:
  /// **'Class teacher · {section}'**
  String homeClassTeacher(String section);

  /// No description provided for @homeBadgeUp.
  ///
  /// In en, this message translates to:
  /// **'▲ {count}'**
  String homeBadgeUp(String count);

  /// No description provided for @homeBadgeDown.
  ///
  /// In en, this message translates to:
  /// **'▼ {count}'**
  String homeBadgeDown(String count);

  /// No description provided for @homeStudentsMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} more student than a week ago} other{{count} more students than a week ago}}'**
  String homeStudentsMore(int count);

  /// No description provided for @homeStudentsFewer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} fewer student than a week ago} other{{count} fewer students than a week ago}}'**
  String homeStudentsFewer(int count);

  /// No description provided for @homeStudentsTrendNote.
  ///
  /// In en, this message translates to:
  /// **'Last 8 weeks {from} → {to}'**
  String homeStudentsTrendNote(String from, String to);

  /// No description provided for @homeStudentsTrendLabel.
  ///
  /// In en, this message translates to:
  /// **'Students over the last 8 weeks, {from} to {to}'**
  String homeStudentsTrendLabel(String from, String to);

  /// No description provided for @homeAdmissionsSplit.
  ///
  /// In en, this message translates to:
  /// **'{newCount} new · {visited} visited · {due} due'**
  String homeAdmissionsSplit(int newCount, int visited, int due);

  /// No description provided for @homeAdmissionsSplitLabel.
  ///
  /// In en, this message translates to:
  /// **'{newCount} new enquiries, {visited} visited, {due} follow-ups due'**
  String homeAdmissionsSplitLabel(int newCount, int visited, int due);

  /// No description provided for @homeWeekAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance this week'**
  String get homeWeekAttendanceTitle;

  /// No description provided for @homeAttendancePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String homeAttendancePercent(String percent);

  /// No description provided for @homeAttendanceNone.
  ///
  /// In en, this message translates to:
  /// **'No register was taken this week.'**
  String get homeAttendanceNone;

  /// No description provided for @homeAttendanceUp.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{▲ {points} point vs last week} other{▲ {points} points vs last week}}'**
  String homeAttendanceUp(int points);

  /// No description provided for @homeAttendanceDown.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{▼ {points} point vs last week} other{▼ {points} points vs last week}}'**
  String homeAttendanceDown(int points);

  /// No description provided for @homeAttendanceUpSpoken.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{Up {points} point from last week} other{Up {points} points from last week}}'**
  String homeAttendanceUpSpoken(int points);

  /// No description provided for @homeAttendanceDownSpoken.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{Down {points} point from last week} other{Down {points} points from last week}}'**
  String homeAttendanceDownSpoken(int points);

  /// No description provided for @homeAttendanceSame.
  ///
  /// In en, this message translates to:
  /// **'Same as last week'**
  String get homeAttendanceSame;

  /// No description provided for @homeAttendanceDayReading.
  ///
  /// In en, this message translates to:
  /// **'{day} · {percent}%'**
  String homeAttendanceDayReading(String day, String percent);

  /// No description provided for @homeAttendanceDayNone.
  ///
  /// In en, this message translates to:
  /// **'{day} · no register'**
  String homeAttendanceDayNone(String day);

  /// No description provided for @homeAttendanceDaySpoken.
  ///
  /// In en, this message translates to:
  /// **'{day}, {percent}% present'**
  String homeAttendanceDaySpoken(String day, String percent);

  /// No description provided for @homeAttendanceDayNoneSpoken.
  ///
  /// In en, this message translates to:
  /// **'{day}, no register'**
  String homeAttendanceDayNoneSpoken(String day);

  /// No description provided for @homeFeesCollected.
  ///
  /// In en, this message translates to:
  /// **'Fees collected'**
  String get homeFeesCollected;

  /// No description provided for @homeFeesDues.
  ///
  /// In en, this message translates to:
  /// **'Dues pending'**
  String get homeFeesDues;

  /// No description provided for @feeTotalsOf.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String feeTotalsOf(String total);

  /// No description provided for @feeTotalsPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String feeTotalsPercent(String percent);

  /// No description provided for @feeTotalsPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% collected'**
  String feeTotalsPercentLabel(String percent);

  /// No description provided for @feeTotalsProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Fees collected, {percent}% of {total}'**
  String feeTotalsProgressLabel(String percent, String total);

  /// No description provided for @homeActionRequired.
  ///
  /// In en, this message translates to:
  /// **'Action Required'**
  String get homeActionRequired;

  /// No description provided for @homeActionNone.
  ///
  /// In en, this message translates to:
  /// **'No follow-ups are due.'**
  String get homeActionNone;

  /// No description provided for @homeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get homeViewAll;

  /// No description provided for @homeRecentAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Recent Admissions'**
  String get homeRecentAdmissions;

  /// No description provided for @homeRecentAdmissionsNone.
  ///
  /// In en, this message translates to:
  /// **'No enquiries yet.'**
  String get homeRecentAdmissionsNone;

  /// No description provided for @homeEnquiryFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow up {date}'**
  String homeEnquiryFollowUp(String date);

  /// No description provided for @homeUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Events'**
  String get homeUpcomingEvents;

  /// No description provided for @homeEventsNone.
  ///
  /// In en, this message translates to:
  /// **'No events are coming up.'**
  String get homeEventsNone;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeTimetableToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s timetable'**
  String get homeTimetableToday;

  /// No description provided for @homeTimetableNone.
  ///
  /// In en, this message translates to:
  /// **'No periods today.'**
  String get homeTimetableNone;

  /// No description provided for @homeFullWeek.
  ///
  /// In en, this message translates to:
  /// **'Full week'**
  String get homeFullWeek;

  /// No description provided for @homePeriod.
  ///
  /// In en, this message translates to:
  /// **'Period {number}'**
  String homePeriod(int number);

  /// No description provided for @homeBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get homeBreak;

  /// No description provided for @homeLessonNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get homeLessonNow;

  /// No description provided for @homeLessonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get homeLessonNext;

  /// No description provided for @homeBreakMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String homeBreakMinutes(int minutes);

  /// No description provided for @homeLessonProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the period gone'**
  String homeLessonProgress(int percent);

  /// No description provided for @homeLessonTimes.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String homeLessonTimes(String start, String end);

  /// No description provided for @homeAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get homeAttendanceTitle;

  /// No description provided for @homeMyClass.
  ///
  /// In en, this message translates to:
  /// **'My class'**
  String get homeMyClass;

  /// No description provided for @homeClassOverline.
  ///
  /// In en, this message translates to:
  /// **'{section} · {count, plural, =1{{count} student} other{{count} students}}'**
  String homeClassOverline(String section, int count);

  /// No description provided for @homeClassAttendanceToday.
  ///
  /// In en, this message translates to:
  /// **'Attendance today'**
  String get homeClassAttendanceToday;

  /// No description provided for @homePresentToday.
  ///
  /// In en, this message translates to:
  /// **'present today'**
  String get homePresentToday;

  /// No description provided for @homePresentTodaySpoken.
  ///
  /// In en, this message translates to:
  /// **'{present} of {total} present today'**
  String homePresentTodaySpoken(int present, int total);

  /// No description provided for @homePresentRest.
  ///
  /// In en, this message translates to:
  /// **'{present} present · {rest} not present'**
  String homePresentRest(int present, int rest);

  /// No description provided for @homeRegisterNotTaken.
  ///
  /// In en, this message translates to:
  /// **'Register not taken yet'**
  String get homeRegisterNotTaken;

  /// No description provided for @homeResultPassed.
  ///
  /// In en, this message translates to:
  /// **'{passed}/{total} passed'**
  String homeResultPassed(int passed, int total);

  /// No description provided for @homeClassAverageShort.
  ///
  /// In en, this message translates to:
  /// **'class avg'**
  String get homeClassAverageShort;

  /// No description provided for @homeAttendanceNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get homeAttendanceNotSubmitted;

  /// No description provided for @homeAttendanceSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get homeAttendanceSubmitted;

  /// No description provided for @homeAttendanceHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday: {title}'**
  String homeAttendanceHoliday(String title);

  /// No description provided for @homeAttendanceMark.
  ///
  /// In en, this message translates to:
  /// **'Mark attendance'**
  String get homeAttendanceMark;

  /// No description provided for @homeChildToday.
  ///
  /// In en, this message translates to:
  /// **'{name} today'**
  String homeChildToday(String name);

  /// No description provided for @homeTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeTodayTitle;

  /// No description provided for @homeStatusToday.
  ///
  /// In en, this message translates to:
  /// **'{status} today'**
  String homeStatusToday(String status);

  /// No description provided for @homeNotMarkedYet.
  ///
  /// In en, this message translates to:
  /// **'Not marked yet'**
  String get homeNotMarkedYet;

  /// No description provided for @homeAttendanceMonth.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% attended this month'**
  String homeAttendanceMonth(String percentage);

  /// No description provided for @homeAttendanceMonthNone.
  ///
  /// In en, this message translates to:
  /// **'No day is marked this month yet.'**
  String get homeAttendanceMonthNone;

  /// No description provided for @homeAttendanceThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get homeAttendanceThisMonth;

  /// No description provided for @homeLastDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last day marked} other{Last {count} days marked}}'**
  String homeLastDays(int count);

  /// No description provided for @homeStripSpoken.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last day marked: {parts}} other{Last {count} days marked: {parts}}}'**
  String homeStripSpoken(int count, String parts);

  /// No description provided for @homeStripPart.
  ///
  /// In en, this message translates to:
  /// **'{count} {status}'**
  String homeStripPart(int count, String status);

  /// No description provided for @homeDiaryEntries.
  ///
  /// In en, this message translates to:
  /// **'Diary entries'**
  String get homeDiaryEntries;

  /// No description provided for @homeDiaryNotes.
  ///
  /// In en, this message translates to:
  /// **'Diary & homework'**
  String get homeDiaryNotes;

  /// No description provided for @homeDiaryBy.
  ///
  /// In en, this message translates to:
  /// **'By {teacher}'**
  String homeDiaryBy(String teacher);

  /// No description provided for @homeDiaryNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing written yet.'**
  String get homeDiaryNone;

  /// No description provided for @homeRecentResults.
  ///
  /// In en, this message translates to:
  /// **'Recent exam results'**
  String get homeRecentResults;

  /// No description provided for @homeRecentResultsNone.
  ///
  /// In en, this message translates to:
  /// **'No results are published yet.'**
  String get homeRecentResultsNone;

  /// No description provided for @homeRecentMarks.
  ///
  /// In en, this message translates to:
  /// **'Recent marks'**
  String get homeRecentMarks;

  /// No description provided for @homeRecentMarksNone.
  ///
  /// In en, this message translates to:
  /// **'No marks are published yet.'**
  String get homeRecentMarksNone;

  /// No description provided for @homeMarksLine.
  ///
  /// In en, this message translates to:
  /// **'{obtained} / {total} · {percentage}%'**
  String homeMarksLine(String obtained, String total, String percentage);

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @eventsPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get eventsPreviousMonth;

  /// No description provided for @eventsNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get eventsNextMonth;

  /// No description provided for @eventsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get eventsFilterAll;

  /// No description provided for @eventsFilterHolidays.
  ///
  /// In en, this message translates to:
  /// **'Holidays'**
  String get eventsFilterHolidays;

  /// No description provided for @eventsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No events this month'**
  String get eventsEmptyTitle;

  /// No description provided for @eventsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Events and holidays your school adds show up here.'**
  String get eventsEmptyMessage;

  /// No description provided for @eventsEmptyHolidaysTitle.
  ///
  /// In en, this message translates to:
  /// **'No holidays this month'**
  String get eventsEmptyHolidaysTitle;

  /// No description provided for @eventHolidayTag.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get eventHolidayTag;

  /// No description provided for @eventWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get eventWhen;

  /// No description provided for @eventOneDay.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String eventOneDay(String date);

  /// No description provided for @eventDays.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String eventDays(String start, String end);

  /// No description provided for @eventVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get eventVenue;

  /// No description provided for @eventAudience.
  ///
  /// In en, this message translates to:
  /// **'Told to'**
  String get eventAudience;

  /// No description provided for @eventAudienceEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get eventAudienceEveryone;

  /// No description provided for @eventAudienceStudents.
  ///
  /// In en, this message translates to:
  /// **'Students and parents'**
  String get eventAudienceStudents;

  /// No description provided for @eventAudienceStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get eventAudienceStaff;

  /// No description provided for @eventScope.
  ///
  /// In en, this message translates to:
  /// **'Belongs to'**
  String get eventScope;

  /// No description provided for @eventScopeSociety.
  ///
  /// In en, this message translates to:
  /// **'The whole Society'**
  String get eventScopeSociety;

  /// No description provided for @eventScopeInstitution.
  ///
  /// In en, this message translates to:
  /// **'One Institution'**
  String get eventScopeInstitution;

  /// No description provided for @eventHolidayType.
  ///
  /// In en, this message translates to:
  /// **'Kind of holiday'**
  String get eventHolidayType;

  /// No description provided for @eventHolidayPublic.
  ///
  /// In en, this message translates to:
  /// **'Public holiday'**
  String get eventHolidayPublic;

  /// No description provided for @eventHolidayVacation.
  ///
  /// In en, this message translates to:
  /// **'Vacation'**
  String get eventHolidayVacation;

  /// No description provided for @eventHolidayEvent.
  ///
  /// In en, this message translates to:
  /// **'Event holiday'**
  String get eventHolidayEvent;

  /// No description provided for @eventHolidayOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get eventHolidayOptional;

  /// No description provided for @eventHolidayFor.
  ///
  /// In en, this message translates to:
  /// **'Holiday for'**
  String get eventHolidayFor;

  /// No description provided for @eventHolidayForStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get eventHolidayForStudents;

  /// No description provided for @eventHolidayForStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get eventHolidayForStaff;

  /// No description provided for @eventHolidayForBoth.
  ///
  /// In en, this message translates to:
  /// **'Students and staff'**
  String get eventHolidayForBoth;

  /// No description provided for @eventHolidayClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get eventHolidayClasses;

  /// No description provided for @eventHolidayEveryClass.
  ///
  /// In en, this message translates to:
  /// **'Every class'**
  String get eventHolidayEveryClass;

  /// No description provided for @eventHolidaySomeClasses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} class} other{{count} classes}}'**
  String eventHolidaySomeClasses(int count);

  /// No description provided for @errorEventNotFound.
  ///
  /// In en, this message translates to:
  /// **'This event is no longer available.'**
  String get errorEventNotFound;

  /// No description provided for @errorChildAccessBlocked.
  ///
  /// In en, this message translates to:
  /// **'Access to this child\'s information is blocked. Contact the school.'**
  String get errorChildAccessBlocked;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super Admin'**
  String get roleSuperAdmin;

  /// No description provided for @roleSocietyOwner.
  ///
  /// In en, this message translates to:
  /// **'Society Owner'**
  String get roleSocietyOwner;

  /// No description provided for @roleInstitutionAdmin.
  ///
  /// In en, this message translates to:
  /// **'Institution Admin'**
  String get roleInstitutionAdmin;

  /// No description provided for @roleTeacherStaff.
  ///
  /// In en, this message translates to:
  /// **'Teacher / Staff'**
  String get roleTeacherStaff;

  /// No description provided for @roleStudentParent.
  ///
  /// In en, this message translates to:
  /// **'Parent / Student'**
  String get roleStudentParent;

  /// No description provided for @roleTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get roleTeacher;

  /// No description provided for @roleParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get roleParent;

  /// No description provided for @roleBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get roleBlocked;

  /// No description provided for @chooseRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a role'**
  String get chooseRoleTitle;

  /// No description provided for @chooseRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can switch roles later from Profile.'**
  String get chooseRoleSubtitle;

  /// No description provided for @roleCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current role'**
  String get roleCurrent;

  /// No description provided for @noRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'No role available'**
  String get noRoleTitle;

  /// No description provided for @noRoleBody.
  ///
  /// In en, this message translates to:
  /// **'This account has no active role. Ask your Society to add you, then sign in again.'**
  String get noRoleBody;

  /// No description provided for @errorContextNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'You no longer have that role. Choose another one or sign in again.'**
  String get errorContextNotAvailable;

  /// No description provided for @errorAccessBlocked.
  ///
  /// In en, this message translates to:
  /// **'Access is blocked for that role. Choose another one or contact your Society.'**
  String get errorAccessBlocked;

  /// No description provided for @errorSectionBlocked.
  ///
  /// In en, this message translates to:
  /// **'Access is blocked for your group. Contact your Society.'**
  String get errorSectionBlocked;

  /// No description provided for @errorSectionBlockedOwners.
  ///
  /// In en, this message translates to:
  /// **'Access to your Society is blocked. Contact BravyNix support.'**
  String get errorSectionBlockedOwners;

  /// No description provided for @blockedOwnersNotice.
  ///
  /// In en, this message translates to:
  /// **'Access to {society} is blocked. Contact BravyNix support.'**
  String blockedOwnersNotice(String society);

  /// No description provided for @blockedStaffNotice.
  ///
  /// In en, this message translates to:
  /// **'Your access to {society} is blocked. Contact your Society.'**
  String blockedStaffNotice(String society);

  /// No description provided for @blockedChildNotice.
  ///
  /// In en, this message translates to:
  /// **'Access to {child}\'s information is blocked. Contact the school.'**
  String blockedChildNotice(String child);

  /// No description provided for @childSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Change child'**
  String get childSwitchHint;

  /// No description provided for @childSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a child'**
  String get childSwitchTitle;

  /// No description provided for @childDetail.
  ///
  /// In en, this message translates to:
  /// **'{classSection}, {institution}'**
  String childDetail(String classSection, String institution);

  /// No description provided for @childNoClass.
  ///
  /// In en, this message translates to:
  /// **'Not placed in a class yet'**
  String get childNoClass;

  /// No description provided for @blockedParentNotice.
  ///
  /// In en, this message translates to:
  /// **'Access to your children\'s information is blocked. Contact the school.'**
  String get blockedParentNotice;

  /// No description provided for @blocksTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked in {society}'**
  String blocksTitle(String society);

  /// No description provided for @blockTitleOwners.
  ///
  /// In en, this message translates to:
  /// **'Owners'**
  String get blockTitleOwners;

  /// No description provided for @blockTitleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff of {institution}'**
  String blockTitleStaff(String institution);

  /// No description provided for @blockTitleStudents.
  ///
  /// In en, this message translates to:
  /// **'Parents of {institution}'**
  String blockTitleStudents(String institution);

  /// No description provided for @blockReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String blockReason(String reason);

  /// No description provided for @blockedOn.
  ///
  /// In en, this message translates to:
  /// **'Blocked on {date}'**
  String blockedOn(String date);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRole;

  /// No description provided for @profileSociety.
  ///
  /// In en, this message translates to:
  /// **'Society'**
  String get profileSociety;

  /// No description provided for @themeColour.
  ///
  /// In en, this message translates to:
  /// **'Theme colour'**
  String get themeColour;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'BravyNix Teal'**
  String get accentTeal;

  /// No description provided for @accentForestGreen.
  ///
  /// In en, this message translates to:
  /// **'Forest Green'**
  String get accentForestGreen;

  /// No description provided for @accentRoyalPurple.
  ///
  /// In en, this message translates to:
  /// **'Royal Purple'**
  String get accentRoyalPurple;

  /// No description provided for @accentSteelBlue.
  ///
  /// In en, this message translates to:
  /// **'Steel Blue'**
  String get accentSteelBlue;

  /// No description provided for @accentRosePink.
  ///
  /// In en, this message translates to:
  /// **'Rose Pink'**
  String get accentRosePink;

  /// No description provided for @accentSunsetOrange.
  ///
  /// In en, this message translates to:
  /// **'Sunset Orange'**
  String get accentSunsetOrange;

  /// No description provided for @accentDarkCyan.
  ///
  /// In en, this message translates to:
  /// **'Dark Cyan'**
  String get accentDarkCyan;

  /// No description provided for @switchRole.
  ///
  /// In en, this message translates to:
  /// **'Switch role'**
  String get switchRole;

  /// No description provided for @switchRoleDetail.
  ///
  /// In en, this message translates to:
  /// **'Use the app as another role'**
  String get switchRoleDetail;

  /// No description provided for @platformDuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform dues'**
  String get platformDuesTitle;

  /// No description provided for @platformDuesDetail.
  ///
  /// In en, this message translates to:
  /// **'What BravyNix has charged your Society'**
  String get platformDuesDetail;

  /// No description provided for @platformDuesBannerDue.
  ///
  /// In en, this message translates to:
  /// **'You are due {amount}'**
  String platformDuesBannerDue(String amount);

  /// No description provided for @platformDuesBannerPaid.
  ///
  /// In en, this message translates to:
  /// **'All dues are paid'**
  String get platformDuesBannerPaid;

  /// No description provided for @platformDuesBannerPaidDetail.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting for payment.'**
  String get platformDuesBannerPaidDetail;

  /// No description provided for @platformDuesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No dues yet'**
  String get platformDuesEmptyTitle;

  /// No description provided for @platformDuesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'BravyNix has not charged your Society anything so far.'**
  String get platformDuesEmptyMessage;

  /// No description provided for @platformDuesSection.
  ///
  /// In en, this message translates to:
  /// **'Dues'**
  String get platformDuesSection;

  /// No description provided for @platformPriceRatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Price per student'**
  String get platformPriceRatesTitle;

  /// No description provided for @platformPriceRatesFailed.
  ///
  /// In en, this message translates to:
  /// **'The prices could not be loaded.'**
  String get platformPriceRatesFailed;

  /// No description provided for @platformPriceRatePerStudent.
  ///
  /// In en, this message translates to:
  /// **'{amount} per student'**
  String platformPriceRatePerStudent(String amount);

  /// No description provided for @platformPriceRateSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String platformPriceRateSince(String date);

  /// No description provided for @platformPriceRateFrom.
  ///
  /// In en, this message translates to:
  /// **'{amount} per student from {date}'**
  String platformPriceRateFrom(String amount, String date);

  /// No description provided for @platformPriceRateNotYet.
  ///
  /// In en, this message translates to:
  /// **'No charge yet'**
  String get platformPriceRateNotYet;

  /// No description provided for @platformPriceRateNone.
  ///
  /// In en, this message translates to:
  /// **'No price set yet'**
  String get platformPriceRateNone;

  /// No description provided for @dueStatusDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dueStatusDue;

  /// No description provided for @dueStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get dueStatusPaid;

  /// No description provided for @dueStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get dueStatusCancelled;

  /// No description provided for @dueStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get dueStatusOverdue;

  /// No description provided for @duePeriod.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String duePeriod(String start, String end);

  /// No description provided for @duePayBy.
  ///
  /// In en, this message translates to:
  /// **'Pay by {date}'**
  String duePayBy(String date);

  /// No description provided for @duePaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date}'**
  String duePaidOn(String date);

  /// No description provided for @dueDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dueDetailTitle;

  /// No description provided for @duePayByLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay by'**
  String get duePayByLabel;

  /// No description provided for @duePaidOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get duePaidOnLabel;

  /// No description provided for @dueInvoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get dueInvoiceNumber;

  /// No description provided for @duePeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get duePeriodLabel;

  /// No description provided for @dueTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get dueTotal;

  /// No description provided for @dueStudentsTimesRate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} student} other{{count} students}} × {rate}'**
  String dueStudentsTimesRate(int count, String rate);

  /// No description provided for @dueAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get dueAdjustment;

  /// No description provided for @dueHowReached.
  ///
  /// In en, this message translates to:
  /// **'How the total was reached'**
  String get dueHowReached;

  /// No description provided for @duePaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get duePaymentTitle;

  /// No description provided for @duePaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get duePaidBy;

  /// No description provided for @duePaymentReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get duePaymentReference;

  /// No description provided for @dueReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get dueReceipt;

  /// No description provided for @duePaymentProof.
  ///
  /// In en, this message translates to:
  /// **'Payment proof'**
  String get duePaymentProof;

  /// No description provided for @dueFileHint.
  ///
  /// In en, this message translates to:
  /// **'View or download'**
  String get dueFileHint;

  /// No description provided for @dueCancelledNote.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by BravyNix. You do not owe this.'**
  String get dueCancelledNote;

  /// No description provided for @paymentModeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentModeCash;

  /// No description provided for @paymentModeBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get paymentModeBankTransfer;

  /// No description provided for @paymentModeUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get paymentModeUpi;

  /// No description provided for @paymentModeCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get paymentModeCheque;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @schoolSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'School setup'**
  String get schoolSetupTitle;

  /// No description provided for @schoolSetupDetail.
  ///
  /// In en, this message translates to:
  /// **'Your Institutions and how they are set up'**
  String get schoolSetupDetail;

  /// No description provided for @institutionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Institutions'**
  String get institutionsTitle;

  /// No description provided for @institutionsDetail.
  ///
  /// In en, this message translates to:
  /// **'The Institutions you work in'**
  String get institutionsDetail;

  /// No description provided for @institutionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Institutions yet'**
  String get institutionsEmptyTitle;

  /// No description provided for @institutionsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'There is no active Institution for you to work in.'**
  String get institutionsEmptyMessage;

  /// No description provided for @institutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get institutionTitle;

  /// No description provided for @institutionSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Change Institution'**
  String get institutionSwitchHint;

  /// No description provided for @institutionSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an Institution'**
  String get institutionSwitchTitle;

  /// No description provided for @institutionCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get institutionCode;

  /// No description provided for @institutionPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get institutionPlace;

  /// No description provided for @institutionBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get institutionBoard;

  /// No description provided for @institutionAffiliation.
  ///
  /// In en, this message translates to:
  /// **'Affiliation number'**
  String get institutionAffiliation;

  /// No description provided for @institutionGstin.
  ///
  /// In en, this message translates to:
  /// **'GSTIN'**
  String get institutionGstin;

  /// No description provided for @institutionContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get institutionContact;

  /// No description provided for @addressSection.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressSection;

  /// No description provided for @institutionPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get institutionPhone;

  /// No description provided for @institutionTelephone.
  ///
  /// In en, this message translates to:
  /// **'Telephone'**
  String get institutionTelephone;

  /// No description provided for @institutionClassesOffered.
  ///
  /// In en, this message translates to:
  /// **'Classes offered'**
  String get institutionClassesOffered;

  /// No description provided for @institutionNoClassesOffered.
  ///
  /// In en, this message translates to:
  /// **'No class categories are offered yet.'**
  String get institutionNoClassesOffered;

  /// No description provided for @institutionDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Institution'**
  String get institutionDeactivate;

  /// No description provided for @institutionDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String institutionDeactivateTitle(String name);

  /// No description provided for @institutionDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves your list, and the Institution Admins of it lose access to it. Nothing is deleted.'**
  String get institutionDeactivateMessage;

  /// No description provided for @institutionDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Institution deactivated'**
  String get institutionDeactivated;

  /// No description provided for @institutionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Institution'**
  String get institutionAdd;

  /// No description provided for @institutionAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Institution'**
  String get institutionAddTitle;

  /// No description provided for @institutionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get institutionEdit;

  /// No description provided for @institutionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Institution'**
  String get institutionEditTitle;

  /// No description provided for @institutionSaved.
  ///
  /// In en, this message translates to:
  /// **'Institution saved'**
  String get institutionSaved;

  /// No description provided for @institutionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get institutionSave;

  /// No description provided for @institutionFormBasics.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get institutionFormBasics;

  /// No description provided for @institutionName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get institutionName;

  /// No description provided for @institutionCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'Letters and digits. It can\'t be changed after saving.'**
  String get institutionCodeHelper;

  /// No description provided for @institutionBoardNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get institutionBoardNone;

  /// No description provided for @addressLine1.
  ///
  /// In en, this message translates to:
  /// **'Address line 1'**
  String get addressLine1;

  /// No description provided for @addressLine2.
  ///
  /// In en, this message translates to:
  /// **'Address line 2'**
  String get addressLine2;

  /// No description provided for @addressPincode.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get addressPincode;

  /// No description provided for @placeCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get placeCountry;

  /// No description provided for @placeState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get placeState;

  /// No description provided for @placeCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get placeCity;

  /// No description provided for @phoneCountryCode.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get phoneCountryCode;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @institutionNoCategories.
  ///
  /// In en, this message translates to:
  /// **'There are no class categories to choose from.'**
  String get institutionNoCategories;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @errorFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get errorFieldRequired;

  /// No description provided for @errorInstitutionDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another Institution already uses this code.'**
  String get errorInstitutionDuplicate;

  /// No description provided for @errorVersionConflict.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this. Your changes were not saved.'**
  String get errorVersionConflict;

  /// No description provided for @institutionReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get institutionReload;

  /// No description provided for @errorCategoryInUse.
  ///
  /// In en, this message translates to:
  /// **'Classes already use a category you unticked, so it has to stay offered. Tick it again to save.'**
  String get errorCategoryInUse;

  /// No description provided for @errorReferenceInactive.
  ///
  /// In en, this message translates to:
  /// **'Something you chose is no longer available. Choose again.'**
  String get errorReferenceInactive;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Check the fields marked in red.'**
  String get errorValidation;

  /// No description provided for @academicYearsTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic years'**
  String get academicYearsTitle;

  /// No description provided for @academicYearsDetail.
  ///
  /// In en, this message translates to:
  /// **'The school years of each Institution'**
  String get academicYearsDetail;

  /// No description provided for @academicYearsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No academic years yet'**
  String get academicYearsEmptyTitle;

  /// No description provided for @academicYearsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the first year. It becomes the current year.'**
  String get academicYearsEmptyMessage;

  /// No description provided for @academicYearAdd.
  ///
  /// In en, this message translates to:
  /// **'Add academic year'**
  String get academicYearAdd;

  /// No description provided for @academicYearAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add academic year'**
  String get academicYearAddTitle;

  /// No description provided for @academicYearEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit academic year'**
  String get academicYearEditTitle;

  /// No description provided for @academicYearEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get academicYearEdit;

  /// No description provided for @academicYearCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get academicYearCurrent;

  /// No description provided for @academicYearCurrentHint.
  ///
  /// In en, this message translates to:
  /// **'To deactivate this year, make another year current first.'**
  String get academicYearCurrentHint;

  /// No description provided for @backToList.
  ///
  /// In en, this message translates to:
  /// **'Back to the list'**
  String get backToList;

  /// No description provided for @academicYearMakeCurrent.
  ///
  /// In en, this message translates to:
  /// **'Make current'**
  String get academicYearMakeCurrent;

  /// No description provided for @academicYearDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get academicYearDeactivate;

  /// No description provided for @academicYearDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String academicYearDeactivateTitle(String name);

  /// No description provided for @academicYearDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves the list and its dates are free again. Nothing is deleted.'**
  String get academicYearDeactivateMessage;

  /// No description provided for @academicYearDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Academic year deactivated'**
  String get academicYearDeactivated;

  /// No description provided for @academicYearMadeCurrent.
  ///
  /// In en, this message translates to:
  /// **'{name} is now the current year'**
  String academicYearMadeCurrent(String name);

  /// No description provided for @academicYearSaved.
  ///
  /// In en, this message translates to:
  /// **'Academic year saved'**
  String get academicYearSaved;

  /// No description provided for @academicYearName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get academicYearName;

  /// No description provided for @academicYearNameHelper.
  ///
  /// In en, this message translates to:
  /// **'For example 2026-2027'**
  String get academicYearNameHelper;

  /// No description provided for @academicYearStart.
  ///
  /// In en, this message translates to:
  /// **'Starts on'**
  String get academicYearStart;

  /// No description provided for @academicYearEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends on'**
  String get academicYearEnd;

  /// No description provided for @academicYearDates.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String academicYearDates(String start, String end);

  /// No description provided for @academicYearSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get academicYearSave;

  /// No description provided for @errorYearOverlap.
  ///
  /// In en, this message translates to:
  /// **'These dates overlap another academic year of this Institution.'**
  String get errorYearOverlap;

  /// No description provided for @errorYearDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another academic year of this Institution has this name.'**
  String get errorYearDuplicate;

  /// No description provided for @examsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get examsTitle;

  /// No description provided for @examsDetail.
  ///
  /// In en, this message translates to:
  /// **'The exam names of an academic year, with their kind and dates'**
  String get examsDetail;

  /// No description provided for @examsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No exams yet'**
  String get examsEmptyTitle;

  /// No description provided for @examsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the exams of this academic year, such as Term 1. Their datesheets, marks and results are built from them.'**
  String get examsEmptyMessage;

  /// No description provided for @examsFilterYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get examsFilterYear;

  /// No description provided for @examsFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get examsFilterClear;

  /// No description provided for @examsFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Opens choices'**
  String get examsFilterHint;

  /// No description provided for @examAdd.
  ///
  /// In en, this message translates to:
  /// **'Add exam'**
  String get examAdd;

  /// No description provided for @examAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add exam'**
  String get examAddTitle;

  /// No description provided for @examEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit exam'**
  String get examEditTitle;

  /// No description provided for @examEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get examEdit;

  /// No description provided for @examDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get examDeactivate;

  /// No description provided for @examDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String examDeactivateTitle(String name);

  /// No description provided for @examDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves the list and its name is free again. An exam with papers cannot be deactivated until they are removed.'**
  String get examDeactivateMessage;

  /// No description provided for @examDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Exam deactivated'**
  String get examDeactivated;

  /// No description provided for @examSaved.
  ///
  /// In en, this message translates to:
  /// **'Exam saved'**
  String get examSaved;

  /// No description provided for @examDates.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String examDates(String start, String end);

  /// No description provided for @examDatesheetPublished.
  ///
  /// In en, this message translates to:
  /// **'Datesheet published'**
  String get examDatesheetPublished;

  /// No description provided for @examYearNote.
  ///
  /// In en, this message translates to:
  /// **'Academic year {year}. The exam days must fall inside it.'**
  String examYearNote(String year);

  /// No description provided for @examName.
  ///
  /// In en, this message translates to:
  /// **'Exam name'**
  String get examName;

  /// No description provided for @examNameHelper.
  ///
  /// In en, this message translates to:
  /// **'For example Term 1'**
  String get examNameHelper;

  /// No description provided for @examType.
  ///
  /// In en, this message translates to:
  /// **'Kind of exam'**
  String get examType;

  /// No description provided for @examStart.
  ///
  /// In en, this message translates to:
  /// **'First day'**
  String get examStart;

  /// No description provided for @examEnd.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get examEnd;

  /// No description provided for @examSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get examSave;

  /// No description provided for @examTypeUnitTest.
  ///
  /// In en, this message translates to:
  /// **'Unit test'**
  String get examTypeUnitTest;

  /// No description provided for @examTypeMidTerm.
  ///
  /// In en, this message translates to:
  /// **'Mid term'**
  String get examTypeMidTerm;

  /// No description provided for @examTypeFinal.
  ///
  /// In en, this message translates to:
  /// **'Final'**
  String get examTypeFinal;

  /// No description provided for @examTypeQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get examTypeQuarterly;

  /// No description provided for @examTypeHalfYearly.
  ///
  /// In en, this message translates to:
  /// **'Half yearly'**
  String get examTypeHalfYearly;

  /// No description provided for @examTypeAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get examTypeAnnual;

  /// No description provided for @errorExamDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another exam of this academic year has this name.'**
  String get errorExamDuplicate;

  /// No description provided for @errorExamStartOutside.
  ///
  /// In en, this message translates to:
  /// **'Pick a day inside the academic year.'**
  String get errorExamStartOutside;

  /// No description provided for @errorExamEndOutside.
  ///
  /// In en, this message translates to:
  /// **'Pick a day inside the academic year, not before the first day.'**
  String get errorExamEndOutside;

  /// No description provided for @errorExamPaperOutside.
  ///
  /// In en, this message translates to:
  /// **'A paper of this exam falls outside these days. Move or remove the paper first.'**
  String get errorExamPaperOutside;

  /// No description provided for @errorExamInUse.
  ///
  /// In en, this message translates to:
  /// **'This exam has papers. Remove them first.'**
  String get errorExamInUse;

  /// No description provided for @errorExamYearInactive.
  ///
  /// In en, this message translates to:
  /// **'This academic year has been deactivated.'**
  String get errorExamYearInactive;

  /// No description provided for @errorExamNotFound.
  ///
  /// In en, this message translates to:
  /// **'This exam could not be found. It may have been deactivated.'**
  String get errorExamNotFound;

  /// No description provided for @examDatesheet.
  ///
  /// In en, this message translates to:
  /// **'Datesheet'**
  String get examDatesheet;

  /// No description provided for @datesheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Datesheet'**
  String get datesheetTitle;

  /// No description provided for @datesheetExamLine.
  ///
  /// In en, this message translates to:
  /// **'{exam}: {start} to {end}'**
  String datesheetExamLine(String exam, String start, String end);

  /// No description provided for @datesheetEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No papers yet'**
  String get datesheetEmptyTitle;

  /// No description provided for @datesheetEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the papers of this exam, section by section. Publish the datesheet when it is ready, so parents and teachers can read it.'**
  String get datesheetEmptyMessage;

  /// No description provided for @datesheetNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No papers for this section'**
  String get datesheetNoMatchTitle;

  /// No description provided for @datesheetNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Clear the filter to see the papers of every section.'**
  String get datesheetNoMatchMessage;

  /// No description provided for @datesheetFilterSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get datesheetFilterSection;

  /// No description provided for @examScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam datesheet'**
  String get examScheduleTitle;

  /// No description provided for @myPapersTitle.
  ///
  /// In en, this message translates to:
  /// **'My papers and invigilation'**
  String get myPapersTitle;

  /// No description provided for @myPapersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No papers for you'**
  String get myPapersEmptyTitle;

  /// No description provided for @myPapersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'The papers you mark or invigilate this year show here as soon as the school adds them.'**
  String get myPapersEmptyMessage;

  /// No description provided for @errorMyPapersNotFound.
  ///
  /// In en, this message translates to:
  /// **'You have no staff record at this school, so there are no papers to show.'**
  String get errorMyPapersNotFound;

  /// No description provided for @paperExamLine.
  ///
  /// In en, this message translates to:
  /// **'Exam: {name}'**
  String paperExamLine(String name);

  /// No description provided for @marksTitle.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get marksTitle;

  /// No description provided for @paperMarksEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter marks'**
  String get paperMarksEnter;

  /// No description provided for @paperMarksOpen.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get paperMarksOpen;

  /// No description provided for @marksSheetPaper.
  ///
  /// In en, this message translates to:
  /// **'{subject}, {exam}'**
  String marksSheetPaper(String subject, String exam);

  /// No description provided for @marksStatusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get marksStatusNotStarted;

  /// No description provided for @marksStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get marksStatusDraft;

  /// No description provided for @marksStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get marksStatusSubmitted;

  /// No description provided for @marksStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get marksStatusLocked;

  /// No description provided for @marksStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get marksStatusCancelled;

  /// No description provided for @marksVerifiedBy.
  ///
  /// In en, this message translates to:
  /// **'Verified by {name}'**
  String marksVerifiedBy(String name);

  /// No description provided for @marksSubmittedNote.
  ///
  /// In en, this message translates to:
  /// **'This sheet is submitted for checking. A change you save is shown to the admins to check again.'**
  String get marksSubmittedNote;

  /// No description provided for @marksLockedNote.
  ///
  /// In en, this message translates to:
  /// **'This sheet is locked. Its marks can no longer be changed.'**
  String get marksLockedNote;

  /// No description provided for @marksCancelledNote.
  ///
  /// In en, this message translates to:
  /// **'This sheet was cancelled. Its marks can no longer be changed.'**
  String get marksCancelledNote;

  /// No description provided for @marksFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get marksFieldLabel;

  /// No description provided for @marksOutOf.
  ///
  /// In en, this message translates to:
  /// **'out of {max}'**
  String marksOutOf(int max);

  /// No description provided for @marksAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get marksAbsent;

  /// No description provided for @marksSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get marksSaveDraft;

  /// No description provided for @marksSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get marksSubmit;

  /// No description provided for @marksSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get marksSaveChanges;

  /// No description provided for @marksSaved.
  ///
  /// In en, this message translates to:
  /// **'Marks saved'**
  String get marksSaved;

  /// No description provided for @marksSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Marks submitted for checking'**
  String get marksSubmitted;

  /// No description provided for @marksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No students on the roll'**
  String get marksEmptyTitle;

  /// No description provided for @marksEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No student is placed in this section on the day of the paper.'**
  String get marksEmptyMessage;

  /// No description provided for @marksReload.
  ///
  /// In en, this message translates to:
  /// **'Read the marks again'**
  String get marksReload;

  /// No description provided for @marksVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Marks to verify'**
  String get marksVerifyTitle;

  /// No description provided for @marksVerifyFilter.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get marksVerifyFilter;

  /// No description provided for @marksVerifyToVerify.
  ///
  /// In en, this message translates to:
  /// **'To verify'**
  String get marksVerifyToVerify;

  /// No description provided for @marksNoticeCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'This marks sheet was cancelled'**
  String get marksNoticeCancelledTitle;

  /// No description provided for @marksNoticeCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'It was cancelled after the notice was sent, and its paper is free for a new sheet.'**
  String get marksNoticeCancelledMessage;

  /// No description provided for @marksVerifyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No sheets here'**
  String get marksVerifyEmptyTitle;

  /// No description provided for @marksVerifyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No marks sheet is in this state. Sheets teachers submit for checking appear under To verify.'**
  String get marksVerifyEmptyMessage;

  /// No description provided for @marksVerifyPaperDay.
  ///
  /// In en, this message translates to:
  /// **'Paper on {day}'**
  String marksVerifyPaperDay(String day);

  /// No description provided for @marksVerifyStudents.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} student} other{{count} students}}, {absent} absent'**
  String marksVerifyStudents(int count, int absent);

  /// No description provided for @marksVerifyEnteredBy.
  ///
  /// In en, this message translates to:
  /// **'Entered by {name}'**
  String marksVerifyEnteredBy(String name);

  /// No description provided for @marksVerifySubmittedBy.
  ///
  /// In en, this message translates to:
  /// **'Submitted by {name} on {when}'**
  String marksVerifySubmittedBy(String name, String when);

  /// No description provided for @marksLock.
  ///
  /// In en, this message translates to:
  /// **'Verify and lock'**
  String get marksLock;

  /// No description provided for @marksLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock this sheet?'**
  String get marksLockTitle;

  /// No description provided for @marksLockMessage.
  ///
  /// In en, this message translates to:
  /// **'The marks become final and your name is shown as the one who verified them. Only the Society Owner can open the sheet again.'**
  String get marksLockMessage;

  /// No description provided for @marksLockedDone.
  ///
  /// In en, this message translates to:
  /// **'Sheet locked'**
  String get marksLockedDone;

  /// No description provided for @marksSaveBeforeLock.
  ///
  /// In en, this message translates to:
  /// **'Save your changes before you lock the sheet.'**
  String get marksSaveBeforeLock;

  /// No description provided for @marksCancelSheet.
  ///
  /// In en, this message translates to:
  /// **'Cancel sheet'**
  String get marksCancelSheet;

  /// No description provided for @marksCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this sheet?'**
  String get marksCancelTitle;

  /// No description provided for @marksCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'The marks are kept in the record, and the paper starts again with a blank sheet. A sheet that is locked cannot be cancelled.'**
  String get marksCancelMessage;

  /// No description provided for @marksCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Why is it cancelled?'**
  String get marksCancelReason;

  /// No description provided for @marksCancelReasonShort.
  ///
  /// In en, this message translates to:
  /// **'Say why the sheet is cancelled.'**
  String get marksCancelReasonShort;

  /// No description provided for @marksCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel sheet'**
  String get marksCancelConfirm;

  /// No description provided for @marksKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep sheet'**
  String get marksKeep;

  /// No description provided for @marksCancelledDone.
  ///
  /// In en, this message translates to:
  /// **'Sheet cancelled'**
  String get marksCancelledDone;

  /// No description provided for @marksUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock sheet'**
  String get marksUnlock;

  /// No description provided for @marksUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock this sheet?'**
  String get marksUnlockTitle;

  /// No description provided for @marksUnlockMessage.
  ///
  /// In en, this message translates to:
  /// **'The sheet goes back to Submitted so the marks can be corrected, and an admin locks it again. It cannot be unlocked while the section\'s result is published.'**
  String get marksUnlockMessage;

  /// No description provided for @marksUnlockReason.
  ///
  /// In en, this message translates to:
  /// **'Why is it unlocked?'**
  String get marksUnlockReason;

  /// No description provided for @marksUnlockReasonShort.
  ///
  /// In en, this message translates to:
  /// **'Say why the sheet is unlocked.'**
  String get marksUnlockReasonShort;

  /// No description provided for @marksUnlockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get marksUnlockConfirm;

  /// No description provided for @marksUnlockedDone.
  ///
  /// In en, this message translates to:
  /// **'Sheet unlocked'**
  String get marksUnlockedDone;

  /// No description provided for @errorMarksNone.
  ///
  /// In en, this message translates to:
  /// **'Enter marks for at least one student, or mark a student Absent.'**
  String get errorMarksNone;

  /// No description provided for @errorMarksIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Please enter marks for all students. {count, plural, =1{{count} student is} other{{count} students are}} still without marks.'**
  String errorMarksIncomplete(int count);

  /// No description provided for @errorMarksCheck.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} mark needs} other{{count} marks need}} a look. They are shown below.'**
  String errorMarksCheck(int count);

  /// No description provided for @errorMarksAboveMax.
  ///
  /// In en, this message translates to:
  /// **'A mark is above the most this paper is marked out of.'**
  String get errorMarksAboveMax;

  /// No description provided for @errorMarksStateChanged.
  ///
  /// In en, this message translates to:
  /// **'This sheet is not where it was when you opened it. Read it again to see where it stands.'**
  String get errorMarksStateChanged;

  /// No description provided for @errorMarksResultPublished.
  ///
  /// In en, this message translates to:
  /// **'The result of this section is published, so its marks cannot be unlocked. Withdraw the published result first.'**
  String get errorMarksResultPublished;

  /// No description provided for @errorMarksNotEditable.
  ///
  /// In en, this message translates to:
  /// **'This sheet is locked or cancelled and can no longer be changed.'**
  String get errorMarksNotEditable;

  /// No description provided for @errorMarksNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'Only the subject teacher of this paper can enter its marks.'**
  String get errorMarksNotAssigned;

  /// No description provided for @errorMarksPaperNotFound.
  ///
  /// In en, this message translates to:
  /// **'This paper could not be found. It may have been removed.'**
  String get errorMarksPaperNotFound;

  /// No description provided for @errorMarksNotInSection.
  ///
  /// In en, this message translates to:
  /// **'A student is not in this section on the day of the paper.'**
  String get errorMarksNotInSection;

  /// No description provided for @errorMarksFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter marks, or mark the student Absent.'**
  String get errorMarksFieldRequired;

  /// No description provided for @errorMarksFieldAbove.
  ///
  /// In en, this message translates to:
  /// **'Above the most this paper is marked out of ({max}).'**
  String errorMarksFieldAbove(int max);

  /// No description provided for @errorMarksFieldNotInSection.
  ///
  /// In en, this message translates to:
  /// **'Not in this section on the day of the paper.'**
  String get errorMarksFieldNotInSection;

  /// No description provided for @paperDutyMarks.
  ///
  /// In en, this message translates to:
  /// **'You mark this paper'**
  String get paperDutyMarks;

  /// No description provided for @paperDutyInvigilate.
  ///
  /// In en, this message translates to:
  /// **'You invigilate'**
  String get paperDutyInvigilate;

  /// No description provided for @childExamsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No exams yet'**
  String get childExamsEmptyTitle;

  /// No description provided for @childExamsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'The school has not added an exam for this year.'**
  String get childExamsEmptyMessage;

  /// No description provided for @childExamFilter.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get childExamFilter;

  /// No description provided for @childDatesheetNotOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Datesheet not out yet'**
  String get childDatesheetNotOutTitle;

  /// No description provided for @childDatesheetNotOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You are told when the school publishes it.'**
  String get childDatesheetNotOutMessage;

  /// No description provided for @childDatesheetNoPapersTitle.
  ///
  /// In en, this message translates to:
  /// **'No papers for this class'**
  String get childDatesheetNoPapersTitle;

  /// No description provided for @childDatesheetNoPapersMessage.
  ///
  /// In en, this message translates to:
  /// **'The datesheet is out but has no paper for this child\'s class.'**
  String get childDatesheetNoPapersMessage;

  /// No description provided for @datesheetDayDate.
  ///
  /// In en, this message translates to:
  /// **'{day}, {date}'**
  String datesheetDayDate(String day, String date);

  /// No description provided for @datesheetDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} paper} other{{count} papers}}'**
  String datesheetDayCount(int count);

  /// No description provided for @datesheetPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish datesheet'**
  String get datesheetPublish;

  /// No description provided for @datesheetPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish the datesheet?'**
  String get datesheetPublishTitle;

  /// No description provided for @datesheetPublishMessage.
  ///
  /// In en, this message translates to:
  /// **'Parents and teachers are told, and parents can read it from then on. A datesheet is published once; a paper changed later tells them by itself.'**
  String get datesheetPublishMessage;

  /// No description provided for @paperAdd.
  ///
  /// In en, this message translates to:
  /// **'Add paper'**
  String get paperAdd;

  /// No description provided for @paperAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add paper'**
  String get paperAddTitle;

  /// No description provided for @paperEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit paper'**
  String get paperEditTitle;

  /// No description provided for @paperEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get paperEdit;

  /// No description provided for @paperRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get paperRemove;

  /// No description provided for @paperRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the {subject} paper?'**
  String paperRemoveTitle(String subject);

  /// No description provided for @paperRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves the datesheet, and its section, time and room are free again. A paper with marks sent for checking or verified cannot be removed.'**
  String get paperRemoveMessage;

  /// No description provided for @paperRemoved.
  ///
  /// In en, this message translates to:
  /// **'Paper removed'**
  String get paperRemoved;

  /// No description provided for @paperSaved.
  ///
  /// In en, this message translates to:
  /// **'Paper saved'**
  String get paperSaved;

  /// No description provided for @paperRoom.
  ///
  /// In en, this message translates to:
  /// **'Room: {room}'**
  String paperRoom(String room);

  /// No description provided for @paperMarks.
  ///
  /// In en, this message translates to:
  /// **'Maximum {max}, passing {passing}'**
  String paperMarks(int max, int passing);

  /// No description provided for @paperTeacher.
  ///
  /// In en, this message translates to:
  /// **'Subject teacher: {name}'**
  String paperTeacher(String name);

  /// No description provided for @paperInvigilator.
  ///
  /// In en, this message translates to:
  /// **'Invigilator: {name}'**
  String paperInvigilator(String name);

  /// No description provided for @paperExamNote.
  ///
  /// In en, this message translates to:
  /// **'{exam} runs from {start} to {end}. A paper must be on one of these days.'**
  String paperExamNote(String exam, String start, String end);

  /// No description provided for @paperSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get paperSection;

  /// No description provided for @paperSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get paperSubject;

  /// No description provided for @paperFixedNote.
  ///
  /// In en, this message translates to:
  /// **'The section and the subject cannot be changed. To change one, remove the paper and add another.'**
  String get paperFixedNote;

  /// No description provided for @paperDate.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get paperDate;

  /// No description provided for @paperStart.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get paperStart;

  /// No description provided for @paperEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get paperEnd;

  /// No description provided for @paperRoomLabel.
  ///
  /// In en, this message translates to:
  /// **'Room (optional)'**
  String get paperRoomLabel;

  /// No description provided for @paperMaxMarks.
  ///
  /// In en, this message translates to:
  /// **'Maximum marks'**
  String get paperMaxMarks;

  /// No description provided for @paperMaxMarksHelper.
  ///
  /// In en, this message translates to:
  /// **'1 to 1,000'**
  String get paperMaxMarksHelper;

  /// No description provided for @paperPassingMarks.
  ///
  /// In en, this message translates to:
  /// **'Passing marks'**
  String get paperPassingMarks;

  /// No description provided for @paperPassingMarksHelper.
  ///
  /// In en, this message translates to:
  /// **'Not above the maximum'**
  String get paperPassingMarksHelper;

  /// No description provided for @paperTeacherLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject teacher (optional)'**
  String get paperTeacherLabel;

  /// No description provided for @paperInvigilatorLabel.
  ///
  /// In en, this message translates to:
  /// **'Invigilator (optional)'**
  String get paperInvigilatorLabel;

  /// No description provided for @paperNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get paperNone;

  /// No description provided for @paperSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get paperSave;

  /// No description provided for @paperNoOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to choose from yet'**
  String get paperNoOptionsTitle;

  /// No description provided for @paperNoOptionsMessage.
  ///
  /// In en, this message translates to:
  /// **'A paper needs a section and a subject. Add the classes and sections of this Institution and the subjects of the school first.'**
  String get paperNoOptionsMessage;

  /// No description provided for @errorPaperDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This section already has a paper for this subject in this exam.'**
  String get errorPaperDuplicate;

  /// No description provided for @errorPaperOverlap.
  ///
  /// In en, this message translates to:
  /// **'This section has another paper at that time. Papers may touch but not overlap.'**
  String get errorPaperOverlap;

  /// No description provided for @errorPaperInvigilatorBusy.
  ///
  /// In en, this message translates to:
  /// **'That invigilator is on another paper at that time.'**
  String get errorPaperInvigilatorBusy;

  /// No description provided for @errorPaperRoomTaken.
  ///
  /// In en, this message translates to:
  /// **'That room is in use at that time.'**
  String get errorPaperRoomTaken;

  /// No description provided for @errorPaperHasMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks are entered for this paper. Its day and maximum cannot change. A paper with marks sent for checking or verified cannot be removed.'**
  String get errorPaperHasMarks;

  /// No description provided for @errorPaperStaffElsewhere.
  ///
  /// In en, this message translates to:
  /// **'That staff member is based at another Institution.'**
  String get errorPaperStaffElsewhere;

  /// No description provided for @errorPaperStaffBlocked.
  ///
  /// In en, this message translates to:
  /// **'That staff member\'s access is blocked.'**
  String get errorPaperStaffBlocked;

  /// No description provided for @errorPaperNotFound.
  ///
  /// In en, this message translates to:
  /// **'This paper could not be found. It may have been removed.'**
  String get errorPaperNotFound;

  /// No description provided for @errorPaperMaxMarks.
  ///
  /// In en, this message translates to:
  /// **'Enter a maximum from 1 to 1,000.'**
  String get errorPaperMaxMarks;

  /// No description provided for @errorPaperPassingAboveMax.
  ///
  /// In en, this message translates to:
  /// **'Passing marks cannot be above the maximum.'**
  String get errorPaperPassingAboveMax;

  /// No description provided for @errorPaperEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get errorPaperEndBeforeStart;

  /// No description provided for @errorPaperDayOutside.
  ///
  /// In en, this message translates to:
  /// **'Choose a day the exam runs.'**
  String get errorPaperDayOutside;

  /// No description provided for @errorDatesheetEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add at least one paper before publishing the datesheet.'**
  String get errorDatesheetEmpty;

  /// No description provided for @errorDatesheetPublished.
  ///
  /// In en, this message translates to:
  /// **'This datesheet is already published.'**
  String get errorDatesheetPublished;

  /// No description provided for @gradeBandsTitle.
  ///
  /// In en, this message translates to:
  /// **'Grade bands'**
  String get gradeBandsTitle;

  /// No description provided for @gradeBandsDetail.
  ///
  /// In en, this message translates to:
  /// **'The grades report cards give, by percentage'**
  String get gradeBandsDetail;

  /// No description provided for @gradeBandsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No grade bands yet'**
  String get gradeBandsEmptyTitle;

  /// No description provided for @gradeBandsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the grades of this Institution. A result cannot be published until it has at least one.'**
  String get gradeBandsEmptyMessage;

  /// No description provided for @gradeBandsRule.
  ///
  /// In en, this message translates to:
  /// **'Each band covers a range of percent, both ends included, and no two bands may share a value. 81 to 90.99 and 91 to 100 sit side by side; 81 to 91 and 91 to 100 overlap.'**
  String get gradeBandsRule;

  /// No description provided for @gradeBandAdd.
  ///
  /// In en, this message translates to:
  /// **'Add grade band'**
  String get gradeBandAdd;

  /// No description provided for @gradeBandAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add grade band'**
  String get gradeBandAddTitle;

  /// No description provided for @gradeBandEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit grade band'**
  String get gradeBandEditTitle;

  /// No description provided for @gradeBandEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get gradeBandEdit;

  /// No description provided for @gradeBandDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get gradeBandDeactivate;

  /// No description provided for @gradeBandDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String gradeBandDeactivateTitle(String name);

  /// No description provided for @gradeBandDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves the list and its name and range are free again. Results already published keep their grade.'**
  String get gradeBandDeactivateMessage;

  /// No description provided for @gradeBandDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Grade band deactivated'**
  String get gradeBandDeactivated;

  /// No description provided for @gradeBandSaved.
  ///
  /// In en, this message translates to:
  /// **'Grade band saved'**
  String get gradeBandSaved;

  /// No description provided for @gradeBandRange.
  ///
  /// In en, this message translates to:
  /// **'{min}% to {max}%'**
  String gradeBandRange(String min, String max);

  /// No description provided for @gradeBandPoint.
  ///
  /// In en, this message translates to:
  /// **'Grade point {point}'**
  String gradeBandPoint(String point);

  /// No description provided for @gradeBandName.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get gradeBandName;

  /// No description provided for @gradeBandNameHelper.
  ///
  /// In en, this message translates to:
  /// **'For example A1'**
  String get gradeBandNameHelper;

  /// No description provided for @gradeBandMin.
  ///
  /// In en, this message translates to:
  /// **'Lowest percentage'**
  String get gradeBandMin;

  /// No description provided for @gradeBandRangeHelper.
  ///
  /// In en, this message translates to:
  /// **'0 to 100'**
  String get gradeBandRangeHelper;

  /// No description provided for @gradeBandMax.
  ///
  /// In en, this message translates to:
  /// **'Highest percentage'**
  String get gradeBandMax;

  /// No description provided for @gradeBandPointLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade point (optional)'**
  String get gradeBandPointLabel;

  /// No description provided for @gradeBandPointHelper.
  ///
  /// In en, this message translates to:
  /// **'0 to 10'**
  String get gradeBandPointHelper;

  /// No description provided for @gradeBandDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get gradeBandDescription;

  /// No description provided for @gradeBandDescriptionHelper.
  ///
  /// In en, this message translates to:
  /// **'For example Good'**
  String get gradeBandDescriptionHelper;

  /// No description provided for @gradeBandSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get gradeBandSave;

  /// No description provided for @errorGradeBandDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another grade band of this Institution has this name.'**
  String get errorGradeBandDuplicate;

  /// No description provided for @errorGradeBandOverlap.
  ///
  /// In en, this message translates to:
  /// **'This range shares a percentage with another grade band. Both ends of a range are in the band.'**
  String get errorGradeBandOverlap;

  /// No description provided for @errorGradeBandMinRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage from 0 to 100.'**
  String get errorGradeBandMinRange;

  /// No description provided for @errorGradeBandMaxRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage from 0 to 100, not below the lowest.'**
  String get errorGradeBandMaxRange;

  /// No description provided for @errorGradeBandPointRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a grade point from 0 to 10.'**
  String get errorGradeBandPointRange;

  /// No description provided for @errorGradeBandNotFound.
  ///
  /// In en, this message translates to:
  /// **'This grade band could not be found. It may have been deactivated.'**
  String get errorGradeBandNotFound;

  /// No description provided for @errorNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, such as 90 or 90.5.'**
  String get errorNumberInvalid;

  /// No description provided for @timeSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Period timings'**
  String get timeSlotsTitle;

  /// No description provided for @timeSlotsDetail.
  ///
  /// In en, this message translates to:
  /// **'The periods of the school day, for the current academic year'**
  String get timeSlotsDetail;

  /// No description provided for @timeSlotsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No periods yet'**
  String get timeSlotsEmptyTitle;

  /// No description provided for @timeSlotsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the periods and breaks of the school day. The class timetable is built from them.'**
  String get timeSlotsEmptyMessage;

  /// No description provided for @timeSlotAdd.
  ///
  /// In en, this message translates to:
  /// **'Add period'**
  String get timeSlotAdd;

  /// No description provided for @timeSlotAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add period'**
  String get timeSlotAddTitle;

  /// No description provided for @timeSlotEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit period'**
  String get timeSlotEditTitle;

  /// No description provided for @timeSlotEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get timeSlotEdit;

  /// No description provided for @timeSlotDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get timeSlotDeactivate;

  /// No description provided for @timeSlotDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String timeSlotDeactivateTitle(String name);

  /// No description provided for @timeSlotDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves the list and its number and times are free again. Nothing is deleted.'**
  String get timeSlotDeactivateMessage;

  /// No description provided for @timeSlotDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Period deactivated'**
  String get timeSlotDeactivated;

  /// No description provided for @timeSlotSaved.
  ///
  /// In en, this message translates to:
  /// **'Period saved'**
  String get timeSlotSaved;

  /// No description provided for @timeSlotName.
  ///
  /// In en, this message translates to:
  /// **'Period {number}'**
  String timeSlotName(int number);

  /// No description provided for @timeSlotTimes.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String timeSlotTimes(String start, String end);

  /// No description provided for @timeSlotBreakChip.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get timeSlotBreakChip;

  /// No description provided for @timeSlotNumber.
  ///
  /// In en, this message translates to:
  /// **'Period number'**
  String get timeSlotNumber;

  /// No description provided for @timeSlotNumberHelper.
  ///
  /// In en, this message translates to:
  /// **'1 to 30'**
  String get timeSlotNumberHelper;

  /// No description provided for @timeSlotLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get timeSlotLabel;

  /// No description provided for @timeSlotLabelHelper.
  ///
  /// In en, this message translates to:
  /// **'For example Lunch'**
  String get timeSlotLabelHelper;

  /// No description provided for @timeSlotStart.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get timeSlotStart;

  /// No description provided for @timeSlotEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends at'**
  String get timeSlotEnd;

  /// No description provided for @timeSlotBreak.
  ///
  /// In en, this message translates to:
  /// **'This is a break'**
  String get timeSlotBreak;

  /// No description provided for @timeSlotBreakHelper.
  ///
  /// In en, this message translates to:
  /// **'No lesson is given in a break. It cannot be changed once the period is added.'**
  String get timeSlotBreakHelper;

  /// No description provided for @timeSlotSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get timeSlotSave;

  /// No description provided for @errorTimeSlotDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another period of this year has this number.'**
  String get errorTimeSlotDuplicate;

  /// No description provided for @errorTimeSlotOverlap.
  ///
  /// In en, this message translates to:
  /// **'These times overlap another period of this year. A period may end when the next begins.'**
  String get errorTimeSlotOverlap;

  /// No description provided for @errorTimeSlotInUse.
  ///
  /// In en, this message translates to:
  /// **'A timetable entry sits in this period. Remove it from the timetable first.'**
  String get errorTimeSlotInUse;

  /// No description provided for @errorTimeSlotNotFound.
  ///
  /// In en, this message translates to:
  /// **'This period could not be found. It may have been deactivated.'**
  String get errorTimeSlotNotFound;

  /// No description provided for @timetableTitle.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get timetableTitle;

  /// No description provided for @timetableEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No timetable yet'**
  String get timetableEmptyTitle;

  /// No description provided for @timetableEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No lessons have been added to the week yet.'**
  String get timetableEmptyMessage;

  /// No description provided for @timetableDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No periods} =1{{count} period} other{{count} periods}}'**
  String timetableDayCount(int count);

  /// No description provided for @timetableDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is planned for this day.'**
  String get timetableDayEmpty;

  /// No description provided for @timetableBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get timetableBreak;

  /// No description provided for @errorTimetableNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'You can see the timetable of a section you lead or teach.'**
  String get errorTimetableNotAssigned;

  /// No description provided for @errorTimetableNotFound.
  ///
  /// In en, this message translates to:
  /// **'This timetable could not be found.'**
  String get errorTimetableNotFound;

  /// No description provided for @errorTimetableNoYear.
  ///
  /// In en, this message translates to:
  /// **'No current academic year has been set up yet, so there is no timetable to show.'**
  String get errorTimetableNoYear;

  /// No description provided for @timetableEntryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get timetableEntryAdd;

  /// No description provided for @timetableEntryAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get timetableEntryAddTitle;

  /// No description provided for @timetableEntryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get timetableEntryEditTitle;

  /// No description provided for @timetableEntryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get timetableEntryEdit;

  /// No description provided for @timetableEntryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get timetableEntryDelete;

  /// No description provided for @timetableEntryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get timetableEntryDeleteTitle;

  /// No description provided for @timetableEntryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves the timetable, and its period is free again for the section and the teacher.'**
  String get timetableEntryDeleteMessage;

  /// No description provided for @timetableEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get timetableEntryDeleted;

  /// No description provided for @timetableEntrySaved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved'**
  String get timetableEntrySaved;

  /// No description provided for @timetableEntrySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get timetableEntrySave;

  /// No description provided for @timetableEntryDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get timetableEntryDay;

  /// No description provided for @timetableEntryPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get timetableEntryPeriod;

  /// No description provided for @timetableEntryBreak.
  ///
  /// In en, this message translates to:
  /// **'This is a break'**
  String get timetableEntryBreak;

  /// No description provided for @timetableEntryBreakHelper.
  ///
  /// In en, this message translates to:
  /// **'A break has no subject or teacher.'**
  String get timetableEntryBreakHelper;

  /// No description provided for @timetableEntrySubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get timetableEntrySubject;

  /// No description provided for @timetableEntryTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get timetableEntryTeacher;

  /// No description provided for @timetableEntryNoPeriodsTitle.
  ///
  /// In en, this message translates to:
  /// **'No periods yet'**
  String get timetableEntryNoPeriodsTitle;

  /// No description provided for @timetableEntryNoPeriodsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the periods of the school day under Period timings first.'**
  String get timetableEntryNoPeriodsMessage;

  /// No description provided for @errorTimetableSlotTaken.
  ///
  /// In en, this message translates to:
  /// **'This section already has an entry in that period on that day.'**
  String get errorTimetableSlotTaken;

  /// No description provided for @errorTimetableTeacherBusy.
  ///
  /// In en, this message translates to:
  /// **'That teacher already has a lesson in that period on that day.'**
  String get errorTimetableTeacherBusy;

  /// No description provided for @errorTimetableTeacherBusyIn.
  ///
  /// In en, this message translates to:
  /// **'That teacher is already teaching {section} in that period on that day.'**
  String errorTimetableTeacherBusyIn(String section);

  /// No description provided for @errorTimetableInvalidSlot.
  ///
  /// In en, this message translates to:
  /// **'That period cannot take this entry. A break period takes only a break.'**
  String get errorTimetableInvalidSlot;

  /// No description provided for @errorTimetableSubjectNotTaught.
  ///
  /// In en, this message translates to:
  /// **'That teacher does not teach this subject. Add it to their subjects first.'**
  String get errorTimetableSubjectNotTaught;

  /// No description provided for @errorTimetableTeacherElsewhere.
  ///
  /// In en, this message translates to:
  /// **'That teacher is based at another Institution.'**
  String get errorTimetableTeacherElsewhere;

  /// No description provided for @errorTimetableTeacherBlocked.
  ///
  /// In en, this message translates to:
  /// **'That teacher\'s access is blocked.'**
  String get errorTimetableTeacherBlocked;

  /// No description provided for @errorCurrentYearRequired.
  ///
  /// In en, this message translates to:
  /// **'This Institution has no current academic year. Make one current under Academic years first.'**
  String get errorCurrentYearRequired;

  /// No description provided for @errorCurrentYearLocked.
  ///
  /// In en, this message translates to:
  /// **'The current year can\'t be deactivated. Make another year current first.'**
  String get errorCurrentYearLocked;

  /// No description provided for @subjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjectsTitle;

  /// No description provided for @subjectsDetail.
  ///
  /// In en, this message translates to:
  /// **'The subjects every Institution of the Society teaches'**
  String get subjectsDetail;

  /// No description provided for @subjectsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet'**
  String get subjectsEmptyTitle;

  /// No description provided for @subjectsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the subjects your Institutions teach. They are shared by all of them.'**
  String get subjectsEmptyMessage;

  /// No description provided for @subjectAdd.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get subjectAdd;

  /// No description provided for @subjectAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get subjectAddTitle;

  /// No description provided for @subjectEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit subject'**
  String get subjectEditTitle;

  /// No description provided for @subjectEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get subjectEdit;

  /// No description provided for @subjectDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get subjectDeactivate;

  /// No description provided for @subjectDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String subjectDeactivateTitle(String name);

  /// No description provided for @subjectDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves the list and its name and code are free again. Nothing is deleted.'**
  String get subjectDeactivateMessage;

  /// No description provided for @subjectDeactivated.
  ///
  /// In en, this message translates to:
  /// **'{name} deactivated'**
  String subjectDeactivated(String name);

  /// No description provided for @subjectSaved.
  ///
  /// In en, this message translates to:
  /// **'Subject saved'**
  String get subjectSaved;

  /// No description provided for @subjectName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get subjectName;

  /// No description provided for @subjectCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get subjectCode;

  /// No description provided for @subjectCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional, like MATH'**
  String get subjectCodeHelper;

  /// No description provided for @subjectSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get subjectSave;

  /// No description provided for @errorSubjectDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another subject has this name or code.'**
  String get errorSubjectDuplicate;

  /// No description provided for @errorSubjectNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another subject has this name.'**
  String get errorSubjectNameTaken;

  /// No description provided for @errorSubjectCodeTaken.
  ///
  /// In en, this message translates to:
  /// **'Another subject has this code.'**
  String get errorSubjectCodeTaken;

  /// No description provided for @errorSubjectNotFound.
  ///
  /// In en, this message translates to:
  /// **'This subject could not be found. It may have been deactivated.'**
  String get errorSubjectNotFound;

  /// No description provided for @classesTitle.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get classesTitle;

  /// No description provided for @classesDetail.
  ///
  /// In en, this message translates to:
  /// **'The classes of each Institution and their sections'**
  String get classesDetail;

  /// No description provided for @classesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No classes yet'**
  String get classesEmptyTitle;

  /// No description provided for @classesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the classes this Institution teaches, from the categories it offers.'**
  String get classesEmptyMessage;

  /// No description provided for @classAdd.
  ///
  /// In en, this message translates to:
  /// **'Add class'**
  String get classAdd;

  /// No description provided for @classAddSeveral.
  ///
  /// In en, this message translates to:
  /// **'Add several'**
  String get classAddSeveral;

  /// No description provided for @classAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add class'**
  String get classAddTitle;

  /// No description provided for @classEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit class'**
  String get classEditTitle;

  /// No description provided for @classEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get classEdit;

  /// No description provided for @classDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get classDeactivate;

  /// No description provided for @classDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String classDeactivateTitle(String name);

  /// No description provided for @classDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'Its sections are deactivated with it. Nothing is deleted.'**
  String get classDeactivateMessage;

  /// No description provided for @classDeactivated.
  ///
  /// In en, this message translates to:
  /// **'{name} deactivated'**
  String classDeactivated(String name);

  /// No description provided for @classSaved.
  ///
  /// In en, this message translates to:
  /// **'Class saved'**
  String get classSaved;

  /// No description provided for @classesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} class added} other{{count} classes added}}'**
  String classesAdded(int count);

  /// No description provided for @classSections.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sections} =1{{count} section} other{{count} sections}}'**
  String classSections(int count);

  /// No description provided for @classPredefined.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classPredefined;

  /// No description provided for @classStream.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get classStream;

  /// No description provided for @classStreamHelper.
  ///
  /// In en, this message translates to:
  /// **'For example PCMC'**
  String get classStreamHelper;

  /// No description provided for @classDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get classDisplayName;

  /// No description provided for @classDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Class name'**
  String get classDisplayNameHint;

  /// No description provided for @classCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get classCode;

  /// No description provided for @classCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get classCodeHelper;

  /// No description provided for @classChooseOne.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get classChooseOne;

  /// No description provided for @classSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get classSave;

  /// No description provided for @classBulkTitle.
  ///
  /// In en, this message translates to:
  /// **'Add several classes'**
  String get classBulkTitle;

  /// No description provided for @classBulkMessage.
  ///
  /// In en, this message translates to:
  /// **'Tick the classes to add. Pre-University classes have streams, so add them one at a time.'**
  String get classBulkMessage;

  /// No description provided for @classBulkAlready.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get classBulkAlready;

  /// No description provided for @classBulkNone.
  ///
  /// In en, this message translates to:
  /// **'Every class of the categories this Institution offers is already added, or needs a stream.'**
  String get classBulkNone;

  /// No description provided for @classBulkAdd.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add classes} =1{Add {count} class} other{Add {count} classes}}'**
  String classBulkAdd(int count);

  /// No description provided for @errorClassDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another class of this Institution already has this name or stream.'**
  String get errorClassDuplicate;

  /// No description provided for @errorClassNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another class of this Institution has this name.'**
  String get errorClassNameTaken;

  /// No description provided for @errorClassTaken.
  ///
  /// In en, this message translates to:
  /// **'This class is already added to this Institution.'**
  String get errorClassTaken;

  /// No description provided for @errorClassNotOffered.
  ///
  /// In en, this message translates to:
  /// **'This Institution does not offer this class\'s category. Tick the category on the Institution first.'**
  String get errorClassNotOffered;

  /// No description provided for @errorStreamNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Only Pre-University classes have a stream.'**
  String get errorStreamNotAllowed;

  /// No description provided for @errorClassHasStudents.
  ///
  /// In en, this message translates to:
  /// **'Students are placed in this class. Move them first.'**
  String get errorClassHasStudents;

  /// No description provided for @classBulkItemRefused.
  ///
  /// In en, this message translates to:
  /// **'{name}: {reason}'**
  String classBulkItemRefused(String name, String reason);

  /// No description provided for @errorClassNotFound.
  ///
  /// In en, this message translates to:
  /// **'This class could not be found. It may have been deactivated.'**
  String get errorClassNotFound;

  /// No description provided for @errorSectionNotFound.
  ///
  /// In en, this message translates to:
  /// **'This section could not be found. It may have been deactivated.'**
  String get errorSectionNotFound;

  /// No description provided for @classOpenSections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get classOpenSections;

  /// No description provided for @sectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get sectionsTitle;

  /// No description provided for @sectionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No sections yet'**
  String get sectionsEmptyTitle;

  /// No description provided for @sectionsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the sections of {name}, such as A and B.'**
  String sectionsEmptyMessage(String name);

  /// No description provided for @sectionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get sectionAdd;

  /// No description provided for @sectionAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get sectionAddTitle;

  /// No description provided for @sectionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit section'**
  String get sectionEditTitle;

  /// No description provided for @sectionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get sectionEdit;

  /// No description provided for @sectionDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get sectionDeactivate;

  /// No description provided for @sectionDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String sectionDeactivateTitle(String name);

  /// No description provided for @sectionDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'Its name can be used again. Nothing is deleted.'**
  String get sectionDeactivateMessage;

  /// No description provided for @sectionDeactivated.
  ///
  /// In en, this message translates to:
  /// **'{name} deactivated'**
  String sectionDeactivated(String name);

  /// No description provided for @sectionSaved.
  ///
  /// In en, this message translates to:
  /// **'Section saved'**
  String get sectionSaved;

  /// No description provided for @sectionCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity {count}'**
  String sectionCapacity(int count);

  /// No description provided for @sectionNoCapacity.
  ///
  /// In en, this message translates to:
  /// **'No capacity set'**
  String get sectionNoCapacity;

  /// No description provided for @sectionStudents.
  ///
  /// In en, this message translates to:
  /// **'Students {count}'**
  String sectionStudents(String count);

  /// No description provided for @sectionPredefined.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get sectionPredefined;

  /// No description provided for @sectionDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sectionDisplayName;

  /// No description provided for @sectionDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Section name'**
  String get sectionDisplayNameHint;

  /// No description provided for @sectionCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get sectionCapacityLabel;

  /// No description provided for @sectionCapacityHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional. A warning, not a limit'**
  String get sectionCapacityHelper;

  /// No description provided for @sectionCapacityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 1 to 32767.'**
  String get sectionCapacityInvalid;

  /// No description provided for @sectionChooseOne.
  ///
  /// In en, this message translates to:
  /// **'Choose a section'**
  String get sectionChooseOne;

  /// No description provided for @sectionNoneLeft.
  ///
  /// In en, this message translates to:
  /// **'Every predefined section is already added to this class.'**
  String get sectionNoneLeft;

  /// No description provided for @sectionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sectionSave;

  /// No description provided for @errorSectionDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another section of this class already has this name.'**
  String get errorSectionDuplicate;

  /// No description provided for @errorSectionNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another section of this class has this name.'**
  String get errorSectionNameTaken;

  /// No description provided for @errorSectionTaken.
  ///
  /// In en, this message translates to:
  /// **'This section is already added to this class.'**
  String get errorSectionTaken;

  /// No description provided for @errorSectionHasStudents.
  ///
  /// In en, this message translates to:
  /// **'Students are placed in this section. Move them first.'**
  String get errorSectionHasStudents;

  /// No description provided for @errorYearNotFound.
  ///
  /// In en, this message translates to:
  /// **'This academic year could not be found. It may have been deactivated.'**
  String get errorYearNotFound;

  /// No description provided for @errorInstitutionNotFound.
  ///
  /// In en, this message translates to:
  /// **'This Institution could not be found. It may have been deactivated.'**
  String get errorInstitutionNotFound;

  /// No description provided for @boardCbse.
  ///
  /// In en, this message translates to:
  /// **'CBSE'**
  String get boardCbse;

  /// No description provided for @boardIcse.
  ///
  /// In en, this message translates to:
  /// **'ICSE'**
  String get boardIcse;

  /// No description provided for @boardState.
  ///
  /// In en, this message translates to:
  /// **'State Board'**
  String get boardState;

  /// No description provided for @boardIb.
  ///
  /// In en, this message translates to:
  /// **'IB'**
  String get boardIb;

  /// No description provided for @boardIgcse.
  ///
  /// In en, this message translates to:
  /// **'IGCSE'**
  String get boardIgcse;

  /// No description provided for @boardOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get boardOther;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get errorForbidden;

  /// No description provided for @errorDueNotFound.
  ///
  /// In en, this message translates to:
  /// **'This due could not be found. It may belong to another Society.'**
  String get errorDueNotFound;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @filesAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get filesAddPhoto;

  /// No description provided for @filesChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get filesChangePhoto;

  /// No description provided for @filesRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get filesRemovePhoto;

  /// No description provided for @filesPhotoSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get filesPhotoSourceTitle;

  /// No description provided for @filesTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get filesTakePhoto;

  /// No description provided for @filesChooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get filesChooseFromGallery;

  /// No description provided for @filesUploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo'**
  String get filesUploadingPhoto;

  /// No description provided for @profilePhotoOf.
  ///
  /// In en, this message translates to:
  /// **'Photo of {name}'**
  String profilePhotoOf(String name);

  /// No description provided for @profilePhotoOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the photo full screen'**
  String get profilePhotoOpen;

  /// No description provided for @photoViewerClose.
  ///
  /// In en, this message translates to:
  /// **'Close photo'**
  String get photoViewerClose;

  /// No description provided for @errorPhotoNotUsable.
  ///
  /// In en, this message translates to:
  /// **'This photo could not be used. Choose another one.'**
  String get errorPhotoNotUsable;

  /// No description provided for @filesAddLogo.
  ///
  /// In en, this message translates to:
  /// **'Add logo'**
  String get filesAddLogo;

  /// No description provided for @filesChangeLogo.
  ///
  /// In en, this message translates to:
  /// **'Change logo'**
  String get filesChangeLogo;

  /// No description provided for @filesRemoveLogo.
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get filesRemoveLogo;

  /// No description provided for @filesUploadingLogo.
  ///
  /// In en, this message translates to:
  /// **'Uploading logo'**
  String get filesUploadingLogo;

  /// No description provided for @logoOf.
  ///
  /// In en, this message translates to:
  /// **'Logo of {name}'**
  String logoOf(String name);

  /// No description provided for @logoOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the logo full screen'**
  String get logoOpen;

  /// No description provided for @errorLogoNotUsable.
  ///
  /// In en, this message translates to:
  /// **'This picture could not be used as the logo. Choose another one.'**
  String get errorLogoNotUsable;

  /// No description provided for @homeSchoolLogo.
  ///
  /// In en, this message translates to:
  /// **'School logo'**
  String get homeSchoolLogo;

  /// No description provided for @institutionLogoHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on the home screen and beside the Institution\'s name. A square picture looks best.'**
  String get institutionLogoHint;

  /// No description provided for @errorFileEmpty.
  ///
  /// In en, this message translates to:
  /// **'This file is empty. Choose another one.'**
  String get errorFileEmpty;

  /// No description provided for @errorFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 5 MB. Choose a smaller one.'**
  String get errorFileTooLarge;

  /// No description provided for @errorFileTypeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This kind of file can\'t be used here. Choose a different one.'**
  String get errorFileTypeNotAllowed;

  /// No description provided for @errorFileCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'The file is damaged or is not what it says it is. Choose it again.'**
  String get errorFileCheckFailed;

  /// No description provided for @errorFileNotArrived.
  ///
  /// In en, this message translates to:
  /// **'The file did not arrive. Send it again.'**
  String get errorFileNotArrived;

  /// No description provided for @errorFileRefused.
  ///
  /// In en, this message translates to:
  /// **'The file could not be sent. Send it again.'**
  String get errorFileRefused;

  /// No description provided for @errorFileSchoolNotFound.
  ///
  /// In en, this message translates to:
  /// **'You can\'t add files for this school.'**
  String get errorFileSchoolNotFound;

  /// No description provided for @errorFilePickCamera.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera. Try again.'**
  String get errorFilePickCamera;

  /// No description provided for @errorFilePickGallery.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your photos. Try again.'**
  String get errorFilePickGallery;

  /// No description provided for @errorCameraRefused.
  ///
  /// In en, this message translates to:
  /// **'This app isn\'t allowed to use the camera. Allow it in Settings, then try again.'**
  String get errorCameraRefused;

  /// No description provided for @errorFilePickFiles.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your files. Try again.'**
  String get errorFilePickFiles;

  /// No description provided for @errorFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'This file is no longer there, or you can\'t open it.'**
  String get errorFileNotFound;

  /// No description provided for @errorFileNotReady.
  ///
  /// In en, this message translates to:
  /// **'This file is still being prepared. Try again in a few seconds.'**
  String get errorFileNotReady;

  /// No description provided for @errorFileLinkRefused.
  ///
  /// In en, this message translates to:
  /// **'The link to this file ran out. Try again.'**
  String get errorFileLinkRefused;

  /// No description provided for @errorFileNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This file is no longer available. Go back to see the latest.'**
  String get errorFileNoLongerAvailable;

  /// No description provided for @fileView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get fileView;

  /// No description provided for @fileDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get fileDownload;

  /// No description provided for @fileViewerClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get fileViewerClose;

  /// No description provided for @fileViewerNotShowable.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be shown here'**
  String get fileViewerNotShowable;

  /// No description provided for @fileViewerNotShowableHint.
  ///
  /// In en, this message translates to:
  /// **'Download it to open it with another app on your phone.'**
  String get fileViewerNotShowableHint;

  /// No description provided for @staffDocumentViewLabel.
  ///
  /// In en, this message translates to:
  /// **'View {title}'**
  String staffDocumentViewLabel(String title);

  /// No description provided for @staffDocumentDownloadLabel.
  ///
  /// In en, this message translates to:
  /// **'Download {title}'**
  String staffDocumentDownloadLabel(String title);

  /// No description provided for @staffTitle.
  ///
  /// In en, this message translates to:
  /// **'Teachers / Staff'**
  String get staffTitle;

  /// No description provided for @staffDetail.
  ///
  /// In en, this message translates to:
  /// **'The teachers and staff of each Institution'**
  String get staffDetail;

  /// No description provided for @staffSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name or ID'**
  String get staffSearchHint;

  /// No description provided for @staffSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get staffSearchClear;

  /// No description provided for @staffEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No staff yet'**
  String get staffEmptyTitle;

  /// No description provided for @staffEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Teachers and staff added to this Institution appear here.'**
  String get staffEmptyMessage;

  /// No description provided for @staffNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No staff match \"{query}\"'**
  String staffNoMatchTitle(String query);

  /// No description provided for @staffNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or search by Employee ID.'**
  String get staffNoMatchMessage;

  /// No description provided for @staffLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get staffLoadMore;

  /// No description provided for @staffBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get staffBlocked;

  /// No description provided for @staffDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get staffDeactivate;

  /// No description provided for @staffDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String staffDeactivateTitle(String name);

  /// No description provided for @staffDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'They can no longer sign in as staff, any Admin Access they hold is taken away, and their class and subject assignments end. Nothing is deleted.'**
  String get staffDeactivateMessage;

  /// No description provided for @staffDeactivated.
  ///
  /// In en, this message translates to:
  /// **'{name} deactivated'**
  String staffDeactivated(String name);

  /// No description provided for @errorStaffNotFound.
  ///
  /// In en, this message translates to:
  /// **'This staff member could not be found. They may have been deactivated.'**
  String get errorStaffNotFound;

  /// No description provided for @errorCannotActOnSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do this to your own record.'**
  String get errorCannotActOnSelf;

  /// No description provided for @staffProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher profile'**
  String get staffProfileTitle;

  /// No description provided for @staffOwnTitle.
  ///
  /// In en, this message translates to:
  /// **'My details'**
  String get staffOwnTitle;

  /// No description provided for @staffOwnDetail.
  ///
  /// In en, this message translates to:
  /// **'Your staff record and documents'**
  String get staffOwnDetail;

  /// No description provided for @personFormContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get personFormContact;

  /// No description provided for @staffSectionEmployment.
  ///
  /// In en, this message translates to:
  /// **'Employment'**
  String get staffSectionEmployment;

  /// No description provided for @staffSectionEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get staffSectionEducation;

  /// No description provided for @staffSectionEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts'**
  String get staffSectionEmergency;

  /// No description provided for @staffEmployeeId.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get staffEmployeeId;

  /// No description provided for @staffDesignation.
  ///
  /// In en, this message translates to:
  /// **'Designation'**
  String get staffDesignation;

  /// No description provided for @staffCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get staffCategory;

  /// No description provided for @personGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get personGender;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @personDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get personDateOfBirth;

  /// No description provided for @personBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get personBloodGroup;

  /// No description provided for @personNationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get personNationality;

  /// No description provided for @personMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get personMobile;

  /// No description provided for @personAlternateNumber.
  ///
  /// In en, this message translates to:
  /// **'Alternate number'**
  String get personAlternateNumber;

  /// No description provided for @staffAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get staffAddress;

  /// No description provided for @staffJoiningDate.
  ///
  /// In en, this message translates to:
  /// **'Joining date'**
  String get staffJoiningDate;

  /// No description provided for @staffResignationDate.
  ///
  /// In en, this message translates to:
  /// **'Resignation date'**
  String get staffResignationDate;

  /// No description provided for @staffEmploymentType.
  ///
  /// In en, this message translates to:
  /// **'Employment type'**
  String get staffEmploymentType;

  /// No description provided for @employmentFullTime.
  ///
  /// In en, this message translates to:
  /// **'Full time'**
  String get employmentFullTime;

  /// No description provided for @employmentPartTime.
  ///
  /// In en, this message translates to:
  /// **'Part time'**
  String get employmentPartTime;

  /// No description provided for @employmentVisiting.
  ///
  /// In en, this message translates to:
  /// **'Visiting'**
  String get employmentVisiting;

  /// No description provided for @employmentContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get employmentContract;

  /// No description provided for @staffPrimaryContact.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get staffPrimaryContact;

  /// No description provided for @staffContactRelation.
  ///
  /// In en, this message translates to:
  /// **'{name} ({relation})'**
  String staffContactRelation(String name, String relation);

  /// No description provided for @staffAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add staff'**
  String get staffAddTitle;

  /// No description provided for @staffEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit staff'**
  String get staffEditTitle;

  /// No description provided for @formSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get formSave;

  /// No description provided for @staffSaved.
  ///
  /// In en, this message translates to:
  /// **'Staff saved'**
  String get staffSaved;

  /// No description provided for @personFormPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get personFormPhoto;

  /// No description provided for @personPhotoKept.
  ///
  /// In en, this message translates to:
  /// **'A photo is saved. Choose another to replace it.'**
  String get personPhotoKept;

  /// No description provided for @staffPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff photo'**
  String get staffPhotoLabel;

  /// No description provided for @personFormPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personFormPersonal;

  /// No description provided for @personFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get personFirstName;

  /// No description provided for @personLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get personLastName;

  /// No description provided for @staffEmailAddHelper.
  ///
  /// In en, this message translates to:
  /// **'They sign in with a code sent to this email.'**
  String get staffEmailAddHelper;

  /// No description provided for @staffEmailEditHelper.
  ///
  /// In en, this message translates to:
  /// **'The login email can\'t be changed here.'**
  String get staffEmailEditHelper;

  /// No description provided for @personFormAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get personFormAddress;

  /// No description provided for @staffFormEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get staffFormEducation;

  /// No description provided for @staffFormEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts'**
  String get staffFormEmergency;

  /// No description provided for @choiceNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get choiceNone;

  /// No description provided for @masterEntryKept.
  ///
  /// In en, this message translates to:
  /// **'No longer offered (kept)'**
  String get masterEntryKept;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseDate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear {label}'**
  String clearDate(String label);

  /// No description provided for @staffEducationRow.
  ///
  /// In en, this message translates to:
  /// **'Education {number}'**
  String staffEducationRow(int number);

  /// No description provided for @staffEducationDegree.
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get staffEducationDegree;

  /// No description provided for @staffEducationQualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get staffEducationQualification;

  /// No description provided for @staffEducationSpecialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get staffEducationSpecialization;

  /// No description provided for @staffEducationSchool.
  ///
  /// In en, this message translates to:
  /// **'School or college'**
  String get staffEducationSchool;

  /// No description provided for @staffEducationYear.
  ///
  /// In en, this message translates to:
  /// **'Year of passing'**
  String get staffEducationYear;

  /// No description provided for @staffAddEducation.
  ///
  /// In en, this message translates to:
  /// **'Add education'**
  String get staffAddEducation;

  /// No description provided for @staffRemoveEducation.
  ///
  /// In en, this message translates to:
  /// **'Remove education {number}'**
  String staffRemoveEducation(int number);

  /// No description provided for @staffContactRow.
  ///
  /// In en, this message translates to:
  /// **'Contact {number}'**
  String staffContactRow(int number);

  /// No description provided for @staffContactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get staffContactName;

  /// No description provided for @staffContactRelationLabel.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get staffContactRelationLabel;

  /// No description provided for @staffAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add emergency contact'**
  String get staffAddContact;

  /// No description provided for @staffRemoveContact.
  ///
  /// In en, this message translates to:
  /// **'Remove contact {number}'**
  String staffRemoveContact(int number);

  /// No description provided for @personUploadingWait.
  ///
  /// In en, this message translates to:
  /// **'Wait for the photo to finish sending.'**
  String get personUploadingWait;

  /// No description provided for @staffTabPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get staffTabPersonal;

  /// No description provided for @staffTabAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get staffTabAccess;

  /// No description provided for @staffTabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get staffTabSettings;

  /// No description provided for @staffAccessSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects they can teach'**
  String get staffAccessSubjects;

  /// No description provided for @staffAccessSubjectsHelper.
  ///
  /// In en, this message translates to:
  /// **'Only these can be assigned to them in a section.'**
  String get staffAccessSubjectsHelper;

  /// No description provided for @staffAccessSubjectsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet. Add them under School setup, Subjects.'**
  String get staffAccessSubjectsEmpty;

  /// No description provided for @staffAccessInstitutions.
  ///
  /// In en, this message translates to:
  /// **'Other Institutions'**
  String get staffAccessInstitutions;

  /// No description provided for @staffAccessInstitutionsHelper.
  ///
  /// In en, this message translates to:
  /// **'They can see these Institutions besides their own. They only view there.'**
  String get staffAccessInstitutionsHelper;

  /// No description provided for @staffAccessInstitutionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is no other Institution in this Society.'**
  String get staffAccessInstitutionsEmpty;

  /// No description provided for @staffAccessSaveSubjects.
  ///
  /// In en, this message translates to:
  /// **'Save subjects'**
  String get staffAccessSaveSubjects;

  /// No description provided for @staffAccessSaveInstitutions.
  ///
  /// In en, this message translates to:
  /// **'Save Institutions'**
  String get staffAccessSaveInstitutions;

  /// No description provided for @staffAccessSaved.
  ///
  /// In en, this message translates to:
  /// **'Access saved'**
  String get staffAccessSaved;

  /// No description provided for @staffSettingsAccess.
  ///
  /// In en, this message translates to:
  /// **'Access to the app'**
  String get staffSettingsAccess;

  /// No description provided for @staffSettingsActive.
  ///
  /// In en, this message translates to:
  /// **'They can use the app as staff.'**
  String get staffSettingsActive;

  /// No description provided for @staffSettingsBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'They are blocked. They cannot use the app as staff or Admin of this Society.'**
  String get staffSettingsBlockedMessage;

  /// No description provided for @staffBlockAction.
  ///
  /// In en, this message translates to:
  /// **'Block access'**
  String get staffBlockAction;

  /// No description provided for @staffUnblockAction.
  ///
  /// In en, this message translates to:
  /// **'Unblock access'**
  String get staffUnblockAction;

  /// No description provided for @staffBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String staffBlockTitle(String name);

  /// No description provided for @staffBlockMessage.
  ///
  /// In en, this message translates to:
  /// **'They are signed out at once and cannot use the app as staff or Admin of this Society until you unblock them. Their record is kept.'**
  String get staffBlockMessage;

  /// No description provided for @staffUnblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}?'**
  String staffUnblockTitle(String name);

  /// No description provided for @staffUnblockMessage.
  ///
  /// In en, this message translates to:
  /// **'They can use the app as staff again.'**
  String get staffUnblockMessage;

  /// No description provided for @staffBlockDone.
  ///
  /// In en, this message translates to:
  /// **'{name} blocked'**
  String staffBlockDone(String name);

  /// No description provided for @staffUnblockDone.
  ///
  /// In en, this message translates to:
  /// **'{name} unblocked'**
  String staffUnblockDone(String name);

  /// No description provided for @errorStaffAccessState.
  ///
  /// In en, this message translates to:
  /// **'Their access is already as you asked. The screen is up to date now.'**
  String get errorStaffAccessState;

  /// No description provided for @errorStaffBlockForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the Society Owner can change the access of an Institution Admin.'**
  String get errorStaffBlockForbidden;

  /// No description provided for @errorSubjectAssigned.
  ///
  /// In en, this message translates to:
  /// **'They are assigned to teach one of the subjects you removed. End that assignment first.'**
  String get errorSubjectAssigned;

  /// No description provided for @errorAdminAccessHeld.
  ///
  /// In en, this message translates to:
  /// **'They are an Institution Admin at one of the Institutions you removed. Take that Admin Access away first.'**
  String get errorAdminAccessHeld;

  /// No description provided for @errorEmployeeIdTaken.
  ///
  /// In en, this message translates to:
  /// **'Another staff member of this Institution has this Employee ID.'**
  String get errorEmployeeIdTaken;

  /// No description provided for @errorStaffDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This person already has a staff record in this Society.'**
  String get errorStaffDuplicate;

  /// No description provided for @staffAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin access'**
  String get staffAdminTitle;

  /// No description provided for @staffAdminHelper.
  ///
  /// In en, this message translates to:
  /// **'An Admin runs an Institution: its school setup, staff and students. They are told by email when it is given.'**
  String get staffAdminHelper;

  /// No description provided for @staffAdminEmpty.
  ///
  /// In en, this message translates to:
  /// **'They are not at an Institution that can be given Admin access.'**
  String get staffAdminEmpty;

  /// No description provided for @staffAdminIs.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get staffAdminIs;

  /// No description provided for @staffAdminIsNot.
  ///
  /// In en, this message translates to:
  /// **'Not an Admin here.'**
  String get staffAdminIsNot;

  /// No description provided for @staffAdminGrantAction.
  ///
  /// In en, this message translates to:
  /// **'Make Admin'**
  String get staffAdminGrantAction;

  /// No description provided for @staffAdminRevokeAction.
  ///
  /// In en, this message translates to:
  /// **'Take away Admin access'**
  String get staffAdminRevokeAction;

  /// No description provided for @staffAdminGrantTitle.
  ///
  /// In en, this message translates to:
  /// **'Make {name} an Admin of {institution}?'**
  String staffAdminGrantTitle(String name, String institution);

  /// No description provided for @staffAdminGrantMessage.
  ///
  /// In en, this message translates to:
  /// **'They can run this Institution. They are told by email.'**
  String get staffAdminGrantMessage;

  /// No description provided for @staffAdminRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Take away Admin access of {name} to {institution}?'**
  String staffAdminRevokeTitle(String name, String institution);

  /// No description provided for @staffAdminRevokeMessage.
  ///
  /// In en, this message translates to:
  /// **'They are signed out as Admin of this Society at once. Their staff access stays.'**
  String get staffAdminRevokeMessage;

  /// No description provided for @staffAdminGranted.
  ///
  /// In en, this message translates to:
  /// **'{name} is now an Admin of {institution}'**
  String staffAdminGranted(String name, String institution);

  /// No description provided for @staffAdminRevoked.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer an Admin of {institution}'**
  String staffAdminRevoked(String name, String institution);

  /// No description provided for @errorAdminAlready.
  ///
  /// In en, this message translates to:
  /// **'They are already an Admin of this Institution. The screen is up to date now.'**
  String get errorAdminAlready;

  /// No description provided for @errorAdminStaffBlocked.
  ///
  /// In en, this message translates to:
  /// **'They are blocked. Unblock them under Settings before giving Admin access.'**
  String get errorAdminStaffBlocked;

  /// No description provided for @errorAdminNotAtInstitution.
  ///
  /// In en, this message translates to:
  /// **'They are not at this Institution. Add it under Other Institutions and save first.'**
  String get errorAdminNotAtInstitution;

  /// No description provided for @errorAdminNotHeld.
  ///
  /// In en, this message translates to:
  /// **'They no longer hold Admin access here. The screen is up to date now.'**
  String get errorAdminNotHeld;

  /// No description provided for @errorAdminAccountState.
  ///
  /// In en, this message translates to:
  /// **'Their account cannot hold this role right now.'**
  String get errorAdminAccountState;

  /// No description provided for @staffClassTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Class teacher'**
  String get staffClassTeacherTitle;

  /// No description provided for @staffClassTeacherHelper.
  ///
  /// In en, this message translates to:
  /// **'The section they lead in an academic year. A section has one class teacher, and a teacher leads one section.'**
  String get staffClassTeacherHelper;

  /// No description provided for @staffClassTeacherYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get staffClassTeacherYear;

  /// No description provided for @staffClassTeacherSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get staffClassTeacherSection;

  /// No description provided for @staffClassTeacherNone.
  ///
  /// In en, this message translates to:
  /// **'No section'**
  String get staffClassTeacherNone;

  /// No description provided for @staffClassTeacherNoYears.
  ///
  /// In en, this message translates to:
  /// **'Add an academic year under School setup first.'**
  String get staffClassTeacherNoYears;

  /// No description provided for @staffClassTeacherSave.
  ///
  /// In en, this message translates to:
  /// **'Save class teacher'**
  String get staffClassTeacherSave;

  /// No description provided for @staffClassTeacherSaved.
  ///
  /// In en, this message translates to:
  /// **'Class teacher saved'**
  String get staffClassTeacherSaved;

  /// No description provided for @errorClassTeacherTaken.
  ///
  /// In en, this message translates to:
  /// **'Another teacher is already the class teacher of this section for this year.'**
  String get errorClassTeacherTaken;

  /// No description provided for @errorClassTeacherNotFound.
  ///
  /// In en, this message translates to:
  /// **'The staff member, the year or the section could not be found. It may have been deactivated.'**
  String get errorClassTeacherNotFound;

  /// No description provided for @errorStaffBlocked.
  ///
  /// In en, this message translates to:
  /// **'They are blocked. Unblock them under Settings first.'**
  String get errorStaffBlocked;

  /// No description provided for @staffTeachingTitle.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get staffTeachingTitle;

  /// No description provided for @staffTeachingHelper.
  ///
  /// In en, this message translates to:
  /// **'The subjects they teach in each section of an academic year. Only a subject on their list above can be given to them.'**
  String get staffTeachingHelper;

  /// No description provided for @staffTeachingYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get staffTeachingYear;

  /// No description provided for @staffTeachingNoYears.
  ///
  /// In en, this message translates to:
  /// **'Add an academic year under School setup first.'**
  String get staffTeachingNoYears;

  /// No description provided for @staffTeachingNone.
  ///
  /// In en, this message translates to:
  /// **'They do not teach in any section this year.'**
  String get staffTeachingNone;

  /// No description provided for @staffTeachingNoSubjects.
  ///
  /// In en, this message translates to:
  /// **'Add subjects to their list above and save, then give them a section.'**
  String get staffTeachingNoSubjects;

  /// No description provided for @staffTeachingNoSections.
  ///
  /// In en, this message translates to:
  /// **'Add a class with a section under School setup first.'**
  String get staffTeachingNoSections;

  /// No description provided for @staffTeachingChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get staffTeachingChoose;

  /// No description provided for @staffTeachingSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get staffTeachingSection;

  /// No description provided for @staffTeachingSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get staffTeachingSubject;

  /// No description provided for @staffTeachingAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get staffTeachingAssign;

  /// No description provided for @staffTeachingEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get staffTeachingEnd;

  /// No description provided for @staffTeachingEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End {subject} in {section}?'**
  String staffTeachingEndTitle(String subject, String section);

  /// No description provided for @staffTeachingEndMessage.
  ///
  /// In en, this message translates to:
  /// **'They stop teaching it. The record stays as history.'**
  String get staffTeachingEndMessage;

  /// No description provided for @staffTeachingEndAction.
  ///
  /// In en, this message translates to:
  /// **'End assignment'**
  String get staffTeachingEndAction;

  /// No description provided for @staffTeachingAssigned.
  ///
  /// In en, this message translates to:
  /// **'{subject} in {section} assigned'**
  String staffTeachingAssigned(String subject, String section);

  /// No description provided for @staffTeachingEnded.
  ///
  /// In en, this message translates to:
  /// **'{subject} in {section} ended'**
  String staffTeachingEnded(String subject, String section);

  /// No description provided for @errorTeachingDuplicate.
  ///
  /// In en, this message translates to:
  /// **'They already teach this subject in this section this year.'**
  String get errorTeachingDuplicate;

  /// No description provided for @errorSubjectNotTaught.
  ///
  /// In en, this message translates to:
  /// **'This subject is not on their list. Add it to their subjects and save first.'**
  String get errorSubjectNotTaught;

  /// No description provided for @errorTeachingNotFound.
  ///
  /// In en, this message translates to:
  /// **'The assignment, the section or the subject could not be found. It may have been ended or deactivated.'**
  String get errorTeachingNotFound;

  /// No description provided for @identityTitle.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get identityTitle;

  /// No description provided for @aadhaar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number'**
  String get aadhaar;

  /// No description provided for @aadhaarNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get aadhaarNotSet;

  /// No description provided for @aadhaarShow.
  ///
  /// In en, this message translates to:
  /// **'Show full number'**
  String get aadhaarShow;

  /// No description provided for @aadhaarSet.
  ///
  /// In en, this message translates to:
  /// **'Set number'**
  String get aadhaarSet;

  /// No description provided for @aadhaarChange.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get aadhaarChange;

  /// No description provided for @aadhaarClear.
  ///
  /// In en, this message translates to:
  /// **'Clear number'**
  String get aadhaarClear;

  /// No description provided for @aadhaarSetHelper.
  ///
  /// In en, this message translates to:
  /// **'Twelve digits, the first one from 2 to 9. It is kept sealed and shown masked.'**
  String get aadhaarSetHelper;

  /// No description provided for @aadhaarInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the twelve digits.'**
  String get aadhaarInvalid;

  /// No description provided for @aadhaarSave.
  ///
  /// In en, this message translates to:
  /// **'Save number'**
  String get aadhaarSave;

  /// No description provided for @aadhaarSaved.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number saved'**
  String get aadhaarSaved;

  /// No description provided for @aadhaarSavedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number saved. Another Institution of the Society holds this number too.'**
  String get aadhaarSavedElsewhere;

  /// No description provided for @aadhaarCleared.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number cleared'**
  String get aadhaarCleared;

  /// No description provided for @aadhaarClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the Aadhaar number of {name}?'**
  String aadhaarClearTitle(String name);

  /// No description provided for @aadhaarClearMessage.
  ///
  /// In en, this message translates to:
  /// **'The number is removed. You can set it again later.'**
  String get aadhaarClearMessage;

  /// No description provided for @aadhaarRevealTitle.
  ///
  /// In en, this message translates to:
  /// **'Show Aadhaar number'**
  String get aadhaarRevealTitle;

  /// No description provided for @aadhaarReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (at least 10 characters)'**
  String get aadhaarReason;

  /// No description provided for @aadhaarReasonHelper.
  ///
  /// In en, this message translates to:
  /// **'It is kept in the audit log with your name.'**
  String get aadhaarReasonHelper;

  /// No description provided for @aadhaarReasonShort.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters.'**
  String get aadhaarReasonShort;

  /// No description provided for @aadhaarRevealAction.
  ///
  /// In en, this message translates to:
  /// **'Show number'**
  String get aadhaarRevealAction;

  /// No description provided for @aadhaarRevealed.
  ///
  /// In en, this message translates to:
  /// **'This is hidden again when you close it.'**
  String get aadhaarRevealed;

  /// No description provided for @aadhaarDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get aadhaarDone;

  /// No description provided for @errorAadhaarInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid Aadhaar number. Check the twelve digits.'**
  String get errorAadhaarInvalid;

  /// No description provided for @errorAadhaarExists.
  ///
  /// In en, this message translates to:
  /// **'This Aadhaar number is already recorded for someone in this Society.'**
  String get errorAadhaarExists;

  /// No description provided for @errorAadhaarNotSet.
  ///
  /// In en, this message translates to:
  /// **'No Aadhaar number is set for them.'**
  String get errorAadhaarNotSet;

  /// No description provided for @errorRevealLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached today\'s limit of ten reveals. Try again tomorrow.'**
  String get errorRevealLimit;

  /// No description provided for @errorRoleConflict.
  ///
  /// In en, this message translates to:
  /// **'This email belongs to a platform account, which can\'t also be staff.'**
  String get errorRoleConflict;

  /// No description provided for @filesChooseDocument.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get filesChooseDocument;

  /// No description provided for @filesChooseCsv.
  ///
  /// In en, this message translates to:
  /// **'Choose CSV file'**
  String get filesChooseCsv;

  /// No description provided for @filesChangeDocument.
  ///
  /// In en, this message translates to:
  /// **'Change file'**
  String get filesChangeDocument;

  /// No description provided for @filesRemoveDocument.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get filesRemoveDocument;

  /// No description provided for @filesUploadingDocument.
  ///
  /// In en, this message translates to:
  /// **'Uploading file'**
  String get filesUploadingDocument;

  /// No description provided for @filesDocumentHint.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG, PNG or WebP, up to 5 MB.'**
  String get filesDocumentHint;

  /// No description provided for @filesCsvHint.
  ///
  /// In en, this message translates to:
  /// **'A CSV file, up to 5 MB.'**
  String get filesCsvHint;

  /// No description provided for @staffTabDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get staffTabDocuments;

  /// No description provided for @staffDocumentsHelper.
  ///
  /// In en, this message translates to:
  /// **'Appointment letters, certificates and other files kept with this record.'**
  String get staffDocumentsHelper;

  /// No description provided for @staffDocumentsNone.
  ///
  /// In en, this message translates to:
  /// **'No documents yet.'**
  String get staffDocumentsNone;

  /// No description provided for @staffDocumentAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a document'**
  String get staffDocumentAddTitle;

  /// No description provided for @staffDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get staffDocumentTitle;

  /// No description provided for @staffDocumentAttach.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get staffDocumentAttach;

  /// No description provided for @staffDocumentAdded.
  ///
  /// In en, this message translates to:
  /// **'{title} added'**
  String staffDocumentAdded(String title);

  /// No description provided for @filesNameAndSize.
  ///
  /// In en, this message translates to:
  /// **'{name} · {size}'**
  String filesNameAndSize(String name, String size);

  /// No description provided for @staffDocumentOn.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String staffDocumentOn(String date);

  /// No description provided for @staffDocumentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get staffDocumentRemove;

  /// No description provided for @staffDocumentRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {title}?'**
  String staffDocumentRemoveTitle(String title);

  /// No description provided for @staffDocumentRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves this record now. The file itself is deleted after 30 days.'**
  String get staffDocumentRemoveMessage;

  /// No description provided for @staffDocumentRemoved.
  ///
  /// In en, this message translates to:
  /// **'{title} removed'**
  String staffDocumentRemoved(String title);

  /// No description provided for @errorDocumentDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This file is attached already.'**
  String get errorDocumentDuplicate;

  /// No description provided for @errorDocumentInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be attached. Remove it and choose it again.'**
  String get errorDocumentInvalid;

  /// No description provided for @errorDocumentNotFound.
  ///
  /// In en, this message translates to:
  /// **'The document, the file or the staff member could not be found. It may have been removed.'**
  String get errorDocumentNotFound;

  /// No description provided for @errorDocumentOpen.
  ///
  /// In en, this message translates to:
  /// **'This phone could not open the file.'**
  String get errorDocumentOpen;

  /// No description provided for @classroomTitle.
  ///
  /// In en, this message translates to:
  /// **'My students'**
  String get classroomTitle;

  /// No description provided for @classroomDetail.
  ///
  /// In en, this message translates to:
  /// **'The students of the sections you lead or teach'**
  String get classroomDetail;

  /// No description provided for @classroomSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name or roll'**
  String get classroomSearchHint;

  /// No description provided for @classroomEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No students in your sections yet'**
  String get classroomEmptyTitle;

  /// No description provided for @classroomEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Students of the sections you lead or teach this year appear here.'**
  String get classroomEmptyMessage;

  /// No description provided for @classroomNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or search by roll number.'**
  String get classroomNoMatchMessage;

  /// No description provided for @studentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get studentsTitle;

  /// No description provided for @studentsDetail.
  ///
  /// In en, this message translates to:
  /// **'The students of each Institution'**
  String get studentsDetail;

  /// No description provided for @studentsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name or ID'**
  String get studentsSearchHint;

  /// No description provided for @studentsSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get studentsSearchClear;

  /// No description provided for @studentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No students yet'**
  String get studentsEmptyTitle;

  /// No description provided for @studentsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Students added to this Institution appear here.'**
  String get studentsEmptyMessage;

  /// No description provided for @studentsNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No students match \"{query}\"'**
  String studentsNoMatchTitle(String query);

  /// No description provided for @studentsNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or search by Admission ID or roll number.'**
  String get studentsNoMatchMessage;

  /// No description provided for @studentsNoFilterMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No students in this selection'**
  String get studentsNoFilterMatchTitle;

  /// No description provided for @studentsNoFilterMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another year, class or section, or clear the filters.'**
  String get studentsNoFilterMatchMessage;

  /// No description provided for @studentsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get studentsLoadMore;

  /// No description provided for @studentsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get studentsBlocked;

  /// No description provided for @studentsRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll {roll}'**
  String studentsRoll(String roll);

  /// No description provided for @studentsAdmissionId.
  ///
  /// In en, this message translates to:
  /// **'ID {id}'**
  String studentsAdmissionId(String id);

  /// No description provided for @studentsFilterYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get studentsFilterYear;

  /// No description provided for @studentsFilterClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get studentsFilterClass;

  /// No description provided for @studentsFilterSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get studentsFilterSection;

  /// No description provided for @studentsFilterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get studentsFilterAny;

  /// No description provided for @studentsFiltersClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get studentsFiltersClear;

  /// No description provided for @studentsFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Opens choices'**
  String get studentsFilterHint;

  /// No description provided for @studentsDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get studentsDeactivate;

  /// No description provided for @studentsDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String studentsDeactivateTitle(String name);

  /// No description provided for @studentsDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'Their guardians lose access to this child, and their class placement ends today. Nothing is deleted. Why are you deactivating?'**
  String get studentsDeactivateMessage;

  /// No description provided for @studentsReasonLeft.
  ///
  /// In en, this message translates to:
  /// **'Left the Institution'**
  String get studentsReasonLeft;

  /// No description provided for @studentsReasonMistake.
  ///
  /// In en, this message translates to:
  /// **'Added by mistake'**
  String get studentsReasonMistake;

  /// No description provided for @studentsReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Another reason'**
  String get studentsReasonOther;

  /// No description provided for @studentsDeactivated.
  ///
  /// In en, this message translates to:
  /// **'{name} deactivated'**
  String studentsDeactivated(String name);

  /// No description provided for @errorStudentNotFound.
  ///
  /// In en, this message translates to:
  /// **'This student could not be found. They may have been deactivated.'**
  String get errorStudentNotFound;

  /// No description provided for @errorStudentProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'This student could not be found.'**
  String get errorStudentProfileNotFound;

  /// No description provided for @studentsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add student'**
  String get studentsAddTitle;

  /// No description provided for @studentConvertTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert to student'**
  String get studentConvertTitle;

  /// No description provided for @studentFromEnquiryNote.
  ///
  /// In en, this message translates to:
  /// **'Filled in from the enquiry. Check the details, add the parents\' numbers that are missing, and choose the section and roll number.'**
  String get studentFromEnquiryNote;

  /// No description provided for @studentPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Student photo'**
  String get studentPhotoLabel;

  /// No description provided for @studentFormAdmission.
  ///
  /// In en, this message translates to:
  /// **'Admission'**
  String get studentFormAdmission;

  /// No description provided for @studentAdmissionNo.
  ///
  /// In en, this message translates to:
  /// **'Admission ID'**
  String get studentAdmissionNo;

  /// No description provided for @studentAdmissionDate.
  ///
  /// In en, this message translates to:
  /// **'Admission date'**
  String get studentAdmissionDate;

  /// No description provided for @studentAdmissionDateHelper.
  ///
  /// In en, this message translates to:
  /// **'The day the class placement starts. Today when left empty.'**
  String get studentAdmissionDateHelper;

  /// No description provided for @studentContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Student\'s email'**
  String get studentContactEmail;

  /// No description provided for @studentContactEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'Not a login. Guardians sign in with their own email.'**
  String get studentContactEmailHelper;

  /// No description provided for @studentFormPlacement.
  ///
  /// In en, this message translates to:
  /// **'Class and section'**
  String get studentFormPlacement;

  /// No description provided for @studentYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get studentYear;

  /// No description provided for @studentClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get studentClass;

  /// No description provided for @studentSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get studentSection;

  /// No description provided for @studentRollNumber.
  ///
  /// In en, this message translates to:
  /// **'Roll number'**
  String get studentRollNumber;

  /// No description provided for @studentFormGuardians.
  ///
  /// In en, this message translates to:
  /// **'Parents and guardians'**
  String get studentFormGuardians;

  /// No description provided for @studentFormGuardiansHelper.
  ///
  /// In en, this message translates to:
  /// **'Add one to five. Exactly one is the primary guardian.'**
  String get studentFormGuardiansHelper;

  /// No description provided for @studentGuardianRow.
  ///
  /// In en, this message translates to:
  /// **'Guardian {number}'**
  String studentGuardianRow(int number);

  /// No description provided for @studentRemoveGuardian.
  ///
  /// In en, this message translates to:
  /// **'Remove guardian {number}'**
  String studentRemoveGuardian(int number);

  /// No description provided for @studentGuardianRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get studentGuardianRelation;

  /// No description provided for @relationFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relationFather;

  /// No description provided for @relationMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relationMother;

  /// No description provided for @relationGuardian.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get relationGuardian;

  /// No description provided for @relationGrandparent.
  ///
  /// In en, this message translates to:
  /// **'Grandparent'**
  String get relationGrandparent;

  /// No description provided for @relationSibling.
  ///
  /// In en, this message translates to:
  /// **'Sibling'**
  String get relationSibling;

  /// No description provided for @relationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get relationOther;

  /// No description provided for @studentGuardianEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get studentGuardianEmail;

  /// No description provided for @studentGuardianEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'Their login. A parent who already has an account is linked by this email.'**
  String get studentGuardianEmailHelper;

  /// No description provided for @studentGuardianOccupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get studentGuardianOccupation;

  /// No description provided for @studentGuardianPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary guardian'**
  String get studentGuardianPrimary;

  /// No description provided for @studentGuardianEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get studentGuardianEmergency;

  /// No description provided for @studentAddGuardian.
  ///
  /// In en, this message translates to:
  /// **'Add guardian'**
  String get studentAddGuardian;

  /// No description provided for @guardianEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit guardian'**
  String get guardianEditTitle;

  /// No description provided for @guardianEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get guardianEdit;

  /// No description provided for @guardianRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get guardianRemove;

  /// No description provided for @guardianNoLogin.
  ///
  /// In en, this message translates to:
  /// **'No email yet, so they cannot sign in to the app.'**
  String get guardianNoLogin;

  /// No description provided for @guardianKeepPrimary.
  ///
  /// In en, this message translates to:
  /// **'To remove the primary guardian, first make another guardian the primary.'**
  String get guardianKeepPrimary;

  /// No description provided for @guardianRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String guardianRemoveTitle(String name);

  /// No description provided for @guardianRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'They will no longer be a guardian of this student, and will lose access to them in the app.'**
  String get guardianRemoveMessage;

  /// No description provided for @guardianRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String guardianRemoved(String name);

  /// No description provided for @guardianAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String guardianAdded(String name);

  /// No description provided for @guardianLoginChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change their login email?'**
  String get guardianLoginChangeTitle;

  /// No description provided for @guardianLoginChangeMessage.
  ///
  /// In en, this message translates to:
  /// **'From now on {email} is their sign-in for this student. The old address no longer is, and is told by email.'**
  String guardianLoginChangeMessage(String email);

  /// No description provided for @guardianLoginChangeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get guardianLoginChangeConfirm;

  /// No description provided for @guardianLoginRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove their login?'**
  String get guardianLoginRemoveTitle;

  /// No description provided for @guardianLoginRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'They will no longer be able to sign in for this student. Their address is told by email.'**
  String get guardianLoginRemoveMessage;

  /// No description provided for @guardianLoginRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove login'**
  String get guardianLoginRemoveConfirm;

  /// No description provided for @errorGuardianAlready.
  ///
  /// In en, this message translates to:
  /// **'This person is already a guardian of this student.'**
  String get errorGuardianAlready;

  /// No description provided for @errorGuardianLimit.
  ///
  /// In en, this message translates to:
  /// **'A student can have at most five guardians.'**
  String get errorGuardianLimit;

  /// No description provided for @errorGuardianIsPrimary.
  ///
  /// In en, this message translates to:
  /// **'This is the primary guardian. Make another guardian the primary first.'**
  String get errorGuardianIsPrimary;

  /// No description provided for @errorGuardianLast.
  ///
  /// In en, this message translates to:
  /// **'A student must keep at least one guardian.'**
  String get errorGuardianLast;

  /// No description provided for @errorGuardianBlocked.
  ///
  /// In en, this message translates to:
  /// **'This email belongs to a blocked account, so it can\'t be a parent\'s login.'**
  String get errorGuardianBlocked;

  /// No description provided for @errorGuardianInactive.
  ///
  /// In en, this message translates to:
  /// **'This email belongs to an inactive account, so it can\'t be a parent\'s login.'**
  String get errorGuardianInactive;

  /// No description provided for @errorGuardianEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email was taken a moment ago. Try again.'**
  String get errorGuardianEmailInUse;

  /// No description provided for @errorGuardianNotFound.
  ///
  /// In en, this message translates to:
  /// **'This guardian or student is no longer available.'**
  String get errorGuardianNotFound;

  /// No description provided for @studentFormIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get studentFormIdentity;

  /// No description provided for @studentAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number'**
  String get studentAadhaar;

  /// No description provided for @studentAadhaarHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional. Twelve digits, kept encrypted.'**
  String get studentAadhaarHelper;

  /// No description provided for @studentBirthCertificate.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate number'**
  String get studentBirthCertificate;

  /// No description provided for @studentCertificateSet.
  ///
  /// In en, this message translates to:
  /// **'Set number'**
  String get studentCertificateSet;

  /// No description provided for @studentCertificateChange.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get studentCertificateChange;

  /// No description provided for @studentCertificateClear.
  ///
  /// In en, this message translates to:
  /// **'Clear number'**
  String get studentCertificateClear;

  /// No description provided for @studentCertificateRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the number as it is written on the certificate.'**
  String get studentCertificateRequired;

  /// No description provided for @studentCertificateSaved.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate number saved'**
  String get studentCertificateSaved;

  /// No description provided for @studentCertificateCleared.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate number cleared'**
  String get studentCertificateCleared;

  /// No description provided for @studentCertificateClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the birth certificate number of {name}?'**
  String studentCertificateClearTitle(String name);

  /// No description provided for @studentCertificateClearMessage.
  ///
  /// In en, this message translates to:
  /// **'The number is removed. You can set it again later.'**
  String get studentCertificateClearMessage;

  /// No description provided for @studentAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent access'**
  String get studentAccessTitle;

  /// No description provided for @studentManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage student'**
  String get studentManageTitle;

  /// No description provided for @studentAccessActive.
  ///
  /// In en, this message translates to:
  /// **'Parents and guardians can see this child.'**
  String get studentAccessActive;

  /// No description provided for @studentAccessBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Parent access is blocked. Parents and guardians cannot see this child. Their other children are not affected.'**
  String get studentAccessBlockedMessage;

  /// No description provided for @studentBlockAction.
  ///
  /// In en, this message translates to:
  /// **'Block parent access'**
  String get studentBlockAction;

  /// No description provided for @studentUnblockAction.
  ///
  /// In en, this message translates to:
  /// **'Restore parent access'**
  String get studentUnblockAction;

  /// No description provided for @studentBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block parent access to {name}?'**
  String studentBlockTitle(String name);

  /// No description provided for @studentBlockMessage.
  ///
  /// In en, this message translates to:
  /// **'Parents and guardians will not see this child until you restore access. Their other children and their accounts are not affected.'**
  String get studentBlockMessage;

  /// No description provided for @studentUnblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore parent access to {name}?'**
  String studentUnblockTitle(String name);

  /// No description provided for @studentUnblockMessage.
  ///
  /// In en, this message translates to:
  /// **'Parents and guardians will see this child again.'**
  String get studentUnblockMessage;

  /// No description provided for @studentBlockDone.
  ///
  /// In en, this message translates to:
  /// **'Parent access to {name} blocked'**
  String studentBlockDone(String name);

  /// No description provided for @studentUnblockDone.
  ///
  /// In en, this message translates to:
  /// **'Parent access to {name} restored'**
  String studentUnblockDone(String name);

  /// No description provided for @errorStudentAccessState.
  ///
  /// In en, this message translates to:
  /// **'Someone else already changed this child\'s parent access. The screen now shows how it is.'**
  String get errorStudentAccessState;

  /// No description provided for @studentEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit student'**
  String get studentEditTitle;

  /// No description provided for @studentSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String studentSaved(String name);

  /// No description provided for @studentAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String studentAdded(String name);

  /// No description provided for @studentWarnOverCapacity.
  ///
  /// In en, this message translates to:
  /// **'The section is now over its capacity.'**
  String get studentWarnOverCapacity;

  /// No description provided for @studentWarnAadhaarElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Another Institution of the Society holds this Aadhaar number.'**
  String get studentWarnAadhaarElsewhere;

  /// No description provided for @studentFormNoPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up a class first'**
  String get studentFormNoPlacesTitle;

  /// No description provided for @studentFormNoPlacesMessage.
  ///
  /// In en, this message translates to:
  /// **'Add an academic year, a class and a section before adding students.'**
  String get studentFormNoPlacesMessage;

  /// No description provided for @errorStudentFormNotFound.
  ///
  /// In en, this message translates to:
  /// **'The Institution, year, class, section or photo could not be found. It may have been deactivated.'**
  String get errorStudentFormNotFound;

  /// No description provided for @errorAdmissionNoTaken.
  ///
  /// In en, this message translates to:
  /// **'Another student of this Institution has this Admission ID.'**
  String get errorAdmissionNoTaken;

  /// No description provided for @errorRollNumberTaken.
  ///
  /// In en, this message translates to:
  /// **'Another student in this section has this roll number.'**
  String get errorRollNumberTaken;

  /// No description provided for @errorAadhaarDuplicateInInstitution.
  ///
  /// In en, this message translates to:
  /// **'A student of this Institution already has this Aadhaar number.'**
  String get errorAadhaarDuplicateInInstitution;

  /// No description provided for @errorTargetClassBelowSource.
  ///
  /// In en, this message translates to:
  /// **'The student cannot be put in a class below the one they came from.'**
  String get errorTargetClassBelowSource;

  /// No description provided for @errorClassUnchanged.
  ///
  /// In en, this message translates to:
  /// **'The student is in this class already. Change the section instead.'**
  String get errorClassUnchanged;

  /// No description provided for @errorNoCurrentPlacement.
  ///
  /// In en, this message translates to:
  /// **'The student is not in a class this year.'**
  String get errorNoCurrentPlacement;

  /// No description provided for @errorSectionNotInClass.
  ///
  /// In en, this message translates to:
  /// **'This section is not in the class chosen.'**
  String get errorSectionNotInClass;

  /// No description provided for @errorStudentYearNotActive.
  ///
  /// In en, this message translates to:
  /// **'This academic year is not active.'**
  String get errorStudentYearNotActive;

  /// No description provided for @errorInactiveSection.
  ///
  /// In en, this message translates to:
  /// **'This section is deactivated.'**
  String get errorInactiveSection;

  /// No description provided for @errorPrimaryGuardianRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose exactly one primary guardian.'**
  String get errorPrimaryGuardianRequired;

  /// No description provided for @errorGuardianRoleConflict.
  ///
  /// In en, this message translates to:
  /// **'A guardian\'s email belongs to a platform account, which can\'t also be a parent.'**
  String get errorGuardianRoleConflict;

  /// No description provided for @studentMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Change class or section'**
  String get studentMoveTitle;

  /// No description provided for @studentMoveSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String studentMoveSince(String date);

  /// No description provided for @studentMoveFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get studentMoveFrom;

  /// No description provided for @studentMoveCorrectHelper.
  ///
  /// In en, this message translates to:
  /// **'The class is corrected for the whole year, as if the student had been in it from the start. To change only from a day, keep the class and choose another section.'**
  String get studentMoveCorrectHelper;

  /// No description provided for @studentMoveFromHelper.
  ///
  /// In en, this message translates to:
  /// **'The first day in the new section or with the new roll number. Today when left empty, or the first day of the placement when that comes later.'**
  String get studentMoveFromHelper;

  /// No description provided for @studentMoved.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s placement was changed.'**
  String studentMoved(String name);

  /// No description provided for @studentProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studentProfileTitle;

  /// No description provided for @studentProfileDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Deactivated'**
  String get studentProfileDeactivated;

  /// No description provided for @studentProfileNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get studentProfileNotSet;

  /// No description provided for @studentProfileNoContact.
  ///
  /// In en, this message translates to:
  /// **'No contact details are recorded for the student. Their guardians\' are below.'**
  String get studentProfileNoContact;

  /// No description provided for @studentsMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get studentsMove;

  /// No description provided for @studentsPromote.
  ///
  /// In en, this message translates to:
  /// **'Promote'**
  String get studentsPromote;

  /// No description provided for @studentsPromoteClass.
  ///
  /// In en, this message translates to:
  /// **'Promote a class'**
  String get studentsPromoteClass;

  /// No description provided for @studentsMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get studentsMoreActions;

  /// No description provided for @promotionTitleOne.
  ///
  /// In en, this message translates to:
  /// **'Promote student'**
  String get promotionTitleOne;

  /// No description provided for @promotionTitleGroup.
  ///
  /// In en, this message translates to:
  /// **'Promote a class'**
  String get promotionTitleGroup;

  /// No description provided for @promotionFrom.
  ///
  /// In en, this message translates to:
  /// **'Promote from'**
  String get promotionFrom;

  /// No description provided for @promotionTo.
  ///
  /// In en, this message translates to:
  /// **'Promote to'**
  String get promotionTo;

  /// No description provided for @promotionAllSections.
  ///
  /// In en, this message translates to:
  /// **'Every section'**
  String get promotionAllSections;

  /// No description provided for @promotionCompletes.
  ///
  /// In en, this message translates to:
  /// **'Completes the final class'**
  String get promotionCompletes;

  /// No description provided for @promotionCompletesHelper.
  ///
  /// In en, this message translates to:
  /// **'They leave the school. Each is deactivated as completed, and their guardians lose the child. Only for the last class of the Institution.'**
  String get promotionCompletesHelper;

  /// No description provided for @promotionKeepRollNumbers.
  ///
  /// In en, this message translates to:
  /// **'Keep roll numbers'**
  String get promotionKeepRollNumbers;

  /// No description provided for @promotionKeepRollNumbersHelper.
  ///
  /// In en, this message translates to:
  /// **'When off, the students are numbered again in the new section, after the highest number there.'**
  String get promotionKeepRollNumbersHelper;

  /// No description provided for @promotionRollNumberHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave it as it is to keep the roll number.'**
  String get promotionRollNumberHelper;

  /// No description provided for @promotionAction.
  ///
  /// In en, this message translates to:
  /// **'Promote'**
  String get promotionAction;

  /// No description provided for @promotionDoneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get promotionDoneAction;

  /// No description provided for @promotionConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Promote to {target}?'**
  String promotionConfirmTitle(String target);

  /// No description provided for @promotionConfirmGroup.
  ///
  /// In en, this message translates to:
  /// **'Every active student of the class or section chosen is promoted together, all or none. A student who already has a place in the new year is left where they are.'**
  String get promotionConfirmGroup;

  /// No description provided for @promotionConfirmCompletesTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete the final class?'**
  String get promotionConfirmCompletesTitle;

  /// No description provided for @promotionConfirmCompletes.
  ///
  /// In en, this message translates to:
  /// **'Each student leaves the school: they are deactivated as completed, and their guardians lose the child. Their records stay readable.'**
  String get promotionConfirmCompletes;

  /// No description provided for @promotionDoneOne.
  ///
  /// In en, this message translates to:
  /// **'{name} promoted to {target}'**
  String promotionDoneOne(String name, String target);

  /// No description provided for @promotionDoneOneCompleted.
  ///
  /// In en, this message translates to:
  /// **'{name} completed the final class'**
  String promotionDoneOneCompleted(String name);

  /// No description provided for @promotionDoneGroup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No student was promoted} =1{{count} student promoted to {target}} other{{count} students promoted to {target}}}'**
  String promotionDoneGroup(int count, String target);

  /// No description provided for @promotionDoneCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No student completed the final class} =1{{count} student completed the final class} other{{count} students completed the final class}}'**
  String promotionDoneCompleted(int count);

  /// No description provided for @promotionSkippedNotInSource.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} student is not an active student of this class or section, and was left.} other{{count} students are not active students of this class or section, and were left.}}'**
  String promotionSkippedNotInSource(int count);

  /// No description provided for @promotionSkippedAlreadyEnrolled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} student already has a place in the new year, and was left where they are.} other{{count} students already have a place in the new year, and were left where they are.}}'**
  String promotionSkippedAlreadyEnrolled(int count);

  /// No description provided for @errorPromotionYearNotAfter.
  ///
  /// In en, this message translates to:
  /// **'The new year must begin after the year the students are in now.'**
  String get errorPromotionYearNotAfter;

  /// No description provided for @errorPromotionClassBelow.
  ///
  /// In en, this message translates to:
  /// **'Students cannot go to a class below the one they are in. Choose the same class to repeat it.'**
  String get errorPromotionClassBelow;

  /// No description provided for @errorPromotionNotFinalClass.
  ///
  /// In en, this message translates to:
  /// **'Only the last class of the Institution can be completed.'**
  String get errorPromotionNotFinalClass;

  /// No description provided for @errorPromotionAlreadyEnrolled.
  ///
  /// In en, this message translates to:
  /// **'The student already has a place in the new year.'**
  String get errorPromotionAlreadyEnrolled;

  /// No description provided for @errorPromotionTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That is more than 500 students at once. Promote one section at a time.'**
  String get errorPromotionTooLarge;

  /// No description provided for @errorPromotionNotFound.
  ///
  /// In en, this message translates to:
  /// **'The student, class, year or section could not be found. It may have been deactivated.'**
  String get errorPromotionNotFound;

  /// No description provided for @importStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload students'**
  String get importStudentsTitle;

  /// No description provided for @importStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload staff'**
  String get importStaffTitle;

  /// No description provided for @importFromFile.
  ///
  /// In en, this message translates to:
  /// **'Upload from a file'**
  String get importFromFile;

  /// No description provided for @importSampleStep.
  ///
  /// In en, this message translates to:
  /// **'Step 1. Get the sample file'**
  String get importSampleStep;

  /// No description provided for @importSampleHint.
  ///
  /// In en, this message translates to:
  /// **'Fill it in Excel or Google Sheets, replacing the example rows, and save it as CSV UTF-8. Keep the first row as it is.'**
  String get importSampleHint;

  /// No description provided for @importDownloadSample.
  ///
  /// In en, this message translates to:
  /// **'Download sample file'**
  String get importDownloadSample;

  /// No description provided for @importSampleSaved.
  ///
  /// In en, this message translates to:
  /// **'Sample file saved.'**
  String get importSampleSaved;

  /// No description provided for @importGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'What goes in each column'**
  String get importGuideTitle;

  /// No description provided for @importRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get importRequired;

  /// No description provided for @importOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get importOptional;

  /// No description provided for @importColStudentName.
  ///
  /// In en, this message translates to:
  /// **'Full name, such as Asha Rao'**
  String get importColStudentName;

  /// No description provided for @importColRollNumber.
  ///
  /// In en, this message translates to:
  /// **'No two the same in a section'**
  String get importColRollNumber;

  /// No description provided for @importColClass.
  ///
  /// In en, this message translates to:
  /// **'As named in your school, such as 5th'**
  String get importColClass;

  /// No description provided for @importColSection.
  ///
  /// In en, this message translates to:
  /// **'Such as A'**
  String get importColSection;

  /// No description provided for @importColGuardianName.
  ///
  /// In en, this message translates to:
  /// **'Parent or guardian'**
  String get importColGuardianName;

  /// No description provided for @importColGuardianPhone.
  ///
  /// In en, this message translates to:
  /// **'10 digits'**
  String get importColGuardianPhone;

  /// No description provided for @importColGuardianEmail.
  ///
  /// In en, this message translates to:
  /// **'The parent signs in with it'**
  String get importColGuardianEmail;

  /// No description provided for @importColStaffName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get importColStaffName;

  /// No description provided for @importColEmail.
  ///
  /// In en, this message translates to:
  /// **'They sign in with it'**
  String get importColEmail;

  /// No description provided for @importColPhone.
  ///
  /// In en, this message translates to:
  /// **'10 digits'**
  String get importColPhone;

  /// No description provided for @importColCategory.
  ///
  /// In en, this message translates to:
  /// **'Such as High School'**
  String get importColCategory;

  /// No description provided for @importColDesignation.
  ///
  /// In en, this message translates to:
  /// **'Such as Teacher'**
  String get importColDesignation;

  /// No description provided for @importColEmployeeId.
  ///
  /// In en, this message translates to:
  /// **'No two the same'**
  String get importColEmployeeId;

  /// No description provided for @importColGender.
  ///
  /// In en, this message translates to:
  /// **'Male, Female or Other'**
  String get importColGender;

  /// No description provided for @importColJoiningDate.
  ///
  /// In en, this message translates to:
  /// **'DD-MM-YYYY'**
  String get importColJoiningDate;

  /// No description provided for @importColEmploymentType.
  ///
  /// In en, this message translates to:
  /// **'Full time, Part time, Visiting or Contract'**
  String get importColEmploymentType;

  /// No description provided for @importFileStep.
  ///
  /// In en, this message translates to:
  /// **'Step 2. Choose your filled file'**
  String get importFileStep;

  /// No description provided for @importYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get importYear;

  /// No description provided for @importCheck.
  ///
  /// In en, this message translates to:
  /// **'Check file'**
  String get importCheck;

  /// No description provided for @importNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved yet.'**
  String get importNothingSaved;

  /// No description provided for @importFileNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'{file} · Nothing is saved yet.'**
  String importFileNothingSaved(String file);

  /// No description provided for @importCheckingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking the file'**
  String get importCheckingTitle;

  /// No description provided for @importAddingStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Adding students'**
  String get importAddingStudentsTitle;

  /// No description provided for @importAddingStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Adding staff'**
  String get importAddingStaffTitle;

  /// No description provided for @importWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to start.'**
  String get importWaiting;

  /// No description provided for @importReading.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} rows done'**
  String importReading(int done, int total);

  /// No description provided for @importCheckLeave.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved while the file is checked. Stay here to see what the check finds.'**
  String get importCheckLeave;

  /// No description provided for @importStudentsLeave.
  ///
  /// In en, this message translates to:
  /// **'You can leave this screen. The upload carries on, and the students appear in the list.'**
  String get importStudentsLeave;

  /// No description provided for @importStaffLeave.
  ///
  /// In en, this message translates to:
  /// **'You can leave this screen. The upload carries on, and the staff appear in the list.'**
  String get importStaffLeave;

  /// No description provided for @importCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get importCheckAgain;

  /// No description provided for @importAllReady.
  ///
  /// In en, this message translates to:
  /// **'{ready, plural, =0{The file has no rows} =1{The {ready} row is ready} other{All {ready} rows are ready}}'**
  String importAllReady(int ready);

  /// No description provided for @importSomeReady.
  ///
  /// In en, this message translates to:
  /// **'{ready, plural, =0{No row is ready} =1{{ready} row is ready} other{{ready} rows are ready}}, {mistakes, plural, =1{{mistakes} has a mistake} other{{mistakes} have mistakes}}'**
  String importSomeReady(int ready, int mistakes);

  /// No description provided for @importMistakeColumn.
  ///
  /// In en, this message translates to:
  /// **'Row {row} · {column}'**
  String importMistakeColumn(int row, String column);

  /// No description provided for @importMistakeRow.
  ///
  /// In en, this message translates to:
  /// **'Row {row}'**
  String importMistakeRow(int row);

  /// No description provided for @importInYourFile.
  ///
  /// In en, this message translates to:
  /// **'In your file: {value}'**
  String importInYourFile(String value);

  /// No description provided for @importEmptyInFile.
  ///
  /// In en, this message translates to:
  /// **'In your file: empty'**
  String get importEmptyInFile;

  /// No description provided for @importHowToFix.
  ///
  /// In en, this message translates to:
  /// **'How to fix: {fix}'**
  String importHowToFix(String fix);

  /// No description provided for @importAddCorrect.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add the {count} correct row} other{Add the {count} correct rows}}'**
  String importAddCorrect(int count);

  /// No description provided for @importAddStudents.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add {count} student} other{Add {count} students}}'**
  String importAddStudents(int count);

  /// No description provided for @importAddStaff.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add {count} staff member} other{Add {count} staff}}'**
  String importAddStaff(int count);

  /// No description provided for @importChooseCorrected.
  ///
  /// In en, this message translates to:
  /// **'Choose a corrected file'**
  String get importChooseCorrected;

  /// No description provided for @importChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get importChooseAnother;

  /// No description provided for @importDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload finished'**
  String get importDoneTitle;

  /// No description provided for @importStudentsDone.
  ///
  /// In en, this message translates to:
  /// **'{imported, plural, =1{{imported} student added} other{{imported} students added}}, {skipped, plural, =1{{skipped} row skipped} other{{skipped} rows skipped}}'**
  String importStudentsDone(int imported, int skipped);

  /// No description provided for @importStaffDone.
  ///
  /// In en, this message translates to:
  /// **'{imported, plural, =1{{imported} staff member added} other{{imported} staff added}}, {skipped, plural, =1{{skipped} row skipped} other{{skipped} rows skipped}}'**
  String importStaffDone(int imported, int skipped);

  /// No description provided for @importOverCapacity.
  ///
  /// In en, this message translates to:
  /// **'Some sections now hold more students than their capacity.'**
  String get importOverCapacity;

  /// No description provided for @importRowErrorsMore.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {shown} of {total} rows with mistakes.'**
  String importRowErrorsMore(int shown, int total);

  /// No description provided for @importDoneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get importDoneAction;

  /// No description provided for @importCheckFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The file could not be checked'**
  String get importCheckFailedTitle;

  /// No description provided for @importFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The upload could not run'**
  String get importFailedTitle;

  /// No description provided for @importStoppedTitle.
  ///
  /// In en, this message translates to:
  /// **'The upload stopped part-way'**
  String get importStoppedTitle;

  /// No description provided for @importStudentsStopped.
  ///
  /// In en, this message translates to:
  /// **'{imported, plural, =1{{imported} student was added} other{{imported} students were added}} and {skipped, plural, =1{{skipped} row was skipped} other{{skipped} rows were skipped}} before it stopped. Upload only the rows of the file that were not added.'**
  String importStudentsStopped(int imported, int skipped);

  /// No description provided for @importStaffStopped.
  ///
  /// In en, this message translates to:
  /// **'{imported, plural, =1{{imported} staff member was added} other{{imported} staff were added}} and {skipped, plural, =1{{skipped} row was skipped} other{{skipped} rows were skipped}} before it stopped. Upload only the rows of the file that were not added.'**
  String importStaffStopped(int imported, int skipped);

  /// No description provided for @errorImportSampleNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The sample file could not be saved on this phone. Try again.'**
  String get errorImportSampleNotSaved;

  /// No description provided for @errorImportHeaderInvalid.
  ///
  /// In en, this message translates to:
  /// **'The first row of the file is not the column names of the sample. Keep that row as it is, and choose the file again.'**
  String get errorImportHeaderInvalid;

  /// No description provided for @errorImportTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file has more than 5,000 rows. Split it into parts and upload them one after the other.'**
  String get errorImportTooLarge;

  /// No description provided for @errorImportUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read. Save it as a CSV file in UTF-8 and choose it again.'**
  String get errorImportUnreadable;

  /// No description provided for @errorImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side and nothing was saved. Try again.'**
  String get errorImportFailed;

  /// No description provided for @errorImportFileNotReady.
  ///
  /// In en, this message translates to:
  /// **'The file is not ready. Choose it again.'**
  String get errorImportFileNotReady;

  /// No description provided for @errorImportAlreadyRunning.
  ///
  /// In en, this message translates to:
  /// **'Another upload of this school is still running. Try again when it has finished.'**
  String get errorImportAlreadyRunning;

  /// No description provided for @errorImportNotFound.
  ///
  /// In en, this message translates to:
  /// **'What you chose could not be found. Go back and start again.'**
  String get errorImportNotFound;

  /// No description provided for @starSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get starSilver;

  /// No description provided for @starGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get starGold;

  /// No description provided for @starPlatinum.
  ///
  /// In en, this message translates to:
  /// **'Platinum'**
  String get starPlatinum;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get achievementsTitle;

  /// No description provided for @achievementsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No stars yet} =1{{count} star} other{{count} stars}}'**
  String achievementsTotal(int count);

  /// No description provided for @achievementsGiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Give a star'**
  String get achievementsGiveTitle;

  /// No description provided for @achievementsDescription.
  ///
  /// In en, this message translates to:
  /// **'Why the student earned it'**
  String get achievementsDescription;

  /// No description provided for @achievementsGive.
  ///
  /// In en, this message translates to:
  /// **'Give star'**
  String get achievementsGive;

  /// No description provided for @achievementsRemove.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get achievementsRemove;

  /// No description provided for @achievementsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this star?'**
  String get achievementsRemoveTitle;

  /// No description provided for @achievementsRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'The star leaves the student\'s list and their count.'**
  String get achievementsRemoveMessage;

  /// No description provided for @errorNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'This student is not in one of your sections.'**
  String get errorNotAssigned;

  /// No description provided for @errorAchievementNotFound.
  ///
  /// In en, this message translates to:
  /// **'The student or the star could not be found. The student may have been deactivated.'**
  String get errorAchievementNotFound;

  /// No description provided for @errorImportRunGone.
  ///
  /// In en, this message translates to:
  /// **'This upload is no longer available. Uploads are kept for 7 days. Check the list for what was added.'**
  String get errorImportRunGone;

  /// No description provided for @attendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceTitle;

  /// No description provided for @attendanceDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get attendanceDate;

  /// No description provided for @attendanceNoSectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No classes to mark yet'**
  String get attendanceNoSectionsTitle;

  /// No description provided for @attendanceNoSectionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add classes and sections in School setup, and their students appear here to be marked.'**
  String get attendanceNoSectionsMessage;

  /// No description provided for @attendancePickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a class and a section'**
  String get attendancePickTitle;

  /// No description provided for @attendancePickMessage.
  ///
  /// In en, this message translates to:
  /// **'The students of the section appear here for you to mark.'**
  String get attendancePickMessage;

  /// No description provided for @attendanceNoStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'No students on this day'**
  String get attendanceNoStudentsTitle;

  /// No description provided for @attendanceNoStudentsMessage.
  ///
  /// In en, this message translates to:
  /// **'No student is placed in this section on this day.'**
  String get attendanceNoStudentsMessage;

  /// No description provided for @attendanceSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'{present} of {total} present'**
  String attendanceSummaryTitle(int present, int total);

  /// No description provided for @attendanceSummaryRing.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get attendanceSummaryRing;

  /// No description provided for @attendanceMarkCount.
  ///
  /// In en, this message translates to:
  /// **'{mark}: {count}'**
  String attendanceMarkCount(String mark, int count);

  /// No description provided for @attendanceMarkPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get attendanceMarkPresent;

  /// No description provided for @attendanceMarkPresentShort.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get attendanceMarkPresentShort;

  /// No description provided for @attendanceMarkAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get attendanceMarkAbsent;

  /// No description provided for @attendanceMarkAbsentShort.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get attendanceMarkAbsentShort;

  /// No description provided for @attendanceMarkLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get attendanceMarkLate;

  /// No description provided for @attendanceMarkLateShort.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get attendanceMarkLateShort;

  /// No description provided for @attendanceMarkHalfDay.
  ///
  /// In en, this message translates to:
  /// **'Half day'**
  String get attendanceMarkHalfDay;

  /// No description provided for @attendanceMarkHalfDayShort.
  ///
  /// In en, this message translates to:
  /// **'HD'**
  String get attendanceMarkHalfDayShort;

  /// No description provided for @attendanceMarkLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get attendanceMarkLeave;

  /// No description provided for @attendanceMarkLeaveShort.
  ///
  /// In en, this message translates to:
  /// **'LV'**
  String get attendanceMarkLeaveShort;

  /// No description provided for @attendanceSubmit.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Submit Attendance'**
  String get attendanceSubmit;

  /// No description provided for @attendanceSaveCorrections.
  ///
  /// In en, this message translates to:
  /// **'Save corrections'**
  String get attendanceSaveCorrections;

  /// No description provided for @attendanceVoid.
  ///
  /// In en, this message translates to:
  /// **'Void this register'**
  String get attendanceVoid;

  /// No description provided for @attendanceTakenBy.
  ///
  /// In en, this message translates to:
  /// **'Taken by {name} on {time}'**
  String attendanceTakenBy(String name, String time);

  /// No description provided for @attendanceHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday: {title}'**
  String attendanceHoliday(String title);

  /// No description provided for @attendanceHolidayUntitled.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get attendanceHolidayUntitled;

  /// No description provided for @attendanceViewOnly.
  ///
  /// In en, this message translates to:
  /// **'You mark attendance only at your own Institution.'**
  String get attendanceViewOnly;

  /// No description provided for @attendanceClosed.
  ///
  /// In en, this message translates to:
  /// **'Attendance cannot be taken for this day. It may be outside the current academic year.'**
  String get attendanceClosed;

  /// No description provided for @attendanceSubmitted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Attendance submitted} =1{Attendance submitted for {count} student} other{Attendance submitted for {count} students}}'**
  String attendanceSubmitted(int count);

  /// No description provided for @attendanceCorrected.
  ///
  /// In en, this message translates to:
  /// **'Attendance corrected'**
  String get attendanceCorrected;

  /// No description provided for @attendanceVoided.
  ///
  /// In en, this message translates to:
  /// **'Register voided. The day can be marked again.'**
  String get attendanceVoided;

  /// No description provided for @attendanceVoidTitle.
  ///
  /// In en, this message translates to:
  /// **'Void this register?'**
  String get attendanceVoidTitle;

  /// No description provided for @attendanceVoidMessage.
  ///
  /// In en, this message translates to:
  /// **'The day can then be marked again. Parents who were told about an absence keep that alert.'**
  String get attendanceVoidMessage;

  /// No description provided for @attendanceVoidReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (at least 5 characters)'**
  String get attendanceVoidReason;

  /// No description provided for @attendanceVoidReasonShort.
  ///
  /// In en, this message translates to:
  /// **'At least 5 characters.'**
  String get attendanceVoidReasonShort;

  /// No description provided for @attendanceVoidConfirm.
  ///
  /// In en, this message translates to:
  /// **'Void register'**
  String get attendanceVoidConfirm;

  /// No description provided for @errorAttendanceNotFound.
  ///
  /// In en, this message translates to:
  /// **'This section could not be found. It may have been closed.'**
  String get errorAttendanceNotFound;

  /// No description provided for @errorAttendanceNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'You mark attendance only at your own Institution.'**
  String get errorAttendanceNotAssigned;

  /// No description provided for @errorAttendanceNoYear.
  ///
  /// In en, this message translates to:
  /// **'No current academic year has been set up yet, so attendance cannot be taken.'**
  String get errorAttendanceNoYear;

  /// No description provided for @errorAttendanceFuture.
  ///
  /// In en, this message translates to:
  /// **'This day has not come yet, so it cannot be marked.'**
  String get errorAttendanceFuture;

  /// No description provided for @errorAttendanceOutsideYear.
  ///
  /// In en, this message translates to:
  /// **'This day is outside the current academic year.'**
  String get errorAttendanceOutsideYear;

  /// No description provided for @errorAttendanceHoliday.
  ///
  /// In en, this message translates to:
  /// **'This day is a holiday for the class, so it cannot be marked.'**
  String get errorAttendanceHoliday;

  /// No description provided for @errorAttendanceTaken.
  ///
  /// In en, this message translates to:
  /// **'Attendance for this day was taken meanwhile. The register is shown.'**
  String get errorAttendanceTaken;

  /// No description provided for @errorAttendanceRosterChanged.
  ///
  /// In en, this message translates to:
  /// **'A student joined or left the section meanwhile. The list is read again: check the marks and submit once more.'**
  String get errorAttendanceRosterChanged;

  /// No description provided for @errorAttendanceNotInSection.
  ///
  /// In en, this message translates to:
  /// **'A student is no longer in this section. The list is read again.'**
  String get errorAttendanceNotInSection;

  /// No description provided for @errorAttendanceVersion.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this register meanwhile. The latest is shown: check it and correct again.'**
  String get errorAttendanceVersion;

  /// No description provided for @errorAttendanceVoided.
  ///
  /// In en, this message translates to:
  /// **'This register was voided meanwhile. The day is shown as it is now.'**
  String get errorAttendanceVoided;

  /// No description provided for @errorAttendanceOlderYear.
  ///
  /// In en, this message translates to:
  /// **'Only an Owner or an Admin can correct a register of an earlier year.'**
  String get errorAttendanceOlderYear;

  /// No description provided for @errorStudentMoveAttendanceTaken.
  ///
  /// In en, this message translates to:
  /// **'Attendance was taken for the old section on {date} with this student in it. Choose a later day, or void that register and take it again.'**
  String errorStudentMoveAttendanceTaken(String date);

  /// No description provided for @errorStudentMoveAttendanceTakenNoDay.
  ///
  /// In en, this message translates to:
  /// **'Attendance was already taken for the old section with this student in it. Choose a later day, or void that register and take it again.'**
  String get errorStudentMoveAttendanceTakenNoDay;

  /// No description provided for @attendanceCalendarPartial.
  ///
  /// In en, this message translates to:
  /// **'Partially present'**
  String get attendanceCalendarPartial;

  /// No description provided for @attendanceCalendarHolidayShort.
  ///
  /// In en, this message translates to:
  /// **'H'**
  String get attendanceCalendarHolidayShort;

  /// No description provided for @attendanceCalendarNotMarked.
  ///
  /// In en, this message translates to:
  /// **'Not marked'**
  String get attendanceCalendarNotMarked;

  /// No description provided for @attendanceCalendarNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Not enrolled'**
  String get attendanceCalendarNotEnrolled;

  /// No description provided for @attendanceCalendarWeeklyOff.
  ///
  /// In en, this message translates to:
  /// **'Weekly off'**
  String get attendanceCalendarWeeklyOff;

  /// No description provided for @attendanceCalendarLegend.
  ///
  /// In en, this message translates to:
  /// **'{status}: {days, plural, =1{{days} day} other{{days} days}}'**
  String attendanceCalendarLegend(String status, int days);

  /// No description provided for @attendanceCalendarDay.
  ///
  /// In en, this message translates to:
  /// **'{date}, {status}'**
  String attendanceCalendarDay(String date, String status);

  /// No description provided for @attendanceCalendarMonthRate.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get attendanceCalendarMonthRate;

  /// No description provided for @attendanceCalendarYearRate.
  ///
  /// In en, this message translates to:
  /// **'This year so far'**
  String get attendanceCalendarYearRate;

  /// No description provided for @attendanceCalendarNoRate.
  ///
  /// In en, this message translates to:
  /// **'No day marked yet'**
  String get attendanceCalendarNoRate;

  /// No description provided for @attendanceCalendarRate.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String attendanceCalendarRate(String percent);

  /// No description provided for @attendanceCalendarNoChildTitle.
  ///
  /// In en, this message translates to:
  /// **'No child to show'**
  String get attendanceCalendarNoChildTitle;

  /// No description provided for @attendanceCalendarNoChildMessage.
  ///
  /// In en, this message translates to:
  /// **'A child linked to you appears here, with their attendance.'**
  String get attendanceCalendarNoChildMessage;

  /// No description provided for @attendanceDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get attendanceDayTitle;

  /// No description provided for @attendanceDayMarkedBy.
  ///
  /// In en, this message translates to:
  /// **'Marked by'**
  String get attendanceDayMarkedBy;

  /// No description provided for @attendanceDayMarkedAt.
  ///
  /// In en, this message translates to:
  /// **'Marked on'**
  String get attendanceDayMarkedAt;

  /// No description provided for @attendanceDayCorrectedAt.
  ///
  /// In en, this message translates to:
  /// **'Last corrected'**
  String get attendanceDayCorrectedAt;

  /// No description provided for @attendanceDaySection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get attendanceDaySection;

  /// No description provided for @attendanceDayNoRegister.
  ///
  /// In en, this message translates to:
  /// **'No register was taken for this day.'**
  String get attendanceDayNoRegister;

  /// No description provided for @attendanceDayCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct this register'**
  String get attendanceDayCorrect;

  /// No description provided for @errorAttendanceCalendarOutsideYear.
  ///
  /// In en, this message translates to:
  /// **'No academic year covers this month.'**
  String get errorAttendanceCalendarOutsideYear;

  /// No description provided for @errorAttendanceCalendarNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'You can see the attendance of the students of the sections you lead or teach.'**
  String get errorAttendanceCalendarNotAssigned;

  /// No description provided for @errorAttendanceCalendarNotFound.
  ///
  /// In en, this message translates to:
  /// **'This student could not be found.'**
  String get errorAttendanceCalendarNotFound;

  /// No description provided for @diaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get diaryTitle;

  /// No description provided for @diaryDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get diaryDate;

  /// No description provided for @diarySubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get diarySubject;

  /// No description provided for @diaryDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get diaryDescription;

  /// No description provided for @diaryBy.
  ///
  /// In en, this message translates to:
  /// **'By: {teacher}'**
  String diaryBy(String teacher);

  /// No description provided for @diaryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get diaryAdd;

  /// No description provided for @diaryAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add diary entry'**
  String get diaryAddTitle;

  /// No description provided for @diaryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit diary entry'**
  String get diaryEditTitle;

  /// No description provided for @diarySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get diarySave;

  /// No description provided for @diarySaved.
  ///
  /// In en, this message translates to:
  /// **'Diary entry saved'**
  String get diarySaved;

  /// No description provided for @diaryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get diaryEdit;

  /// No description provided for @diaryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get diaryDelete;

  /// No description provided for @diaryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get diaryDeleteTitle;

  /// No description provided for @diaryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The entry leaves the diary of the section, and its parents no longer see it.'**
  String get diaryDeleteMessage;

  /// No description provided for @diaryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get diaryDeleteConfirm;

  /// No description provided for @diaryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Diary entry deleted'**
  String get diaryDeleted;

  /// No description provided for @diaryChooseSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a section'**
  String get diaryChooseSectionTitle;

  /// No description provided for @diaryChooseSectionMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a class and a section to read its diary.'**
  String get diaryChooseSectionMessage;

  /// No description provided for @diaryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No diary entries'**
  String get diaryEmptyTitle;

  /// No description provided for @diaryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing was written in the diary for this day.'**
  String get diaryEmptyMessage;

  /// No description provided for @diaryNoSectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No classes yet'**
  String get diaryNoSectionsTitle;

  /// No description provided for @diaryNoSectionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add classes and sections in School setup, and their diary appears here.'**
  String get diaryNoSectionsMessage;

  /// No description provided for @diaryNoSubjects.
  ///
  /// In en, this message translates to:
  /// **'None of the subjects you can write for in this section is open, so there is nothing to write the diary for. Ask the school to check the subjects of this section.'**
  String get diaryNoSubjects;

  /// No description provided for @diaryNoChildMessage.
  ///
  /// In en, this message translates to:
  /// **'A child linked to you appears here, with their diary.'**
  String get diaryNoChildMessage;

  /// No description provided for @errorDiaryNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'You can read the diary of a section you lead or teach.'**
  String get errorDiaryNotAssigned;

  /// No description provided for @errorDiaryNotAssignedAdd.
  ///
  /// In en, this message translates to:
  /// **'You can write the diary for a subject you teach in a section, or any subject of a section you lead.'**
  String get errorDiaryNotAssignedAdd;

  /// No description provided for @errorDiaryNotAssignedChange.
  ///
  /// In en, this message translates to:
  /// **'Only the teacher who wrote this entry, an Owner or an Admin can change it.'**
  String get errorDiaryNotAssignedChange;

  /// No description provided for @errorDiaryNoYear.
  ///
  /// In en, this message translates to:
  /// **'No current academic year has been set up yet, so there is no diary.'**
  String get errorDiaryNoYear;

  /// No description provided for @errorDiaryNotFound.
  ///
  /// In en, this message translates to:
  /// **'The diary could not be found. The section may have been closed, or the child is no longer linked to you.'**
  String get errorDiaryNotFound;

  /// No description provided for @errorDiaryEntryGone.
  ///
  /// In en, this message translates to:
  /// **'This entry could not be found. It may have been deleted.'**
  String get errorDiaryEntryGone;

  /// No description provided for @errorDiaryFuture.
  ///
  /// In en, this message translates to:
  /// **'This date has not come yet.'**
  String get errorDiaryFuture;

  /// No description provided for @errorDiaryTooOld.
  ///
  /// In en, this message translates to:
  /// **'An entry can be dated at most 7 days back.'**
  String get errorDiaryTooOld;

  /// No description provided for @errorDiaryOutsideYear.
  ///
  /// In en, this message translates to:
  /// **'This date is outside the current academic year.'**
  String get errorDiaryOutsideYear;

  /// No description provided for @eventAdd.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get eventAdd;

  /// No description provided for @eventAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get eventAddTitle;

  /// No description provided for @eventEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventEditTitle;

  /// No description provided for @eventEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventEdit;

  /// No description provided for @eventDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete event'**
  String get eventDelete;

  /// No description provided for @eventDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this event?'**
  String get eventDeleteTitle;

  /// No description provided for @eventDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves the calendar for everyone it was told to, and a holiday no longer blocks attendance.'**
  String get eventDeleteMessage;

  /// No description provided for @eventDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get eventDeleteConfirm;

  /// No description provided for @eventDeleted.
  ///
  /// In en, this message translates to:
  /// **'Event deleted'**
  String get eventDeleted;

  /// No description provided for @eventSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get eventSave;

  /// No description provided for @eventScopeChange.
  ///
  /// In en, this message translates to:
  /// **'Change where it belongs'**
  String get eventScopeChange;

  /// No description provided for @eventScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Where does this event belong?'**
  String get eventScopeTitle;

  /// No description provided for @eventScopeReload.
  ///
  /// In en, this message translates to:
  /// **'Read the event again'**
  String get eventScopeReload;

  /// No description provided for @eventSaved.
  ///
  /// In en, this message translates to:
  /// **'Event saved'**
  String get eventSaved;

  /// No description provided for @eventFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get eventFieldTitle;

  /// No description provided for @eventFieldDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get eventFieldDuration;

  /// No description provided for @eventFieldDurationHint.
  ///
  /// In en, this message translates to:
  /// **'For example, 3 Days Holiday'**
  String get eventFieldDurationHint;

  /// No description provided for @eventFieldStart.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get eventFieldStart;

  /// No description provided for @eventFieldEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get eventFieldEnd;

  /// No description provided for @eventFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get eventFieldDescription;

  /// No description provided for @eventFieldVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get eventFieldVenue;

  /// No description provided for @eventFieldPicture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get eventFieldPicture;

  /// No description provided for @eventPictureOwn.
  ///
  /// In en, this message translates to:
  /// **'Or use your own picture'**
  String get eventPictureOwn;

  /// No description provided for @eventPictureChooseInstitution.
  ///
  /// In en, this message translates to:
  /// **'Choose the Institution first, to add your own picture.'**
  String get eventPictureChooseInstitution;

  /// No description provided for @eventPictureLabel.
  ///
  /// In en, this message translates to:
  /// **'Picture of the event'**
  String get eventPictureLabel;

  /// No description provided for @eventUploadingWait.
  ///
  /// In en, this message translates to:
  /// **'Wait for the picture to finish sending.'**
  String get eventUploadingWait;

  /// No description provided for @eventFieldInstitution.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get eventFieldInstitution;

  /// No description provided for @eventPictureNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get eventPictureNone;

  /// No description provided for @eventPictureAssembly.
  ///
  /// In en, this message translates to:
  /// **'Assembly'**
  String get eventPictureAssembly;

  /// No description provided for @eventPictureCelebration.
  ///
  /// In en, this message translates to:
  /// **'Celebration'**
  String get eventPictureCelebration;

  /// No description provided for @eventPictureCultural.
  ///
  /// In en, this message translates to:
  /// **'Cultural'**
  String get eventPictureCultural;

  /// No description provided for @eventPictureExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get eventPictureExam;

  /// No description provided for @eventPictureFestival.
  ///
  /// In en, this message translates to:
  /// **'Festival'**
  String get eventPictureFestival;

  /// No description provided for @eventPictureHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get eventPictureHoliday;

  /// No description provided for @eventPictureMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get eventPictureMeeting;

  /// No description provided for @eventPictureScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get eventPictureScience;

  /// No description provided for @eventPictureSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get eventPictureSports;

  /// No description provided for @eventPictureTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get eventPictureTrip;

  /// No description provided for @eventIsHoliday.
  ///
  /// In en, this message translates to:
  /// **'This is a holiday'**
  String get eventIsHoliday;

  /// No description provided for @eventIsHolidayHelper.
  ///
  /// In en, this message translates to:
  /// **'A holiday blocks attendance on its days for the classes it covers.'**
  String get eventIsHolidayHelper;

  /// No description provided for @eventHolidayClassesHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave every class unticked for all classes.'**
  String get eventHolidayClassesHelper;

  /// No description provided for @errorEventPictureInstitution.
  ///
  /// In en, this message translates to:
  /// **'This event\'s picture belongs to another Institution. Change or remove the picture first.'**
  String get errorEventPictureInstitution;

  /// No description provided for @errorEventEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end cannot be before the start.'**
  String get errorEventEndBeforeStart;

  /// No description provided for @errorEventHolidayWho.
  ///
  /// In en, this message translates to:
  /// **'Choose who the holiday is for.'**
  String get errorEventHolidayWho;

  /// No description provided for @errorEventScopeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Only an Owner can add or change an event of the whole Society. An Admin works with the events of their Institution.'**
  String get errorEventScopeNotAllowed;

  /// No description provided for @errorEventNoInstitutions.
  ///
  /// In en, this message translates to:
  /// **'There is no Institution to add an event to.'**
  String get errorEventNoInstitutions;

  /// No description provided for @examResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get examResults;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam results'**
  String get resultsTitle;

  /// No description provided for @resultsChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a section'**
  String get resultsChooseTitle;

  /// No description provided for @resultsChooseMessage.
  ///
  /// In en, this message translates to:
  /// **'A result is published one section at a time. Choose a section to see its students.'**
  String get resultsChooseMessage;

  /// No description provided for @resultsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No students to show'**
  String get resultsEmptyTitle;

  /// No description provided for @resultsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No student is placed in this section on the days of its papers.'**
  String get resultsEmptyMessage;

  /// No description provided for @studentMarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit marks'**
  String get studentMarksTitle;

  /// No description provided for @studentMarksSave.
  ///
  /// In en, this message translates to:
  /// **'Save marks'**
  String get studentMarksSave;

  /// No description provided for @studentMarksEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit marks'**
  String get studentMarksEdit;

  /// No description provided for @studentMarksLockedNote.
  ///
  /// In en, this message translates to:
  /// **'Verified and locked, so its marks are not changed here.'**
  String get studentMarksLockedNote;

  /// No description provided for @resultsNoPapersMessage.
  ///
  /// In en, this message translates to:
  /// **'Add its papers on the datesheet first, then come back for its results.'**
  String get resultsNoPapersMessage;

  /// No description provided for @resultsSummary.
  ///
  /// In en, this message translates to:
  /// **'{passed} of {total} students passed'**
  String resultsSummary(int passed, int total);

  /// No description provided for @resultsAverage.
  ///
  /// In en, this message translates to:
  /// **'Class average: {percentage}%'**
  String resultsAverage(String percentage);

  /// No description provided for @resultsStudentMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks: {obtained}/{total}, Percentage: {percentage}%'**
  String resultsStudentMarks(String obtained, String total, String percentage);

  /// No description provided for @resultsNoMarks.
  ///
  /// In en, this message translates to:
  /// **'No marks yet'**
  String get resultsNoMarks;

  /// No description provided for @resultsPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get resultsPassed;

  /// No description provided for @resultsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get resultsFailed;

  /// No description provided for @resultsGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade {grade}'**
  String resultsGrade(String grade);

  /// No description provided for @resultsPublishedOn.
  ///
  /// In en, this message translates to:
  /// **'Published on {date}'**
  String resultsPublishedOn(String date);

  /// No description provided for @resultsPublishedNote.
  ///
  /// In en, this message translates to:
  /// **'Parents of this section can see their child\'s result.'**
  String get resultsPublishedNote;

  /// No description provided for @resultsBlockerNoPapers.
  ///
  /// In en, this message translates to:
  /// **'This section has no paper in this exam. Add its papers on the datesheet first.'**
  String get resultsBlockerNoPapers;

  /// No description provided for @resultsBlockerNoGradeBands.
  ///
  /// In en, this message translates to:
  /// **'The school has no grade bands, so a result would carry no grade. Add them under Grade bands in School setup.'**
  String get resultsBlockerNoGradeBands;

  /// No description provided for @resultsBlockerSheets.
  ///
  /// In en, this message translates to:
  /// **'These papers are not verified yet:'**
  String get resultsBlockerSheets;

  /// No description provided for @resultsBlockerPaper.
  ///
  /// In en, this message translates to:
  /// **'{subject}: {status}'**
  String resultsBlockerPaper(String subject, String status);

  /// No description provided for @resultsPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish result'**
  String get resultsPublish;

  /// No description provided for @resultsPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish this result?'**
  String get resultsPublishTitle;

  /// No description provided for @resultsPublishMessage.
  ///
  /// In en, this message translates to:
  /// **'The marks are frozen as they are now, and the parents of this section are told. You can withdraw the result later if there is a mistake.'**
  String get resultsPublishMessage;

  /// No description provided for @resultsWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw result'**
  String get resultsWithdraw;

  /// No description provided for @resultsWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this result?'**
  String get resultsWithdrawTitle;

  /// No description provided for @resultsWithdrawMessage.
  ///
  /// In en, this message translates to:
  /// **'Parents stop seeing it at once and are not told. The reason is kept in the audit log.'**
  String get resultsWithdrawMessage;

  /// No description provided for @resultsWithdrawReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get resultsWithdrawReason;

  /// No description provided for @resultsWithdrawTooShort.
  ///
  /// In en, this message translates to:
  /// **'Say why the result is withdrawn.'**
  String get resultsWithdrawTooShort;

  /// No description provided for @resultsPublishedDone.
  ///
  /// In en, this message translates to:
  /// **'Result published'**
  String get resultsPublishedDone;

  /// No description provided for @resultsWithdrawnDone.
  ///
  /// In en, this message translates to:
  /// **'Result withdrawn'**
  String get resultsWithdrawnDone;

  /// No description provided for @errorResultsNotFound.
  ///
  /// In en, this message translates to:
  /// **'This exam or section could not be found. It may have been removed.'**
  String get errorResultsNotFound;

  /// No description provided for @errorResultsAlreadyPublished.
  ///
  /// In en, this message translates to:
  /// **'This section\'s result is already published.'**
  String get errorResultsAlreadyPublished;

  /// No description provided for @errorResultsNoPapers.
  ///
  /// In en, this message translates to:
  /// **'This section has no paper in this exam.'**
  String get errorResultsNoPapers;

  /// No description provided for @errorResultsSheetsNotLocked.
  ///
  /// In en, this message translates to:
  /// **'Some papers are not verified yet, so the result cannot be published.'**
  String get errorResultsSheetsNotLocked;

  /// No description provided for @errorResultsNoGradeBands.
  ///
  /// In en, this message translates to:
  /// **'The school has no grade bands, so the result cannot be published.'**
  String get errorResultsNoGradeBands;

  /// No description provided for @errorResultsWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'This result was already withdrawn.'**
  String get errorResultsWithdrawn;

  /// No description provided for @studentResultsNotPublished.
  ///
  /// In en, this message translates to:
  /// **'Not published yet'**
  String get studentResultsNotPublished;

  /// No description provided for @studentResultsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No results yet'**
  String get studentResultsEmptyTitle;

  /// No description provided for @studentResultsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'A result shows here once the school publishes it.'**
  String get studentResultsEmptyMessage;

  /// No description provided for @studentResultsSubjectMarks.
  ///
  /// In en, this message translates to:
  /// **'{obtained}/{max}'**
  String studentResultsSubjectMarks(String obtained, int max);

  /// No description provided for @studentResultsAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get studentResultsAbsent;

  /// No description provided for @studentResultsVerifiedBy.
  ///
  /// In en, this message translates to:
  /// **'Verified by {name}'**
  String studentResultsVerifiedBy(String name);

  /// No description provided for @errorStudentResultsNotFound.
  ///
  /// In en, this message translates to:
  /// **'This student could not be found.'**
  String get errorStudentResultsNotFound;

  /// No description provided for @errorStudentResultsNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'You can read the results only of students in your sections.'**
  String get errorStudentResultsNotAssigned;

  /// No description provided for @errorStudentResultsNoYear.
  ///
  /// In en, this message translates to:
  /// **'The school has not set a current academic year yet, so there are no results to show.'**
  String get errorStudentResultsNoYear;

  /// No description provided for @feesTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Fees'**
  String get feesTitle;

  /// No description provided for @feesDetail.
  ///
  /// In en, this message translates to:
  /// **'Class-wise fee structures, and what each student has paid'**
  String get feesDetail;

  /// No description provided for @feeReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Fee receipt'**
  String get feeReceiptTitle;

  /// No description provided for @feeReceiptDetail.
  ///
  /// In en, this message translates to:
  /// **'Logo, address and phone number on fee receipts'**
  String get feeReceiptDetail;

  /// No description provided for @feeReceiptLogo.
  ///
  /// In en, this message translates to:
  /// **'School logo'**
  String get feeReceiptLogo;

  /// No description provided for @feeReceiptLogoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From the school profile'**
  String get feeReceiptLogoSubtitle;

  /// No description provided for @feeReceiptNoLogo.
  ///
  /// In en, this message translates to:
  /// **'The school profile has no logo. Add one there to print it.'**
  String get feeReceiptNoLogo;

  /// No description provided for @feeReceiptLogoNotPrintable.
  ///
  /// In en, this message translates to:
  /// **'A receipt can\'t print this logo. Upload it as a JPG or PNG in the school profile.'**
  String get feeReceiptLogoNotPrintable;

  /// No description provided for @feeReceiptAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get feeReceiptAddress;

  /// No description provided for @feeReceiptAddressField.
  ///
  /// In en, this message translates to:
  /// **'Address on the receipt'**
  String get feeReceiptAddressField;

  /// No description provided for @feeReceiptAddressFromProfile.
  ///
  /// In en, this message translates to:
  /// **'Empty uses the profile\'s address.'**
  String get feeReceiptAddressFromProfile;

  /// No description provided for @feeReceiptNotInProfile.
  ///
  /// In en, this message translates to:
  /// **'None in the profile. Type one here.'**
  String get feeReceiptNotInProfile;

  /// No description provided for @feeReceiptPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get feeReceiptPhone;

  /// No description provided for @feeReceiptPhoneField.
  ///
  /// In en, this message translates to:
  /// **'Phone on the receipt'**
  String get feeReceiptPhoneField;

  /// No description provided for @feeReceiptPhoneFromProfile.
  ///
  /// In en, this message translates to:
  /// **'Empty uses the profile\'s number.'**
  String get feeReceiptPhoneFromProfile;

  /// No description provided for @errorFeeReceiptAddress.
  ///
  /// In en, this message translates to:
  /// **'A receipt can\'t print some of these characters, such as emoji.'**
  String get errorFeeReceiptAddress;

  /// No description provided for @errorFeeReceiptPhone.
  ///
  /// In en, this message translates to:
  /// **'Use 6 to 20 digits. Spaces, brackets, hyphens and a + at the start are fine.'**
  String get errorFeeReceiptPhone;

  /// No description provided for @feeReceiptPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview receipt'**
  String get feeReceiptPreview;

  /// No description provided for @feeReceiptSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get feeReceiptSave;

  /// No description provided for @feeReceiptSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. New receipts will follow this choice.'**
  String get feeReceiptSaved;

  /// No description provided for @feeReceiptPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt preview'**
  String get feeReceiptPreviewTitle;

  /// No description provided for @feeReceiptPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'A sample student and payment. No receipt is made.'**
  String get feeReceiptPreviewNote;

  /// No description provided for @feeReceiptPreviewFailed.
  ///
  /// In en, this message translates to:
  /// **'This preview couldn\'t be shown on this phone.'**
  String get feeReceiptPreviewFailed;

  /// No description provided for @feesFilterYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get feesFilterYear;

  /// No description provided for @feesFilterClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get feesFilterClass;

  /// No description provided for @feesFilterSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get feesFilterSection;

  /// No description provided for @feesFilterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get feesFilterAny;

  /// No description provided for @feesFiltersClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get feesFiltersClear;

  /// No description provided for @feesFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Opens choices'**
  String get feesFilterHint;

  /// No description provided for @feesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Fees'**
  String get feesAdd;

  /// No description provided for @feesChooseClassTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get feesChooseClassTitle;

  /// No description provided for @feesChooseClassMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a class to see its fees structure and what its students have paid.'**
  String get feesChooseClassMessage;

  /// No description provided for @feesBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Fees Breakdown'**
  String get feesBreakdownTitle;

  /// No description provided for @feesAppliesToClass.
  ///
  /// In en, this message translates to:
  /// **'Whole class'**
  String get feesAppliesToClass;

  /// No description provided for @feesAppliesToSection.
  ///
  /// In en, this message translates to:
  /// **'Whole section'**
  String get feesAppliesToSection;

  /// No description provided for @feesTotalFees.
  ///
  /// In en, this message translates to:
  /// **'Total Fees'**
  String get feesTotalFees;

  /// No description provided for @feesCategoryDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount {amount}'**
  String feesCategoryDiscount(String amount);

  /// No description provided for @feesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get feesEdit;

  /// No description provided for @feesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get feesDelete;

  /// No description provided for @feesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this fees structure?'**
  String get feesDeleteTitle;

  /// No description provided for @feesDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Its students will have no fees structure, unless the class has one. Receipts already issued stay as they are.'**
  String get feesDeleteMessage;

  /// No description provided for @feesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get feesDeleteConfirm;

  /// No description provided for @feesDeleted.
  ///
  /// In en, this message translates to:
  /// **'Fees structure deleted successfully'**
  String get feesDeleted;

  /// No description provided for @feesTileCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get feesTileCollected;

  /// No description provided for @feesOwing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} student owes} other{{count} students owe}}'**
  String feesOwing(int count);

  /// No description provided for @feesStatusFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feesStatusFilterAll;

  /// No description provided for @feesStatusFilterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get feesStatusFilterPaid;

  /// No description provided for @feesStatusFilterPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get feesStatusFilterPartial;

  /// No description provided for @feesStatusFilterDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get feesStatusFilterDue;

  /// No description provided for @feesStatusFilterNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No students here'**
  String get feesStatusFilterNoneTitle;

  /// No description provided for @feesStatusFilterNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'No student of this class has this status. Choose All to see everyone.'**
  String get feesStatusFilterNoneMessage;

  /// No description provided for @feesStudentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} student} other{{count} students}}'**
  String feesStudentCount(int count);

  /// No description provided for @feesTilePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get feesTilePending;

  /// No description provided for @feesNoStructureTitle.
  ///
  /// In en, this message translates to:
  /// **'No fees structure yet'**
  String get feesNoStructureTitle;

  /// No description provided for @feesNoStructureMessage.
  ///
  /// In en, this message translates to:
  /// **'Please add fees structure and select filters.'**
  String get feesNoStructureMessage;

  /// No description provided for @feesNoStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'No students found in this class'**
  String get feesNoStudentsTitle;

  /// No description provided for @feesNoStudentsMessage.
  ///
  /// In en, this message translates to:
  /// **'Students placed in this class or section appear here once they are added.'**
  String get feesNoStudentsMessage;

  /// No description provided for @feesLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get feesLoadMore;

  /// No description provided for @feesAdmissionId.
  ///
  /// In en, this message translates to:
  /// **'Admission ID {id}'**
  String feesAdmissionId(String id);

  /// No description provided for @feesStudentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String feesStudentPaid(String amount);

  /// No description provided for @feesStudentPending.
  ///
  /// In en, this message translates to:
  /// **'Pending {amount}'**
  String feesStudentPending(String amount);

  /// No description provided for @feesStudentNoStructure.
  ///
  /// In en, this message translates to:
  /// **'No fees structure'**
  String get feesStudentNoStructure;

  /// No description provided for @feesStatusNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get feesStatusNotPaid;

  /// No description provided for @feesStatusPartiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get feesStatusPartiallyPaid;

  /// No description provided for @feesStatusFullyPaid.
  ///
  /// In en, this message translates to:
  /// **'Fully paid'**
  String get feesStatusFullyPaid;

  /// No description provided for @feesFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Fees'**
  String get feesFormAddTitle;

  /// No description provided for @feesFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Fees'**
  String get feesFormEditTitle;

  /// No description provided for @feesFormScopeNote.
  ///
  /// In en, this message translates to:
  /// **'The year, class and section of a structure cannot be changed. Add another structure for them instead.'**
  String get feesFormScopeNote;

  /// No description provided for @feesFormYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get feesFormYear;

  /// No description provided for @feesFormClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get feesFormClass;

  /// No description provided for @feesFormApplyTo.
  ///
  /// In en, this message translates to:
  /// **'Apply to'**
  String get feesFormApplyTo;

  /// No description provided for @feesFormSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get feesFormSection;

  /// No description provided for @feesFormChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get feesFormChoose;

  /// No description provided for @feesFormCategories.
  ///
  /// In en, this message translates to:
  /// **'Fee categories'**
  String get feesFormCategories;

  /// No description provided for @feesFormCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category {number}'**
  String feesFormCategoryTitle(int number);

  /// No description provided for @feesFormCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get feesFormCategoryName;

  /// No description provided for @feesFormCategoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'Tuition, Books, Transport'**
  String get feesFormCategoryNameHint;

  /// No description provided for @feesFormCategoryAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get feesFormCategoryAmount;

  /// No description provided for @feesFormCategoryDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount (₹)'**
  String get feesFormCategoryDiscount;

  /// No description provided for @feesFormAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get feesFormAddCategory;

  /// No description provided for @feesFormRemoveCategory.
  ///
  /// In en, this message translates to:
  /// **'Remove category {number}'**
  String feesFormRemoveCategory(int number);

  /// No description provided for @feesFormInstalments.
  ///
  /// In en, this message translates to:
  /// **'Instalments'**
  String get feesFormInstalments;

  /// No description provided for @feesFormInstalmentCount.
  ///
  /// In en, this message translates to:
  /// **'Number of instalments'**
  String get feesFormInstalmentCount;

  /// No description provided for @feesFormInstalmentDue.
  ///
  /// In en, this message translates to:
  /// **'Instalment {number} due date'**
  String feesFormInstalmentDue(int number);

  /// No description provided for @feesFormInstalmentFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer instalments'**
  String get feesFormInstalmentFewer;

  /// No description provided for @feesFormInstalmentMore.
  ///
  /// In en, this message translates to:
  /// **'More instalments'**
  String get feesFormInstalmentMore;

  /// No description provided for @feesFormTotal.
  ///
  /// In en, this message translates to:
  /// **'Total fees'**
  String get feesFormTotal;

  /// No description provided for @feesFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get feesFormSave;

  /// No description provided for @feesAdded.
  ///
  /// In en, this message translates to:
  /// **'Fees structure added successfully'**
  String get feesAdded;

  /// No description provided for @feesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Fees structure updated successfully'**
  String get feesUpdated;

  /// No description provided for @feesProblemYear.
  ///
  /// In en, this message translates to:
  /// **'Please select academic year'**
  String get feesProblemYear;

  /// No description provided for @feesProblemClass.
  ///
  /// In en, this message translates to:
  /// **'Please select a class'**
  String get feesProblemClass;

  /// No description provided for @feesProblemSection.
  ///
  /// In en, this message translates to:
  /// **'Please select a section'**
  String get feesProblemSection;

  /// No description provided for @feesProblemName.
  ///
  /// In en, this message translates to:
  /// **'Please enter category name'**
  String get feesProblemName;

  /// No description provided for @feesProblemAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get feesProblemAmount;

  /// No description provided for @feesProblemDiscount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount, no more than the category\'s amount'**
  String get feesProblemDiscount;

  /// No description provided for @feesProblemDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another category has this name'**
  String get feesProblemDuplicate;

  /// No description provided for @feesProblemDate.
  ///
  /// In en, this message translates to:
  /// **'Please choose a due date'**
  String get feesProblemDate;

  /// No description provided for @feesProblemNotAscending.
  ///
  /// In en, this message translates to:
  /// **'Each due date must be after the one before'**
  String get feesProblemNotAscending;

  /// No description provided for @feesProblemOutsideYear.
  ///
  /// In en, this message translates to:
  /// **'The due date must be inside the academic year'**
  String get feesProblemOutsideYear;

  /// No description provided for @feesConfirmPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Students have paid under this structure'**
  String get feesConfirmPaidTitle;

  /// No description provided for @feesConfirmPaidMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} student has} other{{count} students have}} paid under this structure. Saving recalculates their fees; receipts already issued never change. Save anyway?'**
  String feesConfirmPaidMessage(int count);

  /// No description provided for @feesConfirmPaidSave.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get feesConfirmPaidSave;

  /// No description provided for @errorFeeStructureExists.
  ///
  /// In en, this message translates to:
  /// **'There is already a fees structure for this class or section in this year. Edit that one instead.'**
  String get errorFeeStructureExists;

  /// No description provided for @errorFeeDuplicateCategory.
  ///
  /// In en, this message translates to:
  /// **'Two categories have the same name.'**
  String get errorFeeDuplicateCategory;

  /// No description provided for @errorFeeInstalmentOutsideYear.
  ///
  /// In en, this message translates to:
  /// **'A due date is outside the academic year.'**
  String get errorFeeInstalmentOutsideYear;

  /// No description provided for @errorFeeInstalmentsNotAscending.
  ///
  /// In en, this message translates to:
  /// **'The due dates must go in order, each after the one before.'**
  String get errorFeeInstalmentsNotAscending;

  /// No description provided for @errorFeeWouldOverpay.
  ///
  /// In en, this message translates to:
  /// **'A student has already paid more than the new total. Raise the fees, or cancel the receipt, first.'**
  String get errorFeeWouldOverpay;

  /// No description provided for @errorFeeStructureInUse.
  ///
  /// In en, this message translates to:
  /// **'A student under this structure has an active receipt. Cancel those receipts first.'**
  String get errorFeeStructureInUse;

  /// No description provided for @errorFeeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This fees structure, class or year could not be found.'**
  String get errorFeeNotFound;

  /// No description provided for @feesTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get feesTabTitle;

  /// No description provided for @feesTabNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'You are not authorized to view this page'**
  String get feesTabNotAuthorized;

  /// No description provided for @feesTabNoStructureTitle.
  ///
  /// In en, this message translates to:
  /// **'No fees for this year'**
  String get feesTabNoStructureTitle;

  /// No description provided for @feesTabNoStructureMessage.
  ///
  /// In en, this message translates to:
  /// **'No fees structure applies to this student in the chosen year.'**
  String get feesTabNoStructureMessage;

  /// No description provided for @feesSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Fees summary'**
  String get feesSummaryTitle;

  /// No description provided for @feesTotalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total Payable'**
  String get feesTotalPayable;

  /// No description provided for @feesPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get feesPaidLabel;

  /// No description provided for @feesBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get feesBalance;

  /// No description provided for @feesInstalmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Instalments'**
  String get feesInstalmentsTitle;

  /// No description provided for @feesInstalmentNumber.
  ///
  /// In en, this message translates to:
  /// **'Instalment {number}'**
  String feesInstalmentNumber(int number);

  /// No description provided for @feesInstalmentAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get feesInstalmentAmount;

  /// No description provided for @feesInstalmentDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String feesInstalmentDue(String date);

  /// No description provided for @feesInstalmentPaidOf.
  ///
  /// In en, this message translates to:
  /// **'{paid} paid of {due}'**
  String feesInstalmentPaidOf(String paid, String due);

  /// No description provided for @feesInstalmentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get feesInstalmentPaid;

  /// No description provided for @feesInstalmentPartiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get feesInstalmentPartiallyPaid;

  /// No description provided for @feesInstalmentOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get feesInstalmentOverdue;

  /// No description provided for @feesInstalmentDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get feesInstalmentDueSoon;

  /// No description provided for @feesInstalmentUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get feesInstalmentUpcoming;

  /// No description provided for @feesReceiptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid receipts'**
  String get feesReceiptsTitle;

  /// No description provided for @feesReceiptsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments have been recorded yet.'**
  String get feesReceiptsEmpty;

  /// No description provided for @feesReceiptCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get feesReceiptCancelled;

  /// No description provided for @feesReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt {number}'**
  String feesReceiptTitle(String number);

  /// No description provided for @feesReceiptViewLabel.
  ///
  /// In en, this message translates to:
  /// **'View receipt {number}'**
  String feesReceiptViewLabel(String number);

  /// No description provided for @feesReceiptDownloadLabel.
  ///
  /// In en, this message translates to:
  /// **'Download receipt {number}'**
  String feesReceiptDownloadLabel(String number);

  /// No description provided for @feesReceiptPreparing.
  ///
  /// In en, this message translates to:
  /// **'The receipt is being prepared.'**
  String get feesReceiptPreparing;

  /// No description provided for @feesReceiptReference.
  ///
  /// In en, this message translates to:
  /// **'Reference {number}'**
  String feesReceiptReference(String number);

  /// No description provided for @feesReceiptNote.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String feesReceiptNote(String note);

  /// No description provided for @feesReceiptCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: {reason}'**
  String feesReceiptCancelReason(String reason);

  /// No description provided for @feesReceiptMeta.
  ///
  /// In en, this message translates to:
  /// **'{mode} · {date}'**
  String feesReceiptMeta(String mode, String date);

  /// No description provided for @feesModeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get feesModeCash;

  /// No description provided for @feesModeBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get feesModeBankTransfer;

  /// No description provided for @feesModeUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get feesModeUpi;

  /// No description provided for @feesModeCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get feesModeCheque;

  /// No description provided for @feesModeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get feesModeOnline;

  /// No description provided for @feesBreakdownFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Full breakdown'**
  String get feesBreakdownFullTitle;

  /// No description provided for @feesBaseFee.
  ///
  /// In en, this message translates to:
  /// **'Total Base Fee'**
  String get feesBaseFee;

  /// No description provided for @feesCategoryDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Category Discounts'**
  String get feesCategoryDiscounts;

  /// No description provided for @feesAdditionalDiscount.
  ///
  /// In en, this message translates to:
  /// **'Additional Discount'**
  String get feesAdditionalDiscount;

  /// No description provided for @feesConcessionNote.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String feesConcessionNote(String note);

  /// No description provided for @feesLineBase.
  ///
  /// In en, this message translates to:
  /// **'Base amount {amount}'**
  String feesLineBase(String amount);

  /// No description provided for @feesLineStructureDiscount.
  ///
  /// In en, this message translates to:
  /// **'Category discount {amount}'**
  String feesLineStructureDiscount(String amount);

  /// No description provided for @feesLineStudentDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount for this student {amount}'**
  String feesLineStudentDiscount(String amount);

  /// No description provided for @feesTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get feesTotalPaid;

  /// No description provided for @errorFeeStudentNotFound.
  ///
  /// In en, this message translates to:
  /// **'This student\'s fees could not be found.'**
  String get errorFeeStudentNotFound;

  /// No description provided for @errorFeeReceiptNotReady.
  ///
  /// In en, this message translates to:
  /// **'The receipt is still being prepared. Try again in a few seconds.'**
  String get errorFeeReceiptNotReady;

  /// No description provided for @feesModify.
  ///
  /// In en, this message translates to:
  /// **'Modify Fees'**
  String get feesModify;

  /// No description provided for @feesModifyHint.
  ///
  /// In en, this message translates to:
  /// **'Give this student an additional discount.'**
  String get feesModifyHint;

  /// No description provided for @feesAdditionalDiscountField.
  ///
  /// In en, this message translates to:
  /// **'Additional discount (₹)'**
  String get feesAdditionalDiscountField;

  /// No description provided for @feesConcessionNoteField.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get feesConcessionNoteField;

  /// No description provided for @feesNewTotalPayable.
  ///
  /// In en, this message translates to:
  /// **'New Total Payable'**
  String get feesNewTotalPayable;

  /// No description provided for @feesAdjustSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get feesAdjustSave;

  /// No description provided for @feesProblemExceedsTotal.
  ///
  /// In en, this message translates to:
  /// **'Discount cannot exceed total fee'**
  String get feesProblemExceedsTotal;

  /// No description provided for @feesRevert.
  ///
  /// In en, this message translates to:
  /// **'Revert'**
  String get feesRevert;

  /// No description provided for @feesRevertTitle.
  ///
  /// In en, this message translates to:
  /// **'Revert the additional discount?'**
  String get feesRevertTitle;

  /// No description provided for @feesRevertMessage.
  ///
  /// In en, this message translates to:
  /// **'The additional discount and its note are removed, and the Total Payable goes back up. Receipts already issued stay as they are.'**
  String get feesRevertMessage;

  /// No description provided for @feesRevertConfirm.
  ///
  /// In en, this message translates to:
  /// **'Revert discount'**
  String get feesRevertConfirm;

  /// No description provided for @feesLineDiscountEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit discount'**
  String get feesLineDiscountEdit;

  /// No description provided for @feesLineDiscountEditLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit discount for {category}'**
  String feesLineDiscountEditLabel(String category);

  /// No description provided for @feesLineDiscountTitle.
  ///
  /// In en, this message translates to:
  /// **'Discount for {category}'**
  String feesLineDiscountTitle(String category);

  /// No description provided for @feesLineDiscountField.
  ///
  /// In en, this message translates to:
  /// **'Discount for this student (₹)'**
  String get feesLineDiscountField;

  /// No description provided for @feesLineDiscountMost.
  ///
  /// In en, this message translates to:
  /// **'The most you can give: {amount}'**
  String feesLineDiscountMost(String amount);

  /// No description provided for @feesInstalmentsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit amounts'**
  String get feesInstalmentsEdit;

  /// No description provided for @feesInstalmentsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit instalments'**
  String get feesInstalmentsEditTitle;

  /// No description provided for @feesInstalmentsEditMessage.
  ///
  /// In en, this message translates to:
  /// **'Share the Total Payable between the instalments. The due dates stay as the structure has them.'**
  String get feesInstalmentsEditMessage;

  /// No description provided for @feesInstalmentAmountField.
  ///
  /// In en, this message translates to:
  /// **'Instalment {number} amount (₹)'**
  String feesInstalmentAmountField(int number);

  /// No description provided for @feesInstalmentsAddUp.
  ///
  /// In en, this message translates to:
  /// **'The instalments add up to the Total Payable.'**
  String get feesInstalmentsAddUp;

  /// No description provided for @feesInstalmentsLeft.
  ///
  /// In en, this message translates to:
  /// **'Left to share: {amount}'**
  String feesInstalmentsLeft(String amount);

  /// No description provided for @feesInstalmentsOver.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String feesInstalmentsOver(String amount);

  /// No description provided for @feesAdjustSaved.
  ///
  /// In en, this message translates to:
  /// **'Fees updated successfully'**
  String get feesAdjustSaved;

  /// No description provided for @feesRevertSaved.
  ///
  /// In en, this message translates to:
  /// **'Additional discount reverted successfully'**
  String get feesRevertSaved;

  /// No description provided for @feesAdjustOutdated.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed these fees. They were read again.'**
  String get feesAdjustOutdated;

  /// No description provided for @errorFeeDiscountExceedsTotal.
  ///
  /// In en, this message translates to:
  /// **'Discount cannot exceed total fee'**
  String get errorFeeDiscountExceedsTotal;

  /// No description provided for @errorFeeInstalmentsDontAdd.
  ///
  /// In en, this message translates to:
  /// **'The instalments must add up to the Total Payable.'**
  String get errorFeeInstalmentsDontAdd;

  /// No description provided for @errorFeeAccountWouldOverpay.
  ///
  /// In en, this message translates to:
  /// **'This student has already paid more than the new Total Payable. Cancel a receipt, or give a smaller discount.'**
  String get errorFeeAccountWouldOverpay;

  /// No description provided for @errorFeeYearClosed.
  ///
  /// In en, this message translates to:
  /// **'This academic year is closed, so its fees cannot be changed.'**
  String get errorFeeYearClosed;

  /// No description provided for @feesRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get feesRecordPayment;

  /// No description provided for @feesPaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}. The receipt gets a number and the parent can download it.'**
  String feesPaymentHint(String amount);

  /// No description provided for @feesPaymentAmountField.
  ///
  /// In en, this message translates to:
  /// **'Amount received (₹)'**
  String get feesPaymentAmountField;

  /// No description provided for @feesPaymentDateField.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get feesPaymentDateField;

  /// No description provided for @feesPaymentModeField.
  ///
  /// In en, this message translates to:
  /// **'Payment mode'**
  String get feesPaymentModeField;

  /// No description provided for @feesPaymentReferenceField.
  ///
  /// In en, this message translates to:
  /// **'Reference number'**
  String get feesPaymentReferenceField;

  /// No description provided for @feesPaymentNoteField.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get feesPaymentNoteField;

  /// No description provided for @feesPaymentProofTitle.
  ///
  /// In en, this message translates to:
  /// **'Proof (optional)'**
  String get feesPaymentProofTitle;

  /// No description provided for @feesPaymentSave.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get feesPaymentSave;

  /// No description provided for @feesPaymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded. Receipt {number}.'**
  String feesPaymentRecorded(String number);

  /// No description provided for @feesProblemExceedsBalance.
  ///
  /// In en, this message translates to:
  /// **'That is more than the balance'**
  String get feesProblemExceedsBalance;

  /// No description provided for @feesProblemFutureDate.
  ///
  /// In en, this message translates to:
  /// **'The date cannot be in the future'**
  String get feesProblemFutureDate;

  /// No description provided for @feesProblemReference.
  ///
  /// In en, this message translates to:
  /// **'Enter the reference number'**
  String get feesProblemReference;

  /// No description provided for @feesReceiptCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel receipt'**
  String get feesReceiptCancel;

  /// No description provided for @feesReceiptCancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel receipt {number}'**
  String feesReceiptCancelLabel(String number);

  /// No description provided for @feesCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel receipt {number}'**
  String feesCancelTitle(String number);

  /// No description provided for @feesCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'The receipt stays in the history as Cancelled and the balance goes back up. The reason is kept in the audit log.'**
  String get feesCancelMessage;

  /// No description provided for @feesCancelReasonField.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get feesCancelReasonField;

  /// No description provided for @feesCancelReasonTooShort.
  ///
  /// In en, this message translates to:
  /// **'Give a reason of at least 5 characters'**
  String get feesCancelReasonTooShort;

  /// No description provided for @feesCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep receipt'**
  String get feesCancelKeep;

  /// No description provided for @feesCancelDone.
  ///
  /// In en, this message translates to:
  /// **'Receipt {number} cancelled.'**
  String feesCancelDone(String number);

  /// No description provided for @feesCancelAlready.
  ///
  /// In en, this message translates to:
  /// **'This receipt was already cancelled. The fees were read again.'**
  String get feesCancelAlready;

  /// No description provided for @errorFeeAmountExceedsBalance.
  ///
  /// In en, this message translates to:
  /// **'That is more than the balance still to pay.'**
  String get errorFeeAmountExceedsBalance;

  /// No description provided for @errorFeeAccountClosed.
  ///
  /// In en, this message translates to:
  /// **'This account is closed, so no payment can be recorded.'**
  String get errorFeeAccountClosed;

  /// No description provided for @errorFeeDateInFuture.
  ///
  /// In en, this message translates to:
  /// **'The payment date cannot be in the future.'**
  String get errorFeeDateInFuture;

  /// No description provided for @errorFeeDateBeforeYear.
  ///
  /// In en, this message translates to:
  /// **'The payment date is before the academic year starts.'**
  String get errorFeeDateBeforeYear;

  /// No description provided for @errorFeeProofInvalid.
  ///
  /// In en, this message translates to:
  /// **'The proof file could not be used. Remove it or choose another.'**
  String get errorFeeProofInvalid;

  /// No description provided for @errorFeeKeyReused.
  ///
  /// In en, this message translates to:
  /// **'This payment was changed after it was tried. Check it and record it again.'**
  String get errorFeeKeyReused;

  /// No description provided for @errorFeeKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'The payment could not be sent. Try again.'**
  String get errorFeeKeyRequired;

  /// No description provided for @errorFeePaymentInProgress.
  ///
  /// In en, this message translates to:
  /// **'The first try is still being recorded. Wait a moment, then tap Record payment again.'**
  String get errorFeePaymentInProgress;

  /// No description provided for @errorFeeAlreadyCancelled.
  ///
  /// In en, this message translates to:
  /// **'This receipt is already cancelled.'**
  String get errorFeeAlreadyCancelled;

  /// No description provided for @admissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Admissions'**
  String get admissionsTitle;

  /// No description provided for @admissionsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name or phone'**
  String get admissionsSearchHint;

  /// No description provided for @admissionsSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get admissionsSearchClear;

  /// No description provided for @admissionsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get admissionsLoadMore;

  /// No description provided for @admissionsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add enquiry'**
  String get admissionsAdd;

  /// No description provided for @admissionsFilterYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get admissionsFilterYear;

  /// No description provided for @admissionsFilterAnyYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get admissionsFilterAnyYear;

  /// No description provided for @admissionsFiltersHint.
  ///
  /// In en, this message translates to:
  /// **'Opens choices'**
  String get admissionsFiltersHint;

  /// No description provided for @admissionsGroupAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get admissionsGroupAll;

  /// No description provided for @admissionsGroupPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get admissionsGroupPending;

  /// No description provided for @admissionsGroupJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get admissionsGroupJoined;

  /// No description provided for @admissionsGroupEnded.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get admissionsGroupEnded;

  /// No description provided for @admissionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No enquiries yet'**
  String get admissionsEmptyTitle;

  /// No description provided for @admissionsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap Add enquiry to record the first one.'**
  String get admissionsEmptyMessage;

  /// No description provided for @admissionsNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No enquiries match \"{query}\"'**
  String admissionsNoMatchTitle(String query);

  /// No description provided for @admissionsNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or search by phone number or enquiry number.'**
  String get admissionsNoMatchMessage;

  /// No description provided for @admissionsEmptyTeacherMessage.
  ///
  /// In en, this message translates to:
  /// **'No enquiry has been given to you yet.'**
  String get admissionsEmptyTeacherMessage;

  /// No description provided for @admissionsNoFilterMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No enquiries in this selection'**
  String get admissionsNoFilterMatchTitle;

  /// No description provided for @admissionsNoFilterMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another year or status.'**
  String get admissionsNoFilterMatchMessage;

  /// No description provided for @admissionsCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get admissionsCall;

  /// No description provided for @admissionsWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get admissionsWhatsApp;

  /// No description provided for @admissionsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get admissionsEdit;

  /// No description provided for @admissionsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get admissionsDelete;

  /// No description provided for @admissionsCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'This phone could not open that. The number is {number}.'**
  String admissionsCannotOpen(String number);

  /// No description provided for @admissionsWhatsAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Hello, we are from {institution}. This is a follow up for {name} in {className} class.'**
  String admissionsWhatsAppMessage(String institution, String name, String className);

  /// No description provided for @admissionsClassAndNumber.
  ///
  /// In en, this message translates to:
  /// **'{className} · {number}'**
  String admissionsClassAndNumber(String className, String number);

  /// No description provided for @admissionsFollowUpOn.
  ///
  /// In en, this message translates to:
  /// **'Follow up on {date}'**
  String admissionsFollowUpOn(String date);

  /// No description provided for @admissionsAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name}'**
  String admissionsAssignedTo(String name);

  /// No description provided for @admissionsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this enquiry?'**
  String get admissionsDeleteTitle;

  /// No description provided for @admissionsDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be on the list.'**
  String admissionsDeleteMessage(String name);

  /// No description provided for @admissionsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get admissionsDeleteConfirm;

  /// No description provided for @admissionsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Enquiry for {name} deleted'**
  String admissionsDeleted(String name);

  /// No description provided for @enquiryStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get enquiryStatusNew;

  /// No description provided for @enquiryStatusFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow up'**
  String get enquiryStatusFollowUp;

  /// No description provided for @enquiryStatusVisited.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get enquiryStatusVisited;

  /// No description provided for @enquiryStatusInterested.
  ///
  /// In en, this message translates to:
  /// **'Interested'**
  String get enquiryStatusInterested;

  /// No description provided for @enquiryStatusAdmitted.
  ///
  /// In en, this message translates to:
  /// **'Admitted'**
  String get enquiryStatusAdmitted;

  /// No description provided for @enquiryStatusNotInterested.
  ///
  /// In en, this message translates to:
  /// **'Not interested'**
  String get enquiryStatusNotInterested;

  /// No description provided for @enquiryStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get enquiryStatusClosed;

  /// No description provided for @enquirySourceWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get enquirySourceWalkIn;

  /// No description provided for @enquirySourcePhoneCall.
  ///
  /// In en, this message translates to:
  /// **'Phone call'**
  String get enquirySourcePhoneCall;

  /// No description provided for @enquirySourceReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get enquirySourceReference;

  /// No description provided for @enquirySourceNewspaper.
  ///
  /// In en, this message translates to:
  /// **'Newspaper'**
  String get enquirySourceNewspaper;

  /// No description provided for @enquirySourcePamphlet.
  ///
  /// In en, this message translates to:
  /// **'Pamphlet'**
  String get enquirySourcePamphlet;

  /// No description provided for @enquirySourceHoarding.
  ///
  /// In en, this message translates to:
  /// **'Hoarding'**
  String get enquirySourceHoarding;

  /// No description provided for @enquirySourceWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get enquirySourceWebsite;

  /// No description provided for @enquirySourceSocialMedia.
  ///
  /// In en, this message translates to:
  /// **'Social media'**
  String get enquirySourceSocialMedia;

  /// No description provided for @enquirySourceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get enquirySourceOther;

  /// No description provided for @enquiryAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add enquiry'**
  String get enquiryAddTitle;

  /// No description provided for @enquiryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit enquiry'**
  String get enquiryEditTitle;

  /// No description provided for @enquirySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get enquirySave;

  /// No description provided for @enquirySaved.
  ///
  /// In en, this message translates to:
  /// **'Enquiry for {name} saved'**
  String enquirySaved(String name);

  /// No description provided for @enquiryDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Enquiry'**
  String get enquiryDetailTitle;

  /// No description provided for @enquiryDetailPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get enquiryDetailPhone;

  /// No description provided for @enquiryDetailAlternate.
  ///
  /// In en, this message translates to:
  /// **'Alternate number'**
  String get enquiryDetailAlternate;

  /// No description provided for @enquiryFollowUpAction.
  ///
  /// In en, this message translates to:
  /// **'Record follow-up'**
  String get enquiryFollowUpAction;

  /// No description provided for @enquiryFollowUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Record follow-up'**
  String get enquiryFollowUpTitle;

  /// No description provided for @enquiryFollowUpStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get enquiryFollowUpStatus;

  /// No description provided for @enquiryFollowUpSave.
  ///
  /// In en, this message translates to:
  /// **'Save follow-up'**
  String get enquiryFollowUpSave;

  /// No description provided for @enquiryFollowUpSaved.
  ///
  /// In en, this message translates to:
  /// **'Follow-up saved for {name}'**
  String enquiryFollowUpSaved(String name);

  /// No description provided for @enquiryFollowUpNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date is needed once the enquiry is Admitted, Not interested or Closed.'**
  String get enquiryFollowUpNoDate;

  /// No description provided for @enquiryConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert to student'**
  String get enquiryConvert;

  /// No description provided for @enquiryConvertedNote.
  ///
  /// In en, this message translates to:
  /// **'This enquiry became a student.'**
  String get enquiryConvertedNote;

  /// No description provided for @enquirySectionQuick.
  ///
  /// In en, this message translates to:
  /// **'The child'**
  String get enquirySectionQuick;

  /// No description provided for @enquirySectionMore.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get enquirySectionMore;

  /// No description provided for @enquirySectionParents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get enquirySectionParents;

  /// No description provided for @enquirySectionFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get enquirySectionFollowUp;

  /// No description provided for @enquiryFieldStudent.
  ///
  /// In en, this message translates to:
  /// **'Student name'**
  String get enquiryFieldStudent;

  /// No description provided for @enquiryFieldClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get enquiryFieldClass;

  /// No description provided for @enquiryFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get enquiryFieldEmail;

  /// No description provided for @enquiryFieldFatherName.
  ///
  /// In en, this message translates to:
  /// **'Father\'s name'**
  String get enquiryFieldFatherName;

  /// No description provided for @enquiryFieldMotherName.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s name'**
  String get enquiryFieldMotherName;

  /// No description provided for @enquiryFieldFatherPhone.
  ///
  /// In en, this message translates to:
  /// **'Father\'s phone'**
  String get enquiryFieldFatherPhone;

  /// No description provided for @enquiryFieldMotherPhone.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s phone'**
  String get enquiryFieldMotherPhone;

  /// No description provided for @enquiryFieldFatherOccupation.
  ///
  /// In en, this message translates to:
  /// **'Father\'s occupation'**
  String get enquiryFieldFatherOccupation;

  /// No description provided for @enquiryFieldMotherOccupation.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s occupation'**
  String get enquiryFieldMotherOccupation;

  /// No description provided for @enquiryFieldAddress.
  ///
  /// In en, this message translates to:
  /// **'Residential address'**
  String get enquiryFieldAddress;

  /// No description provided for @enquiryFieldPreviousSchool.
  ///
  /// In en, this message translates to:
  /// **'Previous school'**
  String get enquiryFieldPreviousSchool;

  /// No description provided for @enquiryFieldSource.
  ///
  /// In en, this message translates to:
  /// **'How they heard of us'**
  String get enquiryFieldSource;

  /// No description provided for @enquiryFieldSourceDetail.
  ///
  /// In en, this message translates to:
  /// **'Source details'**
  String get enquiryFieldSourceDetail;

  /// No description provided for @enquiryFieldFollowUpDate.
  ///
  /// In en, this message translates to:
  /// **'Follow-up date'**
  String get enquiryFieldFollowUpDate;

  /// No description provided for @enquiryFieldRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get enquiryFieldRemarks;

  /// No description provided for @enquiryFieldAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get enquiryFieldAssignedTo;

  /// No description provided for @enquiryUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get enquiryUnassigned;

  /// No description provided for @errorEnquiryNotFound.
  ///
  /// In en, this message translates to:
  /// **'This enquiry could not be found. It may have been deleted.'**
  String get errorEnquiryNotFound;

  /// No description provided for @errorStudentEnquiryAlreadyConverted.
  ///
  /// In en, this message translates to:
  /// **'This enquiry already became a student, so it cannot be converted again.'**
  String get errorStudentEnquiryAlreadyConverted;

  /// No description provided for @errorStudentEnquiryNotAdmitted.
  ///
  /// In en, this message translates to:
  /// **'Only an enquiry marked Admitted can be converted to a student.'**
  String get errorStudentEnquiryNotAdmitted;

  /// No description provided for @errorEnquiryAlreadyConverted.
  ///
  /// In en, this message translates to:
  /// **'This enquiry already became a student, so it cannot be changed.'**
  String get errorEnquiryAlreadyConverted;

  /// No description provided for @errorEnquiryFollowUpPast.
  ///
  /// In en, this message translates to:
  /// **'The follow-up date cannot be in the past.'**
  String get errorEnquiryFollowUpPast;

  /// No description provided for @errorEnquiryYearNotActive.
  ///
  /// In en, this message translates to:
  /// **'This school has no current academic year. Make one current in School setup.'**
  String get errorEnquiryYearNotActive;

  /// No description provided for @errorEnquiryNoClasses.
  ///
  /// In en, this message translates to:
  /// **'Add a class to this school before adding an enquiry.'**
  String get errorEnquiryNoClasses;

  /// No description provided for @adsManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Ads management'**
  String get adsManageTitle;

  /// No description provided for @adsTitle.
  ///
  /// In en, this message translates to:
  /// **'Advertisements'**
  String get adsTitle;

  /// No description provided for @adsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add banner'**
  String get adsAdd;

  /// No description provided for @adsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No banners added yet'**
  String get adsEmptyTitle;

  /// No description provided for @adsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap Add banner to add an advertisement banner for the home screen.'**
  String get adsEmptyMessage;

  /// No description provided for @adLive.
  ///
  /// In en, this message translates to:
  /// **'Showing now'**
  String get adLive;

  /// No description provided for @adNotLive.
  ///
  /// In en, this message translates to:
  /// **'Not showing'**
  String get adNotLive;

  /// No description provided for @adDates.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String adDates(String start, String end);

  /// No description provided for @adAudienceEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get adAudienceEveryone;

  /// No description provided for @adAudienceParents.
  ///
  /// In en, this message translates to:
  /// **'Parents and students'**
  String get adAudienceParents;

  /// No description provided for @adAudienceStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get adAudienceStaff;

  /// No description provided for @adPictureLabel.
  ///
  /// In en, this message translates to:
  /// **'Banner picture: {title}'**
  String adPictureLabel(String title);

  /// No description provided for @adEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit banner'**
  String get adEdit;

  /// No description provided for @adDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove banner'**
  String get adDelete;

  /// No description provided for @adCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy image link'**
  String get adCopyLink;

  /// No description provided for @adLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Image link copied'**
  String get adLinkCopied;

  /// No description provided for @adDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this banner?'**
  String get adDeleteTitle;

  /// No description provided for @adDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this advertisement banner?'**
  String get adDeleteMessage;

  /// No description provided for @adDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get adDeleteConfirm;

  /// No description provided for @adDeleted.
  ///
  /// In en, this message translates to:
  /// **'Banner removed'**
  String get adDeleted;

  /// No description provided for @adAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New banner'**
  String get adAddTitle;

  /// No description provided for @adEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit banner'**
  String get adEditTitle;

  /// No description provided for @adFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get adFieldTitle;

  /// No description provided for @adFieldLink.
  ///
  /// In en, this message translates to:
  /// **'Link (optional)'**
  String get adFieldLink;

  /// No description provided for @adFieldLinkHelper.
  ///
  /// In en, this message translates to:
  /// **'Starts with https://'**
  String get adFieldLinkHelper;

  /// No description provided for @adFieldStart.
  ///
  /// In en, this message translates to:
  /// **'Starts on'**
  String get adFieldStart;

  /// No description provided for @adFieldEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends on'**
  String get adFieldEnd;

  /// No description provided for @adFieldAudience.
  ///
  /// In en, this message translates to:
  /// **'Shown to'**
  String get adFieldAudience;

  /// No description provided for @adFieldOrder.
  ///
  /// In en, this message translates to:
  /// **'Display order'**
  String get adFieldOrder;

  /// No description provided for @adFieldOrderHelper.
  ///
  /// In en, this message translates to:
  /// **'Lower numbers come first. 0 to 999.'**
  String get adFieldOrderHelper;

  /// No description provided for @adFieldPicture.
  ///
  /// In en, this message translates to:
  /// **'Banner picture'**
  String get adFieldPicture;

  /// No description provided for @adPictureChooseInstitution.
  ///
  /// In en, this message translates to:
  /// **'Choose an Institution first, then add the picture.'**
  String get adPictureChooseInstitution;

  /// No description provided for @adPictureFromLink.
  ///
  /// In en, this message translates to:
  /// **'Or copy a picture from a link'**
  String get adPictureFromLink;

  /// No description provided for @adPictureLinkField.
  ///
  /// In en, this message translates to:
  /// **'Image link'**
  String get adPictureLinkField;

  /// No description provided for @adPictureUseLink.
  ///
  /// In en, this message translates to:
  /// **'Use this link'**
  String get adPictureUseLink;

  /// No description provided for @adPictureCopied.
  ///
  /// In en, this message translates to:
  /// **'Picture copied from {url}'**
  String adPictureCopied(String url);

  /// No description provided for @adPictureRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove picture'**
  String get adPictureRemove;

  /// No description provided for @adSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get adSave;

  /// No description provided for @adSaved.
  ///
  /// In en, this message translates to:
  /// **'Banner saved'**
  String get adSaved;

  /// No description provided for @adUploadingWait.
  ///
  /// In en, this message translates to:
  /// **'Wait for the picture to finish before saving.'**
  String get adUploadingWait;

  /// No description provided for @errorAdNotFound.
  ///
  /// In en, this message translates to:
  /// **'This banner no longer exists.'**
  String get errorAdNotFound;

  /// No description provided for @errorAdScopeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Only an Owner can add or change a banner of the whole Society. An Admin works with the banners of their Institution.'**
  String get errorAdScopeNotAllowed;

  /// No description provided for @errorAdEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end date is before the start date.'**
  String get errorAdEndBeforeStart;

  /// No description provided for @errorAdUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an address that starts with https://'**
  String get errorAdUrlInvalid;

  /// No description provided for @errorAdPictureRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a banner picture.'**
  String get errorAdPictureRequired;

  /// No description provided for @errorAdPictureInvalid.
  ///
  /// In en, this message translates to:
  /// **'This picture can\'t be used. Choose another.'**
  String get errorAdPictureInvalid;

  /// No description provided for @errorAdNoInstitutions.
  ///
  /// In en, this message translates to:
  /// **'There is no Institution to add a banner for.'**
  String get errorAdNoInstitutions;

  /// No description provided for @errorAdUrlNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This address can\'t be used. Use a public https address of a picture.'**
  String get errorAdUrlNotAllowed;

  /// No description provided for @errorAdUrlFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be read from this address. Check it and try again.'**
  String get errorAdUrlFetchFailed;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Notes'**
  String get notesTitle;

  /// No description provided for @notesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get notesAdd;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Notes you write are private. No one else can read them.'**
  String get notesEmptyMessage;

  /// No description provided for @notesPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get notesPinned;

  /// No description provided for @noteTitle.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteTitle;

  /// No description provided for @noteAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get noteAddTitle;

  /// No description provided for @noteEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get noteEditTitle;

  /// No description provided for @noteFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get noteFieldTitle;

  /// No description provided for @noteFieldContent.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteFieldContent;

  /// No description provided for @noteSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get noteSave;

  /// No description provided for @noteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get noteSaved;

  /// No description provided for @notePin.
  ///
  /// In en, this message translates to:
  /// **'Pin note'**
  String get notePin;

  /// No description provided for @noteUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin note'**
  String get noteUnpin;

  /// No description provided for @noteEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get noteEdit;

  /// No description provided for @noteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get noteDelete;

  /// No description provided for @noteDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get noteDeleteTitle;

  /// No description provided for @noteDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The note is deleted for good.'**
  String get noteDeleteMessage;

  /// No description provided for @noteDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get noteDeleteConfirm;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get noteDeleted;

  /// No description provided for @noteUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {when}'**
  String noteUpdated(String when);

  /// No description provided for @errorNoteNotFound.
  ///
  /// In en, this message translates to:
  /// **'This note no longer exists.'**
  String get errorNoteNotFound;

  /// No description provided for @checklistsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Checklists'**
  String get checklistsTitle;

  /// No description provided for @checklistsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add checklist'**
  String get checklistsAdd;

  /// No description provided for @checklistsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No checklists yet'**
  String get checklistsEmptyTitle;

  /// No description provided for @checklistsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Checklists you make are private. No one else can read them.'**
  String get checklistsEmptyMessage;

  /// No description provided for @checklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String checklistProgress(int done, int total);

  /// No description provided for @checklistProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'{title}, {done} of {total} points done'**
  String checklistProgressLabel(String title, int done, int total);

  /// No description provided for @checklistStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get checklistStatusCompleted;

  /// No description provided for @checklistStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get checklistStatusInProgress;

  /// No description provided for @checklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklistTitle;

  /// No description provided for @checklistNoPoints.
  ///
  /// In en, this message translates to:
  /// **'This checklist has no points.'**
  String get checklistNoPoints;

  /// No description provided for @checklistAddPoint.
  ///
  /// In en, this message translates to:
  /// **'Add point'**
  String get checklistAddPoint;

  /// No description provided for @checklistAddPointTitle.
  ///
  /// In en, this message translates to:
  /// **'New point'**
  String get checklistAddPointTitle;

  /// No description provided for @checklistAddPointMessage.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get checklistAddPointMessage;

  /// No description provided for @checklistPointLabel.
  ///
  /// In en, this message translates to:
  /// **'Point'**
  String get checklistPointLabel;

  /// No description provided for @checklistPointTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write the point.'**
  String get checklistPointTooShort;

  /// No description provided for @checklistPointAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get checklistPointAdd;

  /// No description provided for @checklistRemovePoint.
  ///
  /// In en, this message translates to:
  /// **'Remove point'**
  String get checklistRemovePoint;

  /// No description provided for @checklistMarkAllDone.
  ///
  /// In en, this message translates to:
  /// **'Mark all done'**
  String get checklistMarkAllDone;

  /// No description provided for @checklistRename.
  ///
  /// In en, this message translates to:
  /// **'Rename checklist'**
  String get checklistRename;

  /// No description provided for @checklistRenameMessage.
  ///
  /// In en, this message translates to:
  /// **'Give the checklist a new name.'**
  String get checklistRenameMessage;

  /// No description provided for @checklistNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get checklistNameLabel;

  /// No description provided for @checklistNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write a name.'**
  String get checklistNameTooShort;

  /// No description provided for @checklistRenameConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get checklistRenameConfirm;

  /// No description provided for @checklistDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete checklist'**
  String get checklistDelete;

  /// No description provided for @checklistDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this checklist?'**
  String get checklistDeleteTitle;

  /// No description provided for @checklistDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The checklist and its points are deleted for good.'**
  String get checklistDeleteMessage;

  /// No description provided for @checklistDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get checklistDeleteConfirm;

  /// No description provided for @checklistDeleted.
  ///
  /// In en, this message translates to:
  /// **'Checklist deleted'**
  String get checklistDeleted;

  /// No description provided for @checklistAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New checklist'**
  String get checklistAddTitle;

  /// No description provided for @checklistFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get checklistFieldTitle;

  /// No description provided for @checklistPointN.
  ///
  /// In en, this message translates to:
  /// **'Point {number}'**
  String checklistPointN(int number);

  /// No description provided for @checklistAddAnotherPoint.
  ///
  /// In en, this message translates to:
  /// **'Add another point'**
  String get checklistAddAnotherPoint;

  /// No description provided for @checklistSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get checklistSave;

  /// No description provided for @checklistSaved.
  ///
  /// In en, this message translates to:
  /// **'Checklist saved'**
  String get checklistSaved;

  /// No description provided for @checklistNeedsPoint.
  ///
  /// In en, this message translates to:
  /// **'Add at least one point.'**
  String get checklistNeedsPoint;

  /// No description provided for @checklistTooManyPoints.
  ///
  /// In en, this message translates to:
  /// **'A checklist holds up to 100 points.'**
  String get checklistTooManyPoints;

  /// No description provided for @errorChecklistNotFound.
  ///
  /// In en, this message translates to:
  /// **'This checklist no longer exists.'**
  String get errorChecklistNotFound;

  /// No description provided for @inboxSend.
  ///
  /// In en, this message translates to:
  /// **'Send notification'**
  String get inboxSend;

  /// No description provided for @sendNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Send notification'**
  String get sendNotificationTitle;

  /// No description provided for @sendNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Notify {name}'**
  String sendNotifyTitle(String name);

  /// No description provided for @sendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get sendTo;

  /// No description provided for @sendToHint.
  ///
  /// In en, this message translates to:
  /// **'Choose who gets it'**
  String get sendToHint;

  /// No description provided for @sendToPerson.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get sendToPerson;

  /// No description provided for @sendAudienceAll.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get sendAudienceAll;

  /// No description provided for @sendAudienceTeachers.
  ///
  /// In en, this message translates to:
  /// **'Only teachers'**
  String get sendAudienceTeachers;

  /// No description provided for @sendAudienceStudents.
  ///
  /// In en, this message translates to:
  /// **'Only students and parents'**
  String get sendAudienceStudents;

  /// No description provided for @sendAudienceSection.
  ///
  /// In en, this message translates to:
  /// **'Students of one section'**
  String get sendAudienceSection;

  /// No description provided for @sendInstitution.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get sendInstitution;

  /// No description provided for @sendAllInstitutions.
  ///
  /// In en, this message translates to:
  /// **'All my institutions'**
  String get sendAllInstitutions;

  /// No description provided for @sendSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get sendSection;

  /// No description provided for @sendSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a section'**
  String get sendSectionHint;

  /// No description provided for @sendNoSections.
  ///
  /// In en, this message translates to:
  /// **'You have no section to send to.'**
  String get sendNoSections;

  /// No description provided for @sendNoAudiences.
  ///
  /// In en, this message translates to:
  /// **'You cannot send notifications.'**
  String get sendNoAudiences;

  /// No description provided for @sendFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get sendFieldTitle;

  /// No description provided for @sendFieldBody.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sendFieldBody;

  /// No description provided for @sendAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendAction;

  /// No description provided for @sendSent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Sent, but there was nobody to tell.} =1{Sent to {count} person.} other{Sent to {count} people.}}'**
  String sendSent(int count);

  /// No description provided for @errorAudienceNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t send to this audience.'**
  String get errorAudienceNotAllowed;

  /// No description provided for @errorSendNotFound.
  ///
  /// In en, this message translates to:
  /// **'That section or person is no longer available.'**
  String get errorSendNotFound;

  /// No description provided for @aiChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat Buddy'**
  String get aiChatTitle;

  /// No description provided for @aiChatOpen.
  ///
  /// In en, this message translates to:
  /// **'Chat Buddy'**
  String get aiChatOpen;

  /// No description provided for @aiChatGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hey {name}! What would you like to explore today?'**
  String aiChatGreeting(String name);

  /// No description provided for @aiChatInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get aiChatInputLabel;

  /// No description provided for @aiChatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type or tap the mic'**
  String get aiChatInputHint;

  /// No description provided for @aiChatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get aiChatSend;

  /// No description provided for @aiChatThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get aiChatThinking;

  /// No description provided for @aiChatYouSaid.
  ///
  /// In en, this message translates to:
  /// **'You said'**
  String get aiChatYouSaid;

  /// No description provided for @aiChatBuddySaid.
  ///
  /// In en, this message translates to:
  /// **'Chat Buddy said'**
  String get aiChatBuddySaid;

  /// No description provided for @aiChatQuestionsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No questions left today} =1{{count} question left today} other{{count} questions left today}}'**
  String aiChatQuestionsLeft(int count);

  /// No description provided for @errorAiDisabled.
  ///
  /// In en, this message translates to:
  /// **'The assistant is not available for this school.'**
  String get errorAiDisabled;

  /// No description provided for @errorAiDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily query limit reached.'**
  String get errorAiDailyLimit;

  /// No description provided for @errorAiMonthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly AI limit reached for this school.'**
  String get errorAiMonthlyLimit;

  /// No description provided for @errorAiPaused.
  ///
  /// In en, this message translates to:
  /// **'The assistant is paused for now. Try again later.'**
  String get errorAiPaused;

  /// No description provided for @errorAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The assistant is busy, please try again.'**
  String get errorAiUnavailable;

  /// No description provided for @aiVoiceListening.
  ///
  /// In en, this message translates to:
  /// **'I\'m listening\nSpeak naturally'**
  String get aiVoiceListening;

  /// No description provided for @aiVoiceMicStart.
  ///
  /// In en, this message translates to:
  /// **'Speak your question'**
  String get aiVoiceMicStart;

  /// No description provided for @aiVoiceMicStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get aiVoiceMicStop;

  /// No description provided for @aiVoiceSpeakerOn.
  ///
  /// In en, this message translates to:
  /// **'Read answers aloud'**
  String get aiVoiceSpeakerOn;

  /// No description provided for @aiVoiceSpeakerOff.
  ///
  /// In en, this message translates to:
  /// **'Stop reading answers aloud'**
  String get aiVoiceSpeakerOff;

  /// No description provided for @errorVoicePermission.
  ///
  /// In en, this message translates to:
  /// **'Mic permission is needed to use voice input'**
  String get errorVoicePermission;

  /// No description provided for @errorVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available on this device'**
  String get errorVoiceUnavailable;

  /// No description provided for @errorVoiceNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'No speech detected. Please try again.'**
  String get errorVoiceNoSpeech;

  /// No description provided for @aiLessonExample.
  ///
  /// In en, this message translates to:
  /// **'Think of it like this'**
  String get aiLessonExample;

  /// No description provided for @aiLessonPicture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get aiLessonPicture;

  /// No description provided for @aiLessonFormula.
  ///
  /// In en, this message translates to:
  /// **'Written as'**
  String get aiLessonFormula;

  /// No description provided for @aiLessonSteps.
  ///
  /// In en, this message translates to:
  /// **'Step by step'**
  String get aiLessonSteps;

  /// No description provided for @aiLessonTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get aiLessonTurn;

  /// No description provided for @aiFollowSimpler.
  ///
  /// In en, this message translates to:
  /// **'Explain more simply'**
  String get aiFollowSimpler;

  /// No description provided for @aiFollowExample.
  ///
  /// In en, this message translates to:
  /// **'Show an example'**
  String get aiFollowExample;

  /// No description provided for @aiFollowQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz me'**
  String get aiFollowQuiz;

  /// No description provided for @aiReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get aiReport;

  /// No description provided for @aiReportedLabel.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get aiReportedLabel;

  /// No description provided for @aiReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this answer'**
  String get aiReportTitle;

  /// No description provided for @aiReportQuestion.
  ///
  /// In en, this message translates to:
  /// **'What was wrong with this answer?'**
  String get aiReportQuestion;

  /// No description provided for @aiReportWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong answer'**
  String get aiReportWrong;

  /// No description provided for @aiReportUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Suspicious or unsafe'**
  String get aiReportUnsafe;

  /// No description provided for @aiReportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get aiReportOther;

  /// No description provided for @aiReportComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get aiReportComment;

  /// No description provided for @aiReportCommentMissing.
  ///
  /// In en, this message translates to:
  /// **'Tell us what was wrong.'**
  String get aiReportCommentMissing;

  /// No description provided for @aiReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get aiReportSend;

  /// No description provided for @aiReportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks. BravyNix will look at this answer.'**
  String get aiReportSent;

  /// No description provided for @aiReportAlready.
  ///
  /// In en, this message translates to:
  /// **'You have already reported this answer.'**
  String get aiReportAlready;

  /// No description provided for @errorAiReportNotFound.
  ///
  /// In en, this message translates to:
  /// **'This answer is no longer in today\'s chat.'**
  String get errorAiReportNotFound;

  /// No description provided for @aiReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI reports'**
  String get aiReportsTitle;

  /// No description provided for @aiReportsIntro.
  ///
  /// In en, this message translates to:
  /// **'Answers of the AI assistant that students or parents reported. You see why and what BravyNix did, never the chat.'**
  String get aiReportsIntro;

  /// No description provided for @aiReportsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No AI reports'**
  String get aiReportsEmptyTitle;

  /// No description provided for @aiReportsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No student or parent has reported an answer.'**
  String get aiReportsEmptyMessage;

  /// No description provided for @aiReportsEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No report has this status.'**
  String get aiReportsEmptyFiltered;

  /// No description provided for @aiReportsStatusAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get aiReportsStatusAll;

  /// No description provided for @aiReportStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get aiReportStatusNew;

  /// No description provided for @aiReportStatusInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get aiReportStatusInReview;

  /// No description provided for @aiReportStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get aiReportStatusResolved;

  /// No description provided for @aiReportDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'AI report'**
  String get aiReportDetailTitle;

  /// No description provided for @aiReportReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get aiReportReasonLabel;

  /// No description provided for @aiReportReportedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Reported on'**
  String get aiReportReportedOnLabel;

  /// No description provided for @aiReportsCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment from the student or parent'**
  String get aiReportsCommentLabel;

  /// No description provided for @aiReportAnswerTitle.
  ///
  /// In en, this message translates to:
  /// **'The reported answer'**
  String get aiReportAnswerTitle;

  /// No description provided for @aiReportWhatWasDone.
  ///
  /// In en, this message translates to:
  /// **'What BravyNix did'**
  String get aiReportWhatWasDone;

  /// No description provided for @aiReportResolvedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Resolved on'**
  String get aiReportResolvedOnLabel;

  /// No description provided for @aiReportChatDeleted.
  ///
  /// In en, this message translates to:
  /// **'The reported answer and the chat were deleted when the report was resolved.'**
  String get aiReportChatDeleted;

  /// No description provided for @aiReportWaiting.
  ///
  /// In en, this message translates to:
  /// **'BravyNix has not looked at this report yet.'**
  String get aiReportWaiting;

  /// No description provided for @aiReportInReviewNote.
  ///
  /// In en, this message translates to:
  /// **'BravyNix is looking at this report.'**
  String get aiReportInReviewNote;

  /// No description provided for @errorAiReportMissing.
  ///
  /// In en, this message translates to:
  /// **'This report could not be found. It may belong to another school.'**
  String get errorAiReportMissing;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi', 'kn', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
