import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_calendar.dart';
import 'package:bravynix_school_erp/features/home/data/home_models.dart';
import 'package:bravynix_school_erp/features/home/data/home_repository_impl.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/home.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({HomeRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: HomeRepositoryImpl(api: api), adapter: adapter);
  }

  group('models', () {
    test("read an Admin's cards", () {
      final overview = HomeModels.overview(adminHomeJson());
      expect(
        overview.greeting,
        HomeGreeting(
          firstName: 'Asha',
          roleName: 'Institution Admin',
          date: DateTime(2026, 12, 13),
          logoUrl: homeLogoUrl,
        ),
      );
      expect(overview.banners, adminHome.banners);
      expect(overview.upcomingEvents?.single.title, 'Annual Day');
      expect(overview.tiles, adminHome.tiles);
      expect(overview.actionRequired, adminHome.actionRequired);
      expect(overview.recentAdmissions, adminHome.recentAdmissions);
      expect(overview.recentAdmissions?.single.followUpDate, isNull);
      expect(overview.studentTrend, const HomeStudentTrend(homeTrend));
      expect(overview.studentTrend?.change, 8);
      expect(overview.admissionsSplit, const HomeAdmissionsSplit(newEnquiries: 5, visited: 4, followUpsDue: 3));
      expect(overview.feesSnapshot, adminHome.feesSnapshot);
      expect(overview.weekAttendance, adminHome.weekAttendance);
      expect(overview.weekAttendance?.days.length, 7);
      expect(overview.weekAttendance?.days.last.percentage, isNull, reason: 'a day with no register');
      expect(overview.weekAttendance?.change, closeTo(2.17, 0.001));
      // Cards of the other roles are not there.
      expect(overview.todayTimetable, isNull);
      expect(overview.classAttendance, isNull);
      expect(overview.recentMarks, isNull);
    });

    test("read a teacher's cards, and tell the class card from a child's by its section", () {
      final overview = HomeModels.overview(teacherHomeJson());
      expect(overview.todayTimetable, teacherHome.todayTimetable);
      expect(overview.classAttendance, teacherHome.classAttendance);
      expect(overview.childAttendance, isNull);
      expect(overview.diaryDue, 2);
      expect(overview.recentDiaryEntries, teacherHome.recentDiaryEntries);
      expect(overview.recentResults, teacherHome.recentResults);
      // A break has no subject or teacher.
      expect(overview.todayTimetable?.last.subjectName, isNull);
    });

    test("read a parent's cards, and tell the child's attendance card by the day's status", () {
      final overview = HomeModels.overview(parentHomeJson());
      expect(overview.childAttendance, parentHome.childAttendance);
      expect(overview.classAttendance, isNull);
      expect(overview.diaryDue, isNull);
      expect(overview.recentMarks, parentHome.recentMarks);
      expect(overview.diaryNotes, parentHome.diaryNotes);
    });

    test('read a strip of days, leave out a day of a status the app does not know and accept none at all', () {
      final json = parentHomeJson();
      final card = json['attendanceCard']! as Map<String, Object?>;
      (card['recentDays']! as List<Object?>).add({'date': '2026-12-14', 'status': 'on_a_trip'});
      expect(HomeModels.overview(json).childAttendance?.recentDays, parentHome.childAttendance?.recentDays);
      card.remove('recentDays');
      expect(HomeModels.overview(json).childAttendance?.recentDays, isEmpty);
    });

    test('read a day status the app does not know as a day with nothing marked', () {
      final json = parentHomeJson();
      (json['attendanceCard']! as Map<String, Object?>)['todayStatus'] = 'on_a_trip';
      expect(HomeModels.overview(json).childAttendance?.todayStatus, DayStatus.notMarked);
    });

    test('keep a card that is null as null, and name the ones that failed', () {
      final overview = HomeModels.overview(
        {...adminHomeJson(), 'tiles': null},
        failedCards: HomeModels.failedCards(['tiles']),
      );
      expect(overview.tiles, isNull);
      expect(overview.failedCards, {'tiles'});
      expect(overview.actionRequired, isNotEmpty);
      expect(HomeModels.failedCards(null), isEmpty);
    });

    test('read an enquiry status the cards name', () {
      expect(HomeModels.overview(adminHomeJson()).actionRequired?.single.status, EnquiryStatus.followUp);
    });
  });

  group('the repository', () {
    test('reads an Institution with institutionId only, and names the failed cards from meta', () async {
      final (:repository, :adapter) = build(
        () => okReply(
          {...adminHomeJson(), 'tiles': null},
          meta: {
            'failedCards': ['tiles'],
          },
        ),
      );
      final overview = await repository.overview(const InstitutionHome('i1'));
      final request = adapter.requests.single;
      expect([request.method, request.uri.path], ['GET', '/v1/home']);
      expect(request.uri.queryParameters, {'institutionId': 'i1'});
      expect(overview.failedCards, {'tiles'});
      expect(overview.tiles, isNull);
    });

    test('reads a child with studentId only', () async {
      final (:repository, :adapter) = build(() => okReply(parentHomeJson(), meta: {'failedCards': <String>[]}));
      final overview = await repository.overview(const ChildHome('s1'));
      expect(adapter.requests.single.uri.queryParameters, {'studentId': 's1'});
      expect(overview.failedCards, isEmpty);
      expect(overview.recentMarks, isNotEmpty);
    });

    test('leaves the chart cards null when the API says so, and refuses a trend of one point', () async {
      final overview = HomeModels.overview({
        ...adminHomeJson(),
        'studentTrend': null,
        'admissionsSplit': null,
        'weekAttendance': null,
        'feesSnapshot': null,
      });
      expect(overview.feesSnapshot, isNull);
      expect(overview.weekAttendance, isNull);
      expect(overview.studentTrend, isNull);
      expect(overview.admissionsSplit, isNull);
      final (:repository, adapter: _) = build(
        () => okReply(
          {
            'studentTrend': [
              {'date': '2026-12-20', 'students': 4},
            ],
          },
          meta: {'failedCards': <String>[]},
        ),
      );
      await expectLater(repository.overview(const InstitutionHome('i1')), throwsA(isA<ApiFailure>()));
    });

    test('says why it was refused', () async {
      final (:repository, adapter: _) = build(() => errorReply(403, 'CHILD_ACCESS_BLOCKED'));
      await expectLater(
        repository.overview(const ChildHome('s1')),
        throwsA(isA<ApiFailure>().having((failure) => failure.code, 'code', 'CHILD_ACCESS_BLOCKED')),
      );
    });

    test('turns an answer that is not the shape promised into a failure', () async {
      final (:repository, adapter: _) = build(
        () => okReply(
          {
            'tiles': {'totalStudents': 'many'},
          },
          meta: {'failedCards': <String>[]},
        ),
      );
      await expectLater(repository.overview(const InstitutionHome('i1')), throwsA(isA<ApiFailure>()));
    });
  });
}
