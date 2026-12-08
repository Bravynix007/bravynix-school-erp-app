import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/ads/data/ads_repository_impl.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ads.dart';
import '../../helpers/fake_http.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({AdsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: AdsRepositoryImpl(api: api), adapter: adapter);
  }

  final input = AdBannerInput(
    title: 'Admissions open',
    imageFileId: 'f2',
    sourceImageUrl: 'https://cdn.test/a.png',
    startDate: DateTime(2026, 12, 5),
    endDate: DateTime(2026, 12, 31),
    audience: AdAudience.parents,
    displayOrder: 4,
  );

  test('reads the banners, with the picture, the dates and what the person may do', () async {
    final (:repository, :adapter) = build(() => okReply([bannerJson(), bannerJson(id: 'b2', linkUrl: null)]));
    final banners = await repository.banners();
    expect(adapter.paths, ['/v1/ad-banners']);
    expect(banners, [banner(), banner(id: 'b2', linkUrl: null)]);
  });

  test('reads a banner the server sent without canEdit as one the person may not change', () async {
    final (:repository, adapter: _) = build(() => okReply([(bannerJson()..remove('canEdit'))]));
    expect((await repository.banners()).single.canEdit, isFalse);
  });

  test('asks for one Institution when told to', () async {
    final (:repository, :adapter) = build(() => okReply(<Object?>[]));
    await repository.banners(institutionId: 'i1');
    expect(adapter.requests.single.uri.queryParameters, {'institutionId': 'i1'});
  });

  test('adds a banner with every field, the link null when there is none, and the Institution only for one', () async {
    final (:repository, :adapter) = build(() => okReply(bannerJson(), status: 201));
    await repository.create(input, scope: EventScope.institution, institutionId: 'i1');
    await repository.create(input, scope: EventScope.society);
    expect(adapter.requests[0].method, 'POST');
    expect(adapter.requests[0].data, {
      'title': 'Admissions open',
      'imageFileId': 'f2',
      'sourceImageUrl': 'https://cdn.test/a.png',
      'linkUrl': null,
      'startDate': '2026-12-05',
      'endDate': '2026-12-31',
      'audience': 2,
      'displayOrder': 4,
      'scope': 2,
      'institutionId': 'i1',
    });
    expect((adapter.requests[1].data! as Map).containsKey('institutionId'), isFalse);
    expect((adapter.requests[1].data! as Map)['scope'], 1);
  });

  test('changes a banner with the version that was read', () async {
    final (:repository, :adapter) = build(() => okReply(bannerJson()));
    await repository.change(banner(id: 'b/1'), input);
    final request = adapter.requests.single;
    expect(request.method, 'PATCH');
    expect(request.uri.path, '/v1/ad-banners/b%2F1');
    expect((request.data! as Map)['version'], 3);
    expect((request.data! as Map)['title'], 'Admissions open');
  });

  test('removes a banner with DELETE', () async {
    final (:repository, :adapter) = build(() => okReply({'id': 'b1', 'status': 0}));
    await repository.remove('b1');
    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.paths, ['/v1/ad-banners/b1']);
  });
}
