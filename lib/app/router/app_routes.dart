/// Every route path in one place. Feature routes are added here as modules land.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const home = '/home';
  static const updateRequired = '/update-required';
  static const chooseRole = '/choose-role';
  static const profile = '/profile';

  /// The bell's screen: the person's notices by tab (NTF-01).
  static const inbox = '/inbox';

  /// The notification settings (ME-05, ME-06).
  static const notificationSettings = '/inbox/settings';

  /// One notice read in full, which takes the notice as the route's `extra`: an announcement opens it.
  static const notice = '/inbox/notice';

  /// Events and holidays (EVT-01), and one of them (EVT-03), which a notice opens by its ID.
  static const events = '/events';
  static const eventPattern = '/events/:id';

  /// The form that adds an event (EVT-02) or changes one (EVT-04), which takes the event to change as the route's
  /// `extra`. Registered before [eventPattern] so `form` is not read as an id.
  static const eventForm = '/events/form';

  /// One event; a notice says which child it is about with [studentId], so a parent of two reads it for that child.
  static String event(String id, {String? studentId}) =>
      '$events/${Uri.encodeComponent(id)}${studentId == null ? '' : '?studentId=${Uri.encodeQueryComponent(studentId)}'}';

  /// Advertisements (ADS-01) and the form that adds a banner (ADS-02) or, with the banner as the route's `extra`, changes
  /// one (ADS-03).
  static const ads = '/ads';
  static const adForm = '/ads/form';

  /// My Notes (NOTE-01), one note read in full and the form that adds or changes one (NOTE-02, NOTE-03). The note and
  /// the form take the note as the route's `extra`: no endpoint reads one note, so the list hands it over.
  static const notes = '/notes';
  static const note = '/notes/note';
  static const noteForm = '/notes/form';

  /// My Checklists (CHK-01), the form that adds one (CHK-02), and one read by its ID (CHK-03). The form is registered
  /// before [checklistPattern] so `form` is not read as an id.
  static const checklists = '/checklists';
  static const checklistForm = '/checklists/form';
  static const checklistPattern = '/checklists/:id';
  static String checklist(String id) => '$checklists/${Uri.encodeComponent(id)}';

  /// Send Notification (ANN-01, ANN-02), and with a student or a teacher as the route's `extra` the "Notify" message of
  /// their profile.
  static const sendNotification = '/send-notification';

  /// A teacher's own staff record and documents (STF-03, STF-14), read only.
  static const ownStaffRecord = '/profile/staff-record';

  /// BIL-01: what BravyNix has charged the Owner's Society. View only.
  static const platformDues = '/platform-dues';

  /// The `:id` pattern, for the router; [platformDue] builds the location of one due.
  static const platformDuePattern = '/platform-dues/:id';
  static String platformDue(String id) => '$platformDues/${Uri.encodeComponent(id)}';

  /// A paid due's PDF receipt shown in the app (BIL-04).
  static const platformDueReceiptPattern = '/platform-dues/:id/receipt';
  static String platformDueReceipt(String id) => '${platformDue(id)}/receipt';

  /// The proof of a due's payment shown in the app (BIL-05).
  static const platformDueProofPattern = '/platform-dues/:id/payment-proof';
  static String platformDueProof(String id) => '${platformDue(id)}/payment-proof';

  /// AI-05: the answers of the assistant that parents reported, for the Owner and the Admins. View only.
  static const aiReports = '/ai-reports';

  /// The `:id` pattern, for the router; [aiReport] builds the location of one report.
  static const aiReportPattern = '/ai-reports/:id';
  static String aiReport(String id) => '$aiReports/${Uri.encodeComponent(id)}';

  /// School setup (decision 3): the hub Owners and Institution Admins reach from Profile.
  static const schoolSetup = '/school-setup';

  /// INS-01: the Institutions the person works in.
  static const institutions = '/school-setup/institutions';

  /// INS-02: the form that adds an Institution. Registered before [institutionPattern] so `new` is not read as an id.
  static const institutionNew = '/school-setup/institutions/new';

  /// The `:id` pattern, for the router; [institution] builds the location of one Institution.
  static const institutionPattern = '/school-setup/institutions/:id';
  static String institution(String id) => '$institutions/${Uri.encodeComponent(id)}';

  /// INS-04: the form that edits one Institution.
  static const institutionEditPattern = '/school-setup/institutions/:id/edit';
  static String institutionEdit(String id) => '${institution(id)}/edit';

  /// Academic years of the chosen Institution (AY-01), and the form that adds or edits one (AY-02, AY-03), which takes
  /// the Institution and the year as the route's `extra`: no endpoint reads one year, so the list hands it over.
  static const academicYears = '/school-setup/academic-years';
  static const academicYearForm = '/school-setup/academic-years/form';

  /// Timetable: a teacher's own week, or a parent's child's (TT-01), and one section's week, which takes the section and
  /// its name as the route's `extra`.
  static const timetable = '/timetable';
  static const sectionTimetable = '/timetable/section';
  static const timetableEntryForm = '/timetable/entry';

  /// Chat Buddy: today's chat with the assistant about the child chosen on the home (AI-01 to AI-03).
  static const aiChat = '/ai-chat';

  /// A teacher's papers to mark and invigilate and a parent's child's datesheet (EXM-10, EXM-05).
  static const examSchedule = '/exam-schedule';

  /// The marks of one paper (EXM-11 to EXM-13), which takes the paper and its names as the route's `extra`.
  static const marksSheet = '/exam-schedule/marks';
  static const marksVerify = '/marks-verify';

  /// The marks sheet a notice names by its ID: read first, then opened as the marks of its paper (EXM-25, EXM-11).
  static const marksOfNotice = '/marks-verify/sheet';
  static String marksOf(String sheetId) => '$marksOfNotice?sheetId=${Uri.encodeQueryComponent(sheetId)}';

  /// The exam datesheet opened on one exam, as a notice about that exam opens it.
  static String examScheduleOf(String? examId) =>
      examId == null ? examSchedule : '$examSchedule?examId=${Uri.encodeQueryComponent(examId)}';

  /// Attendance: the register of one section on one day, taken, corrected or voided (ATT-01 to ATT-06, ATT-09).
  static const attendance = '/attendance';

  /// A parent's calendar of the child shown at the top (ATT-07, ATT-08), and a student's for staff, which takes the
  /// student and their name as the route's `extra`.
  static const attendanceCalendar = '/attendance/calendar';
  static const studentAttendance = '/attendance/student';

  /// The diary of a section for a day, written by staff and read by a parent for the child shown at the top (DIA-01 to
  /// DIA-04).
  static const diary = '/diary';

  /// The diary of a parent's child on [day] (`YYYY-MM-DD`), which a notice about an entry gives: the entry may be dated
  /// a day other than today.
  static String diaryOn(String? day) => day == null ? diary : '$diary?day=${Uri.encodeQueryComponent(day)}';

  /// Period timings of the chosen Institution's current year (TTS-01), and the form that adds or edits one (TTS-02,
  /// TTS-03), which takes the Institution and the period as the route's `extra`: no endpoint reads one period, so the
  /// list hands it over.
  static const timeSlots = '/school-setup/period-timings';
  static const timeSlotForm = '/school-setup/period-timings/form';

  /// Grade bands of the chosen Institution (GRD-01), and the form that adds or edits one (GRD-02, GRD-03), which takes the
  /// Institution and the band as the route's `extra`: no endpoint reads one band, so the list hands it over.
  static const gradeBands = '/school-setup/grade-bands';
  static const gradeBandForm = '/school-setup/grade-bands/form';

  /// Manage Fees (FEE-01, FEE-06), and the form that adds or edits a fees structure (FEE-02, FEE-04), which takes the
  /// Institution, the filter chosen and the structure as the route's `extra`.
  static const fees = '/school-setup/fees';
  static const feeForm = '/school-setup/fees/form';

  /// What the school's fee receipts show (FEE-16, FEE-17), and its preview (FEE-18), which takes the PDF as `extra`.
  static const feeReceipt = '/school-setup/fee-receipt';
  static const feeReceiptPreview = '/school-setup/fee-receipt/preview';

  /// A student's Fees tab for staff, which takes the student, their name and Institution as the route's `extra`, and a
  /// parent's, for the child shown at the top (FEE-07).
  static const studentFees = '/school-setup/students/fees';
  static const childFees = '/fees';

  /// Exam names of the chosen Institution's academic year (EXM-01), and the form that adds or edits one (EXM-02, EXM-03),
  /// which takes the Institution, the exam and its year as the route's `extra`: no endpoint reads one exam, so the list
  /// hands it over.
  static const exams = '/school-setup/exams';
  static const examForm = '/school-setup/exams/form';

  /// A parent's results of the child shown at the top (EXM-23), and a student's for staff, which takes the student, their
  /// name and Institution as the route's `extra`.
  static const childResults = '/exam-results';
  static const studentResults = '/exam-results/student';

  /// The results of one exam, a section at a time (EXM-19 to EXM-22); it takes the exam as `extra`.
  static const examResults = '/school-setup/exams/results';

  /// One student's marks on the papers of an exam, corrected from its results (EXM-18).
  static const studentMarks = '/school-setup/exams/results/marks';

  /// The datesheet of one exam (EXM-05) and the form that adds or edits a paper of it (EXM-06, EXM-07); both take what they
  /// open as the route's `extra`, as no endpoint reads one exam or one paper.
  static const datesheet = '/school-setup/exams/datesheet';
  static const examPaperForm = '/school-setup/exams/datesheet/paper';

  /// Subjects of the Society (SUB-01), and the form that adds or edits one (SUB-02, SUB-03), which takes the subject to
  /// edit as the route's `extra` (null to add): no endpoint reads one subject, so the list hands it over.
  static const subjects = '/school-setup/subjects';
  static const subjectForm = '/school-setup/subjects/form';

  /// Classes of the chosen Institution (CLS-01), the form that adds or edits one (CLS-02, CLS-04) and the bulk add
  /// (CLS-03). The forms take the Institution, and the class to edit, as the route's `extra`: no endpoint reads one
  /// class, so the list hands it over.
  static const classes = '/school-setup/classes';
  static const classForm = '/school-setup/classes/form';
  static const classBulk = '/school-setup/classes/bulk';

  /// The sections of one class (SEC-01) and the form that adds or edits one (SEC-02, SEC-03). Both take what they need
  /// as the route's `extra`: no endpoint reads one class or one section, so the list hands it over.
  static const classSections = '/school-setup/classes/sections';
  static const sectionForm = '/school-setup/classes/sections/form';

  /// Teachers / Staff of the chosen Institution (STF-01), one staff member's profile (STF-03) and the form that adds or
  /// edits one (STF-02, STF-04), which takes the Institution or the staff member as the route's `extra`. The `:id`
  /// pattern is for the router and comes after the form's own location; [staffMember] builds the location of one staff
  /// member.
  static const staff = '/school-setup/staff';
  static const staffForm = '/school-setup/staff/form';
  static const staffMemberPattern = '/school-setup/staff/:id';
  static String staffMember(String id) => '$staff/${Uri.encodeComponent(id)}';

  /// Students of the chosen Institution (STU-01) and the form that adds one (STU-02), which takes the Institution as
  /// the route's `extra`.
  static const students = '/school-setup/students';
  static const studentForm = '/school-setup/students/form';

  /// Adds a guardian to a student, or edits one (GDN-02, GDN-03); takes who as the route's `extra`.
  static const studentGuardian = '/school-setup/students/guardian';

  /// Admission Follow Up → Manage Admissions (ADM-01), and the form that adds an enquiry or changes one, which takes the
  /// Institution and the enquiry as the route's `extra`.
  static const admissions = '/admissions';
  static const enquiryForm = '/admissions/form';

  /// One enquiry (ADM-03), which a notice opens by its ID, and the follow-up form (ADM-05), which takes the enquiry as the
  /// route's `extra`.
  static const enquiryPattern = '/admissions/enquiry/:id';
  static String enquiry(String id) => '/admissions/enquiry/${Uri.encodeComponent(id)}';
  static const enquiryFollowUp = '/admissions/follow-up';

  /// Moves a student to another section or roll number (STU-08); takes the student as the route's `extra`.
  static const studentMove = '/school-setup/students/move';

  /// Promotes one student, or a class or section (STU-09, PRM-01); takes who as the route's `extra`.
  static const studentPromote = '/school-setup/students/promote';

  /// Imports students from a CSV file (IMP-01 to IMP-03); takes the Institution's ID as the route's `extra`.
  static const studentImport = '/school-setup/students/import';
  static const staffImport = '/school-setup/staff/import';

  /// One student's profile (STU-03). The `:id` pattern is for the router and comes after the form's and the move's own
  /// locations; [student] builds the location of one student.
  static const studentPattern = '/school-setup/students/:id';
  static String student(String id) => '$students/${Uri.encodeComponent(id)}';

  /// My students (STU-01 for a teacher): the students of the sections the teacher leads or teaches, and one of them
  /// (STU-03, ACH-01 to ACH-03). The `:id` pattern is for the router; [classroomStudent] builds the location of one.
  static const classroom = '/classroom';
  static const classroomStudentPattern = '/classroom/:id';
  static String classroomStudent(String id) => '$classroom/${Uri.encodeComponent(id)}';

  /// A stored file shown in the app (FIL-03), such as a staff document: its file ID in the path, and the title for the
  /// bar and the content type the record gives in the query. [storedFile] builds the location.
  static const storedFilePattern = '/files/:id';
  static String storedFile(String id, {required String title, String? contentType}) => Uri(
    path: '/files/${Uri.encodeComponent(id)}',
    queryParameters: {'title': title, 'type': ?contentType},
  ).toString();

  /// A fee receipt's PDF shown in the app (FEE-15), by the receipt's ID, with its number for the bar.
  static const receiptPattern = '/receipts/:id';
  static String receipt(String id, {required String number}) =>
      Uri(path: '/receipts/${Uri.encodeComponent(id)}', queryParameters: {'number': number}).toString();

  /// The Society's audit log, for its Owner.
  static const audit = '/audit';

  /// The component gallery, registered in debug and profile builds only.
  static const gallery = '/gallery';

  /// Reachable without a session.
  static const Set<String> public = {splash, login, updateRequired};
}
