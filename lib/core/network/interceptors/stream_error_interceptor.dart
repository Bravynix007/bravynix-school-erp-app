import 'dart:convert';

import 'package:dio/dio.dart';

/// A call that asks for a stream (`ResponseType.stream`) gets the body of a refusal as a stream too. This reads it and
/// puts the decoded JSON back as the error's data, so the interceptors after it, and the client, see the envelope of
/// the refusal as they do for any other call (API design 7.1).
class StreamErrorInterceptor extends Interceptor {
  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final response = err.response;
    final body = response?.data;
    if (response == null || body is! ResponseBody) return handler.next(err);
    Object? decoded;
    try {
      final text = await utf8.decodeStream(body.stream);
      decoded = jsonDecode(text);
    } on Object {
      decoded = null;
    }
    response.data = decoded;
    handler.next(err);
  }
}
