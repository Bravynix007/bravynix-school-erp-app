import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeReply = ({int status, Object? body, Map<String, String> headers});

FakeReply okReply(Object? data, {String code = 'OK', int status = 200, Map<String, Object?>? meta}) => (
  status: status,
  body: {
    'success': true,
    'statusCode': status,
    'code': code,
    'message': 'OK',
    'data': data,
    'meta': meta,
    'requestId': 'req-1',
  },
  headers: const {},
);

FakeReply errorReply(
  int status,
  String code, {
  Map<String, Object?> extra = const {},
  Map<String, String> headers = const {},
}) => (
  status: status,
  body: {
    'success': false,
    'statusCode': status,
    'code': code,
    'message': code,
    'data': null,
    'meta': null,
    'requestId': 'req-2',
    ...extra,
  },
  headers: headers,
);

/// A file, as an endpoint outside the envelope answers one. The adapter sends a body of bytes as it is.
FakeReply fileReply(List<int> bytes) =>
    (status: 200, body: Uint8List.fromList(bytes), headers: const {'content-type': 'application/pdf'});

/// A Dio adapter that answers from a handler and records every request.
class FakeHttpAdapter implements HttpClientAdapter {
  new(this.handler);

  final Future<FakeReply> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  List<String> get paths => [for (final request in requests) request.uri.path];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = await handler(options);
    final headers = {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      for (final entry in reply.headers.entries) entry.key: [entry.value],
    };
    return switch (reply.body) {
      final Uint8List bytes => ResponseBody.fromBytes(bytes, reply.status, headers: headers),
      final body => ResponseBody.fromString(jsonEncode(body), reply.status, headers: headers),
    };
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> bodyOf(RequestOptions options) => options.data! as Map<String, Object?>;
