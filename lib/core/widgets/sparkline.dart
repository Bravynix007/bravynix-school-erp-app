import 'dart:math' as math;

import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:flutter/material.dart';

/// A small line of how a figure moved, with the area under it fading out and a dot on the last point. It is a picture
/// of the figure beside it, not a way to read values off it, so it has no axes; [semanticLabel] says in words what it
/// shows ("Students over the last 8 weeks, 1,150 to 1,240") and the picture itself is hidden from screen readers.
/// [color] is the line, the dot and the area's start; on a filled tile it is the colour of the text on it.
///
/// The line is drawn in when it first shows, and again when its values change, with the area fading in under it and the
/// dot riding its tip and pulsing once at the end. With reduced motion it is drawn at once.
class Sparkline extends StatefulWidget {
  const new({required this.values, required this.color, required this.semanticLabel, this.height = 48, super.key})
    : assert(values.length >= 2, 'A line needs two points');

  final List<num> values;
  final Color color;
  final String semanticLabel;
  final double height;

  @override
  State<Sparkline> createState() => _SparklineState();
}

class _SparklineState extends State<Sparkline> with SingleTickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _draw.value = 1;
    } else if (!_started) {
      _started = true;
      _draw.forward();
    }
  }

  @override
  void didUpdateWidget(Sparkline old) {
    super.didUpdateWidget(old);
    if (!_same(old.values, widget.values) && !reduceMotion(context)) _draw.forward(from: 0);
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: CustomPaint(
            painter: _SparklinePainter(values: widget.values, color: widget.color, progress: _draw),
          ),
        ),
      ),
    );
  }
}

bool _same(List<num> a, List<num> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class _SparklinePainter extends CustomPainter {
  new({required this.values, required this.color, required Animation<double> progress})
    : _progress = progress,
      super(repaint: progress);

  final List<num> values;
  final Color color;
  final Animation<double> _progress;

  /// When each part is drawn, as a share of the whole 900 ms: the line from 150 ms in, the area under it a little
  /// later, the dot's pulse at the end.
  static const _line = Interval(0.15, 0.8, curve: Curves.easeOutCubic);
  static const _fill = Interval(0.4, 0.9);
  static const _pulse = Interval(0.8, 1);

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
    final t = _progress.value;
    final metric = line.computeMetrics().first;
    final drawn = metric.length * _line.transform(t);
    final tip = metric.getTangentForOffset(drawn)?.position ?? points.first;
    // Once, as the line arrives: the dot swells by half and settles.
    final dotRadius = _dotRadius * (1 + 0.5 * math.sin(math.pi * _pulse.transform(t)));
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.35 * _fill.transform(t)),
              color.withValues(alpha: 0),
            ],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        metric.extractPath(0, drawn),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = _strokeWidth
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(tip, dotRadius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) => old.color != color || !_same(old.values, values);
}
