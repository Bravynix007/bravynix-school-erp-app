import 'dart:convert';
import 'dart:typed_data';

import 'package:bravynix_school_erp/core/utils/print_colored.dart';
import 'package:dio/dio.dart';

/// Debug builds only: prints each HTTP attempt, once it ends, as one block with the real data, tokens included. Aadhaar
/// numbers are the exception: they are never logged (API design 10.9).
class ApiConsoleInterceptor extends Interceptor {
  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _print(response.requestOptions, '${response.statusCode}', response.data);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    // With no answer there is no body: the reason stands in its place.
    _print(
      err.requestOptions,
      '${response?.statusCode ?? 'no answer'} (${err.type.name})',
      response == null ? '${err.error ?? err.message}' : response.data,
    );
    handler.next(err);
  }

  static void _print(RequestOptions options, String status, Object? response) {
    final uri = options.uri;
    // STF-12 and STU-11 answer with a full Aadhaar number as `value`.
    final reveal = uri.path.endsWith('/identity/reveal');
    printColored(
      '--------------------------------------------${options.method} ${uri.path}'
      '----------------------------------------\n'
      'Url : $uri',
      color: PrintColor.cyan,
    );
    printColored('Req body : ${_text(options.data)}', color: PrintColor.yellow);
    printColored('status code : $status\nResponse : ${_text(response, reveal: reveal)}');
  }

  static String _text(Object? body, {bool reveal = false}) => switch (body) {
    String() => body,
    ResponseBody() => '<stream>',
    Uint8List() => '<${body.length} bytes>',
    _ => _json.convert(_withoutAadhaar(body, reveal: reveal)),
  };

  static const _json = JsonEncoder.withIndent('  ');

  static Object? _withoutAadhaar(Object? value, {required bool reveal}) => switch (value) {
    Map() => {
      for (final MapEntry(:key, value: entry) in value.entries)
        key: entry != null && (key == 'aadhaar' || key == 'aadhaarNumber' || (reveal && key == 'value'))
            ? '<hidden>'
            : _withoutAadhaar(entry, reveal: reveal),
    },
    List() => [for (final item in value) _withoutAadhaar(item, reveal: reveal)],
    _ => value,
  };
}
