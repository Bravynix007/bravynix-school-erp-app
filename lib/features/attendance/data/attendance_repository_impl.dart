import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/attendance/data/attendance_models.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_calendar.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_repository.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_roster.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<MarkingSections> sections(String institutionId) => _api.data(
    APIEndpoint.attendanceSections,
    query: {'institutionId': institutionId},
    parse: AttendanceModels.sections,
  );

  @override
  Future<AttendanceRoster> roster(String sectionId, String day) => _api.data(
    APIEndpoint.attendanceRoster,
    query: {'sectionId': sectionId, 'date': day},
    parse: AttendanceModels.roster,
  );

  @override
  Future<int> submit({
    required String sectionId,
    required String day,
    required int rosterCount,
    required List<MarkChange> exceptions,
    required String idempotencyKey,
  }) => _api.data(
    APIEndpoint.attendanceSessions,
    method: HttpMethod.post,
    idempotencyKey: idempotencyKey,
    body: AttendanceModels.submitBody(
      sectionId: sectionId,
      day: day,
      rosterCount: rosterCount,
      exceptions: exceptions,
    ),
    parse: AttendanceModels.rosterCount,
  );

  @override
  Future<void> correct(String registerId, int version, List<MarkChange> changes) => _api.data(
    APIEndpoint.attendanceSessionMarks(registerId),
    method: HttpMethod.patch,
    body: AttendanceModels.correctBody(version, changes),
    parse: (_) {},
  );

  @override
  Future<void> voidRegister(String registerId, int version, String reason) => _api.data(
    APIEndpoint.attendanceSessionVoid(registerId),
    method: HttpMethod.post,
    body: {'version': version, 'reason': reason},
    parse: (_) {},
  );

  @override
  Future<AttendanceCalendar> calendar(String studentId, String month) =>
      _api.data(APIEndpoint.studentAttendance(studentId), query: {'month': month}, parse: AttendanceModels.calendar);

  @override
  Future<DayDetail> dayDetail(String studentId, String day) =>
      _api.data(APIEndpoint.studentAttendanceDay(studentId, day), parse: AttendanceModels.dayDetail);
}
