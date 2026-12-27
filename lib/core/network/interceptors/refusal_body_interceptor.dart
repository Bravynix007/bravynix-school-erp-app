import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A call that asks for a stream or for bytes (`ResponseType.stream`, `ResponseType.bytes`) gets the body of a refusal
/// in that form too. This reads it and puts the decoded JSON back as the error's data, so the interceptors after it,
/// and the client, see the envelope of the refusal as they do for any other call (API design 7.1).
class RefusalBodyInterceptor extends Interceptor {
  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final response = err.response;
    final body = response?.data;
    if (response == null || (body is! ResponseBody && body is! Uint8List)) return handler.next(err);
    Object? decoded;
    try {
      final text = body is ResponseBody ? await utf8.decodeStream(body.stream) : utf8.decode(body! as Uint8List);
      decoded = jsonDecode(text);
    } on Object {
      decoded = null;
    }
    response.data = decoded;
    handler.next(err);
  }
}
