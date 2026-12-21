import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_calendar.dart';
import 'package:bravynix_school_erp/features/events/data/event_models.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';

/// JSON → domain for HOME-01. Every card is read on its own, so one that is missing or null is null here and the rest
/// still show. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class HomeModels {
  static HomeOverview overview(Object? raw, {Set<String> failedCards = const {}}) {
    final json = jsonObject(raw);
    return HomeOverview(
      greeting: _card(json['greeting'], _greeting),
      banners: _cards(json['banners'], _banner),
      upcomingEvents: _cards(json['upcomingEvents'], EventModels.event),
      tiles: _card(json['tiles'], _tiles),
      actionRequired: _cards(json['actionRequired'], _enquiry),
      recentAdmissions: _cards(json['recentAdmissions'], _enquiry),
      studentTrend: json['studentTrend'] == null ? null : _trend(json['studentTrend']),
      admissionsSplit: _card(json['admissionsSplit'], _split),
      weekAttendance: _card(json['weekAttendance'], _weekAttendance),
      feesSnapshot: _card(json['feesSnapshot'], _fees),
      todayTimetable: _cards(json['todayTimetable'], _lesson),
      // A teacher's card names its section; a parent's has the child's day.
      classAttendance: _card(
        json['attendanceCard'],
        (card) => card.containsKey('section') ? _classAttendance(card) : null,
      ),
      childAttendance: _card(
        json['attendanceCard'],
        (card) => card.containsKey('todayStatus') ? _childAttendance(card) : null,
      ),
      diaryDue: json['diaryDue'] as int?,
      recentDiaryEntries: _cards(json['recentDiaryEntries'], _diary),
      recentResults: _cards(json['recentResults'], _result),
      recentMarks: _cards(json['recentMarks'], _marks),
      diaryNotes: _cards(json['diaryNotes'], _diary),
      failedCards: failedCards,
    );
  }

  /// The names in `meta.failedCards`.
  static Set<String> failedCards(Object? raw) => switch (raw) {
    final List<dynamic> names => {for (final name in names) name as String},
    _ => const {},
  };

  static T? _card<T>(Object? raw, T? Function(Map<String, dynamic> json) read) =>
      raw == null ? null : read(jsonObject(raw));

  static List<T>? _cards<T>(Object? raw, T Function(Object? json) read) =>
      raw == null ? null : [for (final item in jsonList(raw)) read(item)];

  static HomeGreeting _greeting(Map<String, dynamic> json) => HomeGreeting(
    firstName: json['firstName'] as String?,
    roleName: json['roleName'] as String,
    date: _day(json['date']),
    logoUrl: json['logoUrl'] as String?,
  );

  static HomeBanner _banner(Object? raw) {
    final json = jsonObject(raw);
    return HomeBanner(
      id: json['id'] as String,
      title: json['title'] as String,
      imageUrl: jsonObject(json['image'])['url'] as String,
      linkUrl: json['linkUrl'] as String?,
    );
  }

  static HomeTiles _tiles(Map<String, dynamic> json) => HomeTiles(
    totalStudents: (json['totalStudents'] as num).toInt(),
    teachersAndStaff: (json['teachersAndStaff'] as num).toInt(),
    pendingAdmissions: (json['pendingAdmissions'] as num).toInt(),
  );

  static HomeStudentTrend _trend(Object? raw) {
    final students = [for (final point in jsonList(raw)) (jsonObject(point)['students'] as num).toInt()];
    if (students.length < 2) throw const FormatException('A trend has at least two points');
    return HomeStudentTrend(students);
  }

  static HomeFeesSnapshot _fees(Map<String, dynamic> json) => HomeFeesSnapshot(
    total: json['total'] as String,
    collected: json['collected'] as String,
    pending: json['pending'] as String,
    collectedPercent: (json['collectedPercent'] as num?)?.toDouble(),
  );

  static HomeWeekAttendance _weekAttendance(Map<String, dynamic> json) => HomeWeekAttendance(
    days: [
      for (final raw in jsonList(json['days']))
        HomeAttendanceDay(
          date: _day(jsonObject(raw)['date']),
          percentage: (jsonObject(raw)['percentage'] as num?)?.toDouble(),
        ),
    ],
    weekPercentage: (json['weekPercentage'] as num?)?.toDouble(),
    previousWeekPercentage: (json['previousWeekPercentage'] as num?)?.toDouble(),
  );

  static HomeAdmissionsSplit _split(Map<String, dynamic> json) => HomeAdmissionsSplit(
    newEnquiries: (json['newEnquiries'] as num).toInt(),
    visited: (json['visited'] as num).toInt(),
    followUpsDue: (json['followUpsDue'] as num).toInt(),
  );

  static HomeEnquiry _enquiry(Object? raw) {
    final json = jsonObject(raw);
    final staff = json['assignedStaff'];
    return HomeEnquiry(
      id: json['id'] as String,
      enquiryNo: json['enquiryNo'] as String,
      studentName: json['studentName'] as String,
      className: json['className'] as String,
      status: EnquiryStatus.fromCode(json['enquiryStatus']),
      followUpDate: json['followUpDate'] as String?,
      assignedStaffName: staff == null ? null : jsonObject(staff)['name'] as String,
    );
  }

  static HomeLesson _lesson(Object? raw) {
    final json = jsonObject(raw);
    return HomeLesson(
      periodNo: (json['periodNo'] as num).toInt(),
      label: json['label'] as String?,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      isBreak: json['isBreak'] as bool,
      subjectName: _name(json['subject'], 'name'),
      teacherName: _name(json['teacher'], 'displayName'),
      sectionName: json['sectionName'] as String?,
      className: json['className'] as String?,
    );
  }

  static HomeClassAttendance _classAttendance(Map<String, dynamic> json) {
    final section = jsonObject(json['section']);
    return HomeClassAttendance(
      sectionId: section['id'] as String,
      sectionName: section['name'] as String,
      className: section['className'] as String,
      isHoliday: json['isHoliday'] as bool,
      holidayTitle: json['holidayTitle'] as String?,
      rosterCount: (json['rosterCount'] as num).toInt(),
      presentCount: (json['presentCount'] as num).toInt(),
      isSubmitted: json['isSubmitted'] as bool,
      canMark: json['canMark'] as bool,
    );
  }

  static HomeChildAttendance _childAttendance(Map<String, dynamic> json) => HomeChildAttendance(
    // A status the app does not know reads as a day with nothing marked.
    todayStatus: DayStatus.fromCode(json['todayStatus'] as String) ?? DayStatus.notMarked,
    holidayTitle: json['holidayTitle'] as String?,
    monthPercentage: json['monthPercentage'] as num?,
    recentDays: [
      for (final raw in (json['recentDays'] as List<Object?>?) ?? const []) ?_childDay(jsonObject(raw)),
    ],
  );

  /// A day with a status the app does not know is left out of the strip rather than drawn as something else.
  static HomeChildDay? _childDay(Map<String, dynamic> json) {
    final status = DayStatus.fromCode(json['status'] as String);
    return status == null ? null : HomeChildDay(day: json['date'] as String, status: status);
  }

  static HomeDiaryEntry _diary(Object? raw) {
    final json = jsonObject(raw);
    return HomeDiaryEntry(
      id: json['id'] as String,
      day: _day(json['diaryDate']),
      subjectName: jsonObject(json['subject'])['name'] as String,
      description: json['description'] as String,
      teacherName: _name(json['teacher'], 'displayName'),
      sectionName: json['sectionName'] as String?,
      className: json['className'] as String?,
    );
  }

  static HomeResult _result(Object? raw) {
    final json = jsonObject(raw);
    final section = jsonObject(json['section']);
    return HomeResult(
      publicationId: json['publicationId'] as String,
      examName: jsonObject(json['exam'])['name'] as String,
      sectionName: section['name'] as String?,
      className: section['className'] as String?,
      totalStudents: (json['totalStudents'] as num).toInt(),
      passedStudents: (json['passedStudents'] as num).toInt(),
      classAveragePercentage: json['classAveragePercentage'] as String?,
    );
  }

  static HomeMarks _marks(Object? raw) {
    final json = jsonObject(raw);
    return HomeMarks(
      examName: jsonObject(json['exam'])['name'] as String,
      totalObtained: json['totalObtained'] as num,
      totalMax: json['totalMax'] as num,
      percentage: json['percentage'] as num,
      gradeName: json['gradeName'] as String?,
      isPassed: json['isPassed'] as bool,
    );
  }

  static String? _name(Object? raw, String key) => raw == null ? null : jsonObject(raw)[key] as String;

  static DateTime _day(Object? value) =>
      Formatters.parseDay(value! as String) ?? (throw FormatException('Not a day: $value'));
}
