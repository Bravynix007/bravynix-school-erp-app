import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/fees/data/fees_repository_impl.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fee_receipt.dart';

void main() {
  const config = AppConfig(apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');
  const choice = FeeReceiptChoice(showLogo: true, showAddress: true, showPhone: true, phone: '080 0000 0000');
  const sent = {'showLogo': true, 'showAddress': true, 'address': null, 'showPhone': true, 'phone': '080 0000 0000'};

  ({FeesRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: FeesRepositoryImpl(api: api), adapter: adapter);
  }

  test('reads the choice and what the profile holds (FEE-16)', () async {
    final (:repository, :adapter) = build(() => okReply(receiptSettingsJson()));

    expect(await repository.receiptSettings('i1'), receiptSettings);
    expect(adapter.requests.single.method, 'GET');
    expect(adapter.paths, ['/v1/institutions/i1/fee-receipt']);
  });

  test('saves the whole choice with the version read (FEE-17)', () async {
    final (:repository, :adapter) = build(
      () => okReply(receiptSettingsJson(version: 3, showPhone: true, phone: '080 0000 0000')),
    );

    final saved = await repository.saveReceiptSettings('i1', choice, version: 2);

    expect(saved.version, 3);
    expect(saved.choice.phone, '080 0000 0000');
    expect(adapter.requests.single.method, 'PUT');
    expect(bodyOf(adapter.requests.single), {...sent, 'version': 2});
  });

  test('asks for the preview as a file (FEE-18)', () async {
    final (:repository, :adapter) = build(() => fileReply([37, 80, 68, 70]));

    expect(await repository.previewReceipt('i1', choice), [37, 80, 68, 70]);
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.path, '/v1/institutions/i1/fee-receipt/preview');
    expect(request.responseType, ResponseType.bytes);
    expect(bodyOf(request), sent);
  });

  test('a refused preview is the failure its envelope names, not a file', () async {
    final (:repository, adapter: _) = build(
      () => errorReply(
        400,
        'VALIDATION_FAILED',
        extra: const {
          'errors': [
            {'field': 'address', 'code': 'INVALID_VALUE', 'message': 'no'},
          ],
        },
      ),
    );

    await expectLater(
      repository.previewReceipt('i1', choice),
      throwsA(
        isA<ApiFailure>()
            .having((f) => f.statusCode, 'status', 400)
            .having((f) => f.fieldError('address')?.code, 'address', 'INVALID_VALUE'),
      ),
    );
  });

  test('a refusal of the preview that is no envelope is an unexpected failure', () async {
    final (:repository, adapter: _) = build(() => (status: 502, body: 'gateway', headers: const <String, String>{}));

    await expectLater(
      repository.previewReceipt('i1', choice),
      throwsA(isA<ApiFailure>().having((f) => f.statusCode, 'status', 502)),
    );
  });
}
