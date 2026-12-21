import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_calendar.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';

import 'events.dart';

Map<String, Object?> homeEnquiryJson({
  String id = 'q1',
  String studentName = 'Asha Rao',
  int status = 2,
  String? followUpDate = '2026-12-12',
  Map<String, Object?>? assignedStaff = const {'id': 'st1', 'name': 'Meera Iyer'},
}) => {
  'id': id,
  'enquiryNo': 'ENQ/2026-27/0001',
  'studentName': studentName,
  'className': 'Class 1',
  'enquiryStatus': status,
  'followUpDate': followUpDate,
  'assignedStaff': assignedStaff,
  'createdAt': '2026-12-01T09:30:00.000Z',
};

const Map<String, Object?> homeBannerJson = {
  'id': 'b1',
  'title': 'Admissions open',
  'image': {'id': 'f1', 'url': 'https://cdn.example.com/b1.png'},
  'linkUrl': 'https://example.com/admissions',
};

Map<String, Object?> _greeting(String role, {String? logoUrl}) => {
  'firstName': 'Asha',
  'roleName': role,
  'date': '2026-12-13',
  'logoUrl': logoUrl,
};

/// The logo of the school an Owner's or an Admin's home is about; the other homes' schools have none.
const homeLogoUrl = 'https://cdn.test/public/s1/i1/2/l1';

/// HOME-01 `data` for an Owner or an Admin: the shared cards and the school's.
Map<String, Object?> adminHomeJson() => {
  'greeting': _greeting('Institution Admin', logoUrl: homeLogoUrl),
  'unreadCount': 3,
  'banners': [homeBannerJson],
  'upcomingEvents': [eventJson()],
  'tiles': {'totalStudents': 412, 'teachersAndStaff': 38, 'pendingAdmissions': 9},
  'actionRequired': [homeEnquiryJson()],
  'recentAdmissions': [homeEnquiryJson(id: 'q2', studentName: 'Bala Menon', status: 5, followUpDate: null)],
  'studentTrend': [
    for (final (i, students) in homeTrend.indexed)
      {'date': '2026-11-${(i * 7 + 1).toString().padLeft(2, '0')}', 'students': students},
  ],
  'admissionsSplit': {'newEnquiries': 5, 'visited': 4, 'followUpsDue': 3},
  'weekAttendance': {
    'days': [
      for (final (i, percentage) in homeWeekPercentages.indexed)
        {'date': '2026-12-${(7 + i).toString().padLeft(2, '0')}', 'percentage': percentage},
    ],
    'weekPercentage': 93.17,
    'previousWeekPercentage': 91,
  },
  'feesSnapshot': {'total': '1830000.00', 'collected': '1245000.00', 'pending': '320500.50', 'collectedPercent': 68},
};

/// The seven days ending Sunday 13 Dec 2026, which had no register.
const List<num?> homeWeekPercentages = [93, 95.5, 96, 91, 94, 90, null];

/// Eight weeks of students, the earliest first; the last is the tile's count.
const homeTrend = [380, 384, 390, 395, 398, 401, 404, 412];

const Map<String, Object?> _lessonJson = {
  'periodNo': 2,
  'label': null,
  'startTime': '09:45',
  'endTime': '10:30',
  'isBreak': false,
  'subject': {'id': 'sub1', 'name': 'Mathematics'},
  'teacher': {'id': 't1', 'displayName': 'Meera Iyer'},
  'sectionName': 'A',
  'className': '7th',
};

const Map<String, Object?> _diaryJson = {
  'id': 'd1',
  'diaryDate': '2026-12-12',
  'subject': {'id': 'sub1', 'name': 'Mathematics'},
  'description': 'Exercise 4.2, questions 1 to 6',
  'teacher': {'id': 't1', 'displayName': 'Meera Iyer'},
  'sectionName': 'A',
  'className': '7th',
};

/// HOME-01 `data` for a class teacher.
Map<String, Object?> teacherHomeJson({bool canMark = true, bool isSubmitted = false}) => {
  'greeting': _greeting('Teacher'),
  'unreadCount': 0,
  'banners': <Object?>[],
  'upcomingEvents': <Object?>[],
  'todayTimetable': [
    _lessonJson,
    {
      ..._lessonJson,
      'periodNo': 3,
      'label': 'Lunch',
      'startTime': '10:30',
      'endTime': '11:00',
      'isBreak': true,
      'subject': null,
      'teacher': null,
    },
  ],
  'attendanceCard': {
    'section': {'id': 'sec1', 'name': 'A', 'className': '7th'},
    'date': '2026-12-13',
    'isHoliday': false,
    'holidayTitle': null,
    'rosterCount': 40,
    'presentCount': 37,
    'isSubmitted': isSubmitted,
    'canMark': canMark,
  },
  'diaryDue': 2,
  'recentDiaryEntries': [_diaryJson],
  'recentResults': [
    {
      'publicationId': 'pub1',
      'exam': {'id': 'ex1', 'name': 'Half yearly', 'examType': 2},
      'section': {'id': 'sec1', 'name': 'A', 'className': '7th'},
      'publishedAt': '2026-12-10T08:00:00.000Z',
      'totalStudents': 40,
      'passedStudents': 38,
      'classAveragePercentage': '72.50',
    },
  ],
};

/// HOME-01 `data` for a parent, for the child chosen.
Map<String, Object?> parentHomeJson() => {
  'greeting': _greeting('Parent'),
  'unreadCount': 1,
  'banners': <Object?>[],
  'upcomingEvents': [eventJson()],
  'todayTimetable': [_lessonJson],
  'attendanceCard': {
    'date': '2026-12-13',
    'todayStatus': 'present',
    'holidayTitle': null,
    'month': '2026-12',
    'monthPercentage': 92.5,
    'recentDays': [
      {'date': '2026-12-11', 'status': 'present'},
      {'date': '2026-12-12', 'status': 'absent'},
      {'date': '2026-12-13', 'status': 'holiday'},
    ],
  },
  'recentMarks': [
    {
      'exam': {'id': 'ex1', 'name': 'Half yearly', 'examType': 2},
      'publishedAt': '2026-12-10T08:00:00.000Z',
      'totalObtained': 412,
      'totalMax': 500,
      'percentage': 82.4,
      'gradeName': 'A',
      'isPassed': true,
    },
  ],
  'diaryNotes': [_diaryJson],
};

/// What [adminHomeJson] reads as, for the cards a screen test shows.
final adminHome = HomeOverview(
  greeting: HomeGreeting(
    firstName: 'Asha',
    roleName: 'Institution Admin',
    date: DateTime(2026, 12, 13),
    logoUrl: homeLogoUrl,
  ),
  banners: const [
    HomeBanner(
      id: 'b1',
      title: 'Admissions open',
      imageUrl: 'https://cdn.example.com/b1.png',
      linkUrl: 'https://example.com/admissions',
    ),
  ],
  upcomingEvents: [schoolEvent()],
  tiles: const HomeTiles(totalStudents: 412, teachersAndStaff: 38, pendingAdmissions: 9),
  studentTrend: const HomeStudentTrend(homeTrend),
  admissionsSplit: const HomeAdmissionsSplit(newEnquiries: 5, visited: 4, followUpsDue: 3),
  weekAttendance: HomeWeekAttendance(
    days: [
      for (final (i, percentage) in homeWeekPercentages.indexed)
        HomeAttendanceDay(date: DateTime(2026, 12, 7 + i), percentage: percentage?.toDouble()),
    ],
    weekPercentage: 93.17,
    previousWeekPercentage: 91,
  ),
  feesSnapshot: const HomeFeesSnapshot(
    total: '1830000.00',
    collected: '1245000.00',
    pending: '320500.50',
    collectedPercent: 68,
  ),
  actionRequired: const [
    HomeEnquiry(
      id: 'q1',
      enquiryNo: 'ENQ/2026-27/0001',
      studentName: 'Asha Rao',
      className: 'Class 1',
      status: EnquiryStatus.followUp,
      followUpDate: '2026-12-12',
      assignedStaffName: 'Meera Iyer',
    ),
  ],
  recentAdmissions: const [
    HomeEnquiry(
      id: 'q2',
      enquiryNo: 'ENQ/2026-27/0001',
      studentName: 'Bala Menon',
      className: 'Class 1',
      status: EnquiryStatus.admitted,
      assignedStaffName: 'Meera Iyer',
    ),
  ],
);

const lesson = HomeLesson(
  periodNo: 2,
  startTime: '09:45',
  endTime: '10:30',
  isBreak: false,
  subjectName: 'Mathematics',
  teacherName: 'Meera Iyer',
  sectionName: 'A',
  className: '7th',
);

final diaryEntry = HomeDiaryEntry(
  id: 'd1',
  day: DateTime(2026, 12, 12),
  subjectName: 'Mathematics',
  description: 'Exercise 4.2, questions 1 to 6',
  teacherName: 'Meera Iyer',
  sectionName: 'A',
  className: '7th',
);

final teacherHome = HomeOverview(
  greeting: HomeGreeting(firstName: 'Asha', roleName: 'Teacher', date: DateTime(2026, 12, 13)),
  upcomingEvents: const [],
  todayTimetable: const [
    lesson,
    HomeLesson(
      periodNo: 3,
      label: 'Lunch',
      startTime: '10:30',
      endTime: '11:00',
      isBreak: true,
      sectionName: 'A',
      className: '7th',
    ),
  ],
  classAttendance: const HomeClassAttendance(
    sectionId: 'sec1',
    sectionName: 'A',
    className: '7th',
    isHoliday: false,
    rosterCount: 40,
    presentCount: 37,
    isSubmitted: false,
    canMark: true,
  ),
  diaryDue: 2,
  recentDiaryEntries: [diaryEntry],
  recentResults: const [
    HomeResult(
      publicationId: 'pub1',
      examName: 'Half yearly',
      sectionName: 'A',
      className: '7th',
      totalStudents: 40,
      passedStudents: 38,
      classAveragePercentage: '72.50',
    ),
  ],
);

final parentHome = HomeOverview(
  greeting: HomeGreeting(firstName: 'Asha', roleName: 'Parent', date: DateTime(2026, 12, 13)),
  upcomingEvents: const [],
  todayTimetable: const [lesson],
  childAttendance: const HomeChildAttendance(
    todayStatus: DayStatus.present,
    monthPercentage: 92.5,
    recentDays: [
      HomeChildDay(day: '2026-12-11', status: DayStatus.present),
      HomeChildDay(day: '2026-12-12', status: DayStatus.absent),
      HomeChildDay(day: '2026-12-13', status: DayStatus.holiday),
    ],
  ),
  recentMarks: const [
    HomeMarks(
      examName: 'Half yearly',
      totalObtained: 412,
      totalMax: 500,
      percentage: 82.4,
      gradeName: 'A',
      isPassed: true,
    ),
  ],
  diaryNotes: [diaryEntry],
);
