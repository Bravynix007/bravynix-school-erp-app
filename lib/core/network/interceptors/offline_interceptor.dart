import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/network_status.dart';
import 'package:dio/dio.dart';

/// Refuses every call at once while the phone has no network, as [ApiFailure.offline], so each screen says "No internet
/// connection" instead of waiting out the timeout.
class OfflineInterceptor extends Interceptor {
  new(this._network);

  final NetworkStatus _network;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (await _network.online) {
      handler.next(options);
    } else {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: const ApiFailure.offline(),
        ),
      );
    }
  }
}
