import 'package:flutter/foundation.dart';

enum PrintColor {
  cyan(36),
  yellow(33),
  green(32);

  new(this.code);
  final int code;
}

/// Resets the terminal colour on every line, so later messages keep their own colour.
void printColored(String text, {PrintColor color = PrintColor.green}) {
  if (!kDebugMode) return;
  for (final line in text.split('\n')) {
    debugPrint('\x1B[${color.code}m$line\x1B[0m');
  }
}
