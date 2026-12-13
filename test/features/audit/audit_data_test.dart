import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/audit/data/audit_models.dart';
import 'package:bravynix_school_erp/features/audit/data/audit_repository_impl.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/audit.dart';
import '../../helpers/fake_http.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({AuditRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: AuditRepositoryImpl(api: api), adapter: adapter);
  }

  group('models', () {
    test('read an entry with who, what, when and the values before and after', () {
      expect(AuditModels.entry(auditJson()), auditEntry());
    });

    test('read a Super Admin acting through support access, and a person with no role', () {
      expect(
        AuditModels.entry(auditJson(viaSupportAccess: true, roleCode: 1)).actor,
        const AuditActor(userId: 'u1', displayName: 'Meera Iyer', roleCode: 1, viaSupportAccess: true),
      );
      expect(AuditModels.entry(auditJson(roleCode: null)).actor.roleCode, isNull);
    });

    test('read an entry with no name, record or request ID, as a background job writes it', () {
      final json = auditJson();
      (json['actor']! as Map<String, Object?>)['displayName'] = null;
      json
        ..['entityType'] = null
        ..['entityId'] = null
        ..['requestId'] = null;
      final entry = AuditModels.entry(json);
      expect(entry.actor.displayName, isNull);
      expect(entry.entityType, isNull);
      expect(entry.entityId, isNull);
      expect(entry.requestId, isNull);
    });

    test('read an outcome the app does not know as a failure', () {
      expect(AuditModels.entry(auditJson(outcome: 9)).outcome, AuditOutcome.failed);
      expect(AuditModels.entry(auditJson(outcome: 2)).outcome, AuditOutcome.denied);
    });

    test('keep an entry with no values as none', () {
      final json = auditJson()
        ..['oldValues'] = null
        ..['newValues'] = null;
      final entry = AuditModels.entry(json);
      expect(entry.oldValues, isNull);
      expect(entry.newValues, isNull);
    });
  });

  group('the repository', () {
    test('reads the first page with no filter, and gives the cursor of the next', () async {
      final (:repository, :adapter) = build(
        () => okReply([auditJson()], meta: {'limit': 20, 'nextCursor': 'c2', 'hasMore': true}),
      );
      final page = await repository.entries(const AuditFilter());
      final request = adapter.requests.single;
      expect([request.method, request.uri.path], ['GET', '/v1/audit-logs']);
      expect(request.uri.queryParameters, isEmpty);
      expect(page.items, [auditEntry()]);
      expect(page.nextCursor, 'c2');
    });

    test('sends the filter and the cursor together, and has no cursor on the last page', () async {
      final (:repository, :adapter) = build(
        () => okReply([auditJson()], meta: {'limit': 20, 'nextCursor': null, 'hasMore': false}),
      );
      final page = await repository.entries(
        const AuditFilter(institutionId: 'i1', from: '2026-12-01', to: '2026-12-08'),
        cursor: 'c2',
      );
      expect(adapter.requests.single.uri.queryParameters, {
        'institutionId': 'i1',
        'from': '2026-12-01',
        'to': '2026-12-08',
        'cursor': 'c2',
      });
      expect(page.nextCursor, isNull);
    });
  });
}
