import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/exams/data/exam_paper_models.dart';
import 'package:bravynix_school_erp/features/exams/data/exam_papers_repository_impl.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/exam_papers.dart';
import '../../helpers/fake_http.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({ExamPapersRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: ExamPapersRepositoryImpl(api: api), adapter: adapter);
  }

  group('ExamPaper', () {
    test('names the section after its class, and none when the reader is not told', () {
      expect(mathsPaper.sectionLabel, 'Class 1 · Section A');
      expect(ExamPaperModels.paper(paperJson(forParent: true)).sectionLabel, isNull);
    });
  });

  group('models', () {
    test('read a paper with its room, teacher and invigilator, and a list', () {
      expect(ExamPaperModels.paper(paperJson()), mathsPaper);
      expect(
        ExamPaperModels.papers([
          paperJson(),
          paperJson(
            id: 'p2',
            subjectId: 'u2',
            subjectName: 'Art',
            examDate: '2026-08-11',
            roomName: null,
            named: false,
          ),
        ]).map((paper) => paper.id),
        ['p1', 'p2'],
      );
    });

    test("read a parent's paper, which has no section names and nobody named", () {
      final paper = ExamPaperModels.paper(paperJson(forParent: true));
      expect(paper.sectionName, isNull);
      expect(paper.className, isNull);
      expect(paper.subjectTeacher, isNull);
      expect(paper.invigilator, isNull);
      expect(paper.roomName, '12A');
    });

    test("read a teacher's papers with their exam and duties, leaving out a duty they do not know", () {
      final mine = ExamPaperModels.myPapers([
        myPaperJson(),
        myPaperJson(id: 'p2', duties: ['invigilator', 'something new']),
      ]);
      expect(mine.map((item) => item.paper.id), ['p1', 'p2']);
      expect(mine.first.examName, 'Term 1');
      expect(mine.first.duties, [PaperDuty.marks, PaperDuty.invigilate]);
      expect(mine.last.duties, [PaperDuty.invigilate]);
    });

    test('refuse an answer they cannot read instead of showing a wrong paper', () {
      expect(() => ExamPaperModels.paper('x'), throwsFormatException);
      expect(() => ExamPaperModels.papers({'a': 1}), throwsFormatException);
      expect(() => ExamPaperModels.paper({...paperJson(), 'startTime': null}), throwsA(isA<TypeError>()));
    });

    test('send what is filled in to add, leaving out a room and people that are not named', () {
      expect(
        ExamPaperModels.addBody(
          sectionId: 'e1',
          subjectId: 'u1',
          details: const PaperDetails(
            examDate: '2026-08-10',
            startTime: '09:00',
            endTime: '11:00',
            maxMarks: 100,
            passingMarks: 35,
          ),
        ),
        {
          'sectionId': 'e1',
          'subjectId': 'u1',
          'examDate': '2026-08-10',
          'startTime': '09:00',
          'endTime': '11:00',
          'maxMarks': 100,
          'passingMarks': 35,
        },
      );
      expect(
        ExamPaperModels.addBody(sectionId: 'e1', subjectId: 'u1', details: mathsDetails),
        allOf(
          containsPair('roomName', '12A'),
          containsPair('subjectTeacherStaffMemberId', 'f1'),
          containsPair('invigilatorStaffMemberId', 'f3'),
        ),
      );
    });

    test('send the version with every field to change, and null to clear the room and the people', () {
      expect(
        ExamPaperModels.changeBody(
          mathsPaper,
          const PaperDetails(
            examDate: '2026-08-12',
            startTime: '09:30',
            endTime: '11:30',
            maxMarks: 80,
            passingMarks: 30,
          ),
        ),
        {
          'version': 2,
          'examDate': '2026-08-12',
          'startTime': '09:30',
          'endTime': '11:30',
          'maxMarks': 80,
          'passingMarks': 30,
          'roomName': null,
          'subjectTeacherStaffMemberId': null,
          'invigilatorStaffMemberId': null,
        },
      );
    });
  });

  group('repository', () {
    test("lists a child's papers from EXM-05 by the child alone", () async {
      final (:repository, :adapter) = build(() => okReply([paperJson(forParent: true)]));
      final papers = await repository.papersOfChild('e1', 's1');
      expect(papers.single.sectionName, isNull);
      expect(adapter.requests.last.uri.toString(), 'http://api.test/v1/exams/e1/papers?studentId=s1');
    });

    test("lists the caller's own papers from EXM-10 for an Institution", () async {
      final (:repository, :adapter) = build(() => okReply([myPaperJson()]));
      expect((await repository.mine('i1')).single.duties, [PaperDuty.marks, PaperDuty.invigilate]);
      expect(adapter.requests.last.uri.toString(), 'http://api.test/v1/exam-papers?institutionId=i1&mine=true');
    });

    test('lists the papers of an exam from EXM-05, and of one section when it is named', () async {
      final (:repository, :adapter) = build(() => okReply([paperJson()]));
      expect(await repository.papers('e1'), [mathsPaper]);
      expect(adapter.requests.last.uri.toString(), 'http://api.test/v1/exams/e1/papers');
      await repository.papers('e1', sectionId: 'e2');
      expect(adapter.requests.last.uri.toString(), 'http://api.test/v1/exams/e1/papers?sectionId=e2');
    });

    test('adds a paper with EXM-06', () async {
      final (:repository, :adapter) = build(() => okReply(paperJson(), status: 201));
      expect(await repository.add('e1', sectionId: 'e1', subjectId: 'u1', details: mathsDetails), mathsPaper);
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.paths, ['/v1/exams/e1/papers']);
      expect(adapter.requests.single.data, containsPair('subjectId', 'u1'));
    });

    test('changes a paper with EXM-07, sending the version it read', () async {
      final (:repository, :adapter) = build(() => okReply(paperJson(version: 3)));
      await repository.change(mathsPaper, mathsDetails);
      expect(adapter.paths, ['/v1/exam-papers/p1']);
      expect(adapter.requests.single.method, 'PATCH');
      expect(adapter.requests.single.data, containsPair('version', 2));
    });

    test('removes a paper with EXM-08, encoding the ID it puts in the path', () async {
      final (:repository, :adapter) = build(() => okReply({'id': 'a/b', 'status': 0}));
      await repository.remove('a/b');
      expect(adapter.paths, ['/v1/exam-papers/a%2Fb']);
      expect(adapter.requests.single.method, 'DELETE');
    });

    test('turns a refusal into an ApiFailure for the screen', () async {
      for (final (status, code) in [
        (409, 'PAPER_OVERLAP'),
        (409, 'ROOM_TAKEN'),
        (409, 'INVIGILATOR_DOUBLE_BOOKED'),
        (409, 'PAPER_HAS_MARKS'),
        (404, 'NOT_FOUND'),
      ]) {
        final (:repository, adapter: _) = build(() => errorReply(status, code));
        await expectLater(
          repository.remove('p1'),
          throwsA(isA<ApiFailure>().having((failure) => failure.code, 'code', code)),
        );
      }
    });
  });
}
