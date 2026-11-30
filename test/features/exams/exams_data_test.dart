import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/exams/data/exam_models.dart';
import 'package:bravynix_school_erp/features/exams/data/exams_repository_impl.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/exams.dart';
import '../../helpers/fake_http.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({ExamsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: ExamsRepositoryImpl(api: api), adapter: adapter);
  }

  group('ExamType', () {
    test('knows the six codes the API sends, and nothing else', () {
      expect([
        for (final code in [1, 2, 3, 4, 5, 6]) ExamType.of(code),
      ], ExamType.values);
      expect(ExamType.of(0), isNull);
      expect(ExamType.of(7), isNull);
    });
  });

  group('models', () {
    test('read an exam, with or without a published datesheet, and a list', () {
      expect(ExamModels.exam(examJson()), termOne);
      expect(
        ExamModels.exams([
          examJson(),
          examJson(
            id: 'e2',
            name: 'Term 2',
            examType: 3,
            startDate: '2026-12-01',
            endDate: '2026-12-10',
            datesheetPublishedAt: '2026-11-20T09:00:00.000Z',
            version: 1,
          ),
        ]),
        [termOne, termTwo],
      );
    });

    test('refuse an answer they cannot read instead of showing a wrong exam', () {
      expect(() => ExamModels.exam('x'), throwsFormatException);
      expect(() => ExamModels.exams({'a': 1}), throwsFormatException);
      expect(() => ExamModels.exam(examJson(examType: 9)), throwsFormatException);
      expect(() => ExamModels.exam({...examJson(), 'startDate': null}), throwsA(isA<TypeError>()));
    });

    test('send the Institution and the fields to add, naming the year only when one is chosen', () {
      expect(
        ExamModels.createBody(
          'i1',
          name: 'Term 1',
          type: ExamType.midTerm,
          startDate: '2026-08-10',
          endDate: '2026-08-14',
        ),
        {
          'institutionId': 'i1',
          'name': 'Term 1',
          'examType': 2,
          'startDate': '2026-08-10',
          'endDate': '2026-08-14',
        },
      );
      expect(
        ExamModels.createBody(
          'i1',
          name: 'Term 1',
          type: ExamType.midTerm,
          startDate: '2026-08-10',
          endDate: '2026-08-14',
          academicYearId: 'y0',
        ),
        containsPair('academicYearId', 'y0'),
      );
    });

    test('send the version with the four fields to change', () {
      expect(
        ExamModels.updateBody(
          termOne,
          name: 'Term I',
          type: ExamType.finalExam,
          startDate: '2026-08-11',
          endDate: '2026-08-15',
        ),
        {
          'version': 2,
          'name': 'Term I',
          'examType': 3,
          'startDate': '2026-08-11',
          'endDate': '2026-08-15',
        },
      );
    });
  });

  group('repository', () {
    test('lists the exams of the current year from EXM-01, and of a year when one is named', () async {
      final (:repository, :adapter) = build(() => okReply([examJson()]));
      expect(await repository.exams('i1'), [termOne]);
      expect(adapter.requests.last.uri.toString(), 'http://api.test/v1/exams?institutionId=i1');
      await repository.exams('i1', academicYearId: 'y0');
      expect(adapter.requests.last.uri.toString(), 'http://api.test/v1/exams?institutionId=i1&academicYearId=y0');
    });

    test("lists a parent's child's exams from EXM-01 by the child alone", () async {
      final (:repository, :adapter) = build(() => okReply([examJson()]));
      expect(await repository.examsOfChild('s1'), [termOne]);
      expect(adapter.requests.last.uri.toString(), 'http://api.test/v1/exams?studentId=s1');
    });

    test('adds an exam with EXM-02', () async {
      final (:repository, :adapter) = build(() => okReply(examJson(), status: 201));
      expect(
        await repository.create(
          'i1',
          name: 'Term 1',
          type: ExamType.midTerm,
          startDate: '2026-08-10',
          endDate: '2026-08-14',
        ),
        termOne,
      );
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.paths, ['/v1/exams']);
      expect(adapter.requests.single.data, containsPair('examType', 2));
    });

    test('changes an exam with EXM-03, sending the version it read', () async {
      final (:repository, :adapter) = build(() => okReply(examJson(version: 3)));
      await repository.update(
        termOne,
        name: 'Term 1',
        type: ExamType.midTerm,
        startDate: '2026-08-10',
        endDate: '2026-08-15',
      );
      expect(adapter.paths, ['/v1/exams/e1']);
      expect(adapter.requests.single.method, 'PATCH');
      expect(adapter.requests.single.data, containsPair('version', 2));
    });

    test('deactivates an exam with EXM-04, encoding the ID it puts in the path', () async {
      final (:repository, :adapter) = build(() => okReply({'id': 'a/b', 'status': 0}));
      await repository.deactivate('a/b');
      expect(adapter.paths, ['/v1/exams/a%2Fb']);
      expect(adapter.requests.single.method, 'DELETE');
    });

    test('publishes the datesheet with EXM-09, and reads the exam as it is then', () async {
      final (:repository, :adapter) = build(() => okReply(examJson(datesheetPublishedAt: '2026-11-20T09:00:00.000Z')));
      final exam = await repository.publishDatesheet('a/b');
      expect(exam.datesheetPublishedAt, '2026-11-20T09:00:00.000Z');
      expect(adapter.paths, ['/v1/exams/a%2Fb/datesheet/publish']);
      expect(adapter.requests.single.method, 'POST');
    });

    test('turns a refusal into an ApiFailure for the screen', () async {
      for (final (status, code) in [
        (409, 'EXAM_IN_USE'),
        (409, 'PAPER_OUTSIDE_EXAM'),
        (404, 'NOT_FOUND'),
        (409, 'DATESHEET_PUBLISHED'),
        (422, 'DATESHEET_EMPTY'),
      ]) {
        final (:repository, adapter: _) = build(() => errorReply(status, code));
        await expectLater(
          code.startsWith('DATESHEET') ? repository.publishDatesheet('e1') : repository.deactivate('e1'),
          throwsA(isA<ApiFailure>().having((failure) => failure.code, 'code', code)),
        );
      }
    });
  });
}
