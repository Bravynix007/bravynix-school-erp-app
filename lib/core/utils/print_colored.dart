import 'dart:math' as math;

import 'package:flutter/foundation.dart';

enum PrintColor {
  cyan(36),
  yellow(33),
  green(32);

  new(this.code);
  final int code;
}

/// Android cuts a log line off at 1,023 bytes, so a longer one (a token, a long text) is printed in parts. A character
/// takes up to 4 bytes, so a part holds 250.
const _maxLine = 250;

/// Resets the terminal colour on every line, so later messages keep their own colour.
void printColored(String text, {PrintColor color = PrintColor.green}) {
  if (!kDebugMode) return;
  for (final line in text.split('\n')) {
    final runes = line.runes.toList();
    var start = 0;
    do {
      final end = math.min(start + _maxLine, runes.length);
      debugPrint('\x1B[${color.code}m${String.fromCharCodes(runes, start, end)}\x1B[0m');
      start = end;
    } while (start < runes.length);
  }
}
