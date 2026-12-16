import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/network/network_status.dart';
import 'package:bravynix_school_erp/core/network/sse_parser.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/network.dart';

class _MockConnectivity extends Mock implements Connectivity;

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({ApiClient api, FakeHttpAdapter adapter}) build(NetworkStatus network) {
    final adapter = FakeHttpAdapter((_) async => okReply({'ok': true}));
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      network: network,
      adapter: adapter,
    );
    return (api: api, adapter: adapter);
  }

  group('OfflineInterceptor', () {
    test('with no network, a call fails at once as NO_CONNECTION and nothing is sent', () async {
      final (:api, :adapter) = build(FakeNetworkStatus(isOnline: false));
      await expectLater(
        api.data('home', parse: (data) => data),
        throwsA(
          isA<ApiFailure>()
              .having((failure) => failure.code, 'code', ApiFailure.offlineError)
              .having((failure) => failure.isNetwork, 'isNetwork', isTrue),
        ),
      );
      expect(adapter.requests, isEmpty);
    });

    test('a stream call (Chat Buddy) fails the same way, before it is sent', () async {
      final (:api, :adapter) = build(FakeNetworkStatus(isOnline: false));
      await expectLater(
        api.serverEvents<SseEvent>('ai/ask', body: const {'question': 'Hi'}, parse: (event) => event),
        emitsError(isA<ApiFailure>().having((failure) => failure.code, 'code', ApiFailure.offlineError)),
      );
      expect(adapter.requests, isEmpty);
    });

    test('with a network, the call is sent as before; a network that comes back is used at once', () async {
      final network = FakeNetworkStatus(isOnline: false);
      final (:api, :adapter) = build(network);
      await expectLater(api.data('home', parse: (data) => data), throwsA(isA<ApiFailure>()));
      network.isOnline = true;
      expect(await api.data('home', parse: (data) => data), {'ok': true});
      expect(adapter.paths, ['/v1/home']);
    });
  });

  group('DeviceNetworkStatus', () {
    late _MockConnectivity connectivity;

    setUp(() => connectivity = _MockConnectivity());

    test('is offline only when the phone has no connection of any kind', () async {
      when(() => connectivity.checkConnectivity()).thenAnswer((_) async => [ConnectivityResult.none]);
      expect(await DeviceNetworkStatus(connectivity).online, isFalse);
    });

    test('is online with Wi-Fi, mobile data or a VPN', () async {
      for (final results in [
        [ConnectivityResult.wifi],
        [ConnectivityResult.mobile],
        [ConnectivityResult.vpn, ConnectivityResult.mobile],
      ]) {
        when(() => connectivity.checkConnectivity()).thenAnswer((_) async => results);
        expect(await DeviceNetworkStatus(connectivity).online, isTrue, reason: '$results');
      }
    });

    test('lets the call go out when the phone cannot say', () async {
      when(() => connectivity.checkConnectivity()).thenThrow(PlatformException(code: 'error'));
      expect(await DeviceNetworkStatus(connectivity).online, isTrue);
    });
  });
}
