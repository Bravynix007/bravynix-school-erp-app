import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_calendar.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';
import 'package:equatable/equatable.dart';

/// Whose home screen to read: an Institution for an Owner, an Admin or a teacher, a child for a parent (API design
/// 10.27). The API takes exactly one of the two.
sealed class HomeScope extends Equatable {
  const new();
}

final class InstitutionHome extends HomeScope {
  const new(this.institutionId);

  final String institutionId;

  @override
  List<Object?> get props => [institutionId];
}

final class ChildHome extends HomeScope {
  const new(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// The greeting header: the app adds "Good morning" and the like from the hour.
class HomeGreeting extends Equatable {
  const new({required this.roleName, required this.date, this.firstName, this.logoUrl});

  /// Null for a person who gave no first name.
  final String? firstName;
  final String roleName;

  /// Today in IST.
  final DateTime date;

  /// The public address of the logo of the school the home is about: its Institution's, else its Society's; null when
  /// neither has one.
  final String? logoUrl;

  @override
  List<Object?> get props => [firstName, roleName, date, logoUrl];
}

/// A picture of the carousel, and the address a tap on it opens.
class HomeBanner extends Equatable {
  const new({required this.id, required this.title, required this.imageUrl, this.linkUrl});

  final String id;
  final String title;
  final String imageUrl;
  final String? linkUrl;

  @override
  List<Object?> get props => [id, title, imageUrl, linkUrl];
}

/// The three tiles of an Owner or an Admin.
class HomeTiles extends Equatable {
  const new({
    required this.totalStudents,
    required this.teachersAndStaff,
    required this.pendingAdmissions,
  });

  final int totalStudents;
  final int teachersAndStaff;
  final int pendingAdmissions;

  @override
  List<Object?> get props => [totalStudents, teachersAndStaff, pendingAdmissions];
}

/// The students an Institution had on each of the last eight weeks' days, the earliest first and today last (the
/// last equals [HomeTiles.totalStudents]).
class HomeStudentTrend extends Equatable {
  const new(this.students);

  /// At least two points; the data layer refuses fewer.
  final List<int> students;

  int get first => students.first;
  int get last => students.last;

  /// This week's change: today against the point a week before.
  int get change => students.last - students[students.length - 2];

  @override
  List<Object?> get props => [students];
}

/// Where the open enquiries stand. The counts overlap: a follow-up that is due is also new or visited, and an enquiry
/// that was neither is in no count, so they are never added up; [HomeTiles.pendingAdmissions] is the whole.
class HomeAdmissionsSplit extends Equatable {
  const new({required this.newEnquiries, required this.visited, required this.followUpsDue});

  final int newEnquiries;
  final int visited;
  final int followUpsDue;

  @override
  List<Object?> get props => [newEnquiries, visited, followUpsDue];
}

/// One day of the week's attendance: the share present, or null for a day with no register (a Sunday, a holiday).
class HomeAttendanceDay extends Equatable {
  const new({required this.date, this.percentage});

  final DateTime date;

  /// 0 to 100.
  final double? percentage;

  @override
  List<Object?> get props => [date, percentage];
}

/// The attendance of the last seven days across an Institution, and how the week stands against the one before.
class HomeWeekAttendance extends Equatable {
  const new({required this.days, this.weekPercentage, this.previousWeekPercentage});

  /// The seven days ending today, the earliest first.
  final List<HomeAttendanceDay> days;

  /// Null for a week with no register.
  final double? weekPercentage;
  final double? previousWeekPercentage;

  /// This week against the last, in points, when both weeks have registers.
  double? get change {
    final now = weekPercentage;
    final before = previousWeekPercentage;
    return now == null || before == null ? null : now - before;
  }

  @override
  List<Object?> get props => [days, weekPercentage, previousWeekPercentage];
}

/// The fees of the Institution's current academic year over every open account. Money arrives as exact decimal strings
/// and stays strings (API design 7.3).
class HomeFeesSnapshot extends Equatable {
  const new({required this.total, required this.collected, required this.pending, this.collectedPercent});

  final String total;
  final String collected;
  final String pending;

  /// 0 to 100, one decimal; null while nothing is billed.
  final double? collectedPercent;

  /// [collectedPercent] as a whole number to say aloud and show: 99.6 is not "100%" while something is pending, nor 0.4
  /// "0%" once something is collected, as a head would read those as all paid or none paid.
  int? get shownPercent {
    final percent = collectedPercent?.round();
    if (percent == null) return null;
    final collectedPaise = paiseOf(collected) ?? 0;
    final pendingPaise = paiseOf(pending) ?? 0;
    return collectedPaise > 0 && pendingPaise > 0 ? percent.clamp(1, 99) : percent;
  }

  @override
  List<Object?> get props => [total, collected, pending, collectedPercent];
}

/// An enquiry as a card of the home screen: who, for which class, where it stands and when to follow up.
class HomeEnquiry extends Equatable {
  const new({
    required this.id,
    required this.enquiryNo,
    required this.studentName,
    required this.className,
    required this.status,
    this.followUpDate,
    this.assignedStaffName,
  });

  final String id;
  final String enquiryNo;
  final String studentName;
  final String className;
  final EnquiryStatus status;

  /// `YYYY-MM-DD`.
  final String? followUpDate;
  final String? assignedStaffName;

  /// The server keeps the date of an Admitted or ended enquiry, but there is nothing left to follow up.
  String? get nextFollowUp => status.isOpen ? followUpDate : null;

  @override
  List<Object?> get props => [id, enquiryNo, studentName, className, status, followUpDate, assignedStaffName];
}

/// One period of today's timetable.
class HomeLesson extends Equatable {
  const new({
    required this.periodNo,
    required this.startTime,
    required this.endTime,
    required this.isBreak,
    this.label,
    this.subjectName,
    this.teacherName,
    this.sectionName,
    this.className,
  });

  final int periodNo;
  final String? label;

  /// `HH:mm`.
  final String startTime;
  final String endTime;
  final bool isBreak;
  final String? subjectName;
  final String? teacherName;
  final String? sectionName;
  final String? className;

  @override
  List<Object?> get props => [
    periodNo,
    label,
    startTime,
    endTime,
    isBreak,
    subjectName,
    teacherName,
    sectionName,
    className,
  ];
}

/// The attendance card of a class teacher: how the section they lead stands today.
class HomeClassAttendance extends Equatable {
  const new({
    required this.sectionId,
    required this.sectionName,
    required this.className,
    required this.isHoliday,
    required this.rosterCount,
    required this.presentCount,
    required this.isSubmitted,
    required this.canMark,
    this.holidayTitle,
  });

  final String sectionId;
  final String sectionName;
  final String className;
  final bool isHoliday;
  final String? holidayTitle;
  final int rosterCount;

  /// Students on the roll who are Present; everyone until a session is submitted.
  final int presentCount;
  final bool isSubmitted;

  /// Whether the Mark button is offered now.
  final bool canMark;

  @override
  List<Object?> get props => [
    sectionId,
    sectionName,
    className,
    isHoliday,
    holidayTitle,
    rosterCount,
    presentCount,
    isSubmitted,
    canMark,
  ];
}

/// The attendance card of a parent: the child's day, and the month so far.
class HomeChildAttendance extends Equatable {
  const new({required this.todayStatus, this.holidayTitle, this.monthPercentage, this.recentDays = const []});

  final DayStatus todayStatus;
  final String? holidayTitle;

  /// Null while no day of the month was marked.
  final num? monthPercentage;

  /// The last days with a mark or a holiday, oldest first (up to 14), for the strip of dots.
  final List<HomeChildDay> recentDays;

  @override
  List<Object?> get props => [todayStatus, holidayTitle, monthPercentage, recentDays];
}

/// One day of the strip on a parent's home: what the day was.
class HomeChildDay extends Equatable {
  const new({required this.day, required this.status});

  /// `YYYY-MM-DD`.
  final String day;
  final DayStatus status;

  @override
  List<Object?> get props => [day, status];
}

/// A diary entry as a card of the home screen.
class HomeDiaryEntry extends Equatable {
  const new({
    required this.id,
    required this.day,
    required this.subjectName,
    required this.description,
    this.teacherName,
    this.sectionName,
    this.className,
  });

  final String id;
  final DateTime day;
  final String subjectName;
  final String description;
  final String? teacherName;
  final String? sectionName;
  final String? className;

  @override
  List<Object?> get props => [id, day, subjectName, description, teacherName, sectionName, className];
}

/// A result a teacher's sections last had published.
class HomeResult extends Equatable {
  const new({
    required this.publicationId,
    required this.examName,
    required this.totalStudents,
    required this.passedStudents,
    this.sectionName,
    this.className,
    this.classAveragePercentage,
  });

  final String publicationId;
  final String examName;
  final String? sectionName;
  final String? className;
  final int totalStudents;
  final int passedStudents;

  /// A decimal as text, for example `78.50`; null when no mark was entered.
  final String? classAveragePercentage;

  @override
  List<Object?> get props => [
    publicationId,
    examName,
    sectionName,
    className,
    totalStudents,
    passedStudents,
    classAveragePercentage,
  ];
}

/// One result of the child, without its subjects.
class HomeMarks extends Equatable {
  const new({
    required this.examName,
    required this.totalObtained,
    required this.totalMax,
    required this.percentage,
    required this.isPassed,
    this.gradeName,
  });

  final String examName;
  final num totalObtained;
  final num totalMax;
  final num percentage;
  final String? gradeName;
  final bool isPassed;

  @override
  List<Object?> get props => [examName, totalObtained, totalMax, percentage, gradeName, isPassed];
}

/// Every card of HOME-01 but the unread count, which the bell reads on its own so that it can read it again on the way back from the inbox. A card the role does not have, one with nothing to say and one that could not be computed
/// are all null; [failedCards] names the last kind, so the screen can tell the person something is missing.
class HomeOverview extends Equatable {
  const new({
    this.greeting,
    this.banners,
    this.upcomingEvents,
    this.tiles,
    this.actionRequired,
    this.recentAdmissions,
    this.studentTrend,
    this.admissionsSplit,
    this.weekAttendance,
    this.feesSnapshot,
    this.todayTimetable,
    this.classAttendance,
    this.childAttendance,
    this.diaryDue,
    this.recentDiaryEntries,
    this.recentResults,
    this.recentMarks,
    this.diaryNotes,
    this.failedCards = const {},
  });

  final HomeGreeting? greeting;
  final List<HomeBanner>? banners;
  final List<SchoolEvent>? upcomingEvents;

  /// Owner and Admin.
  final HomeTiles? tiles;
  final List<HomeEnquiry>? actionRequired;
  final List<HomeEnquiry>? recentAdmissions;
  final HomeStudentTrend? studentTrend;
  final HomeAdmissionsSplit? admissionsSplit;
  final HomeWeekAttendance? weekAttendance;
  final HomeFeesSnapshot? feesSnapshot;

  /// Teacher and parent.
  final List<HomeLesson>? todayTimetable;

  /// Teacher: the section they lead.
  final HomeClassAttendance? classAttendance;

  /// Parent: the child.
  final HomeChildAttendance? childAttendance;

  /// A teacher: how many of today's lessons have no diary entry yet.
  final int? diaryDue;

  /// Teacher.
  final List<HomeDiaryEntry>? recentDiaryEntries;
  final List<HomeResult>? recentResults;

  /// Parent.
  final List<HomeMarks>? recentMarks;
  final List<HomeDiaryEntry>? diaryNotes;

  /// The names of the cards that could not be computed (`meta.failedCards`).
  final Set<String> failedCards;

  @override
  List<Object?> get props => [
    greeting,
    banners,
    upcomingEvents,
    tiles,
    actionRequired,
    recentAdmissions,
    studentTrend,
    admissionsSplit,
    weekAttendance,
    feesSnapshot,
    todayTimetable,
    classAttendance,
    childAttendance,
    diaryDue,
    recentDiaryEntries,
    recentResults,
    recentMarks,
    diaryNotes,
    failedCards,
  ];
}
