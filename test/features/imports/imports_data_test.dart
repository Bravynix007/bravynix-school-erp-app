import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/imports/data/import_models.dart';
import 'package:bravynix_school_erp/features/imports/data/imports_repository_impl.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/imports.dart';

void main() {
  const config = AppConfig(apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({ImportsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: ImportsRepositoryImpl(api: api), adapter: adapter);
  }

  Map<String, Object?> run({
    int status = 3,
    Map<String, Object?>? error,
    int? totalRows = 10,
  }) => {
    'id': 'm1',
    'kind': 'import',
    'runStatus': status,
    'institutionId': 'i1',
    'importType': 1,
    'checkOnly': false,
    'result': {
      'totalRows': totalRows,
      'processedRows': 10,
      'importedRows': 8,
      'skippedRows': 2,
      'overCapacity': true,
      'summary': '8 students imported, 2 row(s) skipped',
      'rowErrors': [
        {
          'row': 4,
          'column': 'RollNumber',
          'value': '2',
          'message': 'RollNumber is already used in this section',
          'fix': 'Give each student in a section their own roll number.',
        },
        {'row': 9, 'column': null, 'value': null, 'message': 'Expected 7 columns but found 4', 'fix': null},
      ],
    },
    'error': error,
  };

  group('IMP-01 and IMP-05', () {
    test('reads the sample file as the text it is', () async {
      // The answer is the file, not the envelope.
      final (:repository, :adapter) = build(
        () => (
          status: 200,
          body: 'Name,RollNumber,Class,Section,GuardianName,GuardianPhone,GuardianEmail\r\n',
          headers: const {},
        ),
      );
      expect(await repository.template(ImportKind.students), startsWith('Name,RollNumber,'));
      final request = adapter.requests.single;
      expect([request.method, request.uri.path], ['GET', '/v1/imports/templates/students']);
    });

    test('asks for the staff sample at its own address', () async {
      final (:repository, :adapter) = build(() => (status: 200, body: 'Name,Email\r\n', headers: const {}));
      expect(await repository.template(ImportKind.staff), startsWith('Name,Email'));
      expect(adapter.requests.single.uri.path, '/v1/imports/templates/staff');
    });

    test('says when the answer is not text', () async {
      final (:repository, adapter: _) = build(() => okReply({'not': 'text'}));
      await expectLater(repository.template(ImportKind.students), throwsA(isA<ApiFailure>()));
    });

    test('keeps the refusal of the server', () async {
      final (:repository, adapter: _) = build(() => errorReply(403, 'FORBIDDEN'));
      await expectLater(
        repository.template(ImportKind.students),
        throwsA(isA<ApiFailure>().having((f) => f.code, 'code', 'FORBIDDEN')),
      );
    });
  });

  group('IMP-02', () {
    FakeReply queued() => okReply({'importId': 'm1', 'runStatus': 1}, code: 'ACCEPTED', status: 202);

    test('sends a student file with its year and the key, and answers with the ID to follow', () async {
      final (:repository, :adapter) = build(queued);
      final id = await repository.start(
        kind: ImportKind.students,
        institutionId: 'i1',
        fileId: 'f1',
        academicYearId: 'y1',
        checkOnly: true,
        idempotencyKey: 'key-1',
      );
      expect(id, 'm1');
      final request = adapter.requests.single;
      expect([request.method, request.uri.path], ['POST', '/v1/imports']);
      expect(request.headers['Idempotency-Key'], 'key-1');
      expect(bodyOf(request), {
        'institutionId': 'i1',
        'importType': 1,
        'fileId': 'f1',
        'academicYearId': 'y1',
        'checkOnly': true,
      });
    });

    test('sends a staff file without a year', () async {
      final (:repository, :adapter) = build(queued);
      await repository.start(
        kind: ImportKind.staff,
        institutionId: 'i1',
        fileId: 'f1',
        checkOnly: false,
        idempotencyKey: 'key-1',
      );
      expect(bodyOf(adapter.requests.single), {
        'institutionId': 'i1',
        'importType': 2,
        'fileId': 'f1',
        'checkOnly': false,
      });
    });

    test('keeps the code of a refusal', () async {
      final (:repository, adapter: _) = build(() => errorReply(409, 'IMPORT_ALREADY_RUNNING'));
      await expectLater(
        repository.start(
          kind: ImportKind.staff,
          institutionId: 'i1',
          fileId: 'f1',
          checkOnly: true,
          idempotencyKey: 'k',
        ),
        throwsA(isA<ApiFailure>().having((f) => f.code, 'code', 'IMPORT_ALREADY_RUNNING')),
      );
    });
  });

  group('IMP-03', () {
    test('reads a finished import with its refused rows', () async {
      final (:repository, :adapter) = build(() => okReply(run()));
      expect(await repository.status('m/1'), importDone);
      expect(adapter.requests.single.uri.path, '/v1/imports/m%2F1');
    });

    test('reads a check as a check', () {
      final check = ImportModels.run({...run(), 'checkOnly': true});
      expect(check.checkOnly, isTrue);
    });

    test('reads one the worker has not counted yet', () async {
      expect(ImportModels.run(run(status: 1, totalRows: null)).totalRows, isNull);
      expect(ImportModels.run(run(status: 2)).status, ImportStatus.running);
    });

    test('reads why an import that read no row stopped', () {
      final refused = ImportModels.run({
        ...run(status: 4, totalRows: null),
        'error': {'code': 'CSV_HEADER_INVALID', 'message': 'The first row is wrong'},
      });
      expect([refused.status, refused.errorCode], [ImportStatus.failed, 'CSV_HEADER_INVALID']);
    });

    test('is a failure, not a wrong screen, when the status is one the app does not know', () async {
      final (:repository, adapter: _) = build(() => okReply(run(status: 9)));
      await expectLater(repository.status('m1'), throwsA(isA<ApiFailure>()));
    });
  });
}
