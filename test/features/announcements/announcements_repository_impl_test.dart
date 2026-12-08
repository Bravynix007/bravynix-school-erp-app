import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/announcements/data/announcements_repository_impl.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/announcements.dart';
import '../../helpers/fake_http.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({AnnouncementsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: AnnouncementsRepositoryImpl(api: api), adapter: adapter);
  }

  test('reads what the caller may send to, leaving out an audience this version does not know', () async {
    final (:repository, :adapter) = build(() => okReply(audiencesJson()));
    final audiences = await repository.audiences();
    expect(adapter.paths, ['/v1/announcements/audiences']);
    expect(audiences.audienceTypes, [
      AudienceType.all,
      AudienceType.section,
      AudienceType.student,
      AudienceType.staffMember,
    ]);
    expect(audiences.allInstitutions, isFalse);
    expect(audiences.institutionIds, ['i1']);
    expect(audiences.sectionIds, ['sec1']);
  });

  test('sends an announcement with its key, naming only the target the audience needs', () async {
    final (:repository, :adapter) = build(
      () => okReply({'id': 'a1', 'recipientCount': 42}, status: 202, code: 'SENDING'),
    );
    final sent = await repository.send(
      const AnnouncementDraft(
        audience: AudienceType.section,
        sectionId: 'sec1',
        title: '  Sports day  ',
        body: ' Bring a water bottle. ',
      ),
      idempotencyKey: 'key-1',
    );
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.path, '/v1/announcements');
    expect(request.headers['Idempotency-Key'], 'key-1');
    expect(request.data, {
      'audienceType': 4,
      'targetSectionId': 'sec1',
      'title': 'Sports day',
      'body': 'Bring a water bottle.',
    });
    expect(sent, const SentAnnouncement(id: 'a1', recipientCount: 42));
  });

  test(
    'an Owner naming every Institution sends no institutionId, and a message to one person names the person',
    () async {
      final (:repository, :adapter) = build(() => okReply({'id': 'a2', 'recipientCount': 1}, status: 202));
      await repository.send(
        const AnnouncementDraft(audience: AudienceType.all, title: 't', body: 'b'),
        idempotencyKey: 'k',
      );
      await repository.send(
        const AnnouncementDraft(audience: AudienceType.student, studentId: 's1', title: 't', body: 'b'),
        idempotencyKey: 'k2',
      );
      await repository.send(
        const AnnouncementDraft(audience: AudienceType.teachers, institutionId: 'i1', title: 't', body: 'b'),
        idempotencyKey: 'k3',
      );
      expect(adapter.requests[0].data, {'audienceType': 1, 'title': 't', 'body': 'b'});
      expect(adapter.requests[1].data, {'audienceType': 5, 'targetStudentId': 's1', 'title': 't', 'body': 'b'});
      expect(adapter.requests[2].data, {'audienceType': 2, 'institutionId': 'i1', 'title': 't', 'body': 'b'});
    },
  );
}
