import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/exams/data/results_repository_impl.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/results.dart';

/// EXM-19 to EXM-22 over a fake HTTP adapter.
void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({ResultsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: ResultsRepositoryImpl(api: api), adapter: adapter);
  }

  group('BlockerCode', () {
    test('knows the four codes the API sends, and not another', () {
      expect(BlockerCode.of('NO_PAPERS'), BlockerCode.noPapers);
      expect(BlockerCode.of('SHEETS_NOT_LOCKED'), BlockerCode.sheetsNotLocked);
      expect(BlockerCode.of('NO_GRADE_BANDS'), BlockerCode.noGradeBands);
      expect(BlockerCode.of('ALREADY_PUBLISHED'), BlockerCode.alreadyPublished);
      expect(BlockerCode.of('NEW_ONE'), isNull);
    });
  });

  group('PublishPreview', () {
    test('can be published only with nothing in the way and nothing out', () {
      expect(readyPreview.canPublish, isTrue);
      expect(blockedPreview.canPublish, isFalse);
      expect(publishedPreview.canPublish, isFalse);
    });
  });

  group('SectionResult.marksOf', () {
    test("gives the student's mark on each paper in the papers' order, with the papers they have no mark on", () {
      expect(workingSection.marksOf(ashaWorking), [ashaMathsMark, ashaScienceMark, ashaPhysicsMark]);
      expect([ashaMathsMark.locked, ashaScienceMark.locked, ashaPhysicsMark.locked], [false, false, true]);
    });
  });

  group('results (EXM-19)', () {
    test('asks for one section and reads whether it has papers, and the students', () async {
      final (:repository, :adapter) = build(
        () => okReply(
          resultJson(
            students: [
              resultStudentJson(photoFileId: 'f1'),
              resultStudentJson(
                id: 's3',
                roll: '10',
                first: 'Meera',
                last: null,
                obtained: 0,
                max: 0,
                percentage: null,
                grade: null,
                passed: null,
              ),
            ],
          ),
        ),
      );
      final result = await repository.results('e1', 'sec1');
      expect(adapter.requests.single.uri.path, '/v1/exams/e1/results');
      expect(adapter.requests.single.uri.queryParameters, {'sectionId': 'sec1'});
      expect(result.papers, [maths]);
      expect(result.students, [asha, meera]);
    });

    test('reads a section the exam has no paper for as one with no paper', () async {
      final (:repository, adapter: _) = build(() => okReply(resultJson(hasPaper: false, students: [])));
      final result = await repository.results('e1', 'sec1');
      expect([result.papers, result.students], [isEmpty, isEmpty]);
    });

    test('encodes the exam id in the path', () async {
      final (:repository, :adapter) = build(() => okReply(resultJson()));
      await repository.results('a/b', 'sec1');
      expect(adapter.requests.single.uri.path, '/v1/exams/a%2Fb/results');
    });

    test('is a failure for a body that is not the shape promised', () async {
      final (:repository, adapter: _) = build(() => okReply([1]));
      await expectLater(repository.results('e1', 'sec1'), throwsA(isA<ApiFailure>()));
    });
  });

  group('preview (EXM-20)', () {
    test('reads the counts, the average and nothing in the way', () async {
      final (:repository, :adapter) = build(() => okReply(previewJson()));
      expect(await repository.preview('e1', 'sec1'), readyPreview);
      expect(adapter.requests.single.uri.path, '/v1/exams/e1/results/preview');
      expect(adapter.requests.single.uri.queryParameters, {'sectionId': 'sec1'});
    });

    test('reads the publication and the papers still open, and leaves out a blocker it does not know', () async {
      final (:repository, adapter: _) = build(
        () => okReply(
          previewJson(
            publication: {'id': 'pub1', 'publishedAt': '2026-10-20T08:30:00.000Z'},
            blockers: [
              {'code': 'ALREADY_PUBLISHED'},
              {
                'code': 'SHEETS_NOT_LOCKED',
                'papers': [
                  {
                    'examPaperId': 'p1',
                    'subject': {'id': 'u1', 'name': 'Mathematics'},
                    'sheetStatus': 2,
                  },
                  {
                    'examPaperId': 'p2',
                    'subject': {'id': 'u2', 'name': 'Physics'},
                    'sheetStatus': null,
                  },
                ],
              },
              {'code': 'FROM_THE_FUTURE'},
            ],
          ),
        ),
      );
      final preview = await repository.preview('e1', 'sec1');
      expect(preview.publication, const Publication(id: 'pub1', publishedAt: '2026-10-20T08:30:00.000Z'));
      expect(preview.blockers, [
        const Blocker(BlockerCode.alreadyPublished),
        const Blocker(
          BlockerCode.sheetsNotLocked,
          papers: [
            OpenPaper(subjectName: 'Mathematics', sheetStatus: SheetStatus.submitted),
            OpenPaper(subjectName: 'Physics'),
          ],
        ),
      ]);
    });

    test('has no class average while no student has a mark', () async {
      final (:repository, adapter: _) = build(() => okReply(previewJson(average: null)));
      expect((await repository.preview('e1', 'sec1')).classAveragePercentage, isNull);
    });
  });

  group('publish and withdraw (EXM-21, EXM-22)', () {
    test('publishes one section by posting its id', () async {
      final (:repository, :adapter) = build(() => okReply({'id': 'pub1'}, status: 201));
      await repository.publish('e1', 'sec1');
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/v1/exams/e1/publications');
      expect(request.data, {'sectionId': 'sec1'});
    });

    test('withdraws a publication with the reason and no version', () async {
      final (:repository, :adapter) = build(() => okReply({'id': 'pub1'}));
      await repository.withdraw('pub1', 'Wrong marks');
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/v1/result-publications/pub1/withdraw');
      expect(request.data, {'reason': 'Wrong marks'});
    });

    test('lets a refusal through with its code', () async {
      final (:repository, adapter: _) = build(
        () => errorReply(422, 'SHEETS_NOT_LOCKED'),
      );
      await expectLater(
        repository.publish('e1', 'sec1'),
        throwsA(isA<ApiFailure>().having((failure) => failure.code, 'code', 'SHEETS_NOT_LOCKED')),
      );
    });
  });

  group("a student's results (EXM-23)", () {
    test('reads the cards, with a subject that was Absent and the paper that is not verified', () async {
      final (:repository, :adapter) = build(
        () => okReply({
          'studentId': 's1',
          'academicYearId': 'y1',
          'years': resultYearsJson,
          'results': [cardJson()],
        }),
      );
      final read = await repository.studentResults('s1');
      expect(read.cards, [publishedCard]);
      // The years of the Institution come with the cards, so a parent can go back through them.
      expect(read.years, resultYears);
      expect(adapter.requests.single.uri.path, '/v1/students/s1/results');
      expect(adapter.requests.single.uri.queryParameters, isEmpty);
    });

    test('asks for the year chosen, and reads a card that is not published', () async {
      final (:repository, :adapter) = build(
        () => okReply({
          'studentId': 's1',
          'academicYearId': 'y0',
          'years': resultYearsJson,
          'results': [cardJson(publishedAt: null, passed: null)],
        }),
      );
      final cards = (await repository.studentResults('s1', academicYearId: 'y0')).cards;
      expect(adapter.requests.single.uri.queryParameters, {'academicYearId': 'y0'});
      expect(cards.single.publishedAt, isNull);
      expect(cards.single.isPassed, isNull);
    });

    test('has no cards for a student with no result', () async {
      final (:repository, adapter: _) = build(
        () => okReply({'studentId': 's1', 'academicYearId': 'y1', 'years': resultYearsJson, 'results': <Object?>[]}),
      );
      expect((await repository.studentResults('s1')).cards, isEmpty);
    });

    test('lets a refusal through with its code', () async {
      final (:repository, adapter: _) = build(() => errorReply(422, 'CURRENT_YEAR_REQUIRED'));
      await expectLater(
        repository.studentResults('s1'),
        throwsA(isA<ApiFailure>().having((failure) => failure.code, 'code', 'CURRENT_YEAR_REQUIRED')),
      );
    });
  });
}
