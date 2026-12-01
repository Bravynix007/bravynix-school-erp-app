import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/exams/data/marks_sheet_models.dart';
import 'package:bravynix_school_erp/features/exams/data/marks_sheets_repository_impl.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/marks_sheets.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({MarksSheetsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: MarksSheetsRepositoryImpl(api: api), adapter: adapter);
  }

  group('SheetStatus', () {
    test('knows the four codes, and lets only a Draft and a Submitted sheet change', () {
      expect([
        for (final code in [0, 1, 2, 3]) SheetStatus.fromCode(code),
      ], SheetStatus.values);
      expect([for (final status in SheetStatus.values) status.editable], [false, true, true, false]);
      expect(() => SheetStatus.fromCode(9), throwsStateError);
    });
  });

  group('MarkEntry', () {
    test('is marked when it has marks typed, or the student is Absent', () {
      expect(const MarkEntry(enrolmentId: 'n1', marks: '', isAbsent: false).isMarked, isFalse);
      expect(const MarkEntry(enrolmentId: 'n1', marks: '  ', isAbsent: false).isMarked, isFalse);
      expect(const MarkEntry(enrolmentId: 'n1', marks: '0', isAbsent: false).isMarked, isTrue);
      expect(const MarkEntry(enrolmentId: 'n1', marks: '', isAbsent: true).isMarked, isTrue);
    });
  });

  group('models', () {
    test('read a sheet with its roll, marks and Absent', () {
      final sheet = MarksSheetModels.sheet(sheetJson());
      expect(sheet, sheetOf(SheetStatus.draft));
      expect(sheet.roster.map((student) => student.name), ['Asha Rao', 'Ravi Menon', 'Meera']);
      expect(sheet.editable, isTrue);
    });

    test('read the remark on a line, which the screen does not edit but must not lose', () {
      final sheet = MarksSheetModels.sheet(
        sheetJson(
          lines: [
            {'studentEnrolmentId': 'n1', 'isAbsent': false, 'obtainedMarks': 40, 'remarks': 'Re-checked'},
            {'studentEnrolmentId': 'n2', 'isAbsent': true, 'obtainedMarks': null, 'remarks': null},
          ],
        ),
      );
      expect(sheet.lines.map((line) => line.remarks), ['Re-checked', null]);
    });

    test('read a paper nobody has marked: no sheet yet, which can be started', () {
      final sheet = MarksSheetModels.sheet(sheetJson(status: null, lines: []));
      expect(sheet, notStarted);
      expect(sheet.info, isNull);
      expect(sheet.editable, isTrue);
    });

    test('read who verified a Locked sheet, which cannot be changed', () {
      final sheet = MarksSheetModels.sheet(sheetJson(status: 3, lockedBy: 'Kavya Nair'));
      expect(sheet.info!.status, SheetStatus.locked);
      expect(sheet.info!.lockedBy, 'Kavya Nair');
      expect(sheet.editable, isFalse);
    });

    test('refuse an answer they cannot read instead of showing wrong marks', () {
      expect(() => MarksSheetModels.sheet('x'), throwsFormatException);
      expect(() => MarksSheetModels.sheet({...sheetJson(), 'paper': null}), throwsFormatException);
    });

    test('send the lines whole, with the version only after the first save', () {
      const lines = [
        MarkLine(enrolmentId: 'n1', isAbsent: false, marks: 40),
        MarkLine(enrolmentId: 'n2', isAbsent: true, remarks: 'Medical leave'),
      ];
      expect(MarksSheetModels.saveBody(lines, null), {
        'lines': [
          {'studentEnrolmentId': 'n1', 'isAbsent': false, 'obtainedMarks': 40.0, 'remarks': null},
          {'studentEnrolmentId': 'n2', 'isAbsent': true, 'obtainedMarks': null, 'remarks': 'Medical leave'},
        ],
      });
      expect(MarksSheetModels.saveBody(lines, 3), containsPair('version', 3));
    });
  });

  group('repository', () {
    test('reads the sheet of a paper from EXM-11, encoding the ID it puts in the path', () async {
      final (:repository, :adapter) = build(() => okReply(sheetJson()));
      expect(await repository.sheet('p/1'), sheetOf(SheetStatus.draft));
      expect(adapter.requests.single.uri.toString(), 'http://api.test/v1/exam-papers/p%2F1/marks-sheet');
    });

    test('saves the lines with EXM-12, creating the Draft on the first save', () async {
      final (:repository, :adapter) = build(() => okReply(sheetJson(), status: 201));
      const lines = [MarkLine(enrolmentId: 'n1', isAbsent: false, marks: 40)];
      await repository.save('p1', lines: lines);
      expect(adapter.requests.single.method, 'PUT');
      expect(adapter.paths, ['/v1/exam-papers/p1/marks-sheet']);
      expect(adapter.requests.single.data, isNot(contains('version')));
      await repository.save('p1', lines: lines, version: 2);
      expect(adapter.requests.last.data, containsPair('version', 2));
    });

    test('sends back the remarks of the lines it read when it saves them, so a save does not wipe them', () async {
      var reply = okReply(
        sheetJson(
          lines: [
            {'studentEnrolmentId': 'n1', 'isAbsent': false, 'obtainedMarks': 40, 'remarks': 'Re-checked'},
            {'studentEnrolmentId': 'n2', 'isAbsent': true, 'obtainedMarks': null, 'remarks': 'Medical leave'},
          ],
        ),
      );
      final (:repository, :adapter) = build(() => reply);
      final read = await repository.sheet('p1');
      reply = okReply(sheetJson());
      await repository.save('p1', lines: read.lines, version: 1);
      final sent = adapter.requests.last.data as Map<String, Object?>;
      expect((sent['lines']! as List<Object?>).map((line) => (line! as Map<String, Object?>)['remarks']), [
        'Re-checked',
        'Medical leave',
      ]);
    });

    test('submits a sheet with EXM-13, sending the version it read', () async {
      final (:repository, :adapter) = build(() => okReply(sheetJson(status: 2, version: 3)));
      expect((await repository.submit('m1', 2)).info!.status, SheetStatus.submitted);
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.paths, ['/v1/marks-sheets/m1/submit']);
      expect(adapter.requests.single.data, {'version': 2});
    });

    test("lists an Institution's sheets by status with EXM-17", () async {
      final (:repository, :adapter) = build(
        () => okReply([sheetSummaryJson(), sheetSummaryJson(id: 'm2', paperId: 'p2')]),
      );
      final sheets = await repository.sheets('i1', status: SheetStatus.submitted);
      expect(sheets.first, submittedMaths);
      expect(sheets.map((sheet) => sheet.paperId), ['p1', 'p2']);
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.paths, ['/v1/marks-sheets']);
      expect(adapter.requests.single.uri.queryParameters, {'institutionId': 'i1', 'status': '2'});
    });

    test('reads one sheet by its ID with EXM-25, a Cancelled one too', () async {
      final (:repository, :adapter) = build(() => okReply(sheetSummaryJson(status: 0)));
      final sheet = await repository.summary('m1');
      expect([sheet.id, sheet.paperId, sheet.status], ['m1', 'p1', SheetStatus.cancelled]);
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.paths, ['/v1/marks-sheets/m1']);
    });

    test('reads a listed sheet that has no section names or submitter, as a Draft has none', () {
      final json = sheetSummaryJson(status: 1, submittedAt: null);
      (json['paper']! as Map<String, Object?>)
        ..remove('sectionName')
        ..remove('className');
      json['enteredBy'] = null;
      final sheet = MarksSheetModels.summary(json);
      expect(sheet.status, SheetStatus.draft);
      expect([sheet.sectionLabel, sheet.enteredBy, sheet.submittedAt, sheet.submittedBy], everyElement(isNull));
    });

    test("saves one student's marks across papers with EXM-18, naming the papers and sending no remark", () async {
      final (:repository, :adapter) = build(() => okReply({'examId': 'e1', 'studentId': 's1', 'marks': <Object?>[]}));
      await repository.saveStudentMarks('e1', 's1', const [
        PaperMarkLine(paperId: 'p1', isAbsent: false, marks: 42.5),
        PaperMarkLine(paperId: 'p2', isAbsent: true),
      ]);
      expect(adapter.requests.single.method, 'PUT');
      expect(adapter.paths, ['/v1/exams/e1/students/s1/marks']);
      expect(adapter.requests.single.data, {
        'marks': [
          {'examPaperId': 'p1', 'isAbsent': false, 'obtainedMarks': 42.5},
          {'examPaperId': 'p2', 'isAbsent': true, 'obtainedMarks': null},
        ],
      });
    });

    test(
      'locks, cancels and unlocks a sheet with EXM-15, EXM-16 and EXM-24, sending the version and the reason',
      () async {
        final (:repository, :adapter) = build(() => okReply(sheetJson(status: 3, version: 4, lockedBy: 'Priya Nair')));
        final locked = await repository.lock('m1', 3);
        expect(locked.info!.status, SheetStatus.locked);
        await repository.cancel('m1', 3, 'Wrong paper');
        await repository.unlock('m1', 4, 'A mark was wrong');
        expect(adapter.requests.map((request) => request.method), ['POST', 'POST', 'POST']);
        expect(adapter.paths, [
          '/v1/marks-sheets/m1/lock',
          '/v1/marks-sheets/m1/cancel',
          '/v1/marks-sheets/m1/unlock',
        ]);
        expect(adapter.requests.map((request) => request.data), [
          {'version': 3},
          {'version': 3, 'reason': 'Wrong paper'},
          {'version': 4, 'reason': 'A mark was wrong'},
        ]);
      },
    );

    test('turns a refusal into an ApiFailure with the lines it names and what is missing', () async {
      final (:repository, adapter: _) = build(
        () => errorReply(
          422,
          'MARKS_INCOMPLETE',
          extra: {
            'data': {'missing': 2},
            'errors': [
              {'field': 'lines[1].obtainedMarks', 'code': 'MARKS_ABOVE_MAX', 'message': 'x'},
            ],
          },
        ),
      );
      await expectLater(
        repository.submit('m1', 2),
        throwsA(
          isA<ApiFailure>()
              .having((failure) => failure.code, 'code', 'MARKS_INCOMPLETE')
              .having((failure) => failure.details['missing'], 'missing', 2)
              .having((failure) => failure.fieldErrors.single.field, 'field', 'lines[1].obtainedMarks'),
        ),
      );
    });
  });
}
