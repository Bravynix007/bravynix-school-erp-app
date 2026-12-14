import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/achievements/domain/achievements_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/ads/domain/ads_repository.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_reports_repository.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcements_repository.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_repository.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_repository.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_repository.dart';
import 'package:bravynix_school_erp/features/blocks/domain/blocks_repository.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklists_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/class_catalogue.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/classroom/domain/classroom.dart';
import 'package:bravynix_school_erp/features/diary/domain/diary_repository.dart';
import 'package:bravynix_school_erp/features/documents/domain/documents_repository.dart';
import 'package:bravynix_school_erp/features/events/domain/events_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_bands_repository.dart';
import 'package:bravynix_school_erp/features/home/domain/home_repository.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/masters/domain/masters_repository.dart';
import 'package:bravynix_school_erp/features/notes/domain/notes_repository.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notifications_repository.dart';
import 'package:bravynix_school_erp/features/platform_dues/domain/platform_dues_repository.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_repository.dart';
import 'package:bravynix_school_erp/features/students/domain/student_import.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/subjects/domain/subjects_repository.dart';
import 'package:bravynix_school_erp/features/teaching_assignments/domain/teaching_assignments_repository.dart';
import 'package:bravynix_school_erp/features/time_slots/domain/time_slots_repository.dart';
import 'package:bravynix_school_erp/features/timetable/domain/timetable_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAnnouncementsRepository extends Mock implements AnnouncementsRepository;

class MockAcademicYearsRepository extends Mock implements AcademicYearsRepository;

class MockAdmissionsRepository extends Mock implements AdmissionsRepository;

class MockTimeSlotsRepository extends Mock implements TimeSlotsRepository;

class MockGradeBandsRepository extends Mock implements GradeBandsRepository;

class MockFeesRepository extends Mock implements FeesRepository;

class MockExamsRepository extends Mock implements ExamsRepository;

class MockExamPapersRepository extends Mock implements ExamPapersRepository;

class MockMarksSheetsRepository extends Mock implements MarksSheetsRepository;

class MockResultsRepository extends Mock implements ResultsRepository;

class MockTimetableRepository extends Mock implements TimetableRepository;

class MockAttendanceRepository extends Mock implements AttendanceRepository;

class MockDiaryRepository extends Mock implements DiaryRepository;

class MockClassCatalogue extends Mock implements ClassCatalogue;

class MockClassesRepository extends Mock implements ClassesRepository;

class MockClassroomRepository extends Mock implements ClassroomRepository;

class MockAchievementsRepository extends Mock implements AchievementsRepository;

class MockAuthRepository extends Mock implements AuthRepository;

class MockBlocksRepository extends Mock implements BlocksRepository;

class MockEventsRepository extends Mock implements EventsRepository;

class MockNotificationsRepository extends Mock implements NotificationsRepository;

class MockDocumentsRepository extends Mock implements DocumentsRepository;

class MockFileOpening extends Mock implements FileOpening;

class MockFilesRepository extends Mock implements FilesRepository;

class MockAdsRepository extends Mock implements AdsRepository;

class MockHomeRepository extends Mock implements HomeRepository;

class MockAuditRepository extends Mock implements AuditRepository;

class MockInstitutionsRepository extends Mock implements InstitutionsRepository;

class MockMastersRepository extends Mock implements MastersRepository;

class MockPlatformDuesRepository extends Mock implements PlatformDuesRepository;

class MockSectionsRepository extends Mock implements SectionsRepository;

class MockStaffRepository extends Mock implements StaffRepository;

class MockStudentImportsRepository extends Mock implements StudentImportsRepository;

class MockStudentsRepository extends Mock implements StudentsRepository;

class MockSubjectsRepository extends Mock implements SubjectsRepository;

class MockTeachingAssignmentsRepository extends Mock implements TeachingAssignmentsRepository;

const testPerson = Person(
  id: 'p1',
  email: 'asha.rao@example.com',
  firstName: 'Asha',
  lastName: 'Rao',
  preferredLanguage: 'en',
);

const testSession = AuthSession(
  person: testPerson,
  contexts: [AuthContext(role: RoleCode.teacherStaff, societyId: 's1', societyName: 'Sunrise Education Trust')],
  activeContext: AuthContext(role: RoleCode.teacherStaff, societyId: 's1', societyName: 'Sunrise Education Trust'),
);

const ownerNorth = AuthContext(role: RoleCode.societyOwner, societyId: 's1', societyName: 'North Trust');
const ownerSouth = AuthContext(role: RoleCode.societyOwner, societyId: 's2', societyName: 'South Trust');

/// Two roles and no active one: the role chooser shows.
const twoRoleSession = AuthSession(person: testPerson, contexts: [ownerNorth, ownerSouth]);

class MockNotesRepository extends Mock implements NotesRepository;

class MockChecklistsRepository extends Mock implements ChecklistsRepository;

class MockAiChatRepository extends Mock implements AiChatRepository;

class MockAiReportsRepository extends Mock implements AiReportsRepository;
