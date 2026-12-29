/// Relative paths for the school ERP API. Dio supplies the environment-specific base URL.
abstract final class APIEndpoint {
  static const academicYears = 'academic-years';
  static String academicYear(String academicYearId) => '$academicYears/${Uri.encodeComponent(academicYearId)}';
  static String academicYearMakeCurrent(String academicYearId) => '${academicYear(academicYearId)}/make-current';

  static String achievement(String achievementId) => 'achievements/${Uri.encodeComponent(achievementId)}';

  static const adBanners = 'ad-banners';
  static String adBanner(String adBannerId) => '$adBanners/${Uri.encodeComponent(adBannerId)}';

  static const admissionEnquiries = 'admission-enquiries';
  static String admissionEnquiry(String admissionEnquiryId) =>
      '$admissionEnquiries/${Uri.encodeComponent(admissionEnquiryId)}';
  static String admissionEnquiryFollowUp(String admissionEnquiryId) =>
      '${admissionEnquiry(admissionEnquiryId)}/follow-up';
  static String admissionEnquiryStudentDraft(String admissionEnquiryId) =>
      '${admissionEnquiry(admissionEnquiryId)}/student-draft';

  static const aiReports = 'ai-reports';
  static String aiReport(String aiReportId) => '$aiReports/${Uri.encodeComponent(aiReportId)}';

  static const aiConversationsToday = 'ai/conversations/today';
  static const aiMessages = 'ai/messages';
  static const aiChatReports = 'ai/reports';
  static const aiSuggestions = 'ai/suggestions';

  static const announcements = 'announcements';
  static const announcementsAudiences = '$announcements/audiences';

  static const attendanceRoster = 'attendance/roster';
  static const attendanceSections = 'attendance/sections';
  static const attendanceSessions = 'attendance/sessions';
  static String attendanceSessionMarks(String sessionId) =>
      '$attendanceSessions/${Uri.encodeComponent(sessionId)}/marks';
  static String attendanceSessionVoid(String sessionId) => '$attendanceSessions/${Uri.encodeComponent(sessionId)}/void';

  static const auditLogs = 'audit-logs';

  static const authContext = 'auth/context';
  static const authLogout = 'auth/logout';
  static const authLogoutAll = 'auth/logout-all';
  static const authOtp = 'auth/otp';
  static const authOtpVerify = '$authOtp/verify';
  static const authRefresh = 'auth/refresh';

  static const checklists = 'checklists';
  static String checklist(String checklistId) => '$checklists/${Uri.encodeComponent(checklistId)}';
  static String checklistItems(String checklistId) => '${checklist(checklistId)}/items';
  static String checklistItem(String checklistId, String itemId) =>
      '${checklistItems(checklistId)}/${Uri.encodeComponent(itemId)}';
  static String checklistMarkAllDone(String checklistId) => '${checklist(checklistId)}/mark-all-done';

  static const classes = 'classes';
  static String schoolClass(String classId) => '$classes/${Uri.encodeComponent(classId)}';
  static String classSections(String classId) => '${schoolClass(classId)}/sections';
  static const classesBulk = '$classes/bulk';

  static const diaryEntries = 'diary-entries';
  static String diaryEntry(String diaryEntryId) => '$diaryEntries/${Uri.encodeComponent(diaryEntryId)}';

  static const diarySubjects = 'diary-subjects';

  static String document(String documentId) => 'documents/${Uri.encodeComponent(documentId)}';

  static const events = 'events';
  static String event(String eventId) => '$events/${Uri.encodeComponent(eventId)}';
  static String eventScope(String eventId) => '${event(eventId)}/scope';

  static const examPapers = 'exam-papers';
  static String examPaper(String examPaperId) => '$examPapers/${Uri.encodeComponent(examPaperId)}';
  static String examPaperMarksSheet(String examPaperId) => '${examPaper(examPaperId)}/marks-sheet';

  static const exams = 'exams';
  static String exam(String examId) => '$exams/${Uri.encodeComponent(examId)}';
  static String examDatesheetPublish(String examId) => '${exam(examId)}/datesheet/publish';
  static String papersForExam(String examId) => '${exam(examId)}/papers';
  static String examPublications(String examId) => '${exam(examId)}/publications';
  static String examResults(String examId) => '${exam(examId)}/results';
  static String examResultsPreview(String examId) => '${examResults(examId)}/preview';
  static String examStudentMarks(String examId, String studentId) =>
      '${exam(examId)}/students/${Uri.encodeComponent(studentId)}/marks';

  static String feeAccountConcession(String feeAccountId) =>
      'fee-accounts/${Uri.encodeComponent(feeAccountId)}/concession';
  static String feeAccountInstalments(String feeAccountId) =>
      'fee-accounts/${Uri.encodeComponent(feeAccountId)}/instalments';
  static String feeAccountLineDiscount(String feeAccountId, String categoryId) =>
      'fee-accounts/${Uri.encodeComponent(feeAccountId)}/lines/${Uri.encodeComponent(categoryId)}/discount';
  static String feeAccountPayments(String feeAccountId) => 'fee-accounts/${Uri.encodeComponent(feeAccountId)}/payments';

  static String feeReceiptCancel(String feeReceiptId) => 'fee-receipts/${Uri.encodeComponent(feeReceiptId)}/cancel';
  static String feeReceiptDownload(String feeReceiptId) => 'fee-receipts/${Uri.encodeComponent(feeReceiptId)}/download';

  static const feeStructures = 'fee-structures';
  static String feeStructure(String feeStructureId) => '$feeStructures/${Uri.encodeComponent(feeStructureId)}';

  static const feesSummary = 'fees/summary';

  static String fileConfirm(String fileId) => 'files/${Uri.encodeComponent(fileId)}/confirm';
  static String fileDownload(String fileId) => 'files/${Uri.encodeComponent(fileId)}/download';
  static const filesImportFromUrl = 'files/import-from-url';
  static const filesUploads = 'files/uploads';

  static const gradeBands = 'grade-bands';
  static String gradeBand(String gradeBandId) => '$gradeBands/${Uri.encodeComponent(gradeBandId)}';

  static const home = 'home';

  static const imports = 'imports';
  static String bulkImport(String importId) => '$imports/${Uri.encodeComponent(importId)}';
  static const importsTemplatesStudents = '$imports/templates/students';
  static const importsTemplatesStaff = '$imports/templates/staff';

  static const institutions = 'institutions';
  static String institution(String institutionId) => '$institutions/${Uri.encodeComponent(institutionId)}';
  static String institutionFeeReceipt(String institutionId) => '${institution(institutionId)}/fee-receipt';
  static String institutionFeeReceiptPreview(String institutionId) => '${institutionFeeReceipt(institutionId)}/preview';
  static String institutionAdmins(String institutionId) => '${institution(institutionId)}/admins';
  static String institutionAdmin(String institutionId, String adminId) =>
      '${institutionAdmins(institutionId)}/${Uri.encodeComponent(adminId)}';
  static String institutionLogo(String institutionId) => '${institution(institutionId)}/logo';

  static const marksSheets = 'marks-sheets';
  static String marksSheet(String marksSheetId) => '$marksSheets/${Uri.encodeComponent(marksSheetId)}';
  static String marksSheetLock(String marksSheetId) => '${marksSheet(marksSheetId)}/lock';
  static String marksSheetUnlock(String marksSheetId) => '${marksSheet(marksSheetId)}/unlock';
  static String marksSheetCancel(String marksSheetId) => '${marksSheet(marksSheetId)}/cancel';
  static String marksSheetSubmit(String marksSheetId) => '${marksSheet(marksSheetId)}/submit';

  static String mastersResource(String resource) => 'masters/$resource';

  static const me = 'me';
  static const meNotificationPreferences = '$me/notification-preferences';
  static const mePushDevice = '$me/push-device';

  static const notes = 'notes';
  static String note(String noteId) => '$notes/${Uri.encodeComponent(noteId)}';

  static const notifications = 'notifications';
  static String notificationRead(String notificationId) => '$notifications/${Uri.encodeComponent(notificationId)}/read';
  static const notificationsReadAll = '$notifications/read-all';
  static const notificationsUnreadCount = '$notifications/unread-count';

  static const platformDues = 'platform-dues';
  static String platformDue(String platformDueId) => '$platformDues/${Uri.encodeComponent(platformDueId)}';
  static String platformDueReceipt(String platformDueId) => '${platformDue(platformDueId)}/receipt';
  static String platformDuePaymentProof(String platformDueId) => '${platformDue(platformDueId)}/payment-proof';
  static const platformPriceRates = 'platform-price-rates';

  static const promotions = 'promotions';

  static String resultPublicationWithdraw(String resultPublicationId) =>
      'result-publications/${Uri.encodeComponent(resultPublicationId)}/withdraw';

  static const sections = 'sections';
  static String section(String sectionId) => '$sections/${Uri.encodeComponent(sectionId)}';

  static const societyAccessBlocks = 'society/access-blocks';

  static const staff = 'staff';
  static String staffMember(String staffMemberId) => '$staff/${Uri.encodeComponent(staffMemberId)}';
  static String staffMemberBlock(String staffMemberId) => '${staffMember(staffMemberId)}/block';
  static String staffMemberClassTeacher(String staffMemberId) => '${staffMember(staffMemberId)}/class-teacher';
  static String staffMemberDocuments(String staffMemberId) => '${staffMember(staffMemberId)}/documents';
  static String staffMemberIdentity(String staffMemberId) => '${staffMember(staffMemberId)}/identity';
  static String staffMemberIdentityReveal(String staffMemberId) => '${staffMemberIdentity(staffMemberId)}/reveal';
  static String staffMemberInstitutions(String staffMemberId) => '${staffMember(staffMemberId)}/institutions';
  static String staffMemberPhoto(String staffMemberId) => '${staffMember(staffMemberId)}/photo';
  static String staffMemberSubjects(String staffMemberId) => '${staffMember(staffMemberId)}/subjects';
  static String staffMemberUnblock(String staffMemberId) => '${staffMember(staffMemberId)}/unblock';

  static const students = 'students';
  static String student(String studentId) => '$students/${Uri.encodeComponent(studentId)}';
  static String studentAchievements(String studentId) => '${student(studentId)}/achievements';
  static String studentAttendance(String studentId) => '${student(studentId)}/attendance';
  static String studentAttendanceDay(String studentId, String day) =>
      '${studentAttendance(studentId)}/days/${Uri.encodeComponent(day)}';
  static String studentBlock(String studentId) => '${student(studentId)}/block';
  static String studentClass(String studentId) => '${student(studentId)}/class';
  static String studentFeeAccount(String studentId) => '${student(studentId)}/fee-account';
  static String studentGuardians(String studentId) => '${student(studentId)}/guardians';
  static String guardian(String guardianId) => 'guardians/${Uri.encodeComponent(guardianId)}';
  static String studentIdentity(String studentId) => '${student(studentId)}/identity';
  static String studentIdentityReveal(String studentId) => '${studentIdentity(studentId)}/reveal';
  static String studentPlacement(String studentId) => '${student(studentId)}/placement';
  static String studentPromote(String studentId) => '${student(studentId)}/promote';
  static String studentResults(String studentId) => '${student(studentId)}/results';
  static String studentUnblock(String studentId) => '${student(studentId)}/unblock';

  static const subjects = 'subjects';
  static String subject(String subjectId) => '$subjects/${Uri.encodeComponent(subjectId)}';

  static const teachingAssignments = 'teaching-assignments';
  static String teachingAssignment(String teachingAssignmentId) =>
      '$teachingAssignments/${Uri.encodeComponent(teachingAssignmentId)}';

  static const timetableEntries = 'timetable/entries';
  static String timetableEntry(String entryId) => '$timetableEntries/${Uri.encodeComponent(entryId)}';
  static const timetableTimeSlots = 'timetable/time-slots';
  static String timetableTimeSlot(String timeSlotId) => '$timetableTimeSlots/${Uri.encodeComponent(timeSlotId)}';
}
