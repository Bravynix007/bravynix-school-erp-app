import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/app/shell/app_shell.dart';
import 'package:bravynix_school_erp/features/academic_years/presentation/view/academic_year_form_page.dart';
import 'package:bravynix_school_erp/features/academic_years/presentation/view/academic_years_page.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiries_page.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_follow_up_page.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_form_page.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_page.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ad_form_page.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ads_page.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_chat_page.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/view/ai_report_page.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/view/ai_reports_page.dart';
import 'package:bravynix_school_erp/features/announcements/presentation/bloc/send_notification_bloc.dart'
    show NotifyTarget;
import 'package:bravynix_school_erp/features/announcements/presentation/view/send_notification_page.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/view/attendance_calendar_page.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/view/attendance_page.dart';
import 'package:bravynix_school_erp/features/audit/presentation/view/audit_page.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/login/view/login_page.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_chooser_page.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/auth/presentation/splash/splash_page.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklist_form_page.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklist_page.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklists_page.dart';
import 'package:bravynix_school_erp/features/classes/presentation/view/class_bulk_page.dart';
import 'package:bravynix_school_erp/features/classes/presentation/view/class_form_page.dart';
import 'package:bravynix_school_erp/features/classes/presentation/view/classes_page.dart';
import 'package:bravynix_school_erp/features/classroom/presentation/view/classroom_page.dart';
import 'package:bravynix_school_erp/features/classroom/presentation/view/classroom_student_page.dart';
import 'package:bravynix_school_erp/features/diary/presentation/view/diary_page.dart';
import 'package:bravynix_school_erp/features/events/presentation/view/event_form_page.dart';
import 'package:bravynix_school_erp/features/events/presentation/view/event_page.dart';
import 'package:bravynix_school_erp/features/events/presentation/view/events_page.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/datesheet_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_form_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_results_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_schedule_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exams_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_of_notice_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_to_verify_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_form_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_marks_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_results_page.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_receipt_preview_page.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_receipt_settings_page.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_structure_form_page.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fees_page.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/student_fees_page.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/viewed_file.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_viewer_page.dart';
import 'package:bravynix_school_erp/features/gallery/presentation/component_gallery_page.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/view/grade_band_form_page.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/view/grade_bands_page.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_page.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:bravynix_school_erp/features/imports/presentation/view/import_page.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_form_page.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_page.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institutions_page.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/presentation/view/note_form_page.dart';
import 'package:bravynix_school_erp/features/notes/presentation/view/note_page.dart';
import 'package:bravynix_school_erp/features/notes/presentation/view/notes_page.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart' show InboxItem;
import 'package:bravynix_school_erp/features/notifications/presentation/view/inbox_page.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notice_page.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notification_settings_page.dart';
import 'package:bravynix_school_erp/features/platform_dues/domain/platform_dues_repository.dart';
import 'package:bravynix_school_erp/features/platform_dues/presentation/view/platform_due_page.dart';
import 'package:bravynix_school_erp/features/platform_dues/presentation/view/platform_dues_page.dart';
import 'package:bravynix_school_erp/features/profile/presentation/profile_page.dart';
import 'package:bravynix_school_erp/features/school_setup/presentation/school_setup_page.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_day.dart';
import 'package:bravynix_school_erp/features/sections/presentation/view/section_form_page.dart';
import 'package:bravynix_school_erp/features/sections/presentation/view/sections_page.dart';
import 'package:bravynix_school_erp/features/staff/presentation/view/staff_form_page.dart';
import 'package:bravynix_school_erp/features/staff/presentation/view/staff_own_profile_page.dart';
import 'package:bravynix_school_erp/features/staff/presentation/view/staff_page.dart';
import 'package:bravynix_school_erp/features/staff/presentation/view/staff_profile_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/guardian_form_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_form_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_move_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_profile_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_promote_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/students_page.dart';
import 'package:bravynix_school_erp/features/subjects/presentation/view/subject_form_page.dart';
import 'package:bravynix_school_erp/features/subjects/presentation/view/subjects_page.dart';
import 'package:bravynix_school_erp/features/time_slots/presentation/view/time_slot_form_page.dart';
import 'package:bravynix_school_erp/features/time_slots/presentation/view/time_slots_page.dart';
import 'package:bravynix_school_erp/features/timetable/presentation/view/entry_form_page.dart';
import 'package:bravynix_school_erp/features/timetable/presentation/view/timetable_page.dart';
import 'package:bravynix_school_erp/features/update_required/presentation/update_required_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// Where the session state sends a location, or null to stay. Pure, so it is
/// unit tested on its own. Screens are hidden by role for convenience only;
/// the API checks every call (system design 13).
String? sessionRedirect(SessionState session, String location) {
  if (location == AppRoutes.updateRequired) return null;
  // The gallery route exists only in non-release builds.
  if (!kReleaseMode && location == AppRoutes.gallery) return null;
  return switch (session) {
    SessionUnknown() || SessionRestoreFailed() => location == AppRoutes.splash ? null : AppRoutes.splash,
    SessionUnauthenticated() => location == AppRoutes.login ? null : AppRoutes.login,
    // Nothing but the chooser until a role is active; it also says when the account has none.
    SessionAuthenticated(:final session) when session.activeContext == null =>
      location == AppRoutes.chooseRole ? null : AppRoutes.chooseRole,
    SessionAuthenticated() => AppRoutes.public.contains(location) ? AppRoutes.home : null,
  };
}

/// The academic year form needs the Institution and year the list passes as `extra`; opened any other way there is
/// nothing to show, so it goes back to the list. Pure, like [sessionRedirect].
String? academicYearFormRedirect(Object? extra) => extra is AcademicYearFormArgs ? null : AppRoutes.academicYears;

/// The period form needs the Institution and period the list passes as `extra`; opened any other way it goes back to
/// the list.
String? timeSlotFormRedirect(Object? extra) => extra is TimeSlotFormArgs ? null : AppRoutes.timeSlots;

/// The grade band form needs the Institution and band the list passes as `extra`; opened any other way it goes back to
/// the list.
String? gradeBandFormRedirect(Object? extra) => extra is GradeBandFormArgs ? null : AppRoutes.gradeBands;

/// One note is read from the list, which passes it as `extra`; opened any other way it goes back to the list.
String? noteRedirect(Object? extra) => extra is Note ? null : AppRoutes.notes;

/// A notice is read from the inbox, which passes it as `extra`; opened any other way it goes back to the inbox.
String? noticeRedirect(Object? extra) => extra is InboxItem ? null : AppRoutes.inbox;

/// The fees structure form needs the Institution, filter and structure Manage Fees passes as `extra`; opened any other
/// way it goes back to Manage Fees.
String? feeFormRedirect(Object? extra) => extra is FeeFormArgs ? null : AppRoutes.fees;

/// The preview shows the PDF its screen passes as `extra`; opened any other way it goes back there.
String? feeReceiptPreviewRedirect(Object? extra) => extra is Uint8List ? null : AppRoutes.feeReceipt;

/// The exam form needs the Institution, exam and year the list passes as `extra`; opened any other way it goes back to
/// the list.
String? examFormRedirect(Object? extra) => extra is ExamFormArgs ? null : AppRoutes.exams;

/// The datesheet needs the exam the list passes as `extra`; opened any other way it goes back to the exams.
String? datesheetRedirect(Object? extra) => extra is Exam ? null : AppRoutes.exams;

/// The results need the exam the list passes as `extra`; opened any other way they go back to the exams.
String? examResultsRedirect(Object? extra) => extra is Exam ? null : AppRoutes.exams;

/// One student's marks need the exam, the student and their papers, which the results pass as `extra`; opened any other
/// way they go back home.
String? studentMarksRedirect(Object? extra) => extra is StudentMarksArgs ? null : AppRoutes.home;

/// A student's results for staff need the student the profile passes as `extra`; opened any other way they go back home.
String? studentResultsRedirect(Object? extra) => extra is StudentResultsArgs ? null : AppRoutes.home;

/// The marks of a paper need the paper the screen that opens them passes as `extra`; opened any other way they go back
/// home.
String? marksSheetRedirect(Object? extra) => extra is MarksSheetArgs ? null : AppRoutes.home;

/// The paper form needs the exam, and the paper to change, that the datesheet passes as `extra`; opened any other way it
/// goes back to the exams.
String? examPaperFormRedirect(Object? extra) => extra is PaperFormArgs ? null : AppRoutes.exams;

/// The section timetable needs the section the list passes as `extra`; opened any other way it goes back home.
String? sectionTimetableRedirect(Object? extra) => extra is SectionTimetableArgs ? null : AppRoutes.home;

/// The entry form needs the section and Institution the week passes as `extra`; opened any other way it goes home.
String? timetableEntryFormRedirect(Object? extra) => extra is EntryFormArgs ? null : AppRoutes.home;

/// The event form needs the event to change, or none to add, which the screen behind it hands over; opened any other way
/// it goes back to the events, so an Edit that lost its event cannot open as an Add.
String? eventFormRedirect(Object? extra) => extra is EventFormArgs ? null : AppRoutes.events;

/// The class forms need the Institution the list passes as `extra`; opened any other way they go back to the list.
String? classFormRedirect(Object? extra) => extra is ClassFormArgs ? null : AppRoutes.classes;

String? classBulkRedirect(Object? extra) => extra is ClassBulkArgs ? null : AppRoutes.classes;

/// The sections page needs the class, and the section form the class and its sections; opened any other way they go back
/// to the class list.
String? classSectionsRedirect(Object? extra) => extra is SectionsArgs ? null : AppRoutes.classes;

String? sectionFormRedirect(Object? extra) => extra is SectionFormArgs ? null : AppRoutes.classes;

/// The subject form needs the subject (or none, to add) the list passes as `extra`; opened any other way it goes back
/// to the list, so an Edit that lost its subject cannot open as an Add.
String? subjectFormRedirect(Object? extra) => extra is SubjectFormArgs ? null : AppRoutes.subjects;

/// The student form needs the Institution the screen behind it hands over.
String? studentFormRedirect(Object? extra) => extra is StudentFormArgs ? null : AppRoutes.students;

/// The guardian form needs the student, and the guardian when editing, that the profile hands over.
String? guardianFormRedirect(Object? extra) => extra is GuardianFormArgs ? null : AppRoutes.students;

/// The follow-up form needs the enquiry to follow up, which the screen behind it hands over; opened any other way it
/// goes back to the list.
String? enquiryFollowUpRedirect(Object? extra) => extra is Enquiry ? null : AppRoutes.admissions;

/// The enquiry form needs the Institution to add to; opened without it, it goes back to the list.
String? enquiryFormRedirect(Object? extra) => extra is EnquiryFormArgs ? null : AppRoutes.admissions;

/// A student's attendance needs the student the profile hands over.
String? studentAttendanceRedirect(Object? extra) => extra is StudentAttendanceArgs ? null : AppRoutes.home;

/// A student's Fees tab needs the student the profile hands over.
String? studentFeesRedirect(Object? extra) => extra is StudentFeesArgs ? null : AppRoutes.home;

/// The move form needs the student the list hands over.
String? studentMoveRedirect(Object? extra) => extra is StudentMoveArgs ? null : AppRoutes.students;

/// The promotion form needs who is promoted, which the list hands over.
String? studentPromoteRedirect(Object? extra) => extra is StudentPromoteArgs ? null : AppRoutes.students;

/// An upload needs the Institution whose list it was opened from.
String? studentImportRedirect(Object? extra) => extra is String ? null : AppRoutes.students;

/// An upload needs the Institution whose list it was opened from.
String? staffImportRedirect(Object? extra) => extra is String ? null : AppRoutes.staff;

/// A teacher's own record needs the staff member of the role in use; without one it goes back to Profile.
String? ownStaffRecordRedirect(SessionState session) => session.teacherStaffMemberId == null ? AppRoutes.profile : null;

/// A student's profile: a teacher reads the classroom view of their own students (STU-03, D7), so every list that opens
/// a student goes to [AppRoutes.student] and a teacher lands on [AppRoutes.classroomStudent].
String? studentProfileRedirect(SessionState session, String id) =>
    session.activeRole == RoleCode.teacherStaff ? AppRoutes.classroomStudent(id) : null;

/// The staff form needs the Institution or the staff member the screen behind it hands over.
String? staffFormRedirect(Object? extra) => extra is StaffFormArgs ? null : AppRoutes.staff;

/// A stored file the viewer shows, read through FIL-03 each time a link is wanted.
ViewedFile storedFileOf(String id, Map<String, String> query) => ViewedFile(
  title: query['title'] ?? '',
  contentType: query['type'],
  link: () => getIt<FilesRepository>().downloadLink(id),
);

/// A fee receipt the viewer shows: always a PDF, read through FEE-15.
ViewedFile receiptFileOf(String id, {required String title}) =>
    ViewedFile(title: title, contentType: 'application/pdf', link: () => getIt<FeesRepository>().receiptLink(id));

/// A platform due's receipt the viewer shows: always a PDF, read through BIL-04.
ViewedFile dueReceiptFileOf(String id, {required String title}) => ViewedFile(
  title: title,
  contentType: 'application/pdf',
  link: () => getIt<PlatformDuesRepository>().receiptLink(id),
);

/// The proof of a platform due's payment the viewer shows: a picture or a PDF, read through BIL-05.
ViewedFile dueProofFileOf(String id, {required String title}) =>
    ViewedFile(title: title, link: () => getIt<PlatformDuesRepository>().paymentProofLink(id));

/// Re-runs the redirect whenever the session changes. GoRouter does not own
/// its `refreshListenable`, so whoever creates this disposes it.
class SessionChanges extends ChangeNotifier {
  new(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

GoRouter createRouter(SessionBloc session, {required SessionChanges changes}) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: changes,
    redirect: (context, state) => sessionRedirect(session.state, state.matchedLocation),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      // Home and Profile are the two tabs; the rest of the app opens on top of them.
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.profile, builder: (_, _) => const ProfilePage())],
          ),
        ],
      ),
      GoRoute(path: AppRoutes.chooseRole, builder: (_, _) => const RoleChooserPage()),
      GoRoute(path: AppRoutes.inbox, builder: (_, _) => const InboxPage()),
      GoRoute(path: AppRoutes.notificationSettings, builder: (_, _) => const NotificationSettingsPage()),
      GoRoute(
        path: AppRoutes.notice,
        redirect: (_, state) => noticeRedirect(state.extra),
        builder: (_, state) => NoticePage(item: state.extra! as InboxItem),
      ),
      GoRoute(path: AppRoutes.events, builder: (_, _) => const EventsPage()),
      GoRoute(
        path: AppRoutes.eventForm,
        redirect: (_, state) => eventFormRedirect(state.extra),
        builder: (_, state) => EventFormPage(args: state.extra! as EventFormArgs),
      ),
      GoRoute(
        path: AppRoutes.eventPattern,
        builder: (_, state) =>
            EventPage(id: state.pathParameters['id']!, studentId: state.uri.queryParameters['studentId']),
      ),
      GoRoute(
        path: AppRoutes.ownStaffRecord,
        redirect: (_, _) => ownStaffRecordRedirect(session.state),
        builder: (_, _) => StaffOwnProfilePage(staffMemberId: session.state.teacherStaffMemberId!),
      ),
      GoRoute(path: AppRoutes.ads, builder: (_, _) => const AdsPage()),
      GoRoute(path: AppRoutes.audit, builder: (_, _) => const AuditPage()),
      GoRoute(
        path: AppRoutes.adForm,
        builder: (_, state) => AdFormPage(banner: state.extra is AdBanner ? state.extra! as AdBanner : null),
      ),
      GoRoute(path: AppRoutes.notes, builder: (_, _) => const NotesPage()),
      GoRoute(
        path: AppRoutes.note,
        redirect: (_, state) => noteRedirect(state.extra),
        builder: (_, state) => NotePage(note: state.extra! as Note),
      ),
      GoRoute(
        path: AppRoutes.noteForm,
        builder: (_, state) => NoteFormPage(note: state.extra is Note ? state.extra! as Note : null),
      ),
      GoRoute(path: AppRoutes.checklists, builder: (_, _) => const ChecklistsPage()),
      GoRoute(path: AppRoutes.checklistForm, builder: (_, _) => const ChecklistFormPage()),
      GoRoute(
        path: AppRoutes.checklistPattern,
        builder: (_, state) => ChecklistPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.sendNotification,
        builder: (_, state) =>
            SendNotificationPage(target: state.extra is NotifyTarget ? state.extra! as NotifyTarget : null),
      ),
      GoRoute(path: AppRoutes.platformDues, builder: (_, _) => const PlatformDuesPage()),
      GoRoute(
        path: AppRoutes.platformDuePattern,
        builder: (_, state) => PlatformDuePage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.platformDueReceiptPattern,
        builder: (context, state) => FileViewerPage(
          file: dueReceiptFileOf(state.pathParameters['id']!, title: AppLocalizations.of(context).dueReceipt),
        ),
      ),
      GoRoute(
        path: AppRoutes.platformDueProofPattern,
        builder: (context, state) => FileViewerPage(
          file: dueProofFileOf(state.pathParameters['id']!, title: AppLocalizations.of(context).duePaymentProof),
        ),
      ),
      GoRoute(path: AppRoutes.aiReports, builder: (_, _) => const AiReportsPage()),
      GoRoute(
        path: AppRoutes.aiReportPattern,
        builder: (_, state) => AiReportPage(id: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.schoolSetup, builder: (_, _) => const SchoolSetupPage()),
      GoRoute(path: AppRoutes.institutions, builder: (_, _) => const InstitutionsPage()),
      GoRoute(path: AppRoutes.institutionNew, builder: (_, _) => const InstitutionFormPage()),
      GoRoute(
        path: AppRoutes.institutionPattern,
        builder: (_, state) => InstitutionPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.institutionEditPattern,
        builder: (_, state) => InstitutionFormPage(id: state.pathParameters['id']),
      ),
      GoRoute(path: AppRoutes.academicYears, builder: (_, _) => const AcademicYearsPage()),
      GoRoute(
        path: AppRoutes.academicYearForm,
        redirect: (_, state) => academicYearFormRedirect(state.extra),
        builder: (_, state) => AcademicYearFormPage(args: state.extra! as AcademicYearFormArgs),
      ),
      GoRoute(
        path: AppRoutes.attendance,
        builder: (_, state) => AttendancePage(focus: state.extra is SectionDay ? state.extra! as SectionDay : null),
      ),
      GoRoute(path: AppRoutes.attendanceCalendar, builder: (_, _) => const AttendanceCalendarPage()),
      GoRoute(
        path: AppRoutes.studentAttendance,
        redirect: (_, state) => studentAttendanceRedirect(state.extra),
        builder: (_, state) => StudentAttendancePage(args: state.extra! as StudentAttendanceArgs),
      ),
      GoRoute(path: AppRoutes.childFees, builder: (_, _) => const ChildFeesPage()),
      GoRoute(
        path: AppRoutes.studentFees,
        redirect: (_, state) => studentFeesRedirect(state.extra),
        builder: (_, state) => StudentFeesPage(args: state.extra! as StudentFeesArgs),
      ),
      GoRoute(
        path: AppRoutes.diary,
        builder: (_, state) => DiaryPage(day: state.uri.queryParameters['day']),
      ),
      GoRoute(path: AppRoutes.timetable, builder: (_, _) => const TimetablePage()),
      GoRoute(path: AppRoutes.aiChat, builder: (_, _) => const AiChatPage()),
      GoRoute(
        path: AppRoutes.examSchedule,
        builder: (_, state) => ExamSchedulePage(examId: state.uri.queryParameters['examId']),
      ),
      GoRoute(path: AppRoutes.marksVerify, builder: (_, _) => const MarksToVerifyPage()),
      GoRoute(
        path: AppRoutes.marksOfNotice,
        builder: (_, state) => MarksOfNoticePage(sheetId: state.uri.queryParameters['sheetId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.marksSheet,
        redirect: (_, state) => marksSheetRedirect(state.extra),
        builder: (_, state) => MarksSheetPage(args: state.extra! as MarksSheetArgs),
      ),
      GoRoute(
        path: AppRoutes.sectionTimetable,
        redirect: (_, state) => sectionTimetableRedirect(state.extra),
        builder: (_, state) => SectionTimetablePage(args: state.extra! as SectionTimetableArgs),
      ),
      GoRoute(
        path: AppRoutes.timetableEntryForm,
        redirect: (_, state) => timetableEntryFormRedirect(state.extra),
        builder: (_, state) => EntryFormPage(args: state.extra! as EntryFormArgs),
      ),
      GoRoute(path: AppRoutes.timeSlots, builder: (_, _) => const TimeSlotsPage()),
      GoRoute(
        path: AppRoutes.timeSlotForm,
        redirect: (_, state) => timeSlotFormRedirect(state.extra),
        builder: (_, state) => TimeSlotFormPage(args: state.extra! as TimeSlotFormArgs),
      ),
      GoRoute(path: AppRoutes.gradeBands, builder: (_, _) => const GradeBandsPage()),
      GoRoute(
        path: AppRoutes.gradeBandForm,
        redirect: (_, state) => gradeBandFormRedirect(state.extra),
        builder: (_, state) => GradeBandFormPage(args: state.extra! as GradeBandFormArgs),
      ),
      GoRoute(path: AppRoutes.fees, builder: (_, _) => const FeesPage()),
      GoRoute(path: AppRoutes.feeReceipt, builder: (_, _) => const FeeReceiptSettingsPage()),
      GoRoute(
        path: AppRoutes.feeReceiptPreview,
        redirect: (_, state) => feeReceiptPreviewRedirect(state.extra),
        builder: (_, state) => FeeReceiptPreviewPage(pdf: state.extra! as Uint8List),
      ),
      GoRoute(
        path: AppRoutes.feeForm,
        redirect: (_, state) => feeFormRedirect(state.extra),
        builder: (_, state) => FeeStructureFormPage(args: state.extra! as FeeFormArgs),
      ),
      GoRoute(path: AppRoutes.exams, builder: (_, _) => const ExamsPage()),
      GoRoute(
        path: AppRoutes.examForm,
        redirect: (_, state) => examFormRedirect(state.extra),
        builder: (_, state) => ExamFormPage(args: state.extra! as ExamFormArgs),
      ),
      GoRoute(
        path: AppRoutes.datesheet,
        redirect: (_, state) => datesheetRedirect(state.extra),
        builder: (_, state) => DatesheetPage(exam: state.extra! as Exam),
      ),
      GoRoute(path: AppRoutes.childResults, builder: (_, _) => const ChildResultsPage()),
      GoRoute(
        path: AppRoutes.studentResults,
        redirect: (_, state) => studentResultsRedirect(state.extra),
        builder: (_, state) => StudentResultsPage(args: state.extra! as StudentResultsArgs),
      ),
      GoRoute(
        path: AppRoutes.examResults,
        redirect: (_, state) => examResultsRedirect(state.extra),
        builder: (_, state) => ExamResultsPage(exam: state.extra! as Exam),
      ),
      GoRoute(
        path: AppRoutes.studentMarks,
        redirect: (_, state) => studentMarksRedirect(state.extra),
        builder: (_, state) => StudentMarksPage(args: state.extra! as StudentMarksArgs),
      ),
      GoRoute(
        path: AppRoutes.examPaperForm,
        redirect: (_, state) => examPaperFormRedirect(state.extra),
        builder: (_, state) => PaperFormPage(args: state.extra! as PaperFormArgs),
      ),
      GoRoute(path: AppRoutes.subjects, builder: (_, _) => const SubjectsPage()),
      GoRoute(
        path: AppRoutes.subjectForm,
        redirect: (_, state) => subjectFormRedirect(state.extra),
        builder: (_, state) => SubjectFormPage(args: state.extra! as SubjectFormArgs),
      ),
      GoRoute(path: AppRoutes.classes, builder: (_, _) => const ClassesPage()),
      GoRoute(
        path: AppRoutes.classForm,
        redirect: (_, state) => classFormRedirect(state.extra),
        builder: (_, state) => ClassFormPage(args: state.extra! as ClassFormArgs),
      ),
      GoRoute(
        path: AppRoutes.classBulk,
        redirect: (_, state) => classBulkRedirect(state.extra),
        builder: (_, state) => ClassBulkPage(args: state.extra! as ClassBulkArgs),
      ),
      GoRoute(
        path: AppRoutes.classSections,
        redirect: (_, state) => classSectionsRedirect(state.extra),
        builder: (_, state) => SectionsPage(args: state.extra! as SectionsArgs),
      ),
      GoRoute(
        path: AppRoutes.sectionForm,
        redirect: (_, state) => sectionFormRedirect(state.extra),
        builder: (_, state) => SectionFormPage(args: state.extra! as SectionFormArgs),
      ),
      GoRoute(path: AppRoutes.staff, builder: (_, _) => const StaffPage()),
      GoRoute(
        path: AppRoutes.staffImport,
        redirect: (_, state) => staffImportRedirect(state.extra),
        builder: (_, state) => ImportPage(kind: ImportKind.staff, institutionId: state.extra! as String),
      ),
      GoRoute(
        path: AppRoutes.staffForm,
        redirect: (_, state) => staffFormRedirect(state.extra),
        builder: (_, state) => StaffFormPage(args: state.extra! as StaffFormArgs),
      ),
      GoRoute(
        path: AppRoutes.staffMemberPattern,
        builder: (_, state) => StaffProfilePage(id: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.admissions, builder: (_, _) => const EnquiriesPage()),
      GoRoute(
        path: AppRoutes.enquiryForm,
        redirect: (_, state) => enquiryFormRedirect(state.extra),
        builder: (_, state) => EnquiryFormPage(args: state.extra! as EnquiryFormArgs),
      ),
      GoRoute(
        path: AppRoutes.enquiryFollowUp,
        redirect: (_, state) => enquiryFollowUpRedirect(state.extra),
        builder: (_, state) => EnquiryFollowUpPage(enquiry: state.extra! as Enquiry),
      ),
      GoRoute(
        path: AppRoutes.enquiryPattern,
        builder: (_, state) => EnquiryPage(id: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.students, builder: (_, _) => const StudentsPage()),
      GoRoute(
        path: AppRoutes.studentForm,
        redirect: (_, state) => studentFormRedirect(state.extra),
        builder: (_, state) => StudentFormPage(args: state.extra! as StudentFormArgs),
      ),
      GoRoute(
        path: AppRoutes.studentGuardian,
        redirect: (_, state) => guardianFormRedirect(state.extra),
        builder: (_, state) => GuardianFormPage(args: state.extra! as GuardianFormArgs),
      ),
      GoRoute(
        path: AppRoutes.studentMove,
        redirect: (_, state) => studentMoveRedirect(state.extra),
        builder: (_, state) => StudentMovePage(args: state.extra! as StudentMoveArgs),
      ),
      GoRoute(
        path: AppRoutes.studentPromote,
        redirect: (_, state) => studentPromoteRedirect(state.extra),
        builder: (_, state) => StudentPromotePage(args: state.extra! as StudentPromoteArgs),
      ),
      GoRoute(
        path: AppRoutes.studentImport,
        redirect: (_, state) => studentImportRedirect(state.extra),
        builder: (_, state) => ImportPage(kind: ImportKind.students, institutionId: state.extra! as String),
      ),
      GoRoute(
        path: AppRoutes.studentPattern,
        redirect: (_, state) => studentProfileRedirect(session.state, state.pathParameters['id']!),
        builder: (_, state) => StudentProfilePage(id: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.classroom, builder: (_, _) => const ClassroomPage()),
      GoRoute(
        path: AppRoutes.classroomStudentPattern,
        builder: (_, state) => ClassroomStudentPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.storedFilePattern,
        builder: (_, state) =>
            FileViewerPage(file: storedFileOf(state.pathParameters['id']!, state.uri.queryParameters)),
      ),
      GoRoute(
        path: AppRoutes.receiptPattern,
        builder: (context, state) => FileViewerPage(
          file: receiptFileOf(
            state.pathParameters['id']!,
            title: AppLocalizations.of(context).feesReceiptTitle(state.uri.queryParameters['number'] ?? ''),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.updateRequired,
        builder: (_, state) => UpdateRequiredPage(downloadUrl: state.extra as String?),
      ),
      if (!kReleaseMode) GoRoute(path: AppRoutes.gallery, builder: (_, _) => const ComponentGalleryPage()),
    ],
    debugLogDiagnostics: kDebugMode,
  );
}
