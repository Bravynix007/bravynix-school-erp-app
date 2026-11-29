import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/grade_bands/data/grade_band_models.dart';
import 'package:bravynix_school_erp/features/grade_bands/data/grade_bands_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/grade_bands.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({GradeBandsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: GradeBandsRepositoryImpl(api: api), adapter: adapter);
  }

  group('models', () {
    test('read a band with or without a grade point and a description, and a list', () {
      expect(GradeBandModels.band(gradeBandJson()), topBand);
      expect(
        GradeBandModels.bands([
          gradeBandJson(),
          gradeBandJson(
            id: 'g2',
            name: 'B2',
            minPercentage: 60.5,
            maxPercentage: 70.99,
            gradePoint: null,
            description: null,
            version: 1,
          ),
        ]),
        [topBand, lowBand],
      );
    });

    test('refuse an answer they cannot read instead of showing a wrong band', () {
      expect(() => GradeBandModels.band('x'), throwsFormatException);
      expect(() => GradeBandModels.bands({'a': 1}), throwsFormatException);
      expect(() => GradeBandModels.band({...gradeBandJson(), 'minPercentage': null}), throwsA(isA<TypeError>()));
    });

    test('send the Institution and the fields to add, leaving a missing grade point and description out', () {
      expect(GradeBandModels.createBody('i1', name: 'B2', minPercentage: 60.5, maxPercentage: 70.99), {
        'institutionId': 'i1',
        'name': 'B2',
        'minPercentage': 60.5,
        'maxPercentage': 70.99,
      });
      expect(
        GradeBandModels.createBody(
          'i1',
          name: 'A1',
          minPercentage: 91,
          maxPercentage: 100,
          gradePoint: 10,
          description: 'Outstanding',
        ),
        {
          'institutionId': 'i1',
          'name': 'A1',
          'minPercentage': 91,
          'maxPercentage': 100,
          'gradePoint': 10,
          'description': 'Outstanding',
        },
      );
    });

    test('send the version with every field, and null to clear the grade point and the description', () {
      expect(GradeBandModels.updateBody(topBand, name: 'A+', minPercentage: 90, maxPercentage: 100), {
        'version': 2,
        'name': 'A+',
        'minPercentage': 90,
        'maxPercentage': 100,
        'gradePoint': null,
        'description': null,
      });
    });
  });

  group('repository', () {
    test('lists the bands of the Institution from GRD-01', () async {
      final (:repository, :adapter) = build(() => okReply([gradeBandJson()]));
      expect(await repository.bands('i1'), [topBand]);
      expect(adapter.requests.single.uri.toString(), 'http://api.test/v1/grade-bands?institutionId=i1');
    });

    test('adds a band with GRD-02', () async {
      final (:repository, :adapter) = build(() => okReply(gradeBandJson(), status: 201));
      expect(
        await repository.create('i1', name: 'A1', minPercentage: 91, maxPercentage: 100, gradePoint: 10),
        topBand,
      );
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.paths, ['/v1/grade-bands']);
      expect(adapter.requests.single.data, containsPair('minPercentage', 91));
    });

    test('changes a band with GRD-03, sending the version it read', () async {
      final (:repository, :adapter) = build(() => okReply(gradeBandJson(version: 3)));
      await repository.update(
        topBand,
        name: 'A1',
        minPercentage: 90,
        maxPercentage: 100,
        gradePoint: 10,
        description: 'Top',
      );
      expect(adapter.paths, ['/v1/grade-bands/g1']);
      expect(adapter.requests.single.method, 'PATCH');
      expect(adapter.requests.single.data, {
        'version': 2,
        'name': 'A1',
        'minPercentage': 90,
        'maxPercentage': 100,
        'gradePoint': 10,
        'description': 'Top',
      });
    });

    test('deactivates a band with GRD-04, encoding the ID it puts in the path', () async {
      final (:repository, :adapter) = build(() => okReply({'id': 'a/b', 'status': 0}));
      await repository.deactivate('a/b');
      expect(adapter.paths, ['/v1/grade-bands/a%2Fb']);
      expect(adapter.requests.single.method, 'DELETE');
    });

    test('turns a refusal into an ApiFailure for the screen', () async {
      for (final (status, code) in [(409, 'GRADE_BAND_OVERLAP'), (409, 'DUPLICATE'), (404, 'NOT_FOUND')]) {
        final (:repository, adapter: _) = build(() => errorReply(status, code));
        await expectLater(
          repository.deactivate('g1'),
          throwsA(isA<ApiFailure>().having((failure) => failure.code, 'code', code)),
        );
      }
    });
  });
}
