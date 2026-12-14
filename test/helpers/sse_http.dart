import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'fake_http.dart';

/// A Dio adapter for a call that streams. A reply with an SSE body arrives in [chunks], one piece at a time; a refusal
/// is the envelope, as for any other call. Every request is recorded.
class SseHttpAdapter implements HttpClientAdapter {
  new({this.chunks = const [], this.refusal, this.status = 200, this.fail, this.hold = false});

  final List<String> chunks;
  final FakeReply? refusal;
  final int status;

  /// Ends the body with this error instead of closing it, as a dropped connection does.
  final Exception? fail;

  /// Keeps the body open after the last chunk, as a server that is still answering does.
  final bool hold;
  final List<RequestOptions> requests = [];

  /// The future Dio hands the adapter, which completes when the caller cancels the request.
  Future<void>? cancelFuture;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    this.cancelFuture = cancelFuture;
    final refusal = this.refusal;
    if (refusal != null) {
      return ResponseBody.fromString(
        jsonEncode(refusal.body),
        refusal.status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    Stream<Uint8List> body() async* {
      for (final chunk in chunks) {
        yield Uint8List.fromList(utf8.encode(chunk));
      }
      if (fail != null) throw fail!;
      if (hold) await Completer<void>().future;
    }

    return ResponseBody(
      body(),
      status,
      headers: {
        Headers.contentTypeHeader: ['text/event-stream'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// One event as the server writes it.
String sseEvent(String name, Map<String, Object?> data) => 'event: $name\ndata: ${jsonEncode(data)}\n\n';

/// A Dio adapter whose reply is chosen by [answer] for each request, for a call that is repeated: the first reply and
/// the repeat differ. A reply is the envelope of a refusal, or an ordinary answer.
class ScriptedHttpAdapter implements HttpClientAdapter {
  new(this.answer);

  final FakeReply Function(RequestOptions options) answer;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = answer(options);
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
