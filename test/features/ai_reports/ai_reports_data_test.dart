import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_reports/data/ai_report_models.dart';
import 'package:bravynix_school_erp/features/ai_reports/data/ai_reports_repository_impl.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ai_reports.dart';
import '../../helpers/fake_http.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({AiReportsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: AiReportsRepositoryImpl(api: api), adapter: adapter);
  }

  group('models', () {
    test('read a new report with the answer and no comment', () {
      expect(AiReportModels.report(aiReportJson()), aiReport());
    });

    test('read a resolved report: the note, when, and no answer', () {
      final report = AiReportModels.report(
        aiReportJson(status: 3, reason: 3, comment: 'It lied', answer: null, note: 'Prompt fixed'),
      );
      expect(report.status, AiReportStatus.resolved);
      expect(report.reason, AiReportReason.other);
      expect(report.comment, 'It lied');
      expect(report.reportedAnswer, isNull);
      expect(report.resolutionNote, 'Prompt fixed');
      expect(report.statusChangedAt, DateTime.utc(2026, 12, 14, 8));
      expect(report.chatPurgedAt, DateTime.utc(2026, 12, 14, 8));
    });

    test('read a reason or a status the app does not know as the least that says: Other, New', () {
      final report = AiReportModels.report(aiReportJson(reason: 9, status: 9));
      expect(report.reason, AiReportReason.other);
      expect(report.status, AiReportStatus.fresh);
    });

    test('the chat copy of a Super Admin read, if one came, is not kept', () {
      final json = aiReportJson()
        ..['chatCopy'] = [
          {'id': 'm1', 'sender': 'user', 'content': 'secret', 'createdAt': '2026-12-14T06:29:00.000Z'},
        ];
      expect(AiReportModels.report(json), aiReport());
    });
  });

  group('the repository', () {
    test('reads the first page with no filter, and gives the cursor of the next', () async {
      final (:repository, :adapter) = build(
        () => okReply([aiReportJson()], meta: {'limit': 20, 'nextCursor': 'c2', 'hasMore': true}),
      );
      final page = await repository.reports();
      final request = adapter.requests.single;
      expect([request.method, request.uri.path], ['GET', '/v1/ai-reports']);
      expect(request.uri.queryParameters, isEmpty);
      expect(page.items, [aiReport()]);
      expect(page.nextCursor, 'c2');
    });

    test('sends the status and the cursor together, and has no cursor on the last page', () async {
      final (:repository, :adapter) = build(
        () => okReply([aiReportJson()], meta: {'limit': 20, 'nextCursor': null, 'hasMore': false}),
      );
      final page = await repository.reports(status: AiReportStatus.inReview, cursor: 'c2');
      expect(adapter.requests.single.uri.queryParameters, {'reportStatus': '2', 'cursor': 'c2'});
      expect(page.nextCursor, isNull);
    });

    test('has no cursor when the API says there is no more, whatever cursor came with it', () async {
      final (:repository, adapter: _) = build(
        () => okReply([aiReportJson()], meta: {'limit': 20, 'nextCursor': 'stale', 'hasMore': false}),
      );
      expect((await repository.reports()).nextCursor, isNull);
    });

    test('reads one report by its ID, encoded', () async {
      final (:repository, :adapter) = build(() => okReply(aiReportJson(id: 'a/b')));
      final report = await repository.report('a/b');
      expect(adapter.requests.single.uri.path, '/v1/ai-reports/a%2Fb');
      expect(report.id, 'a/b');
    });

    test('a report outside the schools is the failure the API gives', () async {
      final (:repository, adapter: _) = build(() => errorReply(404, 'NOT_FOUND'));
      await expectLater(
        repository.report('r9'),
        throwsA(isA<ApiFailure>().having((f) => f.code, 'code', 'NOT_FOUND')),
      );
    });
  });
}
