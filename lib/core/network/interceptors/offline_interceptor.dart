import 'dart:io';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/network_status.dart';
import 'package:dio/dio.dart';

/// Says why a call got no answer at all: when the phone also has no network, the failure becomes [ApiFailure.offline],
/// so each screen says "No internet" instead of "Can't reach the server". Every call is still sent, because the
/// phone's own answer is a guess (some VPNs and phones report no network when there is one): a wrong guess may only
/// change the words, never stop a call.
class OfflineInterceptor extends Interceptor {
  new(this._network);

  final NetworkStatus _network;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final noAnswer =
        err.type == DioExceptionType.connectionError ||
        (err.type == DioExceptionType.unknown && err.error is SocketException);
    if (noAnswer && !await _network.online) {
      handler.next(err.copyWith(type: DioExceptionType.connectionError, error: const ApiFailure.offline()));
    } else {
      handler.next(err);
    }
  }
}
