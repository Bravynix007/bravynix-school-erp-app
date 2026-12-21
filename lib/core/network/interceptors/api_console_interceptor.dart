import 'dart:convert';
import 'dart:typed_data';

import 'package:bravynix_school_erp/core/network/interceptors/headers_interceptor.dart';
import 'package:bravynix_school_erp/core/utils/print_colored.dart';
import 'package:dio/dio.dart';

/// Logs each HTTP attempt. Scalar payload values are private by default.
class ApiConsoleInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final uri = options.uri;
    final id = _id(options);
    printColored('[URL $id] ${options.method} ${uri.origin}${uri.path}', color: PrintColor.cyan);
    printColored(
      '[REQ $id] query=${jsonEncode(_preview(options.queryParameters))} body=${jsonEncode(_preview(options.data))}',
      color: PrintColor.yellow,
    );
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _response(response.requestOptions, response.statusCode, response.data);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _response(err.requestOptions, err.response?.statusCode, err.response?.data, failure: err.type.name);
    handler.next(err);
  }

  static String _id(RequestOptions options) => options.headers[HeadersInterceptor.requestIdHeader]?.toString() ?? '-';

  static void _response(RequestOptions options, int? status, Object? body, {String? failure}) {
    printColored('[RES ${_id(options)}] ${status ?? 'no HTTP status'} ${failure ?? ''} ${jsonEncode(_preview(body))}');
  }

  // Include only diagnostic values. Free text, signed URLs, tokens, and records stay out of console history.
  static Object? _preview(Object? value, {String? field, int depth = 0}) {
    if (value == null) return null;
    if (value is Uint8List) return '<${value.length} bytes>';
    if (value is List) return '<${value.length} items>';
    if (value is ResponseBody || value is Stream) return '<stream>';
    if (value is FormData) return '<multipart>';
    if (value is Map && depth < 3) {
      return {
        for (final entry in value.entries.take(12))
          if (entry.key is String && _fieldName.hasMatch(entry.key as String))
            entry.key as String: _preview(entry.value, field: entry.key as String, depth: depth + 1),
        if (value.length > 12) '…': '<more fields>',
      };
    }
    if (value is int && _counts.contains(field)) return value;
    if (field == 'success' && value is bool) return value;
    if (field == 'code' && value is String && _errorCode.hasMatch(value)) return value;
    return '<redacted>';
  }

  static final _fieldName = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]{0,40}$');
  static final _errorCode = RegExp(r'^[A-Z][A-Z_]{1,63}$');
  static const _counts = {'page', 'pageSize', 'totalPages', 'totalCount'};
}
