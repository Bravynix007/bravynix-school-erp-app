import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/interceptors/api_console_interceptor.dart';
import 'package:bravynix_school_erp/core/network/interceptors/auth_interceptor.dart';
import 'package:bravynix_school_erp/core/network/interceptors/headers_interceptor.dart';
import 'package:bravynix_school_erp/core/network/interceptors/offline_interceptor.dart';
import 'package:bravynix_school_erp/core/network/interceptors/refusal_body_interceptor.dart';
import 'package:bravynix_school_erp/core/network/network_status.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Builds the [ApiClient] and its two Dio instances: the main one with the
/// auth interceptor, and a bare one for refreshes and repeats. With [network], a call that gets no answer while the phone
/// has no network fails as offline.
ApiClient createApiClient({
  required AppConfig config,
  required AppDevice device,
  required TokenStorage tokens,
  required ApiEvents events,
  required String Function() language,
  NetworkStatus? network,
  HttpClientAdapter? adapter,
}) {
  final options = BaseOptions(
    // A trailing slash so relative paths resolve under /v1.
    baseUrl: '${config.apiBaseUrl}/',
    connectTimeout: ApiClient.defaultTimeout,
    sendTimeout: ApiClient.defaultTimeout,
    receiveTimeout: ApiClient.defaultTimeout,
    contentType: Headers.jsonContentType,
  );
  final headers = HeadersInterceptor(device: device, language: language);
  final common = [
    if (network != null) OfflineInterceptor(network),
    headers,
    RefusalBodyInterceptor(),
    // After the one that reads refusals, so a refused stream or file is logged with its envelope.
    if (kDebugMode) ApiConsoleInterceptor(),
  ];

  Dio build() {
    final dio = Dio(options);
    if (adapter != null) dio.httpClientAdapter = adapter;
    return dio;
  }

  // The bare one repeats a call after a token refresh, and a repeated stream call is refused as a stream too: its
  // refusal is read here, so the repeat reports the same codes as the first try.
  final bare = build()..interceptors.addAll(common);
  final main = build()
    ..interceptors.addAll([
      ...common,
      AuthInterceptor(storage: tokens, refresher: DioTokenRefresher(bare), retryDio: bare, events: events),
    ]);
  return ApiClient(main, events: events);
}
