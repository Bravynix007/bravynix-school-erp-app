import 'dart:math' as math;

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:flutter/material.dart';

/// Draws the picture of a lesson in the app's colours. Words are laid out as text wherever they can be, so they grow
/// with the phone's text size; only the labels beside a shape are painted.
class AiPictureView extends StatelessWidget {
  const new(this.picture, {super.key});

  final AiPicture picture;

  @override
  Widget build(BuildContext context) => switch (picture) {
    final AiFraction fraction => _Fraction(fraction),
    final AiNumberLine line => _NumberLine(line),
    final AiTriangle triangle => _Triangle(triangle),
    final AiRectangle rectangle => _Rectangle(rectangle),
    final AiCircle circle => _Circle(circle),
    final AiLineGraph graph => _LineGraph(graph),
    final AiBarChart chart => _BarChart(chart),
    final AiStages stages => _Stages(stages),
  };
}

/// What the painters draw with.
@immutable
class _Ink {
  const new({required this.line, required this.accent, required this.wash, required this.text, required this.scaler});

  final Color line;
  final Color accent;
  final Color wash;
  final TextStyle text;
  final TextScaler scaler;

  Paint get stroke => Paint()
    ..color = accent
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  Paint get fill => Paint()..color = wash;

  Paint get thin => Paint()
    ..color = line
    ..strokeWidth = 1.5;

  /// Lays out a label; a painted label stops growing at one and a half times, so it stays beside what it names. A word
  /// longer than [maxWidth] makes the label as wide as the word, so that it is not broken in half.
  TextPainter label(String text, {double maxWidth = 120}) {
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      textScaler: scaler.clamp(maxScaleFactor: 1.5),
    );
    var room = maxWidth;
    for (final word in text.split(' ')) {
      painter
        ..text = TextSpan(text: word, style: this.text)
        ..layout();
      room = math.max(room, painter.width.ceilToDouble());
    }
    return painter
      ..text = TextSpan(text: text, style: this.text)
      ..layout(maxWidth: room);
  }

  @override
  bool operator ==(Object other) =>
      other is _Ink &&
      other.line == line &&
      other.accent == accent &&
      other.wash == wash &&
      other.text == text &&
      other.scaler == scaler;

  @override
  int get hashCode => Object.hash(line, accent, wash, text, scaler);
}

_Ink _inkOf(BuildContext context) {
  final theme = Theme.of(context);
  return _Ink(
    line: AppColors.inkTertiary,
    accent: theme.colorScheme.primary,
    wash: theme.colorScheme.secondaryContainer,
    text: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurface),
    scaler: MediaQuery.textScalerOf(context),
  );
}

/// A painted picture as wide as the card.
class _Painted extends StatelessWidget {
  const new({required this.height, required this.painter, super.key});

  final double height;
  final CustomPainter Function(_Ink ink) painter;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: height,
    child: CustomPaint(painter: painter(_inkOf(context))),
  );
}

/// The colour of a part of a picture, beside what it stands for.
class _Legend extends StatelessWidget {
  const new({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: scheme.primary),
          ),
        ),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
      ],
    );
  }
}

class _Fraction extends StatelessWidget {
  const new(this.fraction);

  final AiFraction fraction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final AiFraction(:bar, :parts, :shaded, :shadedLabel, :restLabel) = fraction;
    return Column(
      children: [
        if (bar)
          Row(
            children: [
              for (var index = 0; index < parts; index++)
                Expanded(
                  child: Container(
                    key: ValueKey('aiPicture.piece.$index'),
                    height: 40,
                    decoration: BoxDecoration(
                      color: index < shaded ? scheme.primary : scheme.secondaryContainer,
                      border: Border.all(color: scheme.surface),
                    ),
                  ),
                ),
            ],
          )
        else
          SizedBox.square(
            dimension: 140,
            child: CustomPaint(key: const Key('aiPicture.pie'), painter: _PiePainter(parts, shaded, _inkOf(context))),
          ),
        if (shadedLabel != null || restLabel != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: [
              if (shadedLabel != null) _Legend(color: scheme.primary, label: shadedLabel),
              if (restLabel != null) _Legend(color: scheme.secondaryContainer, label: restLabel),
            ],
          ),
        ],
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  new(this.parts, this.shaded, this.ink);

  final int parts;
  final int shaded;
  final _Ink ink;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    final slice = 2 * math.pi / parts;
    for (var index = 0; index < parts; index++) {
      // From the top, clockwise.
      final start = -math.pi / 2 + index * slice;
      final fill = index < shaded ? (Paint()..color = ink.accent) : ink.fill;
      canvas.drawArc(circle, start, slice, true, fill);
      if (parts > 1) {
        final end = circle.center + Offset(math.cos(start), math.sin(start)) * (circle.width / 2);
        canvas.drawLine(circle.center, end, ink.thin);
      }
    }
    canvas.drawOval(circle, ink.stroke);
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.parts != parts || old.shaded != shaded || old.ink != ink;
}

class _NumberLine extends StatelessWidget {
  const new(this.line);

  final AiNumberLine line;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = _NumberLinePainter(line, _inkOf(context), constraints.maxWidth);
      return CustomPaint(
        key: const Key('aiPicture.numberLine'),
        size: Size(constraints.maxWidth, painter.height),
        painter: painter,
      );
    },
  );
}

/// The line with its numbers below and its marked points named above. Names that would run into each other are put on
/// rows of their own, so the picture is as tall as its names need.
class _NumberLinePainter extends CustomPainter {
  new(this.line, this.ink, this.width) {
    _placeNames();
    _placeNumbers();
  }

  final AiNumberLine line;
  final _Ink ink;
  final double width;

  static const _margin = 16.0;

  /// The room between the line and the words above and below it.
  static const _gap = 10.0;

  /// Each name with its left edge and its row, the lowest row first.
  final _names = <(TextPainter, double, int)>[];
  final _rowHeights = <double>[];
  final _numbers = <(TextPainter, double)>[];

  double get _axis => _rowHeights.fold<double>(0, (sum, height) => sum + height) + _gap;

  double get height => _axis + _gap + _numbers.map((number) => number.$1.height).fold(0, math.max);

  double _at(double value) => _margin + (width - 2 * _margin) * (value - line.from) / (line.to - line.from);

  int get _steps => ((line.to - line.from) / line.step + 1e-9).floor();

  void _placeNames() {
    final ends = <double>[];
    for (final point in [...line.points]..sort((a, b) => a.value.compareTo(b.value))) {
      final name = ink.label(point.label ?? pictureNumber(point.value));
      final left = (_at(point.value) - name.width / 2).clamp(0.0, math.max(0, width - name.width)).toDouble();
      var row = ends.indexWhere((end) => end + AppSpacing.xxs <= left);
      if (row < 0) {
        row = ends.length;
        ends.add(0);
        _rowHeights.add(0);
      }
      ends[row] = left + name.width;
      _rowHeights[row] = math.max(_rowHeights[row], name.height);
      _names.add((name, left, row));
    }
  }

  /// Every tick is drawn; when the numbers would run into each other, every second (or third...) one is written,
  /// counted from zero.
  void _placeNumbers() {
    final values = [for (var index = 0; index <= _steps; index++) line.from + index * line.step];
    final numbers = [for (final value in values) ink.label(pictureNumber(value))];
    final spacing = _at(line.from + line.step) - _at(line.from);
    final widest = numbers.map((number) => number.width).reduce(math.max);
    final stride = math.max(1, ((widest + AppSpacing.xxs) / spacing).ceil());
    final first = (line.from / line.step).round();
    for (final (index, number) in numbers.indexed) {
      if ((first + index) % stride == 0) _numbers.add((number, _at(values[index])));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final axis = _axis;
    canvas.drawLine(Offset(0, axis), Offset(size.width, axis), ink.thin);
    for (var index = 0; index <= _steps; index++) {
      final x = _at(line.from + index * line.step);
      canvas.drawLine(Offset(x, axis - 6), Offset(x, axis + 6), ink.thin);
    }
    for (final (number, x) in _numbers) {
      number.paint(canvas, Offset(x - number.width / 2, axis + _gap));
    }
    for (final point in line.points) {
      canvas.drawCircle(Offset(_at(point.value), axis), 6, Paint()..color = ink.accent);
    }
    for (final (name, left, row) in _names) {
      final below = _rowHeights.take(row).fold<double>(0, (sum, height) => sum + height);
      name.paint(canvas, Offset(left, axis - _gap - below - name.height));
    }
  }

  @override
  bool shouldRepaint(_NumberLinePainter old) => old.line != line || old.ink != ink || old.width != width;
}

class _Triangle extends StatelessWidget {
  const new(this.triangle);

  final AiTriangle triangle;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = _TrianglePainter(triangle, _inkOf(context), constraints.maxWidth);
      return CustomPaint(
        key: const Key('aiPicture.triangle'),
        size: Size(constraints.maxWidth, painter.height),
        painter: painter,
      );
    },
  );
}

/// A triangle with each side named outside it. The room around it grows with the names, so that the shape keeps its
/// size and the picture grows taller instead.
class _TrianglePainter extends CustomPainter {
  new(this.triangle, this.ink, this.width) {
    _place();
  }

  final AiTriangle triangle;
  final _Ink ink;
  final double width;

  /// How tall the shape itself may be, and how wide it is at least left to be.
  static const _shapeHeight = 116.0;
  static const _leastShape = 56.0;

  /// The corners on the card.
  late final List<Offset> _at;

  /// For each side, the two corners it joins.
  late final List<(int, int)> _ends;
  late final List<TextPainter> _names;

  /// Where each name is written.
  late final List<Offset> _namesAt;
  late final double height;

  /// The corners in the triangle's own units, y upwards, and for each side the two corners it joins.
  (List<Offset>, List<(int, int)>) _shape() {
    final sides = triangle.sides;
    if (triangle.rightAngle) {
      final longest = sides.indexOf(sides.reduce(math.max));
      final legs = [0, 1, 2]..remove(longest);
      final [upright, flat] = legs;
      final corners = [Offset.zero, Offset(sides[flat], 0), Offset(0, sides[upright])];
      final ends = List.filled(3, (0, 0));
      ends[flat] = (0, 1);
      ends[upright] = (0, 2);
      ends[longest] = (1, 2);
      return (corners, ends);
    }
    // The third side lies at the bottom; the first is on the right and the second on the left.
    final [a, b, c] = sides;
    final x = (b * b - a * a + c * c) / (2 * c);
    final y = math.sqrt(math.max(0, b * b - x * x));
    return ([Offset.zero, Offset(c, 0), Offset(x, y)], [(1, 2), (0, 2), (0, 1)]);
  }

  void _place() {
    final (corners, ends) = _shape();
    _ends = ends;
    // The side along the bottom has the whole width for its name, the other two a third.
    _names = [
      for (final (index, text) in triangle.labels.indexed)
        ink.label(text, maxWidth: ends[index] == (0, 1) ? width : width / 3),
    ];
    final left = corners.map((p) => p.dx).reduce(math.min);
    final right = corners.map((p) => p.dx).reduce(math.max);
    final top = corners.map((p) => p.dy).reduce(math.max);
    // The second and third corner join the side on the right, the first and third the side on the left. Each gets the
    // room its name needs, leaving the shape at least a little of the width.
    double roomFor((int, int) side) => math.max(64, _names[ends.indexOf(side)].width + 8);
    var leftRoom = roomFor((0, 2));
    var rightRoom = roomFor((1, 2));
    final squeeze = math.min<double>(1, (width - _leastShape) / (leftRoom + rightRoom));
    leftRoom *= squeeze;
    rightRoom *= squeeze;
    final room = width - leftRoom - rightRoom;
    final scale = math.min(room / (right - left), _shapeHeight / top);
    // Placed with the top of the shape at nought, then moved down by what stands above it.
    final base = top * scale;
    final shift = Offset(leftRoom + (room - (right - left) * scale) / 2, base);
    final shape = [for (final p in corners) shift + Offset((p.dx - left) * scale, -p.dy * scale)];
    final names = [for (var index = 0; index < 3; index++) _nameAt(index, shape, base)];
    var highest = 0.0;
    var lowest = base;
    for (final (index, at) in names.indexed) {
      if (triangle.labels[index].isEmpty) continue;
      highest = math.min(highest, at.dy);
      lowest = math.max(lowest, at.dy + _names[index].height);
    }
    final down = Offset(0, AppSpacing.xs - highest);
    _at = [for (final corner in shape) corner + down];
    _namesAt = [for (final at in names) at + down];
    height = lowest - highest + 2 * AppSpacing.xs;
  }

  /// Outside its side, at right angles to it, and within the picture.
  Offset _nameAt(int index, List<Offset> shape, double base) {
    final (from, to) = _ends[index];
    final label = _names[index];
    final middle = (shape[0] + shape[1] + shape[2]) / 3;
    final side = (shape[from] + shape[to]) / 2;
    final along = shape[to] - shape[from];
    var out = Offset(-along.dy, along.dx) / along.distance;
    if ((side - middle).dx * out.dx + (side - middle).dy * out.dy < 0) out = -out;
    // Far enough that no corner of the name crosses the side, however it slopes.
    final centre = side + out * (out.dx.abs() * label.width / 2 + out.dy.abs() * label.height / 2 + 6);
    final corner = centre - Offset(label.width / 2, label.height / 2);
    // The upright and slanting sides meet at the third corner: their names keep to their own side of it.
    final meeting = shape[2].dx;
    final x = switch (_ends[index]) {
      (0, 2) => math.min(corner.dx, meeting - label.width - 2),
      (1, 2) => math.max(corner.dx, meeting + 2),
      _ => corner.dx,
    };
    // Theirs also end above the bottom edge, clear of the name under it.
    return Offset(
      x.clamp(0.0, math.max(0, width - label.width)).toDouble(),
      _ends[index] == (0, 1) ? corner.dy : math.min(corner.dy, base - label.height),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addPolygon(_at, true);
    canvas
      ..drawPath(path, ink.fill)
      ..drawPath(path, ink.stroke);
    if (triangle.rightAngle) {
      const mark = 12.0;
      final corner = _at[0];
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx + mark, corner.dy)
          ..lineTo(corner.dx + mark, corner.dy - mark)
          ..lineTo(corner.dx, corner.dy - mark),
        ink.stroke,
      );
    }
    for (final (index, name) in _names.indexed) {
      if (triangle.labels[index].isNotEmpty) name.paint(canvas, _namesAt[index]);
    }
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.triangle != triangle || old.ink != ink || old.width != width;
}

class _Rectangle extends StatelessWidget {
  const new(this.rectangle);

  final AiRectangle rectangle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final AiRectangle(:width, :height, :widthLabel, :heightLabel) = rectangle;
    // The shape keeps within 180 by 140, whichever side is the longer.
    final scale = math.min(180 / width, 140 / height);
    return Column(
      children: [
        Container(
          key: const Key('aiPicture.rectangle'),
          width: width * scale,
          height: height * scale,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            border: Border.all(color: scheme.primary, width: 2),
          ),
        ),
        // Each side is named under the shape, with an arrow along the way it runs, so a long name has the whole card.
        if (widthLabel != null) _SideLabel(icon: Icons.swap_horiz, label: widthLabel),
        if (heightLabel != null) _SideLabel(icon: Icons.swap_vert, label: heightLabel),
      ],
    );
  }
}

class _SideLabel extends StatelessWidget {
  const new({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xxs),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
      ],
    ),
  );
}

class _Circle extends StatelessWidget {
  const new(this.circle);

  final AiCircle circle;

  @override
  Widget build(BuildContext context) {
    final AiCircle(:radiusLabel, :diameterLabel) = circle;
    return Column(
      children: [
        SizedBox.square(
          dimension: 140,
          child: CustomPaint(
            key: const Key('aiPicture.circle'),
            painter: _CirclePainter(
              radius: radiusLabel != null || diameterLabel == null,
              diameter: diameterLabel != null,
              ink: _inkOf(context),
            ),
          ),
        ),
        // Each length is named under the circle, with an arrow along the way its line runs.
        if (radiusLabel != null) _SideLabel(icon: Icons.north_east, label: radiusLabel),
        if (diameterLabel != null) _SideLabel(icon: Icons.swap_horiz, label: diameterLabel),
      ],
    );
  }
}

/// A circle with the lines that are named: its radius to the upper right, its diameter across. One with neither name has
/// its radius.
class _CirclePainter extends CustomPainter {
  new({required this.radius, required this.diameter, required this.ink});

  final bool radius;
  final bool diameter;
  final _Ink ink;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final length = size.shortestSide / 2 - 2;
    canvas
      ..drawCircle(centre, length, ink.fill)
      ..drawCircle(centre, length, ink.stroke)
      ..drawCircle(centre, 4, Paint()..color = ink.accent);
    if (radius) {
      canvas.drawLine(centre, centre + Offset(math.cos(-math.pi / 4), math.sin(-math.pi / 4)) * length, ink.stroke);
    }
    if (diameter) {
      canvas.drawLine(centre - Offset(length, 0), centre + Offset(length, 0), ink.stroke);
    }
  }

  @override
  bool shouldRepaint(_CirclePainter old) => old.radius != radius || old.diameter != diameter || old.ink != ink;
}

class _LineGraph extends StatelessWidget {
  const new(this.graph);

  final AiLineGraph graph;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    final AiLineGraph(:xLabel, :yLabel) = graph;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (yLabel != null) Text(yLabel, style: style),
        _Painted(key: const Key('aiPicture.graph'), height: 170, painter: (ink) => _LineGraphPainter(graph, ink)),
        if (xLabel != null) Text(xLabel, style: style, textAlign: TextAlign.end),
      ],
    );
  }
}

class _LineGraphPainter extends CustomPainter {
  new(this.graph, this.ink);

  final AiLineGraph graph;
  final _Ink ink;

  @override
  void paint(Canvas canvas, Size size) {
    final ys = [for (final (_, y) in graph.points) y];
    final lowest = math.min<double>(0, ys.reduce(math.min));
    final highest = math.max<double>(0, ys.reduce(math.max));
    final first = graph.points.first.$1;
    final last = graph.points.last.$1;
    final span = highest == lowest ? 1.0 : highest - lowest;
    final top = ink.label(pictureNumber(highest));
    final bottom = ink.label(pictureNumber(lowest));
    final left = math.max(top.width, bottom.width) + 8;
    final right = size.width - 12;
    final ceiling = top.height / 2 + 4;
    final floor = size.height - bottom.height - 8;
    Offset at((double, double) point) => Offset(
      left + (right - left) * (point.$1 - first) / (last - first),
      floor - (floor - ceiling) * (point.$2 - lowest) / span,
    );
    final zero = floor - (floor - ceiling) * (0 - lowest) / span;
    canvas
      ..drawLine(Offset(left, ceiling), Offset(left, floor), ink.thin)
      ..drawLine(Offset(left, zero), Offset(right, zero), ink.thin);
    top.paint(canvas, Offset(0, ceiling - top.height / 2));
    if (highest != lowest) bottom.paint(canvas, Offset(0, floor - bottom.height / 2));
    final path = Path()..addPolygon([for (final point in graph.points) at(point)], false);
    canvas.drawPath(path, ink.stroke);
    var free = double.negativeInfinity;
    for (final point in graph.points) {
      final spot = at(point);
      canvas.drawCircle(spot, 4, Paint()..color = ink.accent);
      final label = ink.label(pictureNumber(point.$1));
      final x = (spot.dx - label.width / 2).clamp(0.0, size.width - label.width);
      if (x > free) {
        label.paint(canvas, Offset(x, floor + 4));
        free = x + label.width + 4;
      }
    }
  }

  @override
  bool shouldRepaint(_LineGraphPainter old) => old.graph != graph || old.ink != ink;
}

class _BarChart extends StatelessWidget {
  const new(this.chart);

  final AiBarChart chart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall;
    final most = chart.bars.map((bar) => bar.value).reduce(math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chart.yLabel case final label?) Text(label, style: theme.textTheme.labelLarge),
        for (final (index, bar) in chart.bars.indexed) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(bar.label ?? '', style: style),
          Row(
            children: [
              Expanded(
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: most == 0 ? 0 : bar.value / most,
                  child: Container(key: ValueKey('aiPicture.bar.$index'), height: 16, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(pictureNumber(bar.value), style: style),
            ],
          ),
        ],
      ],
    );
  }
}

/// A cycle of four stages goes round a square when its words fit two boxes side by side; every other cycle and flow
/// runs down the card.
class _Stages extends StatelessWidget {
  const new(this.stages);

  final AiStages stages;

  static const _arrow = 20.0;

  /// Whether no word of the stages would be broken in a box of half the width.
  bool _fitSquare(BuildContext context, double width) {
    final theme = Theme.of(context).textTheme;
    final room = (width - _arrow) / 2 - 2 * AppSpacing.xs;
    return stages.items.indexed.every((entry) {
      final (index, item) = entry;
      return longestWordWidth(context, _StageBox.titleOf(index + 1, item), theme.labelLarge) <= room &&
          longestWordWidth(context, item.note ?? '', theme.bodySmall) <= room;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AiStages(:items, :cycle) = stages;
    final accent = Theme.of(context).colorScheme.primary;
    Widget box(int index) => _StageBox(number: index + 1, stage: items[index]);
    Widget arrow(IconData icon) => Icon(icon, size: _arrow, color: accent);
    Widget row(Widget first, IconData between, Widget second) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: first),
          arrow(between),
          Expanded(child: second),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (cycle && items.length == 4 && _fitSquare(context, constraints.maxWidth)) {
          return Column(
            key: const Key('aiPicture.cycle'),
            children: [
              row(box(0), Icons.arrow_forward, box(1)),
              Row(
                children: [
                  Expanded(child: arrow(Icons.arrow_upward)),
                  Expanded(child: arrow(Icons.arrow_downward)),
                ],
              ),
              row(box(3), Icons.arrow_back, box(2)),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) arrow(Icons.arrow_downward),
              box(index),
            ],
            // Back to the first.
            if (cycle)
              Row(
                key: const Key('aiPicture.again'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  arrow(Icons.replay),
                  const SizedBox(width: AppSpacing.xxs),
                  Text('1', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _StageBox extends StatelessWidget {
  const new({required this.number, required this.stage});

  final int number;
  final AiStage stage;

  static String titleOf(int number, AiStage stage) => '$number. ${stage.title}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            titleOf(number, stage),
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSecondaryContainer),
          ),
          if (stage.note case final note?)
            Text(note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSecondaryContainer)),
        ],
      ),
    );
  }
}
