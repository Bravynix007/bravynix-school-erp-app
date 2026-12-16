import 'dart:io';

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
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/network.dart';

class _MockConnectivity extends Mock implements Connectivity;

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  /// A client whose server answers [reply]; a reply of null is a connection that never got an answer.
  ({ApiClient api, FakeHttpAdapter adapter}) build(
    NetworkStatus network, {
    FakeReply? Function(RequestOptions options)? reply,
  }) {
    final adapter = FakeHttpAdapter((options) async {
      final answer = reply == null ? okReply({'ok': true}) : reply(options);
      if (answer == null) throw const SocketException('Failed host lookup');
      return answer;
    });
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

  Matcher failsWith(String code) => isA<ApiFailure>().having((failure) => failure.code, 'code', code);

  group('OfflineInterceptor', () {
    test('a call is sent even when the phone says it has no network, and its answer is used', () async {
      final (:api, :adapter) = build(FakeNetworkStatus(isOnline: false));
      expect(await api.data('home', parse: (data) => data), {'ok': true});
      expect(adapter.paths, ['/v1/home']);
    });

    test('a call with no answer while the phone has no network is NO_CONNECTION', () async {
      final (:api, adapter: _) = build(FakeNetworkStatus(isOnline: false), reply: (_) => null);
      await expectLater(api.data('home', parse: (data) => data), throwsA(failsWith(ApiFailure.offlineError)));
      expect(const ApiFailure.offline().isNetwork, isTrue);
    });

    test('a call with no answer while the phone has a network stays NETWORK_ERROR', () async {
      final (:api, adapter: _) = build(FakeNetworkStatus(), reply: (_) => null);
      await expectLater(api.data('home', parse: (data) => data), throwsA(failsWith(ApiFailure.networkError)));
    });

    test('a refusal from the server keeps its code, whatever the phone says', () async {
      final (:api, adapter: _) = build(
        FakeNetworkStatus(isOnline: false),
        reply: (_) => errorReply(403, 'FORBIDDEN'),
      );
      await expectLater(api.data('home', parse: (data) => data), throwsA(failsWith('FORBIDDEN')));
    });

    test('a stream call (Chat Buddy) with no answer while offline is NO_CONNECTION', () async {
      final (:api, adapter: _) = build(FakeNetworkStatus(isOnline: false), reply: (_) => null);
      await expectLater(
        api.serverEvents<SseEvent>('ai/ask', body: const {'question': 'Hi'}, parse: (event) => event),
        emitsError(failsWith(ApiFailure.offlineError)),
      );
    });

    test('a repeat after a token refresh that gets no answer while offline is NO_CONNECTION', () async {
      var calls = 0;
      final (:api, :adapter) = build(
        FakeNetworkStatus(isOnline: false),
        reply: (options) {
          if (options.path == 'auth/refresh') return okReply({'accessToken': 'a2', 'refreshToken': 'r2'});
          calls += 1;
          return calls == 1 ? errorReply(401, 'TOKEN_EXPIRED') : null;
        },
      );
      await expectLater(api.data('home', parse: (data) => data), throwsA(failsWith(ApiFailure.offlineError)));
      expect(adapter.paths, ['/v1/home', '/v1/auth/refresh', '/v1/home']);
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
