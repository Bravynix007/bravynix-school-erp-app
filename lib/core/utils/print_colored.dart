import 'dart:math' as math;

import 'package:flutter/foundation.dart';

enum PrintColor {
  cyan(36),
  yellow(33),
  green(32);

  new(this.code);
  final int code;
}

/// Android cuts a log line off at about 1,000 characters, so a longer one (a token, a long text) is printed in parts.
const _maxLine = 800;

/// Resets the terminal colour on every line, so later messages keep their own colour.
void printColored(String text, {PrintColor color = PrintColor.green}) {
  if (!kDebugMode) return;
  for (final line in text.split('\n')) {
    var start = 0;
    do {
      final end = math.min(start + _maxLine, line.length);
      debugPrint('\x1B[${color.code}m${line.substring(start, end)}\x1B[0m');
      start = end;
    } while (start < line.length);
  }
}
