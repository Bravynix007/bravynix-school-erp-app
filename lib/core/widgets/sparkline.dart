import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A small line of how a figure moved, with the area under it fading out and a dot on the last point. It is a picture
/// of the figure beside it, not a way to read values off it, so it has no axes; [semanticLabel] says in words what it
/// shows ("Students over the last 8 weeks, 1,150 to 1,240") and the picture itself is hidden from screen readers.
/// [color] is the line, the dot and the area's start; on a filled tile it is the colour of the text on it.
class Sparkline extends StatelessWidget {
  const new({required this.values, required this.color, required this.semanticLabel, this.height = 48, super.key})
    : assert(values.length >= 2, 'A line needs two points');

  final List<num> values;
  final Color color;
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _SparklinePainter(values: values, color: color),
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const new({required this.values, required this.color});

  final List<num> values;
  final Color color;

  static const _strokeWidth = 2.5;
  static const _dotRadius = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    // Room for the stroke and the dot at the edges, so neither is cut.
    const inset = _dotRadius + 1;
    final width = size.width - inset * 2;
    final height = size.height - inset * 2;
    // As doubles: a list of ints passed as numbers cannot be reduced by a function of numbers.
    final shown = [for (final value in values) value.toDouble()];
    final low = shown.reduce(math.min);
    final high = shown.reduce(math.max);
    final span = high - low;
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          inset + width * i / (values.length - 1),
          // A line that did not move runs along the middle.
          inset + height * (span == 0 ? 0.5 : 1 - (shown[i] - low) / span),
        ),
    ];
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      line.lineTo(point.dx, point.dy);
    }
    final area = Path.from(line)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        line,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = _strokeWidth
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(points.last, _dotRadius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) => old.color != color || !_same(old.values, values);

  static bool _same(List<num> a, List<num> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
