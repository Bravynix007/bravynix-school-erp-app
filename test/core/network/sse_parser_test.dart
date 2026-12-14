import 'dart:async';
import 'dart:convert';

import 'package:bravynix_school_erp/core/network/sse_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Stream<List<int>> bytes(List<String> chunks) => Stream.fromIterable([for (final chunk in chunks) utf8.encode(chunk)]);

  Future<List<(String, String)>> read(List<String> chunks) async => [
    await for (final event in parseSse(bytes(chunks))) (event.event, event.data),
  ];

  test('reads an event with its name and data', () async {
    expect(await read(['event: delta\ndata: {"text":"Hi"}\n\n']), [('delta', '{"text":"Hi"}')]);
  });

  test('an event with no name is a message, and data lines are joined with a newline', () async {
    expect(await read(['data: one\ndata: two\n\n']), [('message', 'one\ntwo')]);
  });

  test('skips comments and an event with no data, and strips one space only', () async {
    expect(await read([': ping\n\nevent: x\n\ndata:  two spaces\n\n']), [('message', ' two spaces')]);
  });

  test('puts together an event cut anywhere, a character and CRLF lines included', () async {
    const text = 'event: delta\r\ndata: {"text":"नमस्ते"}\r\n\r\n';
    final all = utf8.encode(text);
    final split = [all.sublist(0, 30), all.sublist(30)];
    final events = await parseSse(Stream.fromIterable(split)).toList();
    expect(events.single.event, 'delta');
    expect(events.single.data, '{"text":"नमस्ते"}');
  });

  test('drops an event the stream ended inside of', () async {
    expect(await read(['event: done\ndata: {"a":1}\n\nevent: delta\ndata: {"te']), [('done', '{"a":1}')]);
  });

  test('reads several events of one chunk in order', () async {
    final events = await read(['event: start\ndata: 1\n\nevent: delta\ndata: 2\n\nevent: done\ndata: 3\n\n']);
    expect(events.map((e) => e.$1), ['start', 'delta', 'done']);
  });
}
