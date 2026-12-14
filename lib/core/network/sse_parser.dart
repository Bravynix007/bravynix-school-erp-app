import 'dart:convert';

/// One event of a `text/event-stream`: its name (`message` when it has none) and its data lines joined with a newline.
class SseEvent {
  const new({required this.event, required this.data});

  final String event;
  final String data;
}

/// Reads server-sent events from the bytes of a response (WHATWG HTML, "Server-sent events"): lines `event:` and
/// `data:`, a blank line ends an event, a line that starts with a colon is a comment, and one space after the colon is
/// not part of the value. An event without data is dropped. Bytes cut in the middle of a character are kept for the
/// next chunk.
Stream<SseEvent> parseSse(Stream<List<int>> bytes) async* {
  var event = 'message';
  final data = <String>[];
  // `bind`, not `transform`: a response delivers `Uint8List` chunks, and `transform` checks the stream's real type.
  final lines = const LineSplitter().bind(utf8.decoder.bind(bytes));
  await for (final line in lines) {
    if (line.isEmpty) {
      if (data.isNotEmpty) yield SseEvent(event: event, data: data.join('\n'));
      event = 'message';
      data.clear();
      continue;
    }
    if (line.startsWith(':')) continue;
    final colon = line.indexOf(':');
    final field = colon < 0 ? line : line.substring(0, colon);
    var value = colon < 0 ? '' : line.substring(colon + 1);
    if (value.startsWith(' ')) value = value.substring(1);
    switch (field) {
      case 'event':
        event = value;
      case 'data':
        data.add(value);
    }
  }
  // A stream that ends inside an event has not finished it: the event is dropped, as the standard says.
}
